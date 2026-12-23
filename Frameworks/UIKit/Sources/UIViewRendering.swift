import Foundation
import CoreGraphics
import QuartzCore
import ObjectiveC
import UIKitPrivate

// What a view's content is made of, and drawing a view with its subviews into
// the current context: the part of UIView that turns layers into pixels.

extension UIView {
    /// Whether a subclass overrides `drawRect:`, which is what makes a view draw its own contents.
    @nonobjc var drawsItself: Bool {
        let selector = NSSelectorFromString("drawRect:")
        return class_getMethodImplementation(type(of: self), selector) != class_getMethodImplementation(UIView.self, selector)
    }

    /// Calls `drawRect:` for a part of the view with `ctx` current and turned to UIKit's top-left orientation.
    /// `ctx` is in layer coordinates with y up, `rect` in the view's with y down.
    @nonobjc func drawContents(in ctx: CGContext, bounds: CGRect, rect: CGRect) {
        ctx.translateBy(x: 0, y: bounds.minY + bounds.maxY)
        ctx.scaleBy(x: 1, y: -1)
        GraphicsContexts.drawing(in: ctx) { draw(rect) }
    }

    /// Draws the view and what is in it into `ctx`, in UIKit's orientation, with the view's bounds origin at the
    /// current origin. The walk goes over layers, so sublayers that are not views are drawn as well as subviews.
    @nonobjc func renderTree(into ctx: CGContext, placed: Bool) {
        LayerCompositing.render(layer, into: ctx, placed: placed)
    }
}

/// Layers drawn into a context with y down, the way UIKit's views are laid
/// out: each layer is placed by its position, anchor point and transform,
/// then drawn with its shadow, opacity and mask applied to it and what is in
/// it as a whole: background, contents (upright), its own drawing, its
/// sublayers by z position, and its border on top. Hidden and fully
/// transparent layers draw nothing. A transform with depth is drawn as the
/// flat map that best matches it over the layer, so turns about x and y
/// foreshorten without a perspective taper.
enum LayerCompositing {
    static func render(_ model: CALayer, into ctx: CGContext, placed: Bool) {
        let layer = model.presentation() ?? model
        guard !layer.isHidden, layer.opacity > 0 else { return }
        let bounds = layer.bounds
        ctx.saveGState()
        defer { ctx.restoreGState() }
        if placed {
            guard let placement = placement(of: layer) else { return }
            ctx.concatenate(placement)
        }
        let outline = outlinePath(of: layer, in: bounds)

        // A mask cuts the shadow too, so it clips outside the shadow's group.
        if let mask = model.mask, let image = maskImage(mask, over: bounds, ctx: ctx) {
            clipUpright(ctx, to: bounds, mask: image)
        }
        let shadow = shadowSettings(of: layer, ctx: ctx)
        let grouped = layer.opacity < 1 || shadow != nil
        if grouped {
            if layer.opacity < 1 { ctx.setAlpha(CGFloat(layer.opacity)) }
            if let shadow {
                ctx.setShadow(offset: shadow.offset, blur: shadow.blur, color: shadow.color)
                if let path = layer.shadowPath {
                    // A shadow path casts the shadow by itself: the path is
                    // filled far off to the side, its shadow carried back.
                    let far: CGFloat = 100_000
                    let m = ctx.ctm
                    ctx.saveGState()
                    ctx.setShadow(offset: CGSize(width: shadow.offset.width + m.a * far, height: shadow.offset.height + m.b * far),
                                  blur: shadow.blur, color: shadow.color)
                    ctx.translateBy(x: -far, y: 0)
                    ctx.setFillColor(gray: 0, alpha: 1)
                    ctx.addPath(path)
                    ctx.fillPath()
                    ctx.restoreGState()
                    ctx.setShadow(offset: .zero, blur: 0, color: nil)
                }
            }
            ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        }
        drawOwn(layer, model: model, into: ctx, bounds: bounds, outline: outline)
        if grouped { ctx.endTransparencyLayer() }
    }

