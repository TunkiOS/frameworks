import CoreGraphics
import Foundation
import QuartzCore

// Masks, shadows and group opacity in renderInContext:. The numbers expected
// here were recorded from the system's QuartzCore by drawing the same trees
// through the public API, on macOS 27 and as a Mac Catalyst program.

private let side = 200

/// The tree drawn over white into a bitmap, `scale` set on the context first.
private func drawn(_ layer: CALayer, scale: CGFloat = 1) -> CGContext {
    let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: side, height: side))
    context.scaleBy(x: scale, y: scale)
    layer.render(in: context)
    return context
}

/// Red, green and blue at a point of the bitmap, y counting up.
private func color(_ context: CGContext, _ x: Int, _ y: Int) -> [Int] {
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    return (0..<3).map { Int(data[(side - 1 - y) * side * 4 + x * 4 + $0]) }
}

private func near(_ a: [Int], _ b: [Int], _ tolerance: Int = 2) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= tolerance } }

private func paint(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: r, green: g, blue: b, alpha: a)
}

private func box(_ frame: CGRect, _ color: CGColor?) -> CALayer {
    let layer = CALayer()
    layer.frame = frame
    layer.backgroundColor = color
    return layer
}

/// A clear 200 point square holding one layer.
private func stage(_ layer: CALayer) -> CALayer {
    let root = box(CGRect(x: 0, y: 0, width: side, height: side), nil)
    root.addSublayer(layer)
    return root
}

private func shadow(_ layer: CALayer, _ width: CGFloat, _ height: CGFloat, radius: CGFloat = 0) {
    layer.shadowOpacity = 1
    layer.shadowOffset = CGSize(width: width, height: height)
    layer.shadowRadius = radius
}

private let white = [255, 255, 255], black = [0, 0, 0], red = [255, 0, 0]

