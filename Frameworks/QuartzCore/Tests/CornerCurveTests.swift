import CoreGraphics
import Foundation
import QuartzCore

// Rounded corners as they are drawn: continuous ones, tight ones, some of the four, and one radius for each. The numbers
// were recorded from the system's QuartzCore on macOS 27.0 through the public API: how much of a row is clear before the
// layer begins, in points. The rows of untightened corners are the same from renderInContext: and, but for the corner's
// first point or so, from CARenderer; tight, masked and separate corners are as CARenderer draws them.

/// How opaque each pixel of a drawing is, from 0 to 1, y counting up from 0.
private func coverage(_ layer: CALayer, _ width: Int, _ height: Int) -> [[Double]] {
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    layer.render(in: context)
    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
    return (0..<height).map { y in (0..<width).map { x in Double(bytes[((height - 1 - y) * width + x) * 4 + 3]) / 255 } }
}

private func plate(_ width: Int, _ height: Int, _ radius: CGFloat, _ curve: CALayerCornerCurve) -> CALayer {
    let layer = CALayer()
    layer.frame = CGRect(x: 0, y: 0, width: width, height: height)
    layer.backgroundColor = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
    layer.cornerRadius = radius
    layer.cornerCurve = curve
    return layer
}

/// What is clear of the first half of some rows.
private func clear(_ rows: [[Double]], _ at: [Int], right: Bool = false) -> [Double] {
    at.map { y in
        let row = rows[y], middle = row.count / 2
        return (right ? row[middle...] : row[..<middle]).reduce(0) { $0 + 1 - $1 }
    }
}

private func near(_ a: [Double], _ b: [Double], _ tolerance: Double) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= tolerance } }

/// The radius of a circle that would leave each corner as empty as it is: minimum y first, minimum x first, then around.
private func radii(_ rows: [[Double]]) -> [Double] {
    let half = rows.count / 2
    return [(0, 0), (1, 0), (1, 1), (0, 1)].map { across, up in
        var empty = 0.0
        for y in 0..<half { for x in 0..<half { empty += 1 - rows[up * half + y][across * half + x] } }
        return (empty / (1 - Double.pi / 4)).squareRoot()
    }
}

