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

    /// Whether the layer's class has a drawing of its own, or a subclass overrides `drawLayer:inContext:`.
    @nonobjc func layerDraws(_ layer: CALayer) -> Bool {
        func overrides(_ name: String, _ type: AnyClass, _ base: AnyClass) -> Bool {
            let selector = NSSelectorFromString(name)
            return class_getMethodImplementation(type, selector) != class_getMethodImplementation(base, selector)
        }
        return overrides("drawInContext:", type(of: layer), CALayer.self) || overrides("drawLayer:inContext:", type(of: self), UIView.self)
    }

    /// Whether a new size has the view drawn again: it is one of this framework's that draw themselves, or a subclass of one.
    /// QUIRK: a label's own drawing is out of date as soon as its frame or bounds have another size, while a program's view that draws
    /// itself keeps what it has; observed with `needsDisplay` on Mac Catalyst 27.0, pinned by runResizedControlTests. The system's
    /// other controls are made of views of their own and follow their size too; here they draw what they show.
    @nonobjc final var drawsForItsSize: Bool {
        let own: AnyClass = type(of: self)
        if let known = SizedDrawing.classes[ObjectIdentifier(own)] { return known }
        var found: AnyClass? = own
        while let each = found, class_getImageName(each) != SizedDrawing.image { found = class_getSuperclass(each) }
        let selector = NSSelectorFromString("drawRect:")
        let draws = found.map { class_getMethodImplementation($0, selector) != class_getMethodImplementation(UIView.self, selector) } ?? false
        SizedDrawing.classes[ObjectIdentifier(own)] = draws
        return draws
    }

    /// Marks the whole view without calling `setNeedsDisplay`, which a program may have overridden.
    @nonobjc final func markForDrawing() {
        record.needsDisplay = true
        record.dirty = bounds
        layer.setNeedsDisplay()
    }

    /// Gives a view that draws itself the screen's scale as it enters a window, and has it drawn again at that scale.
    ///
    /// QUIRK: a scale the program set before is replaced, the scale stays when the view leaves the window, and a view that
    /// does not draw itself keeps its own; observed on Mac Catalyst 27.0, pinned by runContentScaleTests.
    @nonobjc func takeScreenScale() {
        guard drawsItself, let screen = window?.screen, layer.contentsScale != screen.scale else { return }
        layer.contentsScale = screen.scale
        if layer.contents != nil { setNeedsDisplay() }
    }

    /// The scale a layer's contents were drawn at, when they are the view's own drawing and not an image that the
    /// program has given the layer.
    @nonobjc final func drawingScale(of contents: Any?) -> CGFloat? {
        guard let image = record.drawnImage, let contents, image === contents as AnyObject else { return nil }
        return record.drawnScale
    }

    /// Draws the view's own contents if the layer waits for them, as a new one does, or they are too coarse. In a window that is at the
    /// layer's scale. Outside one the layer's scale is 1, so a view drawn into a finer picture is drawn at the screen's.
    /// Contents that the program has set stay, however fine the picture, and so does none at all: a layer whose contents were
    /// taken away stays blank until the view is marked.
    @nonobjc func displayIfDue(in ctx: CGContext) {
        let fine = sqrt(abs(ctx.ctm.a * ctx.ctm.d - ctx.ctm.b * ctx.ctm.c)) > max(layer.contentsScale, 1) * 1.001
        let raised = fine && (window == nil || self is UIWindow) ? max(layer.contentsScale, UIScreen.main.scale) : nil
        guard layer.needsDisplay() || drawingScale(of: layer.contents) ?? .infinity < raised ?? 0 else { return }
        record.scaleWhileDrawn = raised
        layer.display()
        record.scaleWhileDrawn = nil
    }

    /// Draws the view and what is in it into `ctx`, in UIKit's orientation, with the view's bounds origin at the
    /// current origin. The walk goes over layers, so sublayers that are not views are drawn as well as subviews.
    @nonobjc func renderTree(into ctx: CGContext, placed: Bool) {
        LayerCompositing.draw(layer, into: ctx, placed: placed)
    }
}

/// The classes of views that were given a size so far, and whether one has them drawn again.
@MainActor private enum SizedDrawing {
    static var classes: [ObjectIdentifier: Bool] = [:]
    /// The image this framework's classes are in.
    static let image = class_getImageName(UIView.self)
}

