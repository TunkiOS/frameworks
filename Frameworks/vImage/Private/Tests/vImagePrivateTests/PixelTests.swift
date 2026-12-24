import Testing
@testable import vImagePrivate

@Suite struct HalfFloatTests {
    @Test func halvesBecomeTheFloatsTheyStandFor() {
        #expect(halfToFloat(0x3C00) == 1)
        #expect(halfToFloat(0xC000) == -2)
        #expect(halfToFloat(0x3800) == 0.5)
        #expect(halfToFloat(0x7BFF) == 65504)
        #expect(halfToFloat(0x7C00) == .infinity)
        #expect(halfToFloat(0x0001) == Float(sign: .plus, exponent: -24, significand: 1))
        #expect(halfToFloat(0x7E00).isNaN)
    }

    @Test func floatsBecomeTheNearestHalf() {
        #expect(floatToHalf(1) == 0x3C00)
        #expect(floatToHalf(-2) == 0xC000)
        #expect(floatToHalf(65504) == 0x7BFF)
        #expect(floatToHalf(1e10) == 0x7C00)
        #expect(floatToHalf(0) == 0)
        for bits: UInt16 in [0x0001, 0x03FF, 0x0400, 0x3555, 0x7BFF, 0x8001, 0xFBFF] { #expect(floatToHalf(halfToFloat(bits)) == bits) }
    }
}

@Suite struct AlphaTests {
    @Test func anOpaqueTopCoversTheBottom() {
        let top = Image<UInt8>(width: 1, height: 1, channels: 4, [255, 10, 20, 30]), bottom = Image<UInt8>(width: 1, height: 1, channels: 4, [255, 200, 200, 200])
        let result = Image<UInt8>(width: 1, height: 1, channels: 4, repeating: 0)
        #expect(Alpha.blend8(top.plane, bottom.plane, result.plane) == Failure.none)
        #expect(result.values == [255, 10, 20, 30])
        #expect(Alpha.premultipliedBlend8(top.plane, bottom.plane, result.plane) == Failure.none)
        #expect(result.values == [255, 10, 20, 30])
    }

    @Test func aClearTopShowsTheBottom() {
        let top = Image<UInt8>(width: 1, height: 1, channels: 4, repeating: 0), bottom = Image<UInt8>(width: 1, height: 1, channels: 4, [255, 1, 2, 3])
        let result = Image<UInt8>(width: 1, height: 1, channels: 4, repeating: 9)
        #expect(Alpha.premultipliedBlend8(top.plane, bottom.plane, result.plane) == Failure.none)
        #expect(result.values == [255, 1, 2, 3])
        #expect(Alpha.blend8(top.plane, bottom.plane, result.plane) == Failure.none)
        #expect(Array(result.values[1...]) == [1, 2, 3])
    }

    @Test func multiplyingOpaquePixelsMultipliesTheirColors() {
        // Alpha is last in these.
        let top = Image<UInt8>(width: 1, height: 1, channels: 4, [128, 255, 0, 255]), bottom = Image<UInt8>(width: 1, height: 1, channels: 4, [128, 100, 77, 255])
        let result = Image<UInt8>(width: 1, height: 1, channels: 4, repeating: 0)
        #expect(Alpha.blend(top.plane, bottom.plane, result.plane, mode: .multiply) == Failure.none)
        #expect(Array(result.values[..<3]) == [64, 100, 0])
    }

    @Test func premultiplyingScalesByAlphaOver255() {
        let source = Image<UInt8>(width: 3, height: 1, [200, 255, 7]), alpha = Image<UInt8>(width: 3, height: 1, [128, 255, 0])
        let result = Image<UInt8>(width: 3, height: 1, repeating: 9)
        #expect(Alpha.premultiplyPlanar8(source.plane, alpha: alpha.plane, result.plane, forward: true) == Failure.none)
        #expect(result.values == [100, 255, 0])
    }
}

@Suite struct ConversionTests {
    @Test func bytesAndFloatsGoBetweenTheirRanges() {
        let bytes = Image<UInt8>(width: 3, height: 1, [0, 51, 255]), floats = Image<Float>(width: 3, height: 1, repeating: -1)
        #expect(Conversion.planar8ToF(bytes.plane, floats.plane, max: 1, min: 0) == Failure.none)
        #expect(close(floats.values, [0, 0.2, 1]))
        let source = Image<Float>(width: 4, height: 1, [-1, 0.5, 2, 0.2]), result = Image<UInt8>(width: 4, height: 1, repeating: 9)
        #expect(Conversion.planarFTo8(source.plane, result.plane, max: 1, min: 0) == Failure.none)
        #expect(result.values == [0, 128, 255, 51])
    }

