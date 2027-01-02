import UIKit

// What `layer.render(in:)` draws of a view, and when a view's layer draws. The pictures are written as letters, row by row from
// the top, and were read from the system's UIKit on Mac Catalyst 27.0.

private func letters(_ image: CGImage) -> String {
    let w = image.width, h = image.height
    var data = [UInt8](repeating: 0, count: w * h * 4)
    let context = CGContext(data: &data, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    return (0..<h).map { y in
        (0..<w).map { x in
            let p = data[((y * w + x) * 4)..<((y * w + x) * 4 + 4)].map { $0 }
            if p[3] < 128 { return "." }
            switch (p[0] > 200, p[1] > 150, p[2] > 200) {
            case (true, true, true): return "w"
            case (true, false, false): return "r"
            case (false, true, false): return "g"
            case (false, false, true): return "b"
            case (false, false, false): return "k"
            default: return "?"
            }
        }.joined()
    }.joined(separator: " ")
}

@MainActor private func rendered(_ view: UIView, scale: CGFloat = 1) -> String {
    let format = UIGraphicsImageRendererFormat()
    format.scale = scale
    return letters(UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { view.layer.render(in: $0.cgContext) }.cgImage!)
}

/// The same into a bitmap that the program made itself, whose y runs up.
@MainActor private func renderedRaw(_ view: UIView) -> String {
    let context = CGContext(data: nil, width: Int(view.bounds.width), height: Int(view.bounds.height), bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    view.layer.render(in: context)
    return letters(context.makeImage()!)
}

/// A picture of 4 by 2: red at the top left, green at the top right, blue at the bottom left.
@MainActor private func picture(_ orientation: UIImage.Orientation = .up) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 2), format: format).image { context in
        for (color, rect) in [(UIColor.white, CGRect(x: 0, y: 0, width: 4, height: 2)), (.red, CGRect(x: 0, y: 0, width: 1, height: 1)),
                              (.green, CGRect(x: 3, y: 0, width: 1, height: 1)), (.blue, CGRect(x: 0, y: 1, width: 1, height: 1))] {
            color.setFill()
            context.fill(rect)
        }
    }
    return UIImage(cgImage: image.cgImage!, scale: 1, orientation: orientation)
}

private final class Drawn: UIView {
    var calls: [String] = []
    override func draw(_ layer: CALayer, in context: CGContext) {
        calls.append("layer \(context.ctm.d < 0 ? "down" : "up") \(context.boundingBoxOfClipPath) \(UIGraphicsGetCurrentContext() === context)")
        context.setFillColor(UIColor.red.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        super.draw(layer, in: context)
    }
    override func draw(_ rect: CGRect) {
        calls.append("rect \(rect)")
        UIColor.blue.setFill()
        UIRectFill(CGRect(x: 2, y: 0, width: 2, height: 2))
    }
}

private final class DrawingLayer: CALayer {
    override func draw(in context: CGContext) {
        context.setFillColor(UIColor.red.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: 2, height: 1))
    }
}
private final class LayerDrawn: UIView {
    override class var layerClass: AnyClass { DrawingLayer.self }
}
private final class Displayed: UIView {
    var displays = 0
    override func display(_ layer: CALayer) { displays += 1 }
}

