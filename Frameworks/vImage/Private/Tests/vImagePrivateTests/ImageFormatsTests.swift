import Testing
@testable import vImagePrivate

/// The bits of bitmap information: where alpha is, and whether colors were multiplied by it.
private enum AlphaInfo {
    static let none: UInt32 = 0, premultipliedLast: UInt32 = 1, premultipliedFirst: UInt32 = 2, last: UInt32 = 3, first: UInt32 = 4
    static let noneSkipLast: UInt32 = 5
}

/// The weights that take RGB to Y'CbCr, from a standard's weights of red and blue in luma.
private func matrix(red kr: Float, blue kb: Float) -> [Float] {
    let kg = 1 - kr - kb
    return [kr, kg, kb, -0.5 * kr / (1 - kb), -0.5 * kg / (1 - kb), 0.5, -0.5 * kg / (1 - kr), -0.5 * kb / (1 - kr)]
}

private func side(_ bitsPerPixel: UInt32, colors: Int = 3, _ info: UInt32, bitsPerComponent: UInt32 = 8) -> ConversionSide {
    ConversionSide.chunky(bitsPerComponent: bitsPerComponent, bitsPerPixel: bitsPerPixel, colors: colors, bitmapInfo: info).0
}

private func convert<In, Out>(_ pixel: [In], _ from: ConversionSide, to: ConversionSide, background: (Double, Double, Double)? = nil,
                              filling: Out, count: Int) -> [Out] {
    let source = Image<In>(width: 1, height: 1, channels: pixel.count, pixel), result = Image<Out>(width: 1, height: 1, channels: count, repeating: filling)
    let converter = PixelConverter(from: from, to: to, background: background)
    #expect(converter.convert({ _ in source.plane }, into: { _ in result.plane }) == Failure.none)
    return result.values
}

@Suite struct PixelLayoutTests {
    @Test func aFormatIsDescribedByItsBits() {
        let (layout, failure) = PixelLayout.describe(bitsPerComponent: 8, bitsPerPixel: 32, colors: 3, bitmapInfo: AlphaInfo.premultipliedLast)
        #expect(failure == Failure.none)
        #expect(layout.pixelBytes == 4 && layout.alpha == .real && layout.premultiplied && layout.component == .byte)
        let skipped = PixelLayout.describe(bitsPerComponent: 16, bitsPerPixel: 64, colors: 3, bitmapInfo: AlphaInfo.noneSkipLast | 0x100).0
        #expect(skipped.alpha == .skip && skipped.component == .half && !skipped.premultiplied)
    }

    @Test func formatsThatCannotBeAreRefused() {
        func failure(_ component: UInt32, _ pixel: UInt32, _ colors: Int, _ info: UInt32) -> Int {
            PixelLayout.describe(bitsPerComponent: component, bitsPerPixel: pixel, colors: colors, bitmapInfo: info).1
        }
        // Too few bits for the channels.
        #expect(failure(8, 16, 3, AlphaInfo.last) == Failure.invalidImageFormat)
        #expect(failure(8, 33, 3, AlphaInfo.last) == Failure.invalidImageFormat)
        // Bytes are not floats.
        #expect(failure(8, 32, 3, AlphaInfo.last | 0x100) == Failure.invalidImageFormat)
        #expect(failure(12, 48, 3, AlphaInfo.none) == Failure.unsupportedConversion)
        #expect(failure(32, 96, 3, AlphaInfo.none) == Failure.unsupportedConversion)
        #expect(failure(8, 32, 4, AlphaInfo.none) == Failure.unsupportedConversion)
        #expect(failure(8, 32, 3, 7) == Failure.unsupportedConversion)
    }
}

@Suite struct PixelConverterTests {
    @Test func alphaMovesFromLastToFirst() {
        let result: [UInt8] = convert([UInt8(10), 20, 30, 255], side(32, AlphaInfo.last), to: side(32, AlphaInfo.first), filling: 9, count: 4)
        #expect(result == [255, 10, 20, 30])
    }

    @Test func wordsOfTheOtherByteOrderAreTurnedAbout() {
        // Alpha first in 32-bit little-endian words is blue, green, red, alpha in memory.
        let result: [UInt8] = convert([UInt8(1), 2, 3, 4], side(32, AlphaInfo.first | 0x2000), to: side(32, AlphaInfo.last), filling: 9, count: 4)
        #expect(result == [3, 2, 1, 4])
    }

