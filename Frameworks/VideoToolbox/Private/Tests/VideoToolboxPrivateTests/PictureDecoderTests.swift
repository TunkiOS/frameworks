import Foundation
import Testing
@testable import VideoToolboxPrivate

#if os(macOS) || os(Linux)
import MediaCore
import PixelBuffers
import VideoCodec

/// Pictures of 64 by 32, a checkerboard that moves three pixels a picture, coded.
private struct Coded {
    let format: CodedVideoFormat
    let pictures: [CodedPicture<Int>]

    init(_ codec: CodecType = .h264, reorders: Bool = false, count: Int = 10, pixelFormat: PixelFormat = .i420, color: ColorInfo = .bt709) throws {
        let encoder = try VideoEncoder(settings: .init(
            codec: codec, width: 64, height: 32, pixelFormat: pixelFormat, timescale: 30, color: color, keyframeInterval: count,
            allowsReordering: reorders
        ))
        var samples: [SampleBuffer] = []
        for index in 0..<count {
            let picture = PixelBuffer(width: 64, height: 32, format: pixelFormat, color: color)
            let wide = pixelFormat.planes[0].bytesPerElement == 2
            for plane in picture.planes.indices {
                let rows = picture.planes[plane].bytesPerRow, size = picture.planes[plane]
                picture.withMutablePlane(plane) { bytes in
                    for y in 0..<size.height {
                        for x in 0..<size.width {
                            let value = plane == 0 ? Self.luma(x, y, index) : 128
                            if wide {
                                bytes.storeBytes(of: UInt16(value) << 2, toByteOffset: y * rows + x * 2, as: UInt16.self)
                            } else {
                                bytes[y * rows + x] = value
                            }
                        }
                    }
                }
            }
            samples += try encoder.encode(picture, presentationTime: MediaTime(value: Int64(index), timescale: 30), keyframe: index == 0)
        }
        samples += try encoder.finish()
        let configuration = encoder.format.configuration
        format = CodedVideoFormat(
            codec: codec.rawValue.rawValue, width: 64, height: 32, configuration: codec == .h264 ? Self.record(configuration) : configuration
        )
        pictures = samples.map { sample in
            let time = sample.presentationTime
            return CodedPicture(
                data: sample.data!.withUnsafeBytes { codec == .h264 ? Self.lengthPrefixed(Array($0)) : Array($0) }, isSync: sample.isSync, presentationTime: Double(time.value) / 30,
                token: Int(time.value)
            )
        }
    }

    /// The NAL units between a stream's start codes, but for supplemental information.
    private static func units(_ stream: [UInt8]) -> [[UInt8]] {
        var units: [[UInt8]] = [], index = 0
        while index < stream.count {
            if index + 3 <= stream.count, stream[index..<index + 3] == [0, 0, 1] {
                units.append([])
                index += 3
            } else {
                units.indices.last.map { units[$0].append(stream[index]) }
                index += 1
            }
        }
        return units.map { unit in Array(unit.reversed().drop { $0 == 0 }.reversed()) }.filter { $0[0] & 31 != 6 }
    }

    /// A stream's NAL units as MP4 files keep them, each after its length.
    private static func lengthPrefixed(_ stream: [UInt8]) -> [UInt8] {
        units(stream).flatMap { [UInt8($0.count >> 24), UInt8($0.count >> 16 & 255), UInt8($0.count >> 8 & 255), UInt8($0.count & 255)] + $0 }
    }

    /// Parameter sets as ISO/IEC 14496-15's AVCDecoderConfigurationRecord.
    private static func record(_ stream: [UInt8]) -> [UInt8] {
        let units = units(stream), sequence = units.first { $0[0] & 31 == 7 }!, picture = units.first { $0[0] & 31 == 8 }!
        return [1, sequence[1], sequence[2], sequence[3], 0xFF, 0xE1, 0, UInt8(sequence.count)] + sequence + [1, 0, UInt8(picture.count)] + picture
    }

    static func luma(_ x: Int, _ y: Int, _ picture: Int) -> UInt8 { ((x + picture * 3) / 8 + y / 8) % 2 == 0 ? 40 : 200 }
}

