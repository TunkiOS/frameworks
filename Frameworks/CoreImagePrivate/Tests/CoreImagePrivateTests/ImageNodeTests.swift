import CoreGraphics
import Testing
@testable import CoreImagePrivate

@Suite struct ImageNodeTests {
    private let red = PixelColor(1, 0, 0, 1), green = PixelColor(0, 1, 0, 1), blue = PixelColor(0, 0, 1, 1), white = PixelColor(1, 1, 1, 1)

    /// A 2 by 2 image: red and green on the top row, blue and white on the bottom.
    private var quad: ImageNode { makeImage(width: 2, height: 2, [red, green, blue, white]) }

    @Test func colorHasNoEdges() {
        let node = ImageNode.color(PixelColor(0.5, 0, 0, 0.5))
        #expect(ImageGeometry.isInfinite(node.extent))
        #expect(node.pixelExtent == nil)
        #expect(render(node, -3, 7, 2, 1) == [PixelColor(0.5, 0, 0, 0.5), PixelColor(0.5, 0, 0, 0.5)])
        #expect(node.makeCGImage() == nil)
    }

    @Test func emptyImageHasNullExtent() {
        #expect(ImageNode.empty.extent.isNull)
        #expect(render(.empty, 0, 0, 2, 2) == Array(repeating: .zero, count: 4))
        #expect(ImageNode.empty.makeCGImage() == nil)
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
        let node = ImageNode.combined(a, b, extent: CGRect(x: 0, y: 0, width: 2, height: 1)) { x, y, column, _ in column == 0 ? x : y }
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

    @Test func bitmapsRoundTripThroughCGImage() throws {
        let colors: [PixelColor] = [red, PixelColor(0, 0.5019608, 0, 1), PixelColor(0, 0, 0.2509804, 0.5019608), .zero]
        let source = makeImage(width: 2, height: 2, colors)
        let image = try #require(source.makeCGImage())
        #expect(image.width == 2 && image.height == 2)
        let again = ImageNode.bitmap(image)
        #expect(again.extent == CGRect(x: 0, y: 0, width: 2, height: 2))
        for (a, b) in zip(render(again, 0, 0, 2, 2), colors) { #expect(close(a, b, 1.0 / 255), "\(a) vs \(b)") }
    }

    @Test func bitmapKeepsItsTopRowOnTop() throws {
        let image = try #require(quad.makeCGImage())
        let node = ImageNode.bitmap(image)
        #expect(close(render(node, 0, 1, 1, 1)[0], red, 1.0 / 255))
        #expect(close(render(node, 1, 0, 1, 1)[0], white, 1.0 / 255))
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

    @Test func tinyBlurChangesNothing() {
        let node = quad
        #expect(node.blurred(sigma: 0.1) === node)
        #expect(node.blurred(sigma: 0) === node)
    }

    @Test func boxRadiiApproximateTheVariance() {
        for sigma in [2.0, 5.0, 10.0, 25.0] {
            let radii = ImageNode.boxRadii(sigma: sigma)
            #expect(radii.count == 3)
            let variance = radii.reduce(0.0) { sum, r in let w = Double(2 * r + 1); return sum + (w * w - 1) / 12 }
            #expect(abs(variance - sigma * sigma) / (sigma * sigma) < 0.2, "sigma \(sigma): \(variance)")
        }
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
        // Orientation 6 sends the lower left corner to the upper left of a 3 by 4 result.
        let moved = CGPoint(x: 0, y: 0).applying(t(6))
        #expect(moved == CGPoint(x: 0, y: 4))
    }
}
