import Testing
@testable import CoreMediaPrivate

@Suite struct TagTests {
    private let video = MediaTag(category: fourCharacterCode("mdia"), kind: .code, bits: UInt64(fourCharacterCode("vide")))
    private func eyes(_ bits: UInt64) -> MediaTag { MediaTag(category: fourCharacterCode("eyes"), kind: .flags, bits: bits) }
    private func layer(_ number: Int64) -> MediaTag { MediaTag(category: fourCharacterCode("vlay"), kind: .integer, bits: UInt64(bitPattern: number)) }
    private func number(_ value: Double) -> MediaTag { MediaTag(category: fourCharacterCode("flot"), kind: .float, bits: value.bitPattern) }

    @Test func orderOfTags() {
        #expect(layer(-3).compare(layer(5)) > 0 && layer(5).compare(layer(6)) < 0)
        #expect(number(-1.5).compare(number(1.5)) < 0)
        #expect(number(.nan).compare(number(1.5)) == 0 && number(-1.5).compare(number(.nan)) == 0)
        #expect(eyes(1).compare(video) < 0 && MediaTag.invalid.compare(eyes(0)) < 0)
        // The kind comes before the value.
        #expect(MediaTag(category: 1, kind: .integer, bits: 9).compare(MediaTag(category: 1, kind: .code, bits: 2)) < 0)
    }

    @Test func sets() {
        var tags = MediaTagSet([eyes(2), video, eyes(1), eyes(2)])
        #expect(tags.tags == [eyes(1), eyes(2), video])
        let other = MediaTagSet([video, layer(5)])
        #expect(tags.union(other).tags == [eyes(1), eyes(2), video, layer(5)] && tags.intersection(other).tags == [video])
        #expect(tags.subtracting(other).tags == [eyes(1), eyes(2)] && tags.symmetricDifference(other).tags == [eyes(1), eyes(2), layer(5)])
        #expect(tags.contains(MediaTagSet().tags) && !tags.contains(other.tags))
        #expect(tags.tags(in: fourCharacterCode("eyes")).count == 2)
        let wasRemoved = tags.remove(eyes(1)), again = tags.remove(eyes(1))
        #expect(wasRemoved && !again && tags.tags == [eyes(2), video])
    }

    @Test func bytesOfTags() {
        let tags = MediaTagSet([eyes(1)]), bytes = tags.bytes
        let words = stride(from: 0, to: bytes.count, by: 4).map { start in bytes[start..<start + 4].reduce(UInt32(0)) { $0 << 8 | UInt32($1) } }
        #expect(words == [60, fourCharacterCode("tgco"), 20, fourCharacterCode("tgin"), 0, fourCharacterCode("tag "), fourCharacterCode("coll"),
                          32, fourCharacterCode("tgli"), 0, 1, fourCharacterCode("eyes"), 7, 0, 1])
        #expect(MediaTagSet(bytes: bytes) == tags && MediaTagSet(bytes: bytes.dropLast()) == nil && MediaTagSet(bytes: []) == nil)
        #expect(MediaTagSet().bytes.count == 44)
    }

    @Test func descriptions() {
        #expect("\(video)" == "{category:'mdia' value:'vide' <OSType>}" && "\(eyes(3))" == "{category:'eyes' value:0x3 <flags>}")
        #expect("\(layer(-3))" == "{category:'vlay' value:-3 <int64>}" && "\(number(1.5))" == "{category:'flot' value:1.50 <Flt64>}")
        #expect("\(MediaTag.invalid)" == "{category:''{INVALID}" && "\(MediaTagSet())" == "CMTagCollection{ }")
    }

    @Test func matches() {
        let groups = [MediaTagSet([video, eyes(1)]), MediaTagSet([video, eyes(2)])]
        #expect(groups.countOfMatches(for: MediaTagSet([video])) == 2 && groups.onlyMatch(for: MediaTagSet([video])) == nil)
        #expect(groups.onlyMatch(for: MediaTagSet([eyes(2)])) == 1 && groups.onlyMatch(for: MediaTagSet([eyes(3)])) == nil)
    }
}