func runRenderEffectTests() {
    let redPaint = paint(1, 0, 0), bluePaint = paint(0, 0, 1)

    // A shadow falls where the offset puts it, under the layer.
    var layer = box(CGRect(x: 60, y: 100, width: 50, height: 50), redPaint)
    shadow(layer, 0, -20)
    var image = drawn(stage(layer))
    check(near(color(image, 80, 90), black) && near(color(image, 80, 120), red), "a shadow falls below a layer offset downward")
    check(near(color(image, 80, 70), white), "and ends where the offset layer would")

    // The color's alpha and the shadow's opacity multiply.
    layer.shadowColor = paint(0, 0, 1, 0.5)
    layer.shadowOpacity = 0.5
    check(near(color(drawn(stage(layer)), 80, 90), [191, 191, 255]), "shadow color alpha times shadow opacity")

    // The blur, at two radii.
    for (radius, rows, levels) in [(CGFloat(5), [98, 94, 90, 86, 82], [7, 44, 117, 196, 242]),
                                   (10, [98, 94, 90, 86, 82], [47, 82, 122, 164, 200])] {
        layer = box(CGRect(x: 60, y: 100, width: 50, height: 50), redPaint)
        shadow(layer, 0, -10, radius: radius)
        image = drawn(stage(layer))
        let got = rows.map { color(image, 85, $0)[0] }
        check(near(got, levels, 4), "blur of radius \(radius): \(got)")
    }

    // Sublayers cast the shadow of a layer that shows nothing itself, and one with nothing casts none.
    layer = box(CGRect(x: 40, y: 40, width: 100, height: 100), nil)
    shadow(layer, 10, 20)
    check(near(color(drawn(stage(layer)), 80, 80), white), "a layer that draws nothing casts no shadow")
    layer.addSublayer(box(CGRect(x: 10, y: 10, width: 20, height: 20), redPaint))
    check(near(color(drawn(stage(layer)), 75, 85), black), "a sublayer is in its superlayer's shadow")

    // The shadow path is not what the system's renderInContext casts.
    layer.shadowPath = CGPath(rect: CGRect(x: 60, y: 0, width: 20, height: 20), transform: nil)
    image = drawn(stage(layer))
    check(near(color(image, 130, 110), white) && near(color(image, 75, 85), black), "the shadow path is not used")

    // The offset turns and grows with the layer, and not with the context.
    layer = box(CGRect(x: 80, y: 80, width: 40, height: 40), redPaint)
    shadow(layer, 30, 0)
    layer.transform = CATransform3DMakeRotation(.pi / 2, 0, 0, 1)
    image = drawn(stage(layer))
    check(near(color(image, 100, 140), black) && near(color(image, 140, 100), white), "the offset turns with the layer")

    layer = box(CGRect(x: 20, y: 60, width: 20, height: 20), redPaint)
    shadow(layer, 0, -10)
    image = drawn(stage(layer), scale: 2)
    check(near(color(image, 60, 115), black) && near(color(image, 60, 105), white), "a context's scale leaves the offset alone")
    layer.transform = CATransform3DMakeScale(2, 2, 1)
    image = drawn(stage(layer))
    check(near(color(image, 30, 35), black) && near(color(image, 30, 25), white), "a layer's scale scales the offset")

    // Clipping to bounds clips the shadow away.
    layer = box(CGRect(x: 60, y: 100, width: 50, height: 50), redPaint)
    shadow(layer, 0, -10)
    layer.masksToBounds = true
    check(near(color(drawn(stage(layer)), 80, 95), white), "masksToBounds leaves no shadow outside")

    // Opacity applies to the shadow and to the layer, each in its turn.
    layer = box(CGRect(x: 40, y: 40, width: 50, height: 50), redPaint)
    shadow(layer, 20, 20)
    layer.opacity = 0.5
    image = drawn(stage(layer))
    check(near(color(image, 100, 100), [127, 127, 127]), "a faded layer's shadow is faded")
    check(near(color(image, 80, 80), [191, 63, 63]), "and shows through the layer: \(color(image, 80, 80))")

    // Group opacity holds whether or not the layer allows it.
    layer = box(CGRect(x: 20, y: 20, width: 100, height: 100), redPaint)
    layer.addSublayer(box(CGRect(x: 0, y: 0, width: 60, height: 60), bluePaint))
    layer.opacity = 0.5
    layer.allowsGroupOpacity = false
    check(near(color(drawn(stage(layer)), 40, 40), [127, 127, 255]), "the layer and its sublayers fade as one")

    // A mask weighs what is drawn by its alpha, sublayers past the bounds included.
    layer = box(CGRect(x: 20, y: 20, width: 50, height: 50), redPaint)
    layer.addSublayer(box(CGRect(x: 40, y: 40, width: 40, height: 40), bluePaint))
    layer.mask = box(CGRect(x: 0, y: 0, width: 70, height: 70), paint(0, 0, 0, 0.5))
    image = drawn(stage(layer))
    check(near(color(image, 30, 30), [255, 127, 127]), "a half transparent mask halves the layer")
    check(near(color(image, 80, 80), [127, 127, 255]) && near(color(image, 95, 95), white), "the mask cuts sublayers where it ends")

    // A sublayer that becomes the mask leaves the sublayers.
    let inside = CALayer(), outside = CALayer()
    outside.addSublayer(inside)
    outside.mask = inside
    check(outside.mask === inside && inside.superlayer === outside && outside.sublayers?.isEmpty != false, "a sublayer can become the mask")
    outside.addSublayer(inside)
    check(outside.mask == nil && outside.sublayers?.first === inside, "and a sublayer again")

    // What the mask does not cover is gone, the shadow too.
    layer = box(CGRect(x: 20, y: 20, width: 50, height: 50), redPaint)
    shadow(layer, 0, -15)
    layer.mask = box(CGRect(x: 0, y: 0, width: 20, height: 20), paint(0, 0, 0))
    image = drawn(stage(layer))
    check(near(color(image, 25, 25), red) && near(color(image, 50, 50), white), "only what the mask covers shows")
    check(near(color(image, 25, 10), white), "the mask cuts the shadow")
}
