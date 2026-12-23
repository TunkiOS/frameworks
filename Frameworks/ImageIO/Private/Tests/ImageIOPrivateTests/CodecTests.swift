import Testing
@testable import ImageIOPrivate

/// A picture whose neighbours differ: colors, or gray, some of it clear.
func picture(_ width: Int, _ height: Int, model: PixelModel = .rgb, hasAlpha: Bool = false, depth: Int = 8) -> Raster {
    var raster = Raster(blank: width, height, model: model, hasAlpha: hasAlpha, depth: depth)
    let bytes = depth / 8
    for index in 0..<width * height {
        let (x, y) = (index % width, index / width)
        for channel in 0..<raster.channels {
            let isAlpha = model == .rgb ? channel == 3 : model == .gray && channel == 1
            let value = isAlpha ? (hasAlpha ? [255, 128, 0][x % 3] : 255) : (x * 17 + y * 31 + channel * 60) & 255
            for byte in 0..<bytes { raster.pixels[(index * raster.channels + channel) * bytes + byte] = UInt8(value) }
        }
    }
    return raster
}

@Suite struct FlateTests {
    @Test func bytesComeBack() {
        var state: UInt32 = 7
        let noise = (0..<5000).map { _ -> UInt8 in state = state &* 1664525 &+ 1013904223; return UInt8(state >> 24) }
        for data in [[], [1], Array("abcabcabcabcabcabc".utf8), [UInt8](repeating: 9, count: 100_000), noise, noise + noise] {
            let back = Flate.expand(Flate.compress(data))
            #expect(back.isComplete && back.bytes == data)
        }
        #expect(Flate.compress([UInt8](repeating: 9, count: 100_000)).count < 1000)
    }

    @Test func readsStoredAndFixedBlocks() {
        // RFC 1951: a stored block of three bytes, and "a" in the fixed codes.
        #expect(Flate.inflate([1, 3, 0, 0xfc, 0xff, 7, 8, 9]).bytes == [7, 8, 9])
        #expect(Flate.inflate([0x4b, 0x04, 0x00]).bytes == Array("a".utf8))
    }

    @Test func damagedDataEnds() {
        let packed = Flate.compress(Array(repeating: Array("some text ".utf8), count: 50).flatMap { $0 })
        #expect(!Flate.expand(Array(packed.prefix(packed.count / 2))).isComplete)
        #expect(!Flate.expand([]).isComplete)
        #expect(Flate.expand(packed, limit: 20).bytes.count <= 20)
    }

    @Test func checksums() {
        // The check values that the standards give for these texts.
        #expect(Flate.crc(Array("123456789".utf8)) == 0xcbf43926)
        #expect(Flate.adler(Array("Wikipedia".utf8)) == 0x11e60398)
    }
}

@Suite struct CodecTests {
    private func roundTrip(_ raster: Raster, _ type: String, _ change: (inout ImageOutput) -> Void = { _ in }) throws -> ImageFile {
        var output = ImageOutput(raster: raster)
        change(&output)
        let data = try #require(ImageFormat.write([output], type: type))
        #expect(ImageFormat.type(of: data) == type)
        let file = try #require(ImageFormat.read(data))
        #expect(!file.frames.contains { !$0.isComplete })
        return file
    }

    @Test(arguments: [(PixelModel.rgb, false, 8), (.rgb, true, 8), (.gray, false, 8), (.gray, true, 8), (.rgb, true, 16), (.gray, false, 16)])
    func pngKeepsPixels(_ kind: (PixelModel, Bool, Int)) throws {
        let raster = picture(37, 11, model: kind.0, hasAlpha: kind.1, depth: kind.2)
        let back = try roundTrip(raster, ImageFormat.png).frames[0].raster
        #expect(back == raster)
    }

    @Test(arguments: [1, 5, 8, 32773])
    func tiffKeepsPixels(_ compression: Int) throws {
        for raster in [picture(200, 90), picture(23, 9, model: .gray), picture(5, 4, model: .cmyk), picture(300, 200, model: .gray, depth: 16)] {
            let file = try roundTrip(raster, ImageFormat.tiff) { $0.properties = ["{TIFF}": ["Compression": .integer(compression)]] }
            #expect(file.frames[0].raster == raster)
            #expect(file.frames[0].properties["{TIFF}"]?["Compression"] == .integer(compression))
        }
    }

