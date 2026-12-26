import CoreGraphics
import Foundation
import QuartzCore

// Layers that show what is behind them, and layers with filters. The levels expected were recorded from the system's
// QuartzCore on macOS 27.0, by rendering the same trees with CARenderer; its renderInContext: draws no filters.

private let side = 200

/// The tree's pixels, y counting up from 0: red, green, blue and alpha.
private struct Drawing {
    var bytes: [UInt8]
    let scale: Int
    subscript(_ x: Int, _ y: Int) -> [Int] {
        let at = ((side * scale - 1 - y * scale) * side * scale + x * scale) * 4
        return (0..<4).map { Int(bytes[at + $0]) }
    }
}

private func drawn(_ layers: [CALayer], scale: Int = 1, over color: CGColor? = nil) -> Drawing {
    let root = CALayer(), size = side * scale
    root.frame = CGRect(x: 0, y: 0, width: side, height: side)
    layers.forEach(root.addSublayer)
    let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    if let color {
        context.setFillColor(color)
        context.fill(CGRect(x: 0, y: 0, width: size, height: size))
    }
    context.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
    root.render(in: context)
    layers.forEach { $0.removeFromSuperlayer() }
    return Drawing(bytes: Array(UnsafeRawBufferPointer(start: context.data!, count: size * size * 4)), scale: scale)
}

private func near(_ a: [Int], _ b: [Int], _ tolerance: Int = 3) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= tolerance } }

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: red, green: green, blue: blue, alpha: alpha)
}

private func box(_ frame: CGRect, _ color: CGColor?) -> CALayer {
    let layer = CALayer()
    layer.frame = frame
    layer.backgroundColor = color
    return layer
}

private func filter(_ type: String, _ inputs: [String: Any] = [:]) -> CAFilter {
    let made = CAFilter.filter(type: type)
    for (key, value) in inputs { made.setValue(value, forKey: key) }
    return made
}

/// Red up to the middle, blue above it.
private func ground() -> [CALayer] {
    [box(CGRect(x: 0, y: 0, width: 200, height: 100), paint(1, 0, 0)), box(CGRect(x: 0, y: 100, width: 200, height: 100), paint(0, 0, 1))]
}

private func backdrop(_ filters: [CAFilter]) -> CABackdropLayer {
    let layer = CABackdropLayer()
    layer.frame = CGRect(x: 50, y: 80, width: 100, height: 60)
    layer.filters = filters
    return layer
}

private let blur: [String: Any] = ["inputRadius": 10, "inputNormalizeEdges": true]

