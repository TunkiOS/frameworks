import CoreGraphics
import Foundation

// Draws a layer tree into a CGContext. All of the drawing is written once,
// against the context's own API, so that it runs wherever CoreGraphics
// does; nothing here knows about a screen.

/// A color every drawn color is multiplied by: the tint a replicator layer
/// gives each of its copies.
struct Tint {
    var red: CGFloat = 1, green: CGFloat = 1, blue: CGFloat = 1, alpha: CGFloat = 1

    var isIdentity: Bool { red == 1 && green == 1 && blue == 1 && alpha == 1 }

    func multiplied(by other: Tint) -> Tint {
        Tint(red: red * other.red, green: green * other.green, blue: blue * other.blue, alpha: alpha * other.alpha)
    }

    /// The tint a color stands for, read in sRGB.
    init(_ color: CGColor?) {
        guard let color, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let srgb = color.converted(to: space, intent: .defaultIntent, options: nil),
              let c = srgb.components, c.count == 4 else { return }
        (red, green, blue, alpha) = (c[0], c[1], c[2], c[3])
    }

    init(red: CGFloat = 1, green: CGFloat = 1, blue: CGFloat = 1, alpha: CGFloat = 1) {
        (self.red, self.green, self.blue, self.alpha) = (red, green, blue, alpha)
    }
}

final class LayerRenderer {
    /// What a layer's values are drawn from: given a model layer and the
    /// delay of the copy being drawn, the layer to read values off.
    typealias Source = (CALayer, CFTimeInterval) -> CALayer

    let ctx: CGContext
    private let source: Source

    init(context: CGContext, source: @escaping Source) {
        ctx = context
        self.source = source
    }

    /// Whether the context's own axes are mirrored, as a context set up for top-left-origin drawing is.
    private var contextIsMirrored: Bool {
        let m = ctx.ctm
        return m.a * m.d - m.b * m.c < 0
    }

    /// Draws the layer in its own coordinates, and its sublayers over it.
    func render(_ root: CALayer) {
        draw(root, isRoot: true, mirrored: contextIsMirrored, tint: Tint(), delay: 0)
    }

    // MARK: Colors

    func tinted(_ color: CGColor, by tint: Tint) -> CGColor {
        guard !tint.isIdentity else { return color }
        let t = Tint(color)
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let result = CGColor(colorSpace: space, components: [t.red * tint.red, t.green * tint.green, t.blue * tint.blue, t.alpha * tint.alpha])
        else { return color }
        return result
    }

    // MARK: Shapes

    /// The outline of a rectangle with some of its corners rounded; the
    /// corners follow the order of the mask's bits, minimum x and y first.
    static func roundedPath(_ rect: CGRect, radius: CGFloat, corners: CACornerMask) -> CGPath {
        let limit = min(rect.width, rect.height) / 2
        let r = min(max(radius, 0), max(limit, 0))
        let path = CGMutablePath()
        guard r > 0, !corners.isEmpty else {
            path.addRect(rect)
            return path
        }
        let radii = [corners.contains(.layerMinXMinYCorner) ? r : 0, corners.contains(.layerMaxXMinYCorner) ? r : 0,
                     corners.contains(.layerMaxXMaxYCorner) ? r : 0, corners.contains(.layerMinXMaxYCorner) ? r : 0]
        // Walk the outline from the start of the bottom edge, rounding each corner it reaches.
        path.move(to: CGPoint(x: rect.minX + radii[0], y: rect.minY))
        let points = [CGPoint(x: rect.maxX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.maxY),
                      CGPoint(x: rect.minX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.minY)]
        for i in 0..<4 {
            let corner = points[i], next = points[(i + 1) % 4]
            if radii[(i + 1) % 4] > 0 {
                path.addArc(tangent1End: corner, tangent2End: next, radius: radii[(i + 1) % 4])
            } else {
                path.addLine(to: corner)
            }
        }
        path.closeSubpath()
        return path
    }

    // MARK: Drawing a layer