func runCornerCurveTests() {
    let every15 = Array(stride(from: 0, through: 120, by: 15))
    var got = clear(coverage(plate(420, 420, 100, .circular), 420, 420), every15)
    check(near(got, [90.8, 46.5, 28.1, 16.2, 8.1, 3.0, 0.5, 0, 0], 0.15), "a circular corner: \(got)")
    got = clear(coverage(plate(420, 420, 100, .continuous), 420, 420), every15)
    check(near(got, [111.1, 46.6, 27.9, 16.1, 8.5, 4.2, 1.8, 0.6, 0.2], 0.1), "a continuous corner reaches farther: \(got)")

    // A radius that leaves the curve less room than it wants, and one that leaves none.
    got = clear(coverage(plate(420, 420, 180, .continuous), 420, 420), Array(stride(from: 15, through: 180, by: 15)))
    check(near(got, [107.7, 79.8, 60.4, 45.4, 33.5, 23.9, 16.5, 10.6, 6.4, 3.4, 1.6, 0.8], 0.6), "a tight continuous corner: \(got)")
    got = clear(coverage(plate(420, 420, 210, .continuous), 420, 420), [0, 15, 60, 120, 180])
    check(near(got, [196.3, 130.8, 62.5, 20.0, 2.1], 0.6), "half the side makes a circle: \(got)")
    got = clear(coverage(plate(420, 200, 100, .continuous), 420, 200), Array(stride(from: 15, through: 90, by: 15)))
    check(near(got, [46.7, 28.1, 16.2, 8.2, 3.1, 0.5], 0.6), "a capsule's corner is tight along its short side alone: \(got)")

    // Some of the corners.
    for curve in [CALayerCornerCurve.circular, .continuous] {
        let layer = plate(400, 200, 60, curve)
        layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMaxYCorner]
        let rows = coverage(layer, 400, 200)
        check(near(clear(rows, [15, 30, 180]), [19.8, 7.8, 0], 0.3), "the corner at the smallest x and y is round")
        check(near(clear(rows, [15, 180, 185], right: true), [0, 15.7, 20.6], 0.8), "and the opposite one")
    }

    // A radius for each corner.
    let layer = plate(200, 200, 60, .circular)
    layer.maskedCorners = .layerMinXMinYCorner
    layer.cornerRadii = CACornerRadii(minXMaxY: CGSize(width: 10, height: 10), maxXMaxY: CGSize(width: 20, height: 20),
                                      maxXMinY: CGSize(width: 30, height: 30), minXMinY: CGSize(width: 40, height: 40))
    var four = radii(coverage(layer, 200, 200))
    check(near(four, [40, 30, 20, 10], 0.2), "each corner has its radius, whatever the one for all and the mask say: \(four)")
    layer.cornerCurve = .continuous
    four = radii(coverage(layer, 200, 200))
    check(near(four, [41.6, 31.2, 20.8, 10.4], 0.6), "and is continuous when the layer's corners are: \(four)")
    layer.cornerCurve = .circular
    layer.cornerRadii = CACornerRadii(minXMaxY: .zero, maxXMaxY: .zero, maxXMinY: .zero, minXMinY: CGSize(width: 40, height: 20))
    four = radii(coverage(layer, 200, 200))
    check(near(four, [28.3, 0, 0, 0], 0.2), "a corner can be longer than it is high: \(four)")
    layer.cornerRadii = CACornerRadii()
    four = radii(coverage(layer, 200, 200))
    check(near(four, [60, 0, 0, 0], 0.3), "without them the one radius counts again: \(four)")
    check(layer.presentation()?.cornerRadii.minXMinY == .zero, "the presentation layer has them")

    // What fills the rest of a row is the border.
    let bordered = plate(400, 400, 100, .continuous)
    bordered.backgroundColor = nil
    bordered.borderWidth = 20
    bordered.borderColor = CGColor(gray: 0, alpha: 1)
    let rows = coverage(bordered, 400, 400)
    got = Array(stride(from: 0, through: 100, by: 10)).map { rows[$0][..<200].reduce(0, +) }
    check(near(got, [91.5, 144.1, 70.5, 32.7, 26.8, 23.8, 22.0, 20.8, 20.3, 20.1, 20.0], 0.15), "a border follows a continuous corner: \(got)")

    // Contents, a shadow and what is inside keep to the same outline.
    let clipping = plate(420, 420, 100, .continuous)
    clipping.backgroundColor = nil
    clipping.masksToBounds = true
    clipping.addSublayer(plate(420, 420, 0, .circular))
    got = clear(coverage(clipping, 420, 420), every15)
    check(near(got, [111.1, 46.6, 27.9, 16.1, 8.5, 4.2, 1.8, 0.6, 0.2], 0.1), "sublayers are cut to a continuous corner: \(got)")
    let casting = plate(200, 200, 50, .continuous), ground = CALayer()
    casting.frame.origin = CGPoint(x: 0, y: 210)
    casting.shadowOpacity = 1
    casting.shadowRadius = 0
    casting.shadowOffset = CGSize(width: 0, height: -210)
    ground.frame = CGRect(x: 0, y: 0, width: 420, height: 420)
    ground.addSublayer(casting)
    let shaded = coverage(ground, 420, 420), alone = coverage(plate(200, 200, 50, .continuous), 200, 200)
    let edges = [10, 20, 40].map { y in shaded[y][..<100].reduce(0) { $0 + 1 - $1 } }
    check(near(edges, clear(alone, [10, 20, 40]), 0.3), "and so does the shadow: \(edges)")
}