    /// The background, contents, own drawing, sublayers and border of a layer.
    private static func drawOwn(_ layer: CALayer, model: CALayer, into ctx: CGContext, bounds: CGRect, outline: CGPath) {
        if let view = model.delegate as? UIView, view.drawsItself, model.contents == nil || model.needsDisplay() { model.display() }
        else if !(model.delegate is UIView), model.needsDisplay() { model.display() }
        if let color = layer.backgroundColor {
            ctx.setFillColor(color)
            ctx.addPath(outline)
            ctx.fillPath()
        }
        ctx.saveGState()
        if layer.masksToBounds {
            ctx.addPath(outline)
            ctx.clip()
        }
        if let contents = model.contents, CFGetTypeID(contents as CFTypeRef) == CGImage.typeID {
            drawContents(contents as! CGImage, of: layer, into: ctx, bounds: bounds)
        }
        model._compatDrawOwnContents(in: ctx)
        let children = (model.sublayers ?? []).enumerated().sorted {
            ($0.element.zPosition, $0.offset) < ($1.element.zPosition, $1.offset)
        }
        let inner = layer.sublayerTransform
        if !CATransform3DIsIdentity(inner) {
            let anchor = CGPoint(x: bounds.midX, y: bounds.midY)
            ctx.translateBy(x: anchor.x, y: anchor.y)
            ctx.concatenate(flattened(inner, about: .zero, size: bounds.size) ?? .identity)
            ctx.translateBy(x: -anchor.x, y: -anchor.y)
        }
        for (_, child) in children { render(child, into: ctx, placed: true) }
        ctx.restoreGState()
        if layer.borderWidth > 0, let color = layer.borderColor {
            let width = layer.borderWidth
            ctx.setStrokeColor(color)
            ctx.setLineWidth(width)
            ctx.addPath(outlinePath(of: layer, in: bounds.insetBy(dx: width / 2, dy: width / 2), shrink: width / 2))
            ctx.strokePath()
        }
    }

    /// Where a layer goes in its superlayer's space: to its position, turned
    /// by its transform about its anchor point. Nil when it is out of sight.
    private static func placement(of layer: CALayer) -> CGAffineTransform? {
        let bounds = layer.bounds
        let anchor = CGPoint(x: bounds.minX + layer.anchorPoint.x * bounds.width,
                             y: bounds.minY + layer.anchorPoint.y * bounds.height)
        guard let turn = flattened(layer.transform, about: .zero, size: bounds.size) else { return nil }
        if !layer.isDoubleSided, turn.a * turn.d - turn.b * turn.c < 0, !CATransform3DIsAffine(layer.transform) { return nil }
        return CGAffineTransform(translationX: -anchor.x, y: -anchor.y)
            .concatenating(turn)
            .concatenating(CGAffineTransform(translationX: layer.position.x, y: layer.position.y))
    }

    /// The flat map of a transform about a point; nil when it puts part of
    /// the layer behind the eye.
    private static func flattened(_ t: CATransform3D, about point: CGPoint, size: CGSize) -> CGAffineTransform? {
        if CATransform3DIsAffine(t) { return CATransform3DGetAffineTransform(t) }
        let m = [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24,
                 t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map(Double.init)
        guard let f = DepthFlattening.affine(m, aboutX: Double(point.x), y: Double(point.y),
                                             width: Double(size.width), height: Double(size.height)) else { return nil }
        return CGAffineTransform(a: f[0], b: f[1], c: f[2], d: f[3], tx: f[4], ty: f[5])
    }

    /// The layer's outline: its bounds with its corners rounded, circular or
    /// continuous, on the corners it masks.
    static func outlinePath(of layer: CALayer, in rect: CGRect, shrink: CGFloat = 0) -> CGPath {
        let radius = max(0, layer.cornerRadius - shrink)
        guard radius > 0 else { return CGPath(rect: rect, transform: nil) }
        let mask = layer.maskedCorners
        let masked = [mask.contains(.layerMinXMinYCorner), mask.contains(.layerMaxXMinYCorner),
                      mask.contains(.layerMaxXMaxYCorner), mask.contains(.layerMinXMaxYCorner)]
        let continuous = layer.cornerCurve == .continuous
        if !continuous, masked.allSatisfy({ $0 }) {
            let r = min(radius, min(rect.width, rect.height) / 2)
            return CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil)
        }
        let corners = RoundedOutline.corners(x: Double(rect.minX), y: Double(rect.minY), width: Double(rect.width),
                                             height: Double(rect.height), radius: Double(radius),
                                             continuous: continuous, masked: masked)
        let squares = [CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
                       CGPoint(x: rect.maxX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY)]
        let path = CGMutablePath()
        for (index, corner) in corners.enumerated() {
            func point(_ p: (x: Double, y: Double)) -> CGPoint { CGPoint(x: p.x, y: p.y) }
            if let corner {
                if index == 0 { path.move(to: point(corner.start)) } else { path.addLine(to: point(corner.start)) }
                path.addCurve(to: point(corner.end), control1: point(corner.control1), control2: point(corner.control2))
            } else if index == 0 {
                path.move(to: squares[0])
            } else {
                path.addLine(to: squares[index])
            }
        }
        path.closeSubpath()
        return path
    }