    private func draw(_ model: CALayer, isRoot: Bool, mirrored parentMirrored: Bool, tint: Tint, delay: CFTimeInterval) {
        if model.needsDisplay() { model.display() }
        let layer = source(model, delay)
        let opacity = CGFloat(layer.opacity)
        guard !layer.isHidden, opacity > 0 else { return }

        ctx.saveGState()
        defer { ctx.restoreGState() }
        var mirrored = parentMirrored
        // The layer under draw is the root of the render, so only its sublayers are placed.
        if !isRoot {
            ctx.concatenate(layer.ownMatrix)
            if layer.isGeometryFlipped { mirrored.toggle() }
        }
        let bounds = layer.bounds
        let outline = LayerRenderer.roundedPath(bounds, radius: layer.cornerRadius, corners: layer.maskedCorners)
        let isTransformLayer = layer is CATransformLayer

        if layer.masksToBounds {
            ctx.addPath(outline)
            ctx.clip()
        }

        // The mask limits what is drawn to the area it covers, and weighs it by its alpha.
        let maskLayer = model.mask
        var maskArea: CGRect?
        if let maskLayer {
            let area = maskLayer.bounds.applying(source(maskLayer, delay).ownMatrix)
            maskArea = area
            ctx.clip(to: area)
        }
        let grouped = opacity < 1 || maskLayer != nil
        if opacity < 1 { ctx.setAlpha(opacity) }
        if grouped { ctx.beginTransparencyLayer(auxiliaryInfo: nil) }

        // A shadow with a path of its own is drawn apart; otherwise the layer
        // and everything on it are drawn as a group that casts it.
        let casts = layer.shadowOpacity > 0 && !isTransformLayer
        if casts, let shadowPath = layer.shadowPath { drawShadow(of: shadowPath, layer: layer) }
        let groupCastsShadow = casts && layer.shadowPath == nil && setShadow(layer)
        if groupCastsShadow { ctx.beginTransparencyLayer(auxiliaryInfo: nil) }

        if !isTransformLayer {
            if let color = layer.backgroundColor {
                ctx.addPath(outline)
                ctx.setFillColor(tinted(color, by: tint))
                ctx.fillPath()
            }
            paintContents(of: layer, mirrored: mirrored, tint: tint)
        }
        drawSublayers(of: model, values: layer, mirrored: mirrored, tint: tint, delay: delay)
        if !isTransformLayer { drawBorder(of: layer, tint: tint) }

        if groupCastsShadow { ctx.endTransparencyLayer() }
        if grouped {
            if let maskLayer, let area = maskArea { applyMask(maskLayer, over: area, mirrored: mirrored, delay: delay) }
            ctx.endTransparencyLayer()
        }
    }

    private func drawBorder(of layer: CALayer, tint: Tint) {
        let width = layer.borderWidth
        guard width > 0, let color = layer.borderColor else { return }
        let rect = layer.bounds.insetBy(dx: width / 2, dy: width / 2)
        guard rect.width > 0, rect.height > 0 else { return }
        ctx.addPath(LayerRenderer.roundedPath(rect, radius: max(layer.cornerRadius - width / 2, 0), corners: layer.maskedCorners))
        ctx.setStrokeColor(tinted(color, by: tint))
        ctx.setLineWidth(width)
        ctx.strokePath()
    }

    // MARK: Sublayers

    private func drawSublayers(of model: CALayer, values layer: CALayer, mirrored: Bool, tint: Tint, delay: CFTimeInterval) {
        let children = model.sublayers ?? []
        guard !children.isEmpty else { return }
        ctx.saveGState()
        defer { ctx.restoreGState() }
        let inner = layer.sublayerMatrix
        guard let replicator = layer as? CAReplicatorLayer, replicator.instanceCount != 1 else {
            ctx.concatenate(inner)
            for child in children { draw(child, isRoot: false, mirrored: mirrored, tint: tint, delay: delay) }
            return
        }
        // Each copy takes one more step of the instance transform, about the layer's anchor point.
        let b = layer.bounds
        let anchor = CGPoint(x: b.minX + layer.anchorPoint.x * b.width, y: b.minY + layer.anchorPoint.y * b.height)
        let step = CGAffineTransform(translationX: -anchor.x, y: -anchor.y)
            .concatenating(CATransform3DGetAffineTransform(replicator.instanceTransform))
            .concatenating(CGAffineTransform(translationX: anchor.x, y: anchor.y))
        let base = Tint(replicator.instanceColor)
        var placed = CGAffineTransform.identity
        for i in 0..<max(replicator.instanceCount, 0) {
            let n = CGFloat(i)
            let copyTint = tint.multiplied(by: Tint(
                red: min(max(base.red + n * CGFloat(replicator.instanceRedOffset), 0), 1),
                green: min(max(base.green + n * CGFloat(replicator.instanceGreenOffset), 0), 1),
                blue: min(max(base.blue + n * CGFloat(replicator.instanceBlueOffset), 0), 1),
                alpha: min(max(base.alpha + n * CGFloat(replicator.instanceAlphaOffset), 0), 1)))
            ctx.saveGState()
            ctx.concatenate(placed)
            ctx.concatenate(inner)
            let copyDelay = delay + CFTimeInterval(i) * replicator.instanceDelay
            for child in children { draw(child, isRoot: false, mirrored: mirrored, tint: copyTint, delay: copyDelay) }
            ctx.restoreGState()
            placed = placed.concatenating(step)
        }
    }