/// Layers drawn into a context with y down, the way UIKit's views are laid
/// out: each layer is placed by its position, anchor point and transform,
/// then drawn with its shadow, opacity and mask applied to it and what is in
/// it as a whole: background, contents (upright), its own drawing, its
/// sublayers by z position, and its border on top. A layer that shows what is
/// behind it, or that has filters, is drawn by QuartzCore's scene, for which
/// the tree is walked once more. Hidden and fully transparent layers draw
/// nothing. A layer whose transform, with
/// its superlayer's for sublayers, has perspective is drawn flat and then
/// projected.
enum LayerCompositing {
    /// Draws a layer and what is in it, with what is behind its backdrop layers. `moment` has what the layers show,
    /// so that they stay where they are while the tree is walked again, though an animation runs.
    static func draw(_ model: CALayer, into ctx: CGContext, placed: Bool, moment: CALayerMoment = .now()) {
        let scene = CABackdropScene.begin(root: model, context: ctx) { again, scene in
            render(model, into: again, placed: placed, moment: moment, scene: scene)
        }
        render(model, into: ctx, placed: placed, moment: moment, scene: scene)
    }

    /// Draws a layer and what is in it; `placed` where its superlayer has it, which looks at its sublayers through
    /// `outer`. `scene` says when a walk made for a backdrop is over.
    private static func render(_ model: CALayer, into ctx: CGContext, placed: Bool, outer: CATransform3D = CATransform3DIdentity,
                               moment: CALayerMoment, scene: CABackdropScene?) {
        let layer = moment.shown(model)
        guard !layer.isHidden, layer.opacity > 0 else { return }
        if placed, let view = model.delegate as? UIView, view.record.raisedCopy?.superview != nil { return }
        let bounds = layer.bounds
        ctx.saveGState()
        defer { ctx.restoreGState() }
        if placed {
            let whole = CATransform3DConcat(placement(of: layer), outer)
            let seen = PlaneProjection(transform: numbers(whole))
            guard !seen.hides(x: bounds.minX, y: bounds.minY, width: bounds.width, height: bounds.height) else { return }
            if !layer.isDoubleSided, !CATransform3DIsAffine(whole), seen.showsBack(at: bounds.midX, bounds.midY) { return }
            guard let flat = seen.affine else { return renderProjected(model, layer, by: seen, into: ctx, moment: moment) }
            ctx.concatenate(CGAffineTransform(a: flat[0], b: flat[1], c: flat[2], d: flat[3], tx: flat[4], ty: flat[5]))
        }
        guard scene?.enter(model, instance: 0) != false else { return }
        defer { scene?.leave() }
        let outline = layer._compatOutline(in: bounds, inset: 0)
        guard scene?.leadsToEnd != true else {
            return drawOwn(layer, model: model, into: ctx, bounds: bounds, outline: outline, moment: moment, scene: scene)
        }

        // A mask cuts the shadow too, so it clips outside the shadow's group.
        if let mask = model.mask, let image = maskImage(mask, over: bounds, ctx: ctx, moment: moment) {
            clipUpright(ctx, to: bounds, mask: image)
        }
        let shadow = shadowSettings(of: layer, ctx: ctx)
        let blend = layer._compatBlendMode
        let grouped = layer.opacity < 1 || shadow != nil || blend != .normal
        if grouped {
            if blend != .normal { ctx.setBlendMode(blend) }
            if layer.opacity < 1 { ctx.setAlpha(CGFloat(layer.opacity)) }
            if let shadow {
                ctx.setShadow(offset: shadow.offset, blur: shadow.blur, color: shadow.color)
                if let path = layer.shadowPath {
                    // A shadow path casts the shadow by itself: the path is
                    // filled far off to the side, its shadow carried back.
                    let far: CGFloat = 100_000
                    let m = ctx.ctm
                    ctx.saveGState()
                    let back = ContextBase.shadow(offset: CGSize(width: m.a * far, height: m.b * far), blur: 0, in: ctx).offset
                    ctx.setShadow(offset: CGSize(width: shadow.offset.width + back.width, height: shadow.offset.height + back.height),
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
        let filtered = scene?.draw(layer, model: model, in: ctx) { inner in
            drawOwn(layer, model: model, into: inner, bounds: bounds, outline: outline, moment: moment, scene: scene)
        }
        if filtered != true { drawOwn(layer, model: model, into: ctx, bounds: bounds, outline: outline, moment: moment, scene: scene) }
        if grouped { ctx.endTransparencyLayer() }
    }

    /// The background, contents, own drawing, sublayers and border of a layer.
    private static func drawOwn(_ layer: CALayer, model: CALayer, into ctx: CGContext, bounds: CGRect, outline: CGPath,
                                moment: CALayerMoment, scene: CABackdropScene?) {
        if let view = model.delegate as? UIView, view.drawsItself { view.displayIfDue(in: ctx) }
        else if !(model.delegate is UIView), model.needsDisplay() { model.display() }
        let showsBackdrop = (layer as? CABackdropLayer).flatMap { scene?.drawBackdrop(of: $0, model: model, outline: outline, in: ctx) } == true
        if !showsBackdrop, let color = layer.backgroundColor {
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
            drawContents(contents as! CGImage, of: layer, model: model, into: ctx, bounds: bounds)
        }
        model._compatDrawOwnContents(in: ctx)
        let children = (model.sublayers ?? []).enumerated().sorted {
            ($0.element.zPosition, $0.offset) < ($1.element.zPosition, $1.offset)
        }
        let inner = sublayerView(of: layer)
        for (_, child) in children where scene?.hasEnded != true { render(child, into: ctx, placed: true, outer: inner, moment: moment, scene: scene) }
        ctx.restoreGState()
        if scene?.hasEnded != true { layer._compatDrawBorder(in: ctx) }
    }

    /// Where a layer goes in its superlayer's space: to its position, turned by its transform about its anchor point.
    private static func placement(of layer: CALayer) -> CATransform3D {
        let bounds = layer.bounds
        let toAnchor = CATransform3DMakeTranslation(-bounds.minX - layer.anchorPoint.x * bounds.width, -bounds.minY - layer.anchorPoint.y * bounds.height, -layer.anchorPointZ)
        return CATransform3DConcat(CATransform3DConcat(toAnchor, layer.transform), CATransform3DMakeTranslation(layer.position.x, layer.position.y, layer.zPosition))
    }

    /// How a layer looks at its sublayers: through the transform for them, about its middle.
    private static func sublayerView(of layer: CALayer) -> CATransform3D {
        let inner = layer.sublayerTransform, bounds = layer.bounds
        guard !CATransform3DIsIdentity(inner) else { return inner }
        return CATransform3DConcat(CATransform3DConcat(CATransform3DMakeTranslation(-bounds.midX, -bounds.midY, 0), inner),
                                   CATransform3DMakeTranslation(bounds.midX, bounds.midY, 0))
    }

    private static func numbers(_ t: CATransform3D) -> [Double] {
        [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map(Double.init)
    }

    /// Draws a layer seen in perspective: flat into a picture first, which the projection then shows.
    private static func renderProjected(_ model: CALayer, _ layer: CALayer, by seen: PlaneProjection, into ctx: CGContext, moment: CALayerMoment) {
        let area = extent(of: layer, model, moment)
        let limits = ctx.boundingBoxOfClipPath
        let scale = sqrt(abs(ctx.ctm.a * ctx.ctm.d - ctx.ctm.b * ctx.ctm.c))
        guard scale > 0, !area.isEmpty, !limits.isEmpty,
              let shown = seen.bounds(x: area.minX, y: area.minY, width: area.width, height: area.height,
                                      within: (limits.minX, limits.minY, limits.width, limits.height)) else { return }
        // What is nearest to the eye is seen largest; the picture has pixels enough for that, within reason.
        let corners = [(area.minX, area.minY), (area.maxX, area.minY), (area.minX, area.maxY), (area.maxX, area.maxY)]
        let nearest = corners.map { seen.depth($0.0, $0.1) }.min() ?? 1
        let sharp = scale * min(max(1 / max(nearest, 0.25), 1), 4096 / max(area.width, area.height) / scale)
        let size = (width: Int((area.width * sharp).rounded(.up)), height: Int((area.height * sharp).rounded(.up)))
        let target = (width: Int((shown.width * scale).rounded(.up)), height: Int((shown.height * scale).rounded(.up)))
        guard size.width > 0, size.height > 0, target.width > 0, target.height > 0,
              let flat = CGContext(data: nil, width: size.width, height: size.height, bitsPerComponent: 8, bytesPerRow: size.width * 4,
                                   space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let pixels = flat.data else { return }
        flat.translateBy(x: 0, y: CGFloat(size.height))
        flat.scaleBy(x: sharp, y: -sharp)
        flat.translateBy(x: -area.minX, y: -area.minY)
        draw(model, into: flat, placed: false, moment: moment)
        let through = PlaneProjection(scale: 1 / sharp, x: area.minX, y: area.minY).then(seen)
            .then(PlaneProjection(scale: scale, x: -shown.x * scale, y: -shown.y * scale))
        let source = UnsafeBufferPointer(start: UnsafePointer(pixels.assumingMemoryBound(to: UInt8.self)), count: size.width * size.height * 4)
        let drawn = through.draw(source, width: size.width, height: size.height, into: target)
        guard let provider = CGDataProvider(data: Data(drawn) as CFData),
              let image = CGImage(width: target.width, height: target.height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: target.width * 4,
                                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                  provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent) else { return }
        let rect = CGRect(x: shown.x, y: shown.y, width: Double(target.width) / scale, height: Double(target.height) / scale)
        ctx.translateBy(x: 0, y: rect.minY + rect.maxY)
        ctx.scaleBy(x: 1, y: -1)
        ctx.draw(image, in: rect)
    }

    /// The rectangle a layer draws in, in its own space: its bounds, its shadow and what its sublayers show outside.
    private static func extent(of layer: CALayer, _ model: CALayer, _ moment: CALayerMoment) -> CGRect {
        var area = layer.bounds
        if !layer.masksToBounds {
            let outer = sublayerView(of: layer)
            for child in model.sublayers ?? [] {
                let shown = moment.shown(child)
                guard !shown.isHidden, shown.opacity > 0 else { continue }
                let inner = extent(of: shown, child, moment)
                let seen = PlaneProjection(transform: numbers(CATransform3DConcat(placement(of: shown), outer)))
                let corners = [(inner.minX, inner.minY), (inner.maxX, inner.minY), (inner.minX, inner.maxY), (inner.maxX, inner.maxY)]
                for point in corners.compactMap({ seen.project($0.0, $0.1) }) { area = area.union(CGRect(x: point.x, y: point.y, width: 0, height: 0)) }
            }
        }
        if layer.shadowOpacity > 0 {
            let spread = -3 * layer.shadowRadius
            area = area.union((layer.shadowPath?.boundingBox ?? area).insetBy(dx: spread, dy: spread).offsetBy(dx: layer.shadowOffset.width, dy: layer.shadowOffset.height))
        }
        return area
    }

    /// Draws contents where the layer's gravity puts them, upright in a y-down space. Their scale and gravity are the
    /// model's, since `displayLayer:` may have set them just now, with the contents.
    private static func drawContents(_ image: CGImage, of layer: CALayer, model: CALayer, into ctx: CGContext, bounds: CGRect) {
        let unit = layer.contentsRect
        let w = CGFloat(image.width), h = CGFloat(image.height)
        let crop = CGRect(x: unit.minX * w, y: unit.minY * h, width: unit.width * w, height: unit.height * h).integral
        guard let part = crop == CGRect(x: 0, y: 0, width: w, height: h) ? image : image.cropping(to: crop) else { return }
        let drawn = (model.delegate as? UIView)?.drawingScale(of: image)
        let scale = max(drawn ?? model.contentsScale, 1)
        let placed = ContentGravity.frame(
            size: (Double(part.width) / scale, Double(part.height) / scale),
            bounds: LayoutRect(x: bounds.minX, y: bounds.minY, width: bounds.width, height: bounds.height),
            gravity: model.contentsGravity.rawValue)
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
        let given = ContextBase.shadow(offset: offset, blur: 1.95 * layer.shadowRadius * scale, in: ctx)
        return (given.offset, given.blur, color)
    }

    /// The mask layer drawn into a gray image covering the bounds at the
    /// context's scale, the mask's alpha becoming the image's gray.
    private static func maskImage(_ mask: CALayer, over bounds: CGRect, ctx: CGContext, moment: CALayerMoment) -> CGImage? {
        let scale = max(sqrt(abs(ctx.ctm.a * ctx.ctm.d - ctx.ctm.b * ctx.ctm.c)), 1)
        let width = Int((bounds.width * scale).rounded(.up)), height = Int((bounds.height * scale).rounded(.up))
        guard width > 0, height > 0,
              let drawn = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let pixels = drawn.data else { return nil }
        drawn.translateBy(x: 0, y: CGFloat(height))
        drawn.scaleBy(x: scale, y: -scale)
        drawn.translateBy(x: -bounds.minX, y: -bounds.minY)
        draw(mask, into: drawn, placed: true, moment: moment)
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