func runBackdropTests() {
    // A blur of what is behind, which keeps its strength at the edges when told to.
    for scale in [1, 2] {
        let image = drawn(ground() + [backdrop([filter("gaussianBlur", blur)])], scale: scale)
        for (y, level) in [(80, 242), (90, 208), (100, 120), (110, 35), (120, 5)] {
            let got = image[100, y]
            check(near(got, [level, 0, 255 - level, 255], 6), "a blurred backdrop at \(y), scale \(scale): \(got)")
        }
        check(image[100, 79] == [255, 0, 0, 255] && image[49, 98] == [255, 0, 0, 255], "nothing changes outside the layer")
        check(near(image[50, 98], image[100, 98]), "the edges have what is inside alone")
    }
    // Without that, half of the blur at an edge is of nothing, and the unblurred shows through.
    var image = drawn(ground() + [backdrop([filter("gaussianBlur", ["inputRadius": 10])])])
    check(near(image[50, 98], [188, 0, 67, 255], 12), "an edge that is not kept: \(image[50, 98])")

    // The background color goes through the filters with what is behind; sublayers lie over the result.
    var layer = backdrop([filter("colorSaturate", ["inputAmount": 0])])
    layer.backgroundColor = paint(0, 1, 0, 0.5)
    image = drawn(ground() + [layer])
    check(near(image[100, 90], [119, 119, 119, 255]) && near(image[100, 110], [101, 101, 101, 255]), "the background color is filtered: \(image[100, 90])")
    layer = backdrop([filter("colorInvert")])
    layer.addSublayer(box(CGRect(x: 0, y: 0, width: 50, height: 60), paint(0, 1, 0, 0.5)))
    image = drawn(ground() + [layer])
    check(near(image[75, 90], [0, 255, 128, 255]) && near(image[125, 90], [0, 255, 255, 255]), "sublayers are not: \(image[75, 90])")

    // Without filters, or with ones that are off, the layer is as others are.
    let off = filter("colorInvert")
    off.isEnabled = false
    layer = backdrop([off])
    check(drawn(ground() + [layer])[100, 90] == [255, 0, 0, 255], "a filter that is off does nothing")

    // Opacity, corners and a mask apply to the filtered picture.
    layer = backdrop([filter("gaussianBlur", blur)])
    layer.opacity = 0.5
    image = drawn(ground() + [layer])
    check(near(image[100, 90], [231, 0, 24, 255], 5) && near(image[100, 110], [17, 0, 238, 255], 5), "half opaque: \(image[100, 90])")
    layer = backdrop([filter("colorInvert")])
    layer.cornerRadius = 30
    image = drawn(ground() + [layer])
    check(image[52, 82] == [255, 0, 0, 255] && image[52, 110] == [255, 255, 0, 255], "the corners are cut")
    layer = backdrop([filter("gaussianBlur", blur)])
    layer.mask = box(CGRect(x: 0, y: 0, width: 50, height: 60), paint(0, 0, 0, 0.5))
    image = drawn(ground() + [layer])
    check(near(image[75, 90], [231, 0, 24, 255], 5) && image[125, 90] == [255, 0, 0, 255], "the mask cuts it: \(image[75, 90])")

    // What a backdrop in a group sees is all that is behind, also through the group.
    let group = box(CGRect(x: 0, y: 0, width: 200, height: 200), nil)
    group.addSublayer(box(CGRect(x: 0, y: 0, width: 200, height: 90), paint(0, 1, 0)))
    group.addSublayer(backdrop([filter("colorInvert")]))
    group.opacity = 0.5
    image = drawn(ground() + [group])
    check(near(image[100, 82], [255, 0, 128, 255]) && near(image[100, 95], [127, 128, 128, 255]), "in a half opaque group: \(image[100, 82]) \(image[100, 95])")

    // One backdrop sees another; a third costs no more than one more drawing.
    let first = backdrop([filter("gaussianBlur", blur)])
    image = drawn(ground() + [first, backdrop([filter("colorInvert")])])
    check(near(image[100, 90], [47, 255, 207, 255], 5) && near(image[100, 110], [220, 255, 35, 255], 5), "one over another: \(image[100, 90])")
    let stack = (0..<24).map { _ in backdrop([filter("colorInvert")]) }
    let began = Date()
    check(drawn(ground() + stack)[100, 90] == [255, 0, 0, 255], "an even number of inversions change nothing")
    check(Date().timeIntervalSince(began) < 10, "many backdrops are drawn in a time that grows with their number")

    // What comes after a backdrop is not behind it, wherever it lies in the tree.
    let covered = box(CGRect(x: 0, y: 0, width: 200, height: 200), nil)
    covered.addSublayer(backdrop([filter("colorInvert")]))
    covered.addSublayer(box(CGRect(x: 0, y: 0, width: 100, height: 200), paint(0, 1, 0)))
    image = drawn(ground() + [covered, box(CGRect(x: 0, y: 0, width: 200, height: 85), paint(1, 1, 1))])
    check(image[125, 90] == [0, 255, 255, 255] && image[75, 90] == [0, 255, 0, 255] && image[125, 82] == [255, 255, 255, 255], "only what is before counts")

    // A scaled layer's blur is scaled with it, and a turned one's follows.
    layer = backdrop([filter("gaussianBlur", blur)])
    layer.setAffineTransform(CGAffineTransform(scaleX: 0.5, y: 0.5))
    image = drawn(ground() + [layer])
    check(near(image[100, 100], [97, 0, 158, 255], 8) && near(image[100, 110], [3, 0, 252, 255], 5), "a layer at half its size: \(image[100, 100])")
    layer = backdrop([filter("colorInvert")])
    layer.setAffineTransform(CGAffineTransform(rotationAngle: .pi / 2))
    image = drawn(ground() + [layer])
    check(image[100, 70] == [0, 255, 255, 255] && image[60, 90] == [255, 0, 0, 255], "a layer on its side")

    // A group's mask is left out for a backdrop in it, which so needs more of the one before than the mask lets through.
    for filtered in [false, true] {
        let masked = box(CGRect(x: 0, y: 0, width: 200, height: 200), nil), whole = CGRect(x: 0, y: 0, width: 200, height: 200)
        masked.mask = box(CGRect(x: 0, y: 80, width: 200, height: 120), paint(0, 0, 0))
        let large = filtered ? box(whole, nil) : backdrop([filter("colorInvert")])
        large.frame = whole
        if filtered {
            large.filters = [filter("colorInvert")]
            large.addSublayer(box(CGRect(x: 0, y: 0, width: 200, height: 100), paint(0, 1, 1)))
            large.addSublayer(box(CGRect(x: 0, y: 100, width: 200, height: 100), paint(1, 1, 0)))
        }
        masked.addSublayer(large)
        let small = backdrop([filter("colorInvert")])
        small.frame = CGRect(x: 150, y: 0, width: 20, height: 200)
        masked.addSublayer(small)
        image = drawn(ground() + [masked])
        let below = filtered ? [0, 255, 255, 255] : [255, 0, 0, 255], above = filtered ? [255, 255, 0, 255] : [0, 0, 255, 255]
        check([85, 95].allSatisfy { image[160, $0] == below } && [105, 150].allSatisfy { image[160, $0] == above },
              "a second backdrop in a masked group\(filtered ? ", over a filtered layer" : ""): \([85, 95, 105, 150].map { image[160, $0] })")
        check(image[160, 70] == [255, 0, 0, 255], "and the mask cuts it")
    }

    // All of a replicator's copies show what is behind the first one's backdrop. What a copy's vibrant content shows is
    // behind that copy, where the copy before it is half opaque as it is drawn, and only its own group is opaque.
    func copied(_ dx: CGFloat, _ layers: [CALayer], opacity: Float) -> CAReplicatorLayer {
        let copies = CAReplicatorLayer(), group = box(CGRect(x: 0, y: 0, width: 100, height: 100), nil)
        copies.frame = CGRect(x: 0, y: 0, width: 200, height: 200)
        copies.instanceCount = 2
        copies.instanceTransform = CATransform3DMakeTranslation(dx, 0, 0)
        group.opacity = opacity
        layers.forEach(group.addSublayer)
        copies.addSublayer(group)
        return copies
    }
    let red = box(CGRect(x: 0, y: 0, width: 200, height: 200), paint(1, 0, 0)), blue = box(CGRect(x: 60, y: 0, width: 140, height: 200), paint(0, 0, 1))
    func green() -> CALayer { box(CGRect(x: 30, y: 30, width: 40, height: 40), paint(0, 1, 0)) }
    let repeated = backdrop([filter("colorInvert")])
    repeated.frame = CGRect(x: 40, y: 30, width: 40, height: 40)
    image = drawn([red, blue, copied(80, [repeated], opacity: 1)])
    check([45, 125].allSatisfy { image[$0, 50] == [0, 255, 255, 255] } && [75, 155].allSatisfy { image[$0, 50] == [255, 255, 0, 255] },
          "a copy of a backdrop shows the first one's picture: \([45, 75, 125, 155].map { image[$0, 50] })")
    repeated.frame = CGRect(x: 0, y: 30, width: 30, height: 40)
    image = drawn([red, copied(40, [green(), repeated], opacity: 0.5)])
    check(near(image[45, 50], [63, 192, 128, 255]) && near(image[35, 50], [127, 128, 0, 255]), "over the copy before, by half: \(image[45, 50])")
    let bright = box(CGRect(x: 0, y: 30, width: 30, height: 40), nil)
    bright.addSublayer(box(CGRect(x: 0, y: 0, width: 30, height: 40), paint(1, 1, 1)))
    bright.filters = [filter("vibrantDark", ["inputColor0": paint(0.3, 0.3, 0.3), "inputColor1": paint(0.2, 0.2, 0.2, 0.5)])]
    image = drawn([red, copied(40, [green(), bright], opacity: 0.5)])
    check(near(image[15, 50], [235, 5, 5, 255]) && near(image[45, 50], [154, 155, 0, 255]) && near(image[75, 50], [127, 128, 0, 255]),
          "vibrant content of a copy, over the copy before: \([15, 45, 75].map { image[$0, 50] })")

    // While a layer moves, all that one drawing shows is from one moment.
    let moving = backdrop([filter("colorInvert")]), carrier = box(CGRect(x: 0, y: 0, width: 200, height: 200), nil)
    carrier.addSublayer(moving)
    for layer in [moving, carrier] {
        let move = CABasicAnimation(keyPath: "position")
        move.byValue = NSValue(point: CGPoint(x: 40, y: 0))
        move.duration = 1000
        layer.add(move, forKey: "move")
    }
    check(drawn(ground() + [carrier])[100, 90] == [0, 255, 255, 255], "a moving backdrop is drawn")
    let moment = CALayerMoment.now(), shown = moment.shown(moving)
    check(shown !== moving && moment.shown(moving) === shown && CALayerMoment.now().shown(moving) !== shown, "a moment keeps what a layer shows")

    // What the context held before the tree is behind it too.
    check(drawn([backdrop([filter("colorInvert")])], over: paint(1, 1, 0))[100, 90] == [0, 0, 255, 255], "the context's own pixels are behind")
    check(drawn([backdrop([filter("colorInvert")])])[100, 90] == [0, 0, 0, 0], "and nothing is behind an empty one")

    // The filters of a plain layer are for what it draws.
    let faded = box(CGRect(x: 50, y: 80, width: 100, height: 60), paint(1, 0, 0))
    faded.addSublayer(box(CGRect(x: 0, y: 0, width: 50, height: 60), paint(0, 1, 0)))
    faded.filters = [filter("colorSaturate", ["inputAmount": 0])]
    image = drawn(ground() + [faded])
    check(near(image[75, 110], [182, 182, 182, 255]) && near(image[125, 110], [54, 54, 54, 255]) && image[20, 110] == [0, 0, 255, 255], "a layer without color: \(image[75, 110])")

    runVibrancyTests()
    runCompositingTests()
}