    // MARK: Shadows

    /// The offset, blur and color the context casts a layer's shadow with,
    /// for the context as it is now; nil when the shadow would be invisible.
    private func shadowSettings(_ layer: CALayer) -> (offset: CGSize, blur: CGFloat, color: CGColor)? {
        guard let color = layer.shadowColor else { return nil }
        let tint = Tint(color)
        let alpha = tint.alpha * CGFloat(min(max(layer.shadowOpacity, 0), 1))
        guard alpha > 0, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let shadowColor = CGColor(colorSpace: space, components: [tint.red, tint.green, tint.blue, alpha]) else { return nil }
        // The context takes the offset and blur in its own units, not the layer's.
        // The system's blur was observed to spread by a standard deviation equal to the
        // shadow radius (a 50 point square with radius 5 fell from 90% to 10% over
        // about 9 points, on macOS 27); the context's blur is twice its deviation.
        let m = ctx.ctm
        let offset = CGSize(width: layer.shadowOffset.width * m.a + layer.shadowOffset.height * m.c,
                            height: layer.shadowOffset.width * m.b + layer.shadowOffset.height * m.d)
        return (offset, 2 * layer.shadowRadius * abs(m.a * m.d - m.b * m.c).squareRoot(), shadowColor)
    }

    /// Sets the context to cast the layer's shadow from what is drawn next;
    /// false when there is no visible shadow.
    private func setShadow(_ layer: CALayer) -> Bool {
        guard let settings = shadowSettings(layer) else { return false }
        ctx.setShadow(offset: settings.offset, blur: settings.blur, color: settings.color)
        return true
    }

    /// Draws the shadow of a path alone, by filling the path far off to one
    /// side and casting the shadow back to where the path would have been.
    private func drawShadow(of path: CGPath, layer: CALayer) {
        guard let settings = shadowSettings(layer) else { return }
        ctx.saveGState()
        defer { ctx.restoreGState() }
        let far: CGFloat = 65536
        let m = ctx.ctm
        ctx.translateBy(x: far, y: 0)
        ctx.setShadow(offset: CGSize(width: settings.offset.width - far * m.a, height: settings.offset.height - far * m.b),
                      blur: settings.blur, color: settings.color)
        ctx.addPath(path)
        ctx.setFillColor(CGColor(gray: 0, alpha: 1))
        ctx.fillPath()
    }

    // MARK: Masks

    /// Cuts what has been drawn in the current group down to the mask layer's
    /// alpha. The mask is drawn into a bitmap of its own, at the resolution
    /// the context draws at, and laid over the group with the destination-in blend.
    private func applyMask(_ mask: CALayer, over area: CGRect, mirrored: Bool, delay: CFTimeInterval) {
        let m = ctx.ctm
        let scale = max(abs(m.a * m.d - m.b * m.c).squareRoot(), 1)
        let width = Int((area.width * scale).rounded(.up)), height = Int((area.height * scale).rounded(.up))
        guard width > 0, height > 0, width * height <= 1 << 26, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let bitmap = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                     bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue) else {
            // A mask that cannot be drawn hides everything.
            ctx.setBlendMode(.clear)
            ctx.fill(area)
            return
        }
        bitmap.scaleBy(x: CGFloat(width) / area.width, y: CGFloat(height) / area.height)
        bitmap.translateBy(x: -area.minX, y: -area.minY)
        LayerRenderer(context: bitmap, source: source).drawRoot(mask, mirrored: mirrored, delay: delay)
        guard let image = bitmap.makeImage() else { return }
        ctx.saveGState()
        ctx.setBlendMode(.destinationIn)
        ctx.setAlpha(1)
        ctx.draw(image, in: area)
        ctx.restoreGState()
    }

    /// Draws a layer that is placed by its own matrix, as the sublayer it is of the layer a mask belongs to.
    private func drawRoot(_ layer: CALayer, mirrored: Bool, delay: CFTimeInterval) {
        draw(layer, isRoot: false, mirrored: mirrored, tint: Tint(), delay: delay)
    }
}