@MainActor func runRenderedLayerTests() {
    // Images stand upright, whichever way the context's y runs, and as their orientation has them.
    let upright = UIImageView(image: picture())
    check(rendered(upright) == "rwwg bwww", "an image view's layer: \(rendered(upright))")
    check(renderedRaw(upright) == "bwww rwwg", "and where y runs up: \(renderedRaw(upright))")
    let turned = ["rwwg bwww", "wwwb gwwr", "gw ww ww rb", "br ww ww wg", "gwwr wwwb", "bwww rwwg", "rb ww ww gw", "wg ww ww br"]
    for (raw, expected) in turned.enumerated() {
        let view = UIImageView(image: picture(UIImage.Orientation(rawValue: raw)!))
        check(rendered(view) == expected, "an image of orientation \(raw): \(rendered(view))")
    }
    let host = UIView(frame: CGRect(x: 0, y: 0, width: 6, height: 5))
    host.backgroundColor = .white
    let inner = UIImageView(image: picture())
    inner.frame.origin = CGPoint(x: 1, y: 1)
    host.addSubview(inner)
    check(rendered(host) == "wwwwww wrwwgw wbwwww wwwwww wwwwww", "an image view in a view: \(rendered(host))")

    // One to be flipped for right to left is, when it is given to a view that runs that way.
    for (orientation, plain, flipped) in [(UIImage.Orientation.up, "rwwg bwww", "gwwr wwwb"), (.right, "br ww ww wg", "rb ww ww gw")] {
        let image = picture(orientation).imageFlippedForRightToLeftLayoutDirection()
        let view = UIImageView(image: image)
        check(rendered(view) == plain, "left to right: \(rendered(view))")
        view.semanticContentAttribute = .forceRightToLeft
        check(rendered(view) == plain, "QUIRK: a view turned afterwards keeps it: \(rendered(view))")
        view.image = nil
        view.image = image
        check(rendered(view) == flipped, "right to left: \(rendered(view))")
    }

    // A view that draws itself: once, in a context whose y runs down and which is current in drawRect: only.
    let drawn = Drawn(frame: CGRect(x: 0, y: 0, width: 6, height: 4))
    check(drawn.layer.needsDisplay(), "a view that draws itself waits for it")
    for time in ["the first", "the second"] {
        check(rendered(drawn) == "rrbbkk rrbbkk kkkkkk kkkkkk", "\(time) time: \(rendered(drawn))")
    }
    check(drawn.calls == ["layer down (0.0, 0.0, 6.0, 4.0) false", "rect (0.0, 0.0, 6.0, 4.0)"], "it drew once: \(drawn.calls)")
    drawn.bounds.origin = CGPoint(x: 1, y: 1)
    drawn.setNeedsDisplay()
    drawn.calls = []
    drawn.layer.displayIfNeeded()
    check(drawn.calls == ["layer down (1.0, 1.0, 6.0, 4.0) false", "rect (1.0, 1.0, 6.0, 4.0)"], "with the bounds moved: \(drawn.calls)")
    check(drawn.layer.contentsAreFlipped() && !drawn.layer.isGeometryFlipped, "its contents begin at the least y")

    // A view without drawRect: is never marked, so its layer and displayLayer: do not draw.
    let layered = LayerDrawn(frame: CGRect(x: 0, y: 0, width: 4, height: 2))
    layered.setNeedsDisplay()
    check(!layered.layer.needsDisplay() && rendered(layered) == ".... ....", "QUIRK: a layer's own drawing in a view without drawRect: \(rendered(layered))")
    layered.layer.setNeedsDisplay()
    check(rendered(layered) == "rrkk kkkk", "unless the layer is marked: \(rendered(layered))")
    let displayed = Displayed(frame: CGRect(x: 0, y: 0, width: 4, height: 2))
    displayed.setNeedsDisplay()
    displayed.layer.displayIfNeeded()
    check(!displayed.layer.needsDisplay() && displayed.displays == 0, "QUIRK: nor does a view's displayLayer: alone: \(displayed.displays)")

    // The content mode follows the layer's gravity when a program sets that, but for redraw's.
    let view = UIView()
    for (mode, gravity) in ["resize", "resizeAspect", "resizeAspectFill", "resize", "center", "bottom", "top", "left", "right", "bottomLeft",
                            "bottomRight", "topLeft", "topRight"].enumerated() where mode != 3 {
        view.layer.contentsGravity = CALayerContentsGravity(rawValue: gravity)
        check(view.contentMode.rawValue == mode, "gravity \(gravity) is mode \(mode): \(view.contentMode.rawValue)")
    }
    view.contentMode = .redraw
    view.layer.contentsGravity = .center
    check(view.contentMode == .redraw, "redraw stays")
}
