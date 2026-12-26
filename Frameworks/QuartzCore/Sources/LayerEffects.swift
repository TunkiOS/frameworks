import CoreGraphics
import Foundation

// What applies to a layer and everything on it as a whole when it is drawn
// into a context: its opacity, its shadow, its mask and its compositing filter.
//
// QUIRK: Apple's documentation says `renderInContext:` leaves out masks, but
// the system's was observed to apply them and shadows too; to cast a shadow
// from what is drawn and not from `shadowPath`; and to move and blur it by the
// layers' transforms but not the context's. Observed by drawing layer trees
// through the public API into bitmaps on macOS 27, natively and as a Mac
// Catalyst program; RenderEffectTests pins each, and passes against both.

extension CALayer {
    /// Draws what `draw` draws for this layer (the values being presented)
    /// as one group with the layer's opacity, casting the layer's shadow and
    /// cut down to its mask. `base` is the transform the context had when the
    /// render began, `outline` the layer's rounded bounds, and `moment` has
    /// what the mask shows.
    ///
    /// The shadow is cast by the alpha of what is drawn, sublayers and border
    /// included; `shadowPath` is not used. The mask cuts the shadow too, and
    /// so does `masksToBounds`. Without `asWhole` none of this applies.
    final func composite(in ctx: CGContext, base: CGAffineTransform, outline: CGPath, model: CALayer, moment: CALayerMoment, asWhole: Bool, draw: () -> Void) {
        guard asWhole else { return draw() }
        let shadow = self is CATransformLayer ? nil : shadowSettings(transform: ctx.ctm.concatenating(base.inverted()))
        if shadow != nil, masksToBounds {
            ctx.addPath(outline)
            ctx.clip()
        }

        // The mask needs a group of its own, outside the one that casts the
        // shadow, so that it cuts the shadow as well.
        let mask = model.mask
        let shownMask = mask.map { moment.shown($0) }
        var maskArea = CGRect.null
        if let shownMask {
            maskArea = shownMask.bounds.applying(shownMask.ownMatrix)
            ctx.clip(to: maskArea)
            ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        }

        let blend = _compatBlendMode
        let grouped = opacity < 1 || shadow != nil || blend != .normal
        if grouped {
            ctx.saveGState()
            if opacity < 1 { ctx.setAlpha(CGFloat(opacity)) }
            if blend != .normal { ctx.setBlendMode(blend) }
            if let shadow { ctx.setShadow(offset: shadow.offset, blur: shadow.blur, color: shadow.color) }
            ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        }
        draw()
        if grouped {
            ctx.endTransparencyLayer()
            ctx.restoreGState()
        }

        if let mask, let shownMask {
            shownMask.applyAsMask(in: ctx, over: maskArea, model: mask, moment: moment)
            ctx.endTransparencyLayer()
        }
    }

    /// The offset, blur and color of the shadow in the context's own units,
    /// or nil when it would not be seen. `transform` is what the layers have
    /// applied since the render began: the offset and blur follow it, and not
    /// a scale the caller had already put on the context.
    private final func shadowSettings(transform m: CGAffineTransform) -> (offset: CGSize, blur: CGFloat, color: CGColor)? {
        guard shadowOpacity > 0, let color = shadowColor else { return nil }
        let alpha = color.alpha * CGFloat(min(shadowOpacity, 1))
        guard alpha > 0, let faded = color.copy(alpha: alpha) else { return nil }
        let offset = CGSize(width: shadowOffset.width * m.a + shadowOffset.height * m.c,
                            height: shadowOffset.width * m.b + shadowOffset.height * m.d)
        // With this factor the context's blur gave the same samples as the
        // system's layer at radii 5 and 10.
        let blur = 1.95 * shadowRadius * abs(m.a * m.d - m.b * m.c).squareRoot()
        return (offset, blur, faded)
    }

    /// Keeps of the current group only what this layer, as a mask, covers, by
    /// its alpha: the mask is drawn into a bitmap at the context's resolution
    /// and laid over the group with the destination-in blend.
    private final func applyAsMask(in ctx: CGContext, over area: CGRect, model: CALayer, moment: CALayerMoment) {
        let m = ctx.ctm
        let scale = max(abs(m.a * m.d - m.b * m.c).squareRoot(), 1)
        let width = (area.width * scale).rounded(.up), height = (area.height * scale).rounded(.up)
        guard width >= 1, height >= 1, width <= 8192, height <= 8192, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let bitmap = CGContext(data: nil, width: Int(width), height: Int(height), bitsPerComponent: 8, bytesPerRow: 0,
                                     space: space, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue) else {
            // A mask that covers nothing, or cannot be drawn, hides everything.
            ctx.clear(area)
            return
        }
        bitmap.scaleBy(x: width / area.width, y: height / area.height)
        bitmap.translateBy(x: -area.minX, y: -area.minY)
        let base = bitmap.ctm
        bitmap.concatenate(ownMatrix)
        renderTree(in: bitmap, original: model, base: base, moment: moment)
        guard let image = bitmap.makeImage() else { return }
        ctx.saveGState()
        ctx.setBlendMode(.destinationIn)
        ctx.draw(image, in: area)
        ctx.restoreGState()
    }
}