    /// Draws contents where the layer's gravity puts them, upright in a y-down space.
    private static func drawContents(_ image: CGImage, of layer: CALayer, into ctx: CGContext, bounds: CGRect) {
        let unit = layer.contentsRect
        let w = CGFloat(image.width), h = CGFloat(image.height)
        let crop = CGRect(x: unit.minX * w, y: unit.minY * h, width: unit.width * w, height: unit.height * h).integral
        guard let part = crop == CGRect(x: 0, y: 0, width: w, height: h) ? image : image.cropping(to: crop) else { return }
        let scale = max(layer.contentsScale, 1)
        let placed = ContentGravity.frame(
            size: (Double(part.width) / scale, Double(part.height) / scale),
            bounds: LayoutRect(x: bounds.minX, y: bounds.minY, width: bounds.width, height: bounds.height),
            gravity: layer.contentsGravity.rawValue)
        let rect = CGRect(x: placed.x, y: placed.y, width: placed.width, height: placed.height)
        ctx.saveGState()
        ctx.clip(to: bounds)
        ctx.translateBy(x: 0, y: rect.minY + rect.maxY)
        ctx.scaleBy(x: 1, y: -1)
        ctx.draw(part, in: rect)
        ctx.restoreGState()
    }

    /// The shadow's offset and blur in the context's base space, which shadows
    /// are measured in, or nil when there is none to see.
    private static func shadowSettings(of layer: CALayer, ctx: CGContext) -> (offset: CGSize, blur: CGFloat, color: CGColor)? {
        guard layer.shadowOpacity > 0, let base = layer.shadowColor, base.alpha > 0 else { return nil }
        let m = ctx.ctm
        let offset = CGSize(width: m.a * layer.shadowOffset.width + m.c * layer.shadowOffset.height,
                            height: m.b * layer.shadowOffset.width + m.d * layer.shadowOffset.height)
        let scale = sqrt(abs(m.a * m.d - m.b * m.c))
        let color = base.copy(alpha: base.alpha * CGFloat(layer.shadowOpacity)) ?? base
        // Core Animation's renderer found this factor matches the system's blur.
        return (offset, 1.95 * layer.shadowRadius * scale, color)
    }

    /// The mask layer drawn into a gray image covering the bounds at the
    /// context's scale, the mask's alpha becoming the image's gray.
    private static func maskImage(_ mask: CALayer, over bounds: CGRect, ctx: CGContext) -> CGImage? {
        let scale = max(sqrt(abs(ctx.ctm.a * ctx.ctm.d - ctx.ctm.b * ctx.ctm.c)), 1)
        let width = Int((bounds.width * scale).rounded(.up)), height = Int((bounds.height * scale).rounded(.up))
        guard width > 0, height > 0,
              let drawn = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let pixels = drawn.data else { return nil }
        drawn.translateBy(x: 0, y: CGFloat(height))
        drawn.scaleBy(x: scale, y: -scale)
        drawn.translateBy(x: -bounds.minX, y: -bounds.minY)
        render(mask, into: drawn, placed: true)
        var coverage = [UInt8](repeating: 0, count: width * height)
        let rgba = pixels.assumingMemoryBound(to: UInt8.self)
        for index in 0..<(width * height) { coverage[index] = rgba[index * 4 + 3] }
        guard let provider = CGDataProvider(data: Data(coverage) as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: width,
                       space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    /// Clips to a mask image laid upright over a rectangle of a y-down space.
    private static func clipUpright(_ ctx: CGContext, to rect: CGRect, mask: CGImage) {
        let flip = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: rect.minY + rect.maxY)
        ctx.concatenate(flip)
        ctx.clip(to: rect, mask: mask)
        ctx.concatenate(flip)
    }
}