    @Test func tiffMultipliesByAlpha() throws {
        let raster = picture(9, 3, hasAlpha: true)
        let back = try #require(try roundTrip(raster, ImageFormat.tiff).frames[0].raster)
        #expect(back.isPremultiplied && back.hasAlpha)
        #expect(back.straight.pixels[0..<4] == raster.pixels[0..<4])
    }

    @Test func compressionOfTIFFTakesLongData() {
        var state: UInt32 = 3
        let noise = (0..<40_000).map { _ -> UInt8 in state = state &* 1664525 &+ 1013904223; return UInt8(state >> 24) }
        for data in [noise, [UInt8](repeating: 4, count: 40_000), Array(noise[..<1]), Array(noise[..<300]) + [UInt8](repeating: 1, count: 300)] {
            #expect(TIFFFormat.expandCodes(TIFFFormat.compressCodes(data)[...], count: data.count) == data)
            #expect(TIFFFormat.unpackBits(TIFFFormat.packBits(data)[...], count: data.count) == data)
        }
        // The specification's own example of PackBits.
        let packed: [UInt8] = [0xfe, 0xaa, 0x02, 0x80, 0x00, 0x2a, 0xfd, 0xaa, 0x03, 0x80, 0x00, 0x2a, 0x22, 0xf7, 0xaa]
        #expect(TIFFFormat.unpackBits(packed[...], count: 24) == [0xaa, 0xaa, 0xaa, 0x80, 0, 0x2a, 0xaa, 0xaa, 0xaa, 0xaa, 0x80, 0, 0x2a, 0x22]
            + [UInt8](repeating: 0xaa, count: 10))
    }

    @Test func gifKeepsFewColors() throws {
        let raster = picture(12, 9)
        let image = try roundTrip(raster, ImageFormat.gif).frames[0].raster
        #expect(image == raster)
        let codes = (0..<30_000).map { UInt8(($0 * $0 / 7) & 255) }
        for bits in [2, 5, 8] {
            let indexes = codes.map { $0 & UInt8(1 << bits - 1) }
            let back = GIFFormat.expand(GIFFormat.compress(indexes, firstBits: bits), firstBits: bits, count: indexes.count)
            #expect(back.isComplete && back.indexes == indexes)
        }
    }

    @Test func gifComesNearManyColors() throws {
        var raster = Raster(blank: 64, 64, model: .rgb, hasAlpha: false)
        for index in 0..<4096 { raster.pixels.replaceSubrange(index * 4..<index * 4 + 4, with: [UInt8(index % 64 * 4), UInt8(index / 64 * 4), UInt8(index % 7 * 30), 255]) }
        let back = try #require(try roundTrip(raster, ImageFormat.gif).frames[0].raster)
        let worst = zip(raster.pixels, back.pixels).map { abs(Int($0) - Int($1)) }.max()!
        #expect(worst <= 40)
    }

    @Test func gifIsAnimated() throws {
        var first = ImageOutput(raster: picture(6, 4)), second = ImageOutput(raster: picture(6, 4, hasAlpha: true))
        first.properties = ["{GIF}": ["DelayTime": .real(0.25)]]
        second.properties = ["{GIF}": ["DelayTime": .real(0.01)]]
        let data = try #require(ImageFormat.write([first, second], type: ImageFormat.gif, properties: ["{GIF}": ["LoopCount": .integer(3)]]))
        let file = try #require(ImageFormat.read(data))
        #expect(file.frames.count == 2)
        #expect(file.properties["{GIF}"]?["LoopCount"] == .integer(3))
        #expect(file.frames[0].properties["{GIF}"]?["DelayTime"] == .real(0.25))
        #expect(file.frames[1].properties["{GIF}"]?["DelayTime"] == .real(0.1))
        #expect(file.frames[1].properties["{GIF}"]?["UnclampedDelayTime"] == .real(0.01))
    }

    @Test func pngIsAnimated() throws {
        var outputs = [picture(6, 4, hasAlpha: true), picture(6, 4)].map(ImageOutput.init)
        outputs[0].properties = ["{PNG}": ["DelayTime": .real(0.5)]]
        let data = try #require(ImageFormat.write(outputs, type: ImageFormat.png, properties: ["{PNG}": ["LoopCount": .integer(2)]]))
        let file = try #require(ImageFormat.read(data))
        #expect(file.frames.map(\.raster?.pixels) == outputs.map(\.raster.pixels))
        #expect(file.properties["{PNG}"]?["LoopCount"] == .integer(2))
        #expect(file.frames[0].properties["{PNG}"]?["DelayTime"] == .real(0.5))
    }

    @Test func bitmapsKeepPixels() throws {
        for raster in [picture(13, 5), picture(13, 5, hasAlpha: true)] {
            for type in [ImageFormat.bmp, ImageFormat.ico] {
                let back = try roundTrip(raster, type).frames[0].raster
                #expect(back == raster)
            }
        }
    }

    /// A header of 40 bytes with colors from a table, and rows from the bottom.
    private func bitmap(width: Int, height: Int, bits: Int, compression: Int, palette: [UInt8], pixels: [UInt8]) -> [UInt8] {
        var data = ByteBuilder(isLittle: true)
        data.text("BM")
        data.long(54 + palette.count + pixels.count)
        data.long(0)
        data.long(54 + palette.count)
        for value in [40, width, height] { data.long(value) }
        data.short(1)
        data.short(bits)
        for value in [compression, pixels.count, 0, 0, palette.count / 4, 0] { data.long(value) }
        return data.bytes + palette + pixels
    }

    @Test func bitmapsWithTablesAndRuns() throws {
        let palette: [UInt8] = [0, 0, 0, 0, 0, 0, 255, 0, 0, 255, 0, 0]
        let red: [UInt8] = [255, 0, 0, 255], green: [UInt8] = [0, 255, 0, 255], black: [UInt8] = [0, 0, 0, 255]
        let plain = bitmap(width: 3, height: 2, bits: 4, compression: 0, palette: palette, pixels: [0x12, 0, 0, 0, 0x21, 0x10, 0, 0])
        #expect(ImageFormat.read(plain)?.frames.first?.raster?.pixels == green + red + red + red + green + black)
        // Two of red and one of green; the next row starts after "end of line", and is written out.
        let runs = bitmap(width: 3, height: 2, bits: 8, compression: 1, palette: palette, pixels: [2, 1, 1, 2, 0, 0, 0, 3, 2, 1, 0, 0, 0, 1])
        #expect(ImageFormat.read(runs)?.frames.first?.raster?.pixels == green + red + black + red + red + green)
    }

    @Test(arguments: [16, 32, 48, 128, 256, 512])
    func iconFamiliesKeepPixels(_ side: Int) throws {
        let raster = picture(side, side, hasAlpha: true)
        let back = try roundTrip(raster, ImageFormat.icns).frames[0].raster
        #expect(back == raster)
    }

    @Test func iconFamiliesHaveFixedSizes() {
        #expect(ImageFormat.write([ImageOutput(raster: picture(20, 20))], type: ImageFormat.icns) == nil)
    }

    @Test func jpegComesNear() throws {
        for (model, width, height) in [(PixelModel.rgb, 40, 24), (.gray, 33, 17), (.rgb, 1, 1)] {
            var raster = Raster(blank: width, height, model: model, hasAlpha: false)
            for index in raster.pixels.indices { raster.pixels[index] = model == .rgb && index % 4 == 3 ? 255 : UInt8(40 + index / raster.channels % width * 4) }
            let back = try #require(try roundTrip(raster, ImageFormat.jpeg) { $0.quality = 1 }.frames[0].raster)
            #expect(back.width == width && back.height == height && back.model == model)
            #expect(zip(raster.pixels, back.pixels).allSatisfy { abs(Int($0) - Int($1)) <= 6 })
        }
        let small = try #require(ImageFormat.write([change(picture(64, 64)) { $0.quality = 0.1 }], type: ImageFormat.jpeg))
        let large = try #require(ImageFormat.write([change(picture(64, 64)) { $0.quality = 1 }], type: ImageFormat.jpeg))
        #expect(small.count < large.count)
    }

    private func change(_ raster: Raster, _ body: (inout ImageOutput) -> Void) -> ImageOutput {
        var output = ImageOutput(raster: raster)
        body(&output)
        return output
    }

    @Test func jpegIsRewrittenWithTheSamePixels() throws {
        let data = try #require(ImageFormat.write([ImageOutput(raster: picture(20, 10))], type: ImageFormat.jpeg))
        let turned = try #require(JPEGFormat.rewrite(data, as: change(picture(20, 10)) { $0.properties = ["": ["Orientation": .integer(6)]] }))
        let (before, after) = (try #require(ImageFormat.read(data)?.frames.first), try #require(ImageFormat.read(turned)?.frames.first))
        #expect(before.raster == after.raster)
        #expect(after.properties[""]?["Orientation"] == .integer(6))
    }

    @Test(arguments: [ImageFormat.png, ImageFormat.jpeg, ImageFormat.gif, ImageFormat.tiff, ImageFormat.bmp, ImageFormat.ico, ImageFormat.icns])
    func damagedFilesAreRead(_ type: String) throws {
        let data = try #require(ImageFormat.write([ImageOutput(raster: picture(16, 16, hasAlpha: true))], type: type))
        for length in stride(from: 0, to: data.count, by: max(1, data.count / 150)) { _ = ImageFormat.read(Array(data[..<length]), type: type) }
        var state: UInt32 = 11
        for _ in 0..<300 {
            var damaged = data
            for _ in 0..<4 {
                state = state &* 1664525 &+ 1013904223
                damaged[Int(state >> 8) % min(damaged.count, 400)] = UInt8(state & 255)
            }
            _ = ImageFormat.read(damaged, type: type)
        }
    }

    @Test func partsOfAnImageAreShown() throws {
        let data = try #require(ImageFormat.write([ImageOutput(raster: picture(120, 120))], type: ImageFormat.png))
        let frame = try #require(ImageFormat.read(Array(data[..<(data.count * 3 / 4)]))?.frames.first)
        #expect(!frame.isComplete)
        #expect(frame.raster?.pixels.prefix(480) == picture(120, 120).pixels.prefix(480))
    }
}

