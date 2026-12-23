import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import CoreImagePrivate

@Suite struct ImageNodeTests {
    private let red = PixelColor(1, 0, 0, 1), green = PixelColor(0, 1, 0, 1), blue = PixelColor(0, 0, 1, 1), white = PixelColor(1, 1, 1, 1)

    /// A 2 by 2 image: red and green on the top row, blue and white on the bottom.
    private var quad: ImageNode { makeImage(width: 2, height: 2, [red, green, blue, white]) }

    /// A 4 by 4 image whose sixteen grays go from black at the top left to white.
    private var ramp: ImageNode {
        makeImage(width: 4, height: 4, (0..<16).map { let v = Float($0) / 15; return PixelColor(v, v, v, 1) })
    }

    @Test func colorHasNoEdges() {
        let node = ImageNode.color(PixelColor(1, 0, 0, 0.5))
        #expect(ImageGeometry.isInfinite(node.extent))
        #expect(node.pixelExtent == nil)
        #expect(render(node, -3, 7, 2, 1) == [PixelColor(0.5, 0, 0, 0.5), PixelColor(0.5, 0, 0, 0.5)])
    }

    @Test func emptyImageHasNullExtent() {
        #expect(ImageNode.empty.extent.isNull)
        #expect(render(.empty, 0, 0, 2, 2) == Array(repeating: .zero, count: 4))
    }

    @Test func pixelsAreRenderedWhereTheyAre() {
        let node = quad
        #expect(node.extent == CGRect(x: 0, y: 0, width: 2, height: 2))
        #expect(render(node, 0, 0, 2, 2) == [red, green, blue, white])
        // Rows come from the top: the row at y = 1 is the first one.
        #expect(render(node, 0, 1, 2, 1) == [red, green])
        // Outside the extent is transparent.
        #expect(render(node, -1, 0, 4, 1) == [.zero, blue, white, .zero])
    }

    @Test func croppingCutsTheExtent() {
        let node = quad.cropped(to: CGRect(x: 1, y: 0, width: 5, height: 1))
        #expect(node.extent == CGRect(x: 1, y: 0, width: 1, height: 1))
        #expect(render(node, 0, 0, 3, 2) == [.zero, .zero, .zero, .zero, white, .zero])
        #expect(quad.cropped(to: ImageGeometry.infinite).extent == quad.extent)
        #expect(ImageGeometry.isEmpty(quad.cropped(to: CGRect(x: 10, y: 10, width: 1, height: 1)).extent))
    }

    @Test func croppingAColorGivesAFiniteImage() {
        let node = ImageNode.color(red).cropped(to: CGRect(x: 2, y: 3, width: 2, height: 1))
        #expect(node.extent == CGRect(x: 2, y: 3, width: 2, height: 1))
        #expect(render(node, 1, 3, 4, 1) == [.zero, red, red, .zero])
    }

    @Test func clampingRepeatsTheEdges() {
        let node = quad.clamped()
        #expect(ImageGeometry.isInfinite(node.extent))
        // Row y = 1 is [red, green] and y = 0 is [blue, white]; outside, the nearest edge pixel.
        #expect(render(node, -2, 1, 6, 1) == [red, red, red, green, green, green])
        #expect(render(node, 0, -2, 2, 6) == [red, green, red, green, red, green, blue, white, blue, white, blue, white])
        #expect(render(node, -1, 2, 1, 1) == [red])
    }

    @Test func clampingAColorOrAnEmptyImage() {
        #expect(ImageNode.color(red).clamped().extent == ImageGeometry.infinite)
        #expect(ImageNode.empty.clamped().extent.isNull)
    }

    @Test func translationMovesPixelsExactly() {
        let moved = quad.transformed(CGAffineTransform(translationX: 3, y: 1))
        #expect(moved.extent == CGRect(x: 3, y: 1, width: 2, height: 2))
        #expect(render(moved, 3, 1, 2, 2) == [red, green, blue, white])
        #expect(render(moved, 0, 0, 2, 2) == Array(repeating: .zero, count: 4))
        #expect(quad.transformed(.identity) === quad || quad.transformed(.identity).extent == quad.extent)
    }

    @Test func scalingChangesTheExtentAndKeepsFlatColors() {
        let flat = makeImage(width: 2, height: 2, Array(repeating: blue, count: 4))
        let scaled = flat.transformed(CGAffineTransform(scaleX: 2, y: 3))
        #expect(scaled.extent == CGRect(x: 0, y: 0, width: 4, height: 6))
        let middle = render(scaled, 1, 1, 2, 4)
        #expect(middle.allSatisfy { close($0, blue) })
    }

