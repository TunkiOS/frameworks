import Foundation
import Testing
import QTKitPrivate

@Suite struct FourCharacterCodeTests {
    @Test func text() {
        #expect(FourCharacterCode.text(0x6D6F_6F76) == "moov")
        #expect(FourCharacterCode.text(0xA96E_616D) == "\u{A9}nam")
    }

    @Test func code() {
        #expect(FourCharacterCode.code("moov") == 0x6D6F_6F76)
        #expect(FourCharacterCode.code("\u{A9}nam") == 0xA96E_616D)
        #expect(FourCharacterCode.code("movies") == 0x6D6F_7669)
        #expect(FourCharacterCode.code("mo") == 0x6D6F)
        #expect(FourCharacterCode.code("") == 0)
        #expect(FourCharacterCode.code("\u{4E00}") == 0)
    }

    @Test func everyByteRoundTrips() {
        for byte in UInt32(0)...255 {
            #expect(FourCharacterCode.code(FourCharacterCode.text(byte)) == byte)
            #if canImport(Darwin)
            #expect(FourCharacterCode.text(byte).last == String(data: Data([UInt8(byte)]), encoding: .macOSRoman)?.last)
            #endif
        }
    }
}

@Suite struct DataReferenceTests {
    @Test func url() throws {
        let address = try #require(URL(string: "http://example.com/a.mov"))
        let reference = DataReference(url: address)
        #expect(reference.type == "url " && reference.data == Data("http://example.com/a.mov\0".utf8))
        #expect(reference.url == address && reference.contents == nil)
        #expect(DataReference(type: "url ", data: Data([0])).url == nil)
    }

    @Test func memory() {
        let reference = DataReference(contents: Data([1, 2]), name: "a.mov", mimeType: "video/quicktime")
        #expect(reference.type == "hndl" && reference.contents == Data([1, 2]) && reference.url == nil)
        #expect(reference.name == "a.mov" && reference.mimeType == "video/quicktime")
    }
}

@Suite struct SampleDescriptionTests {
    private func big(_ value: Int, _ width: Int) -> [UInt8] {
        (0..<width).reversed().map { UInt8(truncatingIfNeeded: value >> ($0 * 8)) }
    }

    @Test func videoFieldsAndAtomHeadersSwap() {
        var bytes = big(94, 4) + Array("avc1".utf8) + big(0, 6) + big(1, 2)
        bytes += big(0, 4) + big(0, 12) + big(1920, 2) + big(1080, 2) + big(72 << 16, 4) + big(72 << 16, 4)
        bytes += big(0, 4) + big(1, 2) + [3] + Array("abc".utf8) + big(0, 28) + big(24, 2) + big(0xFFFF, 2)
        let header = bytes.count
        #expect(header == 86)
        bytes += big(9, 4) + Array("avcC".utf8) + [7]
        let swapped = [UInt8](SampleDescription.swapVideo(Data(bytes)))
        #expect(Array(swapped[0..<8]) == [94, 0, 0, 0] + Array("1cva".utf8))
        #expect(Array(swapped[32..<36]) == [0x80, 0x07, 0x38, 0x04])
        #expect(Array(swapped[50..<54]) == [3] + Array("abc".utf8))
        #expect(Array(swapped[82..<84]) == [24, 0])
        #expect(Array(swapped[header...]) == [9, 0, 0, 0] + Array("Ccva".utf8) + [7])
    }

    @Test func theSoundVersionDecidesItsFields() {
        let start = big(0, 4) + Array("mp4a".utf8) + big(0, 6) + big(1, 2)
        let rest = big(0, 6) + big(2, 2) + big(16, 2) + big(0, 4) + big(48000 << 16, 4)
        let one = [UInt8](SampleDescription.swapSound(Data(start + big(1, 2) + rest + big(1024, 4) + big(0, 12))))
        #expect(one[16] == 1 && one[24] == 2 && Array(one[36..<40]) == [0, 4, 0, 0])
        let rate = big(Int(48000.0.bitPattern), 8)
        let two = [UInt8](SampleDescription.swapSound(Data(start + big(2, 2) + rest + big(72, 4) + rate + big(6, 4) + big(0, 20))))
        #expect(two[36] == 72 && Array(two[40..<48]) == rate.reversed() && two[48] == 6)
    }

    @Test func aShortDescriptionIsKeptWithinItsBounds() {
        #expect(SampleDescription.swapVideo(Data([0, 0, 0, 6, 1])) == Data([6, 0, 0, 0, 1]))
        #expect(SampleDescription.swapSound(Data()) == Data())
    }
}

@Suite struct UseCountTests {
    @Test func theLastUserFreesTheData() {
        var count = UseCount()
        count.increment()
        #expect(count.count == 2)
        #expect(!count.decrement() && count.isInUse)
        #expect(count.decrement() && !count.isInUse)
        #expect(!count.decrement() && count.count == 0)
    }
}

@Suite struct MetadataTextTests {
    @Test func numbers() {
        #expect(MetadataText.number(" 42 ") == 42 && MetadataText.number("1.5") == 1.5)
        #expect(MetadataText.number("42 bpm") == nil && MetadataText.number("") == nil)
    }

    @Test func dates() {
        let moment = Date(timeIntervalSince1970: 1_246_442_400)
        #expect(MetadataText.date("2009-07-01T10:00:00Z") == moment)
        #expect(MetadataText.date("2009-07-01T12:00:00+02:00") == moment)
        #expect(MetadataText.date("2009-07-01") == Date(timeIntervalSince1970: 1_246_406_400))
        #expect(MetadataText.date("2009") == Date(timeIntervalSince1970: 1_230_768_000))
        #expect(MetadataText.date("soon") == nil)
    }
}