/// A decoded picture's first row of luma, in video range.
private func row(_ picture: DecodedPicture, from decoder: PictureDecoder<Int>) throws -> [UInt8] {
    let base = UnsafeMutableRawPointer.allocate(byteCount: 64 * 48, alignment: 16)
    defer { base.deallocate() }
    try decoder.write(picture, into: PictureMemory(
        pixelFormatType: code("420v"), width: 64, height: 32, isFullRange: false,
        planes: [.init(base: base, bytesPerRow: 64), .init(base: base + 64 * 32, bytesPerRow: 64)]
    ))
    return Array(UnsafeRawBufferPointer(start: base, count: 64))
}

/// Whether it's the picture of its token, away from the squares' edges, which coding blurs.
private func isRight(_ output: PictureDecoder<Int>.Output, from decoder: PictureDecoder<Int>) throws -> Bool {
    let row = try row(#require(output.picture), from: decoder)
    return (2..<62).allSatisfy { x in
        let expected = Coded.luma(x, 0, output.token)
        guard Coded.luma(x - 2, 0, output.token) == expected, Coded.luma(x + 2, 0, output.token) == expected else { return true }
        return abs(Int(row[x]) - Int(expected)) <= 10
    }
}

@Test func eachPictureComesWithItsOwnData() throws {
    let coded = try Coded()
    let decoder = try PictureDecoder<Int>(coded.format)
    for picture in coded.pictures {
        let outputs = decoder.decode(picture)
        #expect(outputs.map(\.token) == [picture.token])
        #expect(try isRight(#require(outputs.first), from: decoder))
    }
    #expect(decoder.finish().isEmpty)
}

@Test func reorderedPicturesAllComeInPresentationOrder() throws {
    let coded = try Coded(reorders: true)
    #expect(coded.pictures.map(\.token) != Array(0..<10))
    let decoder = try PictureDecoder<Int>(coded.format)
    var outputs: [PictureDecoder<Int>.Output] = []
    for picture in coded.pictures { outputs += decoder.decode(picture) }
    outputs += decoder.finish()
    #expect(outputs.map(\.token) == Array(0..<10))
    for output in outputs { #expect(try isRight(output, from: decoder)) }
}

@Test func decodingGoesOnAfterFinishing() throws {
    let coded = try Coded(reorders: true)
    let decoder = try PictureDecoder<Int>(coded.format)
    var outputs: [PictureDecoder<Int>.Output] = []
    // Pictures that depend on what the decoder had before it finished.
    for picture in coded.pictures { outputs += decoder.decode(picture) + decoder.finish() }
    #expect(outputs.map(\.token) == coded.pictures.map(\.token))
    for output in outputs { #expect(try isRight(output, from: decoder)) }
}

@Test func timesThatRepeatOrAreMissingStillPairUp() throws {
    var coded = try Coded().pictures
    let format = try Coded().format
    for index in coded.indices { coded[index].presentationTime = index % 2 == 0 ? 0 : nil }
    let decoder = try PictureDecoder<Int>(format)
    #expect(coded.flatMap { decoder.decode($0) }.map(\.token) == Array(0..<10))
}

@Test func dataThatMakesNoPictureIsAnswered() throws {
    let coded = try Coded()
    let decoder = try PictureDecoder<Int>(coded.format)
    // Pictures whose keyframe it hasn't seen, and no data at all.
    for picture in coded.pictures[1...3] {
        let outputs = decoder.decode(picture)
        #expect(outputs.map(\.token) == [picture.token] && outputs[0].picture == nil)
    }
    let empty = decoder.decode(CodedPicture(data: [], isSync: true, presentationTime: 0, token: 7))
    #expect(empty.map(\.token) == [7] && empty[0].picture == nil)
    // The keyframe then decodes.
    #expect(decoder.decode(coded.pictures[0]).first?.picture != nil)
}

@Test func decodersThatHoldPicturesGiveThemAll() throws {
    // libavcodec needn't have an AV1 encoder.
    guard let coded = try? Coded(.av1, count: 6) else { return }
    let decoder = try PictureDecoder<Int>(coded.format)
    let outputs = coded.pictures.flatMap { decoder.decode($0) } + decoder.finish()
    #expect(outputs.map(\.token) == Array(0..<6))
    #expect(outputs.allSatisfy { $0.picture != nil })
}

@Test func tenBitVideoKeepsItsDepthAndColor() throws {
    let deep = try #require(PixelFormat(ffmpegName: "yuv420p10le"))
    let color = ColorInfo(primaries: .bt2020, transferFunction: .pq, matrix: .bt2020NonConstant, range: .video)
    let coded = try Coded(.hevc, count: 2, pixelFormat: deep, color: color)
    let decoder = try PictureDecoder<Int>(coded.format)
    let outputs = coded.pictures.flatMap { decoder.decode($0) } + decoder.finish()
    #expect(outputs.count == 2)
    let picture = try #require(outputs[0].picture)
    #expect(picture.bitDepth == 10 && picture.width == 64 && picture.height == 32)
    #expect(picture.color == PictureColor(primaries: 9, transferFunction: 16, matrix: 9))
    #expect(try isRight(outputs[0], from: decoder))
}

@Test func picturesAreWrittenInFormatsAndSizesAskedFor() throws {
    let coded = try Coded(count: 1)
    let decoder = try PictureDecoder<Int>(coded.format)
    let picture = try #require(decoder.decode(coded.pictures[0]).first?.picture)
    let base = UnsafeMutableRawPointer.allocate(byteCount: 32 * 16 * 8, alignment: 16)
    defer { base.deallocate() }
    func write(_ type: UInt32, planes: Int = 1, isFullRange: Bool = true) throws -> [UInt8] {
        memset(base, 0x55, 32 * 16 * 8)
        try decoder.write(picture, into: PictureMemory(
            pixelFormatType: type, width: 32, height: 16, isFullRange: isFullRange,
            planes: (0..<planes).map { .init(base: base + $0 * 32 * 16 * 4, bytesPerRow: 128) }
        ))
        return Array(UnsafeRawBufferPointer(start: base, count: 128))
    }
    // Video range's 40 and 200 are 28 and 214 in full range.
    let bgra = try write(code("BGRA"))
    #expect(abs(Int(bgra[4]) - 28) <= 12 && bgra[7] == 255 && abs(Int(bgra[6 * 4]) - 214) <= 12)
    let argb = try write(32)
    #expect(argb[4] == 255 && abs(Int(argb[5]) - 28) <= 12)
    let packed = try write(code("2vuy"), isFullRange: false)
    #expect(abs(Int(packed[0]) - 128) <= 3 && abs(Int(packed[3]) - 40) <= 12)
    #expect(throws: Status.pixelTransferNotSupported) { try write(code("abcd")) }
    #expect(throws: Status.pixelTransferNotSupported) { try write(code("420v"), planes: 1) }
    #expect(PictureDecoder<Int>.canWrite(pixelFormatType: 24) && !PictureDecoder<Int>.canWrite(pixelFormatType: code("abcd")))
    for name: StaticString in ["RGBA", "L008", "y420", "f420", "420v", "420f", "x420", "xf20", "422v", "422f", "444v", "444f", "x422", "xf22", "x444", "xf44", "2vuy", "yuvs"] {
        #expect(PictureDecoder<Int>.canWrite(pixelFormatType: code(name)), "\(name)")
    }
}
#endif

@Test func unknownCodecsHaveNoDecoder() {
    #expect(throws: Status.couldNotFindVideoDecoder) { try PictureDecoder<Int>(CodedVideoFormat(codec: code("abcd"), width: 64, height: 32)) }
}

@Test func uncompressedPicturesHaveNoDecoder() {
    for codec in [code("BGRA"), code("ARGB"), code("2vuy"), code("yuvs"), code("yuv2"), code("v210"), code("v408"), code("raw "), code("420v")] {
        #expect(throws: Status.couldNotFindVideoDecoder) { try PictureDecoder<Int>(CodedVideoFormat(codec: codec, width: 64, height: 32)) }
    }
}
