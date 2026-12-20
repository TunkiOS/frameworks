import CoreGraphics
import Testing
@testable import CoreImagePrivate

@Suite struct BitmapsTests {
    @Test func contextsAreClearedAndLimited() throws {
        let context = try #require(Bitmaps.context(PixelRect(x: 5, y: 5, width: 3, height: 2)))
        #expect(context.width == 3 && context.height == 2)
        let data = try #require(context.data).assumingMemoryBound(to: UInt8.self)
        #expect((0..<24).allSatisfy { data[$0] == 0 })
        #expect(Bitmaps.context(PixelRect()) == nil)
        #expect(Bitmaps.context(PixelRect(x: 0, y: 0, width: 9000, height: 9000)) == nil)
    }

    @Test func drawingLandsOnTheSamePixel() {
        let pixels = Bitmaps.drawing(PixelRect(x: 10, y: 10, width: 4, height: 4)) { context in
            context.setFillColor(CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1))
            context.fill(CGRect(x: 11, y: 12, width: 1, height: 1))
        }
        #expect(pixels.at(11, 12) == PixelColor(1, 0, 0, 1))
        #expect(pixels.at(10, 12) == .zero)
        #expect(pixels.at(11, 11) == .zero)
        #expect(pixels.data.filter { $0.w > 0 }.count == 1)
    }

    @Test func imagesHaveTheBufferSize() throws {
        let image = try #require(Bitmaps.image(PixelBuffer(PixelRect(x: 3, y: 3, width: 5, height: 7))))
        #expect(image.width == 5 && image.height == 7)
        #expect(Bitmaps.image(PixelBuffer(PixelRect())) == nil)
    }
}