    @Test func bytesAndWordsKeepTheirShareOfTheRange() {
        let bytes = Image<UInt8>(width: 3, height: 1, [0, 1, 255]), words = Image<UInt16>(width: 3, height: 1, repeating: 9)
        #expect(Conversion.planar8To16U(bytes.plane, words.plane) == Failure.none)
        #expect(words.values == [0, 257, 65535])
        let back = Image<UInt8>(width: 3, height: 1, repeating: 9)
        #expect(Conversion.planar16UTo8(words.plane, back.plane) == Failure.none)
        #expect(back.values == bytes.values)
    }

    @Test func halvesAndFloatsGoAcrossAsTheyAre() {
        let floats = Image<Float>(width: 3, height: 1, [1, -2, 0.5]), halves = Image<UInt16>(width: 3, height: 1, repeating: 0)
        #expect(Conversion.planarFTo16F(floats.plane, halves.plane) == Failure.none)
        #expect(halves.values == [0x3C00, 0xC000, 0x3800])
        let back = Image<Float>(width: 3, height: 1, repeating: 0)
        #expect(Conversion.planar16FToF(halves.plane, back.plane) == Failure.none)
        #expect(back.values == floats.values)
    }

    @Test func clippingKeepsValuesBetweenTheBounds() {
        let source = Image<Float>(width: 3, height: 1, [-1, 0.5, 2]), result = Image<Float>(width: 3, height: 1, repeating: 9)
        #expect(Conversion.clip(source.plane, result.plane, max: 1, min: 0) == Failure.none)
        #expect(result.values == [0, 0.5, 1])
    }

    @Test func aChannelIsTakenOutByItsIndex() {
        let source = Image<UInt8>(width: 2, height: 1, channels: 4, [1, 2, 3, 4, 5, 6, 7, 8]), result = Image<UInt8>(width: 2, height: 1, repeating: 0)
        #expect(Conversion.extractChannel(source.plane, result.plane, index: 2, UInt8.self) == Failure.none)
        #expect(result.values == [3, 7])
    }

    @Test func fillingWritesOneValueEverywhere() {
        let image = Image<UInt16>(width: 2, height: 2, repeating: 0)
        #expect(Conversion.fill(image.plane, UInt16(7)) == Failure.none)
        #expect(image.values == [7, 7, 7, 7])
    }

    @Test func fiveBitChannelsSpreadOverTheWholeByte() {
        let source = Image<UInt16>(width: 2, height: 1, [0xFFFF, 0x0000]), result = Image<UInt8>(width: 2, height: 1, channels: 4, repeating: 9)
        #expect(Conversion.argb1555To8888(source.plane, result.plane) == Failure.none)
        #expect(result.values == [255, 255, 255, 255, 0, 0, 0, 0])
        let packed = Image<UInt16>(width: 2, height: 1, repeating: 9)
        #expect(Conversion.argb8888To1555(result.plane, packed.plane) == Failure.none)
        #expect(packed.values == source.values)
    }

    @Test func fiveSixFiveGivesRedGreenAndBlue() {
        let source = Image<UInt16>(width: 3, height: 1, [0xF800, 0x07E0, 0x001F]), result = Image<UInt8>(width: 3, height: 1, channels: 4, repeating: 9)
        #expect(Conversion.rgb565To8888(alpha: 255, source.plane, result.plane, red: 1, green: 2, blue: 3, alphaAt: 0) == Failure.none)
        #expect(result.values == [255, 255, 0, 0, 255, 0, 255, 0, 255, 0, 0, 255])
        let packed = Image<UInt16>(width: 3, height: 1, repeating: 9)
        #expect(Conversion.rgb565From8888(result.plane, packed.plane, red: 1, green: 2, blue: 3) == Failure.none)
        #expect(packed.values == source.values)
    }
}