@Suite struct RasterTests {
    @Test func turnsUpright() {
        // Two rows of three: a b c, d e f.
        let raster = Raster(width: 3, height: 2, model: .gray, hasAlpha: false, pixels: Array("abcdef".utf8))!
        let expected = [1: "abcdef", 2: "cbafed", 3: "fedcba", 4: "defabc", 5: "adbecf", 6: "daebfc", 7: "fcebda", 8: "cfbead"]
        for (orientation, text) in expected {
            let turned = raster.upright(from: orientation)
            #expect(turned.pixels == Array(text.utf8))
            #expect(turned.width == (orientation < 5 ? 3 : 2))
        }
    }

    @Test func resizesByAverage() {
        let raster = Raster(width: 4, height: 1, model: .gray, hasAlpha: false, pixels: [0, 100, 200, 100])!
        #expect(raster.resized(width: 2, height: 1).pixels == [50, 150])
        #expect(raster.resized(width: 1, height: 1).pixels == [100])
        #expect(Raster.fitted(40, 30, longest: 10) == (10, 7))
        #expect(Raster.fitted(30, 40, longest: 20) == (15, 20))
    }

    @Test func clearColorsDoNotCount() {
        let raster = Raster(width: 2, height: 1, model: .rgb, hasAlpha: true, pixels: [200, 0, 0, 255, 0, 200, 0, 0])!
        #expect(raster.resized(width: 1, height: 1).pixels == [200, 0, 0, 128])
        #expect(raster.flattened().pixels == [200, 0, 0, 255, 255, 255, 255, 255])
        #expect(Raster(width: 2, height: 1, model: .rgb, hasAlpha: true, pixels: [1]) == nil)
    }
}