    @Test func aSingularTransformGivesNothing() {
        #expect(quad.transformed(CGAffineTransform(scaleX: 0, y: 1)).extent.isNull)
    }

    @Test func transformingAnInfiniteImageStaysInfinite() {
        #expect(ImageGeometry.isInfinite(ImageNode.color(red).transformed(CGAffineTransform(translationX: 5, y: 5)).extent))
    }

    @Test func mappingWorksOnStraightColor() {
        let half = makeImage(width: 1, height: 1, [PixelColor(0.5, 0, 0, 0.5)])   // straight (1, 0, 0, 0.5)
        let inverted = half.mapped { PixelColor(1 - $0.x, 1 - $0.y, 1 - $0.z, $0.w) }
        #expect(close(render(inverted, 0, 0, 1, 1)[0], PixelColor(0, 0.5, 0.5, 0.5)))
        // Transparent pixels stay transparent.
        let clear = makeImage(width: 1, height: 1, [.zero]).mapped { _ in PixelColor(1, 1, 1, 1) }
        #expect(render(clear, 0, 0, 1, 1) == [.zero])
    }

    @Test func rawMappingSeesStoredValues() {
        let node = makeImage(width: 1, height: 1, [PixelColor(0.25, 0.25, 0.25, 0.5)]).mappedRaw { $0 * 2 }
        #expect(render(node, 0, 0, 1, 1) == [PixelColor(0.5, 0.5, 0.5, 1)])
    }

    @Test func combiningGivesColumnAndRow() {
        let a = makeImage(width: 2, height: 1, [red, red]), b = makeImage(width: 2, height: 1, [blue, blue])
        let node = ImageNode.combined(a, b, extent: CGRect(x: 0, y: 0, width: 2, height: 1)) { _ in { x, y, column, _ in column == 0.5 ? x : y } }
        #expect(render(node, 0, 0, 2, 1) == [red, blue])
    }

    @Test func settingAlphaOne() {
        let clear = makeImage(width: 2, height: 1, [.zero, .zero])
        let node = clear.settingAlphaOne(in: CGRect(x: 1, y: 0, width: 1, height: 1))
        #expect(render(node, 0, 0, 2, 1) == [.zero, PixelColor(0, 0, 0, 1)])
        #expect(node.extent == CGRect(x: 0, y: 0, width: 2, height: 1))
        let wider = clear.settingAlphaOne(in: CGRect(x: 0, y: 0, width: 4, height: 1))
        #expect(wider.extent == CGRect(x: 0, y: 0, width: 4, height: 1))
        #expect(render(wider, 2, 0, 2, 1) == [PixelColor(0, 0, 0, 1), PixelColor(0, 0, 0, 1)])
    }

    // The numbers below were read from Core Image on macOS 27, without color management.

    @Test func aPartOfAPixelIsKeptInPart() {
        let node = ramp.cropped(to: CGRect(x: 0.5, y: 0.5, width: 2, height: 2))
        #expect(node.extent == CGRect(x: 0, y: 0, width: 3, height: 3))
        let row = render(node, 0, 1, 4, 1)
        #expect(row.map(\.w) == [0.5, 1, 0.5, 0])
        #expect(close(row[0], PixelColor(0.2667, 0.2667, 0.2667, 0.5)) && close(row[1], PixelColor(0.6, 0.6, 0.6, 1)))
    }

