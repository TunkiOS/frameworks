import Testing
@testable import CoreMediaPrivate

@Suite struct PictureTests {
    private let sps: [UInt8] = [0x67, 0x64, 0x00, 0x28, 0xac, 0xd9, 0x40, 0x78, 0x02, 0x27, 0xe5, 0xc0, 0x44, 0x00, 0x00, 0x03, 0x00, 0x04,
                                0x00, 0x00, 0x03, 0x00, 0xf0, 0x3c, 0x60, 0xc6, 0x58]
    private let pps: [UInt8] = [0x68, 0xeb, 0xe3, 0xcb, 0x22, 0xc0]

    @Test func parameterSets() throws {
        let sets = try VideoParameterSets(codec: .h264, sets: [sps, pps], lengthSize: 4), format = try sets.format()
        #expect(format.width == 1920 && format.height == 1080 && format.chroma == 1 && format.lumaBits == 8 && !format.isInterlaced)
        let record = try sets.record()
        #expect(record.prefix(6) == [1, 0x64, 0, 0x28, 0xff, 0xe1])
        let back = try #require(VideoParameterSets(record: record, codec: .h264))
        #expect(back == sets && back.offsets.count == 2)
        for (set, offset) in zip(back.sets, back.offsets) { #expect(Array(record[offset..<offset + set.count]) == set) }
        #expect(VideoParameterSets(record: record.prefix(12), codec: .h264) == nil)
    }

    @Test func wrongParameterSets() {
        #expect(throws: VideoParameterSets.badArgument) { try VideoParameterSets(codec: .h264, sets: [sps, pps], lengthSize: 3) }
        #expect(throws: VideoParameterSets.badArgument) { try VideoParameterSets(codec: .h264, sets: [sps], lengthSize: 4) }
        #expect(throws: MediaError.self) { try VideoParameterSets(codec: .h264, sets: [pps, pps], lengthSize: 4).format() }
    }

    @Test func apertures() {
        let picture = PictureAperture(width: 720, height: 486, clean: (704, 480, 4, -2), pixelAspect: (10, 11))
        #expect(picture.rect(fromTop: true) == (12, 1, 704, 480) && picture.rect(fromTop: false) == (12, 5, 704, 480))
        #expect(picture.size(usesPixelAspect: true, usesClean: true) == (640, 480))
        #expect(picture.size(usesPixelAspect: false, usesClean: false) == (720, 486))
        #expect(PictureAperture(width: 720, height: 486, pixelAspect: (0, 10)).size(usesPixelAspect: true, usesClean: true) == (720, 486))
    }

    @Test func codes() {
        #expect(fourCharacterCode("avc1") == 0x6176_6331 && fourCharacterText(0x6176_6331) == "avc1")
        #expect(ChromaLocation(rawValue: 0) == .left && ChromaLocation(rawValue: 5) == .bottom && ChromaLocation(rawValue: 6) == nil)
    }
}