@Suite struct PartialFileTests {
    @Test(arguments: [ImageFormat.png, ImageFormat.jpeg, ImageFormat.bmp])
    func whatIsThereIsShown(_ type: String) throws {
        let data = try #require(ImageFormat.write([ImageOutput(raster: picture(90, 80))], type: type))
        let frame = try #require(ImageFormat.read(Array(data[..<(data.count * 4 / 5)]))?.frames.first)
        #expect(frame.shape == ImageShape(width: 90, height: 80, model: .rgb, hasAlpha: false))
        #expect(!frame.isComplete)
        #expect(frame.raster?.width == 90)
    }

    @Test func shapesAreThoseOfThePixels() throws {
        for raster in [picture(5, 4), picture(5, 4, model: .gray), picture(5, 4, hasAlpha: true)] {
            for type in [ImageFormat.png, ImageFormat.tiff, ImageFormat.gif, ImageFormat.jpeg, ImageFormat.bmp] {
                let data = try #require(ImageFormat.write([ImageOutput(raster: raster)], type: type))
                let frame = try #require(ImageFormat.read(data)?.frames.first), pixels = try #require(frame.raster)
                #expect(frame.shape == ImageShape(width: pixels.width, height: pixels.height, model: pixels.model, hasAlpha: pixels.hasAlpha), "\(type)")
            }
        }
    }
}