    @Test func aHalfPixelMoveMixesNeighbours() {
        let node = ramp.transformed(CGAffineTransform(translationX: 0.5, y: 0))
        #expect(node.extent == CGRect(x: 0, y: 0, width: 5, height: 4))
        let row = render(node, 0, 3, 5, 1)
        #expect(row.map(\.w) == [0.5, 1, 1, 1, 0.5])
        for (value, seen) in zip(row, [0, 0.0333, 0.1, 0.1667, 0.1] as [Float]) { #expect(abs(value.x - seen) < 1e-3) }
    }

    @Test func enlargingMixesFourPixels() {
        let node = ramp.transformed(CGAffineTransform(scaleX: 2, y: 2))
        #expect(node.extent == CGRect(x: 0, y: 0, width: 8, height: 8))
        // The mixing reaches a pixel past the extent.
        let row = render(node, -1, 6, 10, 1)
        let alpha: [Float] = [0.25, 0.75, 1, 1, 1, 1, 1, 1, 0.75, 0.25]
        let gray: [Float] = [0.0167, 0.05, 0.0833, 0.1167, 0.15, 0.1833, 0.2167, 0.25, 0.2, 0.0667]
        for (value, (a, g)) in zip(row, zip(alpha, gray)) { #expect(abs(value.w - a) < 1e-3 && abs(value.x - g) < 1e-3) }
        let nearest = ramp.sampling(nearest: true).transformed(CGAffineTransform(scaleX: 2, y: 2))
        for (value, g) in zip(render(nearest, -1, 5, 10, 1), [0, 0.2667, 0.2667, 0.3333, 0.3333, 0.4, 0.4, 0.4667, 0.4667, 0] as [Float]) {
            #expect(abs(value.x - g) < 1e-3)
        }
    }

    @Test func turningMixesFourPixels() {
        let (c, s) = (CGFloat(cos(0.5)), CGFloat(sin(0.5)))
        let node = ramp.transformed(CGAffineTransform(a: c, b: s, c: -s, d: c, tx: 0, ty: 0))
        #expect(node.extent == CGRect(x: -2, y: 0, width: 6, height: 6))
        let row = render(node, -2, 3, 6, 1)
        for (value, (g, a)) in zip(row, [(0, 0.614), (0.0992, 1), (0.2859, 1), (0.4727, 1), (0.3990, 0.629), (0, 0)] as [(Float, Float)]) {
            #expect(abs(value.x - g) < 6e-3 && abs(value.w - a) < 6e-3, "\(value) is not \(g)/\(a)")
        }
    }

    @Test(arguments: [(0.3, 1, [0.8213, 0.0425]), (0.5, 2, [0.4661, 0.1074, 0.0009]), (1, 3, [0.1467, 0.0926, 0.0232, 0.0023]),
                      (2, 6, [0.0390, 0.0344, 0.0239, 0.0130]), (5, 15, [0.0063, 0.0062, 0.0059, 0.0053])] as [(Double, CGFloat, [Float])])
    func blurOfOnePixel(sigma: Double, reach: CGFloat, seen: [Float]) {
        let node = makeImage(width: 1, height: 1, [white]).blurred(sigma: sigma)
        #expect(node.extent == CGRect(x: -reach, y: -reach, width: 2 * reach + 1, height: 2 * reach + 1))
        for (x, value) in seen.enumerated() { #expect(abs(render(node, x, 0, 1, 1)[0].x - value) < max(5e-3 * value, 1e-3), "at \(x)") }
    }

    @Test func blurSpreadsAndKeepsTotal() {
        var colors = Array(repeating: PixelColor.zero, count: 25)
        colors[12] = PixelColor(1, 1, 1, 1)
        let node = makeImage(width: 5, height: 5, colors).blurred(sigma: 1.0)
        #expect(node.extent.width > 5)
        let area = PixelRect(covering: node.extent)
        let total = node.render(area).data.reduce(PixelColor.zero, +)
        #expect(abs(total.w - 1) < 1e-4)
        let center = render(node, 2, 2, 1, 1)[0]
        #expect(center.w < 1 && center.w > 0.05)
        // The blur is symmetric.
        let left = render(node, 1, 2, 1, 1)[0], right = render(node, 3, 2, 1, 1)[0]
        #expect(abs(left.w - right.w) < 1e-5)
    }

    @Test func blurOfAFlatImageInsideStaysFlat() {
        let flat = makeImage(width: 21, height: 21, Array(repeating: PixelColor(0.5, 0.5, 0.5, 1), count: 441))
        let blurred = flat.blurred(sigma: 2)
        #expect(close(render(blurred, 10, 10, 1, 1)[0], PixelColor(0.5, 0.5, 0.5, 1), 1e-4))
    }

    @Test func orientationTransformsTurnTheImageUpright() {
        let size = CGSize(width: 4, height: 3)
        func t(_ o: Int32) -> CGAffineTransform { ImageNode.orientationTransform(o, size: size) }
        #expect(t(1) == .identity && t(0) == .identity && t(9) == .identity)
        #expect(t(2) == CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: 4, ty: 0))
        #expect(t(3) == CGAffineTransform(a: -1, b: 0, c: 0, d: -1, tx: 4, ty: 3))
        #expect(t(4) == CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: 3))
        #expect(t(5) == CGAffineTransform(a: 0, b: -1, c: -1, d: 0, tx: 3, ty: 4))
        #expect(t(6) == CGAffineTransform(a: 0, b: -1, c: 1, d: 0, tx: 0, ty: 4))
        #expect(t(7) == CGAffineTransform(a: 0, b: 1, c: 1, d: 0, tx: 0, ty: 0))
        #expect(t(8) == CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 3, ty: 0))
    }
}
