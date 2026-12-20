import CoreGraphics
import Foundation

// A layer's own content: a contents image placed in the bounds by its
// gravity, and whichever kind of drawing the layer's class adds.

extension LayerRenderer {
    /// Draws what the layer shows besides its background: the contents
    /// image, then the shape, gradient or text a subclass has.
    func paintContents(of layer: CALayer, mirrored: Bool, tint: Tint) {
        if let object = layer.contents, CFGetTypeID(object as CFTypeRef) == CGImage.typeID {
            drawContents(object as! CGImage, of: layer, mirrored: mirrored, tint: tint)
        }
        switch layer {
        case let shape as CAShapeLayer: paintShape(shape, tint: tint)
        case let gradient as CAGradientLayer: paintGradient(gradient, tint: tint)
        case let text as CATextLayer: paintText(text, mirrored: mirrored, tint: tint)
        default: break
        }
    }

    /// Draws an image upright in a rectangle. In a mirrored space, where an
    /// image drawn plainly would be upside down on screen, it is turned over first.
    func drawImage(_ image: CGImage, in rect: CGRect, mirrored: Bool) {
        guard rect.width > 0, rect.height > 0 else { return }
        if mirrored {
            ctx.saveGState()
            ctx.translateBy(x: 0, y: rect.minY + rect.maxY)
            ctx.scaleBy(x: 1, y: -1)
            ctx.draw(image, in: rect)
            ctx.restoreGState()
        } else {
            ctx.draw(image, in: rect)
        }
    }

    /// A copy of an image with every pixel multiplied by a color, alpha included.
    private func tintedImage(_ image: CGImage, by tint: Tint) -> CGImage {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let bitmap = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0,
                                     space: space, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue),
              let data = bitmap.data else { return image }
        bitmap.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let factors = [tint.alpha, tint.red * tint.alpha, tint.green * tint.alpha, tint.blue * tint.alpha]
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        for row in 0..<image.height {
            for column in 0..<image.width {
                let pixel = bytes + row * bitmap.bytesPerRow + column * 4
                for channel in 0..<4 { pixel[channel] = UInt8(min(max(CGFloat(pixel[channel]) * factors[channel], 0), 255).rounded()) }
            }
        }
        return bitmap.makeImage() ?? image
    }

    private func drawContents(_ source: CGImage, of layer: CALayer, mirrored: Bool, tint: Tint) {
        let bounds = layer.bounds
        guard bounds.width > 0, bounds.height > 0 else { return }
        let image = tint.isIdentity ? source : tintedImage(source, by: tint)

        // The part of the image shown. The unit rectangle counts up in the
        // layer's own direction, so in an ordinary layer its y axis runs
        // from the bottom of the picture; the image's rows run from the top.
        let pixels = CGSize(width: image.width, height: image.height)
        let unit = layer.contentsRect.intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
        guard !unit.isNull, unit.width > 0, unit.height > 0 else { return }
        let crop = CGRect(x: unit.minX * pixels.width, y: (mirrored ? unit.minY : 1 - unit.maxY) * pixels.height,
                          width: unit.width * pixels.width, height: unit.height * pixels.height)
        guard let shown = image.cropping(to: crop) else { return }

        let scale = layer.contentsScale > 0 ? layer.contentsScale : 1
        let natural = CGSize(width: CGFloat(shown.width) / scale, height: CGFloat(shown.height) / scale)
        let gravity = layer.contentsGravity.rawValue
        let topIsMaxY = !mirrored
        let target: CGRect
        switch gravity {
        case "resize": target = bounds
        case "resizeAspect", "resizeAspectFill":
            let fit = min(bounds.width / natural.width, bounds.height / natural.height)
            let fill = max(bounds.width / natural.width, bounds.height / natural.height)
            let k = gravity == "resizeAspect" ? fit : fill
            let size = CGSize(width: natural.width * k, height: natural.height * k)
            target = CGRect(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2, width: size.width, height: size.height)
        default:
            let lower = gravity.lowercased()
            var origin = CGPoint(x: bounds.midX - natural.width / 2, y: bounds.midY - natural.height / 2)
            if lower.contains("left") { origin.x = bounds.minX } else if lower.contains("right") { origin.x = bounds.maxX - natural.width }
            if lower.contains("top") { origin.y = topIsMaxY ? bounds.maxY - natural.height : bounds.minY }
            else if lower.contains("bottom") { origin.y = topIsMaxY ? bounds.minY : bounds.maxY - natural.height }
            target = CGRect(origin: origin, size: natural)
        }

        let smaller = target.width < CGFloat(shown.width) || target.height < CGFloat(shown.height)
        switch (smaller ? layer.minificationFilter : layer.magnificationFilter).rawValue {
        case "nearest": ctx.interpolationQuality = .none
        case "trilinear": ctx.interpolationQuality = .high
        default: ctx.interpolationQuality = .medium
        }

        let center = layer.contentsCenter
        if gravity == "resize", center != CGRect(x: 0, y: 0, width: 1, height: 1), center.width > 0, center.height > 0,
           center.minX >= 0, center.minY >= 0, center.maxX <= 1, center.maxY <= 1 {
            drawSlices(shown, center: center, into: target, scale: scale, mirrored: mirrored)
        } else {
            drawImage(shown, in: target, mirrored: mirrored)
        }
    }

    /// Draws an image as nine pieces: the corners at their own size, the
    /// edges stretched along one direction and the middle in both.
    private func drawSlices(_ image: CGImage, center: CGRect, into target: CGRect, scale: CGFloat, mirrored: Bool) {
        let w = CGFloat(image.width), h = CGFloat(image.height)
        let columns = [0, center.minX * w, center.maxX * w, w]
        let top = (mirrored ? center.minY : 1 - center.maxY) * h
        let rows = [0, top, top + center.height * h, h]
        // Pieces' sizes on the target: the edge pieces keep their own size, the middle takes the rest.
        func spans(_ cuts: [CGFloat], total: CGFloat) -> [CGFloat] {
            let first = (cuts[1] - cuts[0]) / scale, last = (cuts[3] - cuts[2]) / scale
            return [first, max(total - first - last, 0), last]
        }
        let widths = spans(columns, total: target.width), heights = spans(rows, total: target.height)
        var y = mirrored ? target.minY : target.maxY
        for row in 0..<3 {
            var x = target.minX
            let rowHeight = heights[row]
            let rect: (CGFloat) -> CGRect = { x in
                CGRect(x: x, y: mirrored ? y : y - rowHeight, width: 0, height: rowHeight)
            }
            for column in 0..<3 {
                var place = rect(x)
                place.size.width = widths[column]
                let part = CGRect(x: columns[column], y: rows[row], width: columns[column + 1] - columns[column],
                                  height: rows[row + 1] - rows[row])
                if part.width > 0, part.height > 0, let piece = image.cropping(to: part) {
                    drawImage(piece, in: place, mirrored: mirrored)
                }
                x += widths[column]
            }
            y += mirrored ? rowHeight : -rowHeight
        }
    }
}
