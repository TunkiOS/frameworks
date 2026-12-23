import Foundation
import Testing
@testable import CoreImagePrivate

@Suite struct BitmapFormatTests {
    @Test func knownCodesHaveLayouts() {
        #expect(BitmapFormat.format(code: 264)?.pixelBytes == 4)
        #expect(BitmapFormat.format(code: 2312)?.pixelBytes == 16)
        #expect(BitmapFormat.format(code: 2056)?.pixelBytes == 8)
        #expect(BitmapFormat.format(code: 1800)?.pixelBytes == 8)
        #expect(BitmapFormat.format(code: 257)?.pixelBytes == 1)
        #expect(BitmapFormat.format(code: 260)?.pixelBytes == 2)
        #expect(BitmapFormat.format(code: 775) == nil)
        #expect(BitmapFormat.format(code: 0) == nil)
    }

    @Test func eightBitOrders() {
        let color = PixelColor(0.2, 0.4, 0.6, 1)
        func written(_ code: Int32) -> [UInt8] {
            var out = [UInt8](repeating: 9, count: 4)
            out.withUnsafeMutableBytes { BitmapFormat.format(code: code)!.write(color, to: $0.baseAddress!) }
            return out
        }
        #expect(written(264) == [51, 102, 153, 255])   // RGBA
        #expect(written(266) == [153, 102, 51, 255])   // BGRA
        #expect(written(265) == [255, 51, 102, 153])   // ARGB
        #expect(written(267) == [255, 153, 102, 51])   // ABGR
        #expect(written(268) == [51, 102, 153, 0])     // RGBX
    }

    @Test func readingInvertsWriting() {
        let color = PixelColor(0.25, 0.5, 0.75, 1)
        for code: Int32 in [264, 265, 266, 267, 1800, 2056, 2312] {
            let format = BitmapFormat.format(code: code)!
            var storage = [UInt8](repeating: 0, count: format.pixelBytes)
            storage.withUnsafeMutableBytes { format.write(color, to: $0.baseAddress!) }
            let back = storage.withUnsafeBytes { format.read($0.baseAddress!) }
            #expect(close(back, color, 1.0 / 200), "format \(code)")
        }
    }

    @Test func floatFormatsKeepValuesBeyondOne() {
        let format = BitmapFormat.format(code: 2312)!
        var storage = [UInt8](repeating: 0, count: 16)
        storage.withUnsafeMutableBytes { format.write(PixelColor(2, -1, 0.125, 1), to: $0.baseAddress!) }
        let back = storage.withUnsafeBytes { format.read($0.baseAddress!) }
        #expect(back == PixelColor(2, -1, 0.125, 1))
    }

    @Test func alphaOnlyLumaAndRedFormats() {
        func roundTrip(_ code: Int32, _ color: PixelColor) -> PixelColor {
            let format = BitmapFormat.format(code: code)!
            var storage = [UInt8](repeating: 0, count: format.pixelBytes)
            storage.withUnsafeMutableBytes { format.write(color, to: $0.baseAddress!) }
            return storage.withUnsafeBytes { format.read($0.baseAddress!) }
        }
        #expect(close(roundTrip(257, PixelColor(0, 0, 0, 0.5)), PixelColor(0, 0, 0, 0.5), 1.0 / 200))
        #expect(close(roundTrip(261, PixelColor(0.5, 0.9, 0.9, 1)), PixelColor(0.5, 0, 0, 1), 1.0 / 200))
        #expect(close(roundTrip(262, PixelColor(0.5, 0.25, 0.9, 1)), PixelColor(0.5, 0.25, 0, 1), 1.0 / 200))
        let gray = roundTrip(259, PixelColor(1, 1, 1, 1))
        #expect(close(gray, PixelColor(1, 1, 1, 1), 1.0 / 100))
        #expect(close(roundTrip(260, PixelColor(0, 0, 0, 0.5)), PixelColor(0, 0, 0, 0.5), 1.0 / 200))
    }

    @Test func writingClampsEightBitValues() {
        var out = [UInt8](repeating: 0, count: 4)
        out.withUnsafeMutableBytes { BitmapFormat.format(code: 264)!.write(PixelColor(2, -3, 0.5, 1), to: $0.baseAddress!) }
        #expect(out == [255, 0, 128, 255])
    }

    @Test func rowsAreReadAndWrittenWithAStride() {
        let format = BitmapFormat.format(code: 264)!
        let source: [UInt8] = [255, 0, 0, 255, 0, 255, 0, 255, 7, 7, 7, 7, 0, 0, 255, 255, 255, 255, 255, 255, 7, 7, 7, 7]
        let pixels = source.withUnsafeBytes { format.read($0.baseAddress!, rowBytes: 12, width: 2, height: 2) }
        #expect(pixels.data == [PixelColor(1, 0, 0, 1), PixelColor(0, 1, 0, 1), PixelColor(0, 0, 1, 1), PixelColor(1, 1, 1, 1)])
        var out = [UInt8](repeating: 7, count: 24)
        out.withUnsafeMutableBytes { format.write(pixels, to: $0.baseAddress!, rowBytes: 12) }
        #expect(out == source)
    }

    @Test func halfFloatsConvert() {
        #expect(HalfFloat.bits(from: 1) == 0x3C00)
        #expect(HalfFloat.bits(from: -2) == 0xC000)
        #expect(HalfFloat.bits(from: 0.5) == 0x3800)
        #expect(HalfFloat.bits(from: 0) == 0)
        #expect(HalfFloat.bits(from: 65504) == 0x7BFF)
        #expect(HalfFloat.bits(from: 1e6) == 0x7C00)
        #expect(HalfFloat.float(from: 0x3C00) == 1)
        #expect(HalfFloat.float(from: 0xC000) == -2)
        #expect(HalfFloat.float(from: 0x0001) == Float(sign: .plus, exponent: -24, significand: 1))
        #expect(HalfFloat.float(from: 0x7C00) == .infinity)
        #expect(HalfFloat.float(from: 0x7E00).isNaN)
        for value: Float in [0.1, 0.333, 3.14159, 1000.5, 0.00006] {
            let back = HalfFloat.float(from: HalfFloat.bits(from: value))
            #expect(abs(back - value) <= abs(value) / 1000 + 1e-7)
        }
    }
}