    @Test func colorBecomesGrayByLuma() {
        let gray = side(8, colors: 1, AlphaInfo.none), rgb = side(24, AlphaInfo.none)
        let white: [UInt8] = [255, 255, 255], red: [UInt8] = [255, 0, 0], green: [UInt8] = [0, 255, 0], middle: [UInt8] = [77]
        #expect(convert(white, rgb, to: gray, filling: UInt8(9), count: 1) == [255])
        #expect(convert(red, rgb, to: gray, filling: UInt8(9), count: 1) == [54])
        #expect(convert(green, rgb, to: gray, filling: UInt8(9), count: 1) == [182])
        #expect(convert(middle, gray, to: rgb, filling: UInt8(9), count: 3) == [77, 77, 77])
    }

    @Test func colorsAreDividedByAlphaWhenItIsNoLongerMultipliedIn() {
        let result: [UInt8] = convert([UInt8(64), 0, 0, 128], side(32, AlphaInfo.premultipliedLast), to: side(32, AlphaInfo.last), filling: 9, count: 4)
        #expect(result == [128, 0, 0, 128])
        let back: [UInt8] = convert(result, side(32, AlphaInfo.last), to: side(32, AlphaInfo.premultipliedLast), filling: 9, count: 4)
        #expect(back == [64, 0, 0, 128])
    }

    @Test func aPixelLosingItsAlphaGoesOntoTheBackground() {
        let clear: [UInt8] = convert([UInt8(255), 0, 0, 0], side(32, AlphaInfo.last), to: side(24, AlphaInfo.none), background: (0, 0, 1), filling: 9, count: 3)
        #expect(clear == [0, 0, 255])
        let opaque: [UInt8] = convert([UInt8(255), 0, 0, 255], side(32, AlphaInfo.last), to: side(24, AlphaInfo.none), background: (0, 0, 1), filling: 9, count: 3)
        #expect(opaque == [255, 0, 0])
    }

    @Test func bytesBecomeFloatsFromZeroToOne() {
        let floats = side(128, AlphaInfo.last | 0x100 | 0x2000, bitsPerComponent: 32)
        let result: [Float] = convert([UInt8(255), 0, 51, 255], side(32, AlphaInfo.last), to: floats, filling: 9, count: 4)
        #expect(close(result, [1, 0, 0.2, 1]))
        let back: [UInt8] = convert(result, floats, to: side(32, AlphaInfo.last), filling: 9, count: 4)
        #expect(back == [255, 0, 51, 255])
    }

    @Test func inPlaceGoesByTheSizesOfPixels() {
        #expect(PixelConverter(from: side(24, AlphaInfo.none), to: side(32, AlphaInfo.last), background: nil).mustOperateOutOfPlace)
        #expect(!PixelConverter(from: side(32, AlphaInfo.last), to: side(24, AlphaInfo.none), background: nil).mustOperateOutOfPlace)
    }

    @Test func aSmallerSourceIsRefused() {
        let source = Image<UInt8>(width: 1, height: 1, channels: 4, repeating: 0), result = Image<UInt8>(width: 2, height: 1, channels: 4, repeating: 0)
        let converter = PixelConverter(from: side(32, AlphaInfo.last), to: side(32, AlphaInfo.first), background: nil)
        #expect(converter.convert({ _ in source.plane }, into: { _ in result.plane }) == Failure.roiLargerThanInputBuffer)
        let missing = Plane(data: nil, height: 1, width: 1, rowBytes: 4)
        #expect(converter.convert({ _ in missing }, into: { _ in result.plane }) == Failure.nullPointerArgument)
    }
}

@Suite struct VideoFormatTests {
    let video = VideoFormat.code("420v"), packed = VideoFormat.code("2vuy"), bgra = VideoFormat.code("BGRA")

    @Test func formatsAreKnownByTheirCodes() throws {
        let format = try #require(VideoFormat.named(video))
        #expect(video == 0x3432_3076)
        #expect(format.isYCbCr && !format.hasAlpha && format.colors == 3)
        #expect(format.names == [BufferType.luminance, BufferType.cb, BufferType.cr])
        #expect(try #require(VideoFormat.named(bgra)).hasAlpha)
        #expect(try #require(VideoFormat.named(VideoFormat.code("L008"))).colors == 1)
        #expect(VideoFormat.named(0) == nil)
    }

