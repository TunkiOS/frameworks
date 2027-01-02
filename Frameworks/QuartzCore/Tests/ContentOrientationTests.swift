import CoreGraphics
import CoreText
import Foundation
import QuartzCore

/// A 4 by 4 picture: white, with its first row's first pixel red and last one green, and its last row's first pixel blue.
private func picture() -> CGImage {
    let context = CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8, bytesPerRow: 16,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func dot(_ x: Int, _ row: Int, _ width: Int, _ height: Int, _ color: CGColor) {
        context.setFillColor(color)
        context.fill(CGRect(x: x, y: 4 - row - height, width: width, height: height))
    }
    dot(0, 0, 4, 4, CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
    dot(0, 0, 1, 1, CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1))
    dot(3, 0, 1, 1, CGColor(srgbRed: 0, green: 1, blue: 0, alpha: 1))
    dot(0, 3, 1, 1, CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1))
    return context.makeImage()!
}

/// What a layer renders, a letter for each pixel, row by row from the top of the picture, which has y down when `down`.
private func rows(_ width: Int, _ height: Int, down: Bool, _ layer: CALayer) -> String {
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    if down {
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
    }
    layer.render(in: context)
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    return (0..<height).map { y in
        (0..<width).map { x in
            let p = (0..<4).map { Int(data[(y * width + x) * 4 + $0]) }
            if p[3] < 100 { return "." }
            switch (p[0] > 128, p[1] > 128, p[2] > 128) {
            case (true, true, true): return "w"
            case (true, false, false): return "r"
            case (false, true, false): return "g"
            case (false, false, true): return "b"
            default: return "k"
            }
        }.joined()
    }.joined(separator: " ")
}

private final class Corner: NSObject, CALayerDelegate {
    var direction: CGFloat = 0
    func draw(_ layer: CALayer, in ctx: CGContext) {
        direction = ctx.ctm.d
        ctx.setFillColor(CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
    }
}

/// Which way up contents are drawn, as the system's renderInContext: had it on macOS and Mac Catalyst 27.0: the two are
/// each other's mirror picture, but for gradients.
func runContentOrientationTests() {
    #if os(macOS)
    let touch = false
    #else
    let touch = true
    #endif
    let upright = "rwwg wwww wwww bwww", turned = "bwww wwww wwww rwwg"
    for down in [false, true] {
        let way = down ? "y down" : "y up"
        // Drawn into a picture whose y runs as the platform's layers have it, contents stand upright.
        let layer = CALayer()
        layer.frame = CGRect(x: 0, y: 0, width: 4, height: 4)
        layer.contents = picture()
        check(layer.contentsAreFlipped() == touch, "contents are flipped where y grows downward")
        check(rows(4, 4, down: down, layer) == (down == touch ? upright : turned), "contents, \(way): \(rows(4, 4, down: down, layer))")
        layer.isGeometryFlipped = true
        check(layer.contentsAreFlipped() != touch, "flipped geometry turns them round")
        check(rows(4, 4, down: down, layer) == (down == touch ? turned : upright), "flipped geometry, \(way): \(rows(4, 4, down: down, layer))")
        let child = CALayer()
        layer.addSublayer(child)
        check(child.contentsAreFlipped() != touch, "a sublayer follows the geometry of the layer it is in")
        child.isGeometryFlipped = true
        check(child.contentsAreFlipped() == touch, "and turns back with its own")

        // What a delegate draws.
        let drawn = CALayer(), corner = Corner()
        drawn.frame = CGRect(x: 0, y: 0, width: 4, height: 4)
        drawn.delegate = corner
        drawn.setNeedsDisplay()
        drawn.displayIfNeeded()
        check(corner.direction == (touch ? -1 : 1), "the context a delegate draws into: \(corner.direction)")
        check(rows(4, 4, down: down, drawn) == (down ? "r... .... .... ...." : ".... .... .... r..."), "a delegate's drawing, \(way): \(rows(4, 4, down: down, drawn))")
        drawn.delegate = nil

        // Gravity names a side by its y; a part of the contents counts from the first row where contents are flipped.
        let placed = CALayer()
        placed.frame = CGRect(x: 0, y: 0, width: 6, height: 6)
        placed.contents = picture()
        placed.contentsGravity = .top
        let top = down == touch ? ".rwwg. .wwww. .wwww. .bwww." : ".bwww. .wwww. .wwww. .rwwg."
        check(rows(6, 6, down: down, placed) == (down ? "...... ...... " + top : top + " ...... ......"), "top gravity, \(way): \(rows(6, 6, down: down, placed))")
        placed.contentsGravity = .resize
        placed.contentsRect = CGRect(x: 0, y: 0, width: 0.5, height: 0.5)
        let part = rows(6, 6, down: down, placed).split(separator: " ").map(String.init)
        check(part[down ? 0 : 5].first == (touch ? "r" : "b") && part[down ? 5 : 0] == "wwwwww", "a quarter of the contents, \(way): \(part)")

        // A text layer's string is at the top where the platform has it; an L has its foot at the other end.
        let text = CATextLayer()
        text.string = "L"
        text.fontSize = 9
        text.foregroundColor = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
        text.frame = CGRect(x: 0, y: 0, width: 7, height: 9)
        let ink = rows(7, 9, down: down, text).split(separator: " ").map { $0.filter { $0 != "." }.count }
        let stem = ink.filter { $0 > 0 }
        check((6...7).contains(stem.count) && (down == touch ? stem.last! > 2 && ink[0] == 0 : stem.first! > 2 && ink[8] == 0), "text, \(way): \(ink)")

        // A gradient goes by y alone.
        let gradient = CAGradientLayer()
        gradient.frame = CGRect(x: 0, y: 0, width: 2, height: 2)
        gradient.colors = [CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1), CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)]
        gradient.locations = [0.5, 0.5]
        check(rows(2, 2, down: down, gradient) == (down ? "rr bb" : "bb rr"), "a gradient, \(way): \(rows(2, 2, down: down, gradient))")
    }
}
