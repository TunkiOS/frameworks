import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import CoreImagePrivate

@Suite struct GeometryTests {
    @Test func infiniteRectangleIsRecognized() {
        #expect(ImageGeometry.isInfinite(ImageGeometry.infinite))
        #expect(!ImageGeometry.isInfinite(CGRect(x: 0, y: 0, width: 100, height: 100)))
        #expect(ImageGeometry.infinite.width == CGFloat.greatestFiniteMagnitude)
    }

    @Test func nullAndZeroSizeAreEmpty() {
        #expect(ImageGeometry.isEmpty(.null))
        #expect(ImageGeometry.isEmpty(CGRect(x: 1, y: 1, width: 0, height: 5)))
        #expect(!ImageGeometry.isEmpty(CGRect(x: 0, y: 0, width: 1, height: 1)))
    }

    @Test func unionSkipsEmptyRectangles() {
        let a = CGRect(x: 0, y: 0, width: 2, height: 2), b = CGRect(x: 5, y: 5, width: 1, height: 1)
        #expect(ImageGeometry.union(a, b) == CGRect(x: 0, y: 0, width: 6, height: 6))
        #expect(ImageGeometry.union(.null, a) == a)
        #expect(ImageGeometry.union(a, .null) == a)
        #expect(ImageGeometry.isInfinite(ImageGeometry.union(a, ImageGeometry.infinite)))
    }

    @Test func intersectionTreatsInfiniteAsEverything() {
        let a = CGRect(x: 0, y: 0, width: 4, height: 4)
        #expect(ImageGeometry.intersection(ImageGeometry.infinite, a) == a)
        #expect(ImageGeometry.intersection(a, CGRect(x: 2, y: 2, width: 4, height: 4)) == CGRect(x: 2, y: 2, width: 2, height: 2))
        #expect(ImageGeometry.isEmpty(ImageGeometry.intersection(a, CGRect(x: 10, y: 10, width: 1, height: 1))))
    }

    @Test func outsetGrowsFiniteRectanglesOnly() {
        #expect(ImageGeometry.outset(CGRect(x: 1, y: 1, width: 2, height: 2), by: 1) == CGRect(x: 0, y: 0, width: 4, height: 4))
        #expect(ImageGeometry.outset(ImageGeometry.infinite, by: 3) == ImageGeometry.infinite)
        #expect(ImageGeometry.outset(.null, by: 3).isNull)
    }

    @Test func transformMovesTheBoundingBox() {
        let rect = CGRect(x: 0, y: 0, width: 2, height: 1)
        #expect(ImageGeometry.transform(rect, by: CGAffineTransform(scaleX: 2, y: 3)) == CGRect(x: 0, y: 0, width: 4, height: 3))
        #expect(ImageGeometry.transform(rect, by: CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 0, ty: 0)) == CGRect(x: -1, y: 0, width: 1, height: 2))
        // The result is grown to whole pixels.
        #expect(ImageGeometry.transform(rect, by: CGAffineTransform(translationX: 0.5, y: 0)) == CGRect(x: 0, y: 0, width: 3, height: 1))
        #expect(ImageGeometry.transform(.null, by: CGAffineTransform(scaleX: 2, y: 2)).isNull)
    }

    @Test func pixelRectCoversTouchedPixels() {
        let r = PixelRect(covering: CGRect(x: 0.5, y: 1.2, width: 2, height: 2))
        #expect(r == PixelRect(x: 0, y: 1, width: 3, height: 3))
        #expect(PixelRect(covering: CGRect(x: 1, y: 1, width: 2, height: 2)) == PixelRect(x: 1, y: 1, width: 2, height: 2))
        #expect(PixelRect(covering: ImageGeometry.infinite).isEmpty)
        #expect(PixelRect(covering: .null).isEmpty)
    }

    @Test func pixelRectArithmetic() {
        let a = PixelRect(x: 0, y: 0, width: 4, height: 4), b = PixelRect(x: 2, y: 3, width: 4, height: 4)
        #expect(a.intersection(b) == PixelRect(x: 2, y: 3, width: 2, height: 1))
        #expect(a.intersection(PixelRect(x: 9, y: 9, width: 1, height: 1)).isEmpty)
        #expect(a.outset(2) == PixelRect(x: -2, y: -2, width: 8, height: 8))
        #expect(a.count == 16 && a.maxX == 4 && a.maxY == 4)
        #expect(PixelRect().count == 0)
    }

    @Test func bufferIndexesRowsFromTheTop() {
        var buffer = PixelBuffer(PixelRect(x: 10, y: 20, width: 3, height: 2))
        #expect(buffer.index(10, 21) == 0)
        #expect(buffer.index(12, 20) == 5)
        buffer.data[buffer.index(11, 20)] = PixelColor(1, 0, 0, 1)
        #expect(buffer.at(11, 20) == PixelColor(1, 0, 0, 1))
        #expect(buffer.at(0, 0) == .zero)
    }

    @Test func clampingRemovesNaNAndOutOfRange() {
        let c = PixelBuffer.clamped(PixelColor(-1, 2, .nan, 0.5))
        #expect(c == PixelColor(0, 1, 0, 0.5))
    }
}