    @Test func aFormatWithNoAlphaKeepsItsHint() throws {
        let plain = VideoImageFormat(try #require(VideoFormat.named(video)), matrix: nil, alphaIsOne: 1)
        #expect(plain.alphaHint == 2)
        plain.setAlphaHint(0)
        #expect(plain.alphaHint == 2)
        let withAlpha = VideoImageFormat(try #require(VideoFormat.named(bgra)), matrix: nil, alphaIsOne: 0)
        withAlpha.setAlphaHint(1)
        #expect(withAlpha.alphaHint == 1)
    }

    @Test func videoRangeLeavesRoomAboveAndBelow() throws {
        let format = VideoImageFormat(try #require(VideoFormat.named(video)), matrix: nil, alphaIsOne: 0)
        let luma = try #require(format.range(of: BufferType.luminance)), chroma = try #require(format.range(of: BufferType.cr))
        #expect([luma[0], luma[1], luma[2], luma[3]] == [0, 16, 235, 255])
        #expect([chroma[0], chroma[1], chroma[2], chroma[3]] == [0, 128, 240, 255])
        #expect(format.range(of: BufferType.alpha) == nil)
        let full = VideoImageFormat(try #require(VideoFormat.named(VideoFormat.code("420f"))), matrix: nil, alphaIsOne: 0)
        let whole = try #require(full.range(of: BufferType.luminance))
        #expect([whole[1], whole[2]] == [0, 255])
    }

    @Test func aSideNeedsAColorSpaceAMatrixAndThePlaceOfChroma() throws {
        let weights = matrix(red: 0.299, blue: 0.114)
        let bare = VideoImageFormat(try #require(VideoFormat.named(video)), matrix: nil, alphaIsOne: 0)
        #expect(bare.side(colors: nil, hasChromaSiting: true).1 == Failure.formatColorSpace)
        #expect(bare.side(colors: 3, hasChromaSiting: false).1 == Failure.formatChromaSiting)
        #expect(bare.side(colors: 3, hasChromaSiting: true).1 == Failure.formatConversionMatrix)
        let whole = VideoImageFormat(try #require(VideoFormat.named(video)), matrix: weights, alphaIsOne: 0)
        let (side, failure) = whole.side(colors: 3, hasChromaSiting: true)
        #expect(failure == Failure.none)
        #expect(side.buffers == 2 && side.order == [BufferType.luminance, BufferType.chroma, BufferType.end])
        // Only two planes need the place of chroma.
        let one = VideoImageFormat(try #require(VideoFormat.named(packed)), matrix: weights, alphaIsOne: 0)
        #expect(one.side(colors: 3, hasChromaSiting: false).1 == Failure.none)
        // A chunky format takes no matrix.
        let chunky = VideoImageFormat(try #require(VideoFormat.named(bgra)), matrix: weights, alphaIsOne: 0)
        #expect(chunky.side(colors: 3, hasChromaSiting: false).0.order[0] == BufferType.graphicsFormat)
        #expect(chunky.side(colors: 1, hasChromaSiting: false).1 == Failure.none)
    }

    @Test func colorsGoToTwoPlanesAndBack() throws {
        let format = VideoImageFormat(try #require(VideoFormat.named(video)), matrix: matrix(red: 0.299, blue: 0.114), alphaIsOne: 0)
        let planes = format.side(colors: 3, hasChromaSiting: true).0, rgb = side(24, AlphaInfo.none)
        let source = Image<UInt8>(width: 2, height: 2, channels: 3, [255, 255, 255, 0, 0, 0, 128, 128, 128, 255, 255, 255])
        let luma = Image<UInt8>(width: 2, height: 2, repeating: 9), chroma = Image<UInt8>(width: 1, height: 1, channels: 2, repeating: 9)
        let there = PixelConverter(from: rgb, to: planes, background: nil)
        #expect(there.mustOperateOutOfPlace)
        #expect(there.convert({ _ in source.plane }, into: { $0 == 0 ? luma.plane : chroma.plane }) == Failure.none)
        #expect(luma.values == [235, 16, 126, 235])
        #expect(chroma.values == [128, 128])
        let result = Image<UInt8>(width: 2, height: 2, channels: 3, repeating: 9)
        let back = PixelConverter(from: planes, to: rgb, background: nil)
        // Both planes are described at the picture's size.
        let wide = Plane(data: chroma.memory, height: 2, width: 2, rowBytes: 2)
        #expect(back.convert({ $0 == 0 ? luma.plane : wide }, into: { _ in result.plane }) == Failure.none)
        #expect(result.values == [255, 255, 255, 0, 0, 0, 128, 128, 128, 255, 255, 255])
    }

    @Test func pairsOfPixelsShareTheirChroma() throws {
        let format = VideoImageFormat(try #require(VideoFormat.named(packed)), matrix: matrix(red: 0.2126, blue: 0.0722), alphaIsOne: 0)
        let pairs = format.side(colors: 3, hasChromaSiting: false).0
        let source = Image<UInt8>(width: 2, height: 1, channels: 3, [255, 255, 255, 0, 0, 0]), result = Image<UInt8>(width: 2, height: 1, channels: 2, repeating: 9)
        #expect(PixelConverter(from: side(24, AlphaInfo.none), to: pairs, background: nil).convert({ _ in source.plane }, into: { _ in result.plane })
            == Failure.none)
        // Cb, Y', Cr, Y'.
        #expect(result.values == [128, 235, 128, 16])
    }
}