/// Content that shows the backdrop's colors, over one plain color.
private func runVibrancyTests() {
    func shown(_ behind: CGColor, _ filter: CAFilter, _ content: CGColor) -> [Int] {
        let layer = box(CGRect(x: 0, y: 0, width: 200, height: 200), nil)
        layer.addSublayer(box(CGRect(x: 0, y: 0, width: 100, height: 200), content))
        layer.filters = [filter]
        let image = drawn([box(CGRect(x: 0, y: 0, width: 200, height: 200), behind), layer])
        check(near(image[150, 100], drawn([box(CGRect(x: 0, y: 0, width: 200, height: 200), behind)])[150, 100], 0), "nothing shows beside the content")
        return image[50, 100]
    }
    let sand = paint(0.9, 0.6, 0.3), white = paint(1, 1, 1)
    let numbers: [Float] = [0.9363, -0.3219, -0.0619, 0, 0.0487, -0.1636, 0.7787, -0.0626, 0, 0.0487, -0.1642, -0.3209, 1.0376, 0, 0.0488, 0, 0, 0, 1, 0]
    let matrix = filter("vibrantColorMatrix", ["inputColorMatrix": numbers.withUnsafeBytes { NSValue(bytes: $0.baseAddress!, objCType: "{CAColorMatrix=ffffffffffffffffffff}") }])
    check(near(shown(sand, matrix, white), [173, 89, 6, 255]), "a vibrant matrix: \(shown(sand, matrix, white))")
    check(near(shown(sand, matrix, paint(1, 0, 0, 0.5)), [201, 121, 41, 255]), "by half")
    let light = filter("vibrantLight", ["inputColor0": paint(0.6, 0.6, 0.6), "inputColor1": paint(0, 0, 0, 0.04)])
    check(near(shown(sand, light, white), [211, 85, 0, 255]) && near(shown(white, light, white), [245, 245, 245, 255]), "vibrant on light: \(shown(sand, light, white))")
    let dark = filter("vibrantDark", ["inputColor0": paint(0.6392, 0.6392, 0.6392), "inputColor1": paint(0.2, 0.2, 0.2, 0.5)])
    check(near(shown(paint(1, 0, 0), dark, white), [216, 10, 10, 255]) && near(shown(paint(0.2, 0.5, 0.8), dark, white), [141, 255, 255, 255]), "vibrant on dark: \(shown(paint(1, 0, 0), dark, white))")
}

/// Layers laid over others by a compositing filter.
private func runCompositingTests() {
    func shown(_ name: Any, _ alpha: CGFloat = 1) -> [Int] {
        let layer = box(CGRect(x: 0, y: 0, width: 200, height: 200), paint(0.7, 0.7, 0.7, alpha))
        layer.compositingFilter = name
        return drawn([box(CGRect(x: 0, y: 0, width: 200, height: 200), paint(0.2, 0.5, 0.8)), layer])[100, 100]
    }
    for (name, levels) in [("darkenBlendMode", [51, 128, 179]), ("lightenBlendMode", [179, 179, 204]), ("multiplyBlendMode", [36, 89, 143]),
                           ("screenBlendMode", [194, 217, 240]), ("overlayBlendMode", [71, 179, 224]), ("plusL", [230, 255, 255]),
                           ("differenceBlendMode", [128, 51, 25]), ("sourceOver", [179, 179, 179])] {
        check(near(shown(filter(name)), levels + [255], 2), "\(name): \(shown(filter(name)))")
        check(shown(name) == shown(filter(name)), "\(name) by name alone")
    }
    check(near(shown("darkenBlendMode", 0.5), [51, 128, 191, 255], 2), "darken by half: \(shown("darkenBlendMode", 0.5))")
}
