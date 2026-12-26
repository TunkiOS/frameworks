@testable import CoreTextPrivate
import Testing

@Suite struct TextStyleTests {
    @Test func aPhonesStyleGrowsWithTheSizePeopleChoose() throws {
        let body = try #require(TextStyle("UICTFontTextStyleBody", platform: TextStyle.Platform.phone))
        #expect(body.size(at: 0) == 14 && body.size(at: TextStyle.usualCategory) == 17 && body.size(at: 11) == 53)
        #expect(body.lineHeight(at: 0) == 19 && body.lineHeight(at: 11) == 62)
    }

    @Test func aMacsStyleHasOneSize() throws {
        let body = try #require(TextStyle("UICTFontTextStyleBody", platform: TextStyle.Platform.mac))
        #expect((0 ..< 12).allSatisfy { body.size(at: $0) == 13 && body.lineHeight(at: $0) == 16 })
        // One that a Mac has no numbers of its own for has a phone's usual one.
        let title = try #require(TextStyle("UICTFontTextStyleExtraLargeTitle", platform: TextStyle.Platform.mac))
        #expect((0 ..< 12).allSatisfy { title.size(at: $0) == 36 && title.lineHeight(at: $0) == 42 })
    }

    @Test func noStyleHasAnotherName() {
        #expect(TextStyle("UICTFontTextStyleBogus", platform: 0) == nil && TextStyle("Body", platform: 0) == nil && TextStyle("", platform: 0) == nil)
    }

    @Test func sizesAreKnownByNameAndPlace() {
        #expect((0 ..< 12).allSatisfy { TextStyle.index(ofCategory: TextStyle.category(at: $0)) == $0 })
        #expect(TextStyle.index(ofCategory: nil) == 3 && TextStyle.index(ofCategory: "L") == 3 && TextStyle.category(at: -1) == TextStyle.category(at: 3))
    }

    @Test func boldTextIsHeavierThanItsWeight() {
        #expect(SystemWeight.bolder(than: 0) == SystemWeight.semibold.trait && SystemWeight.bolder(than: -0.8) == SystemWeight.thin.trait)
        #expect(SystemWeight.bolder(than: Double(Float(0.3))) == SystemWeight.heavy.trait && SystemWeight.bolder(than: 1) == SystemWeight.black.trait)
    }

    @Test func theTallestLettersNameTheLanguage() {
        #expect(TallLanguage.tallest(in: "abc") == nil && TallLanguage.tallest(in: "") == nil)
        #expect(TallLanguage.tallest(in: "aคb") == "th" && TallLanguage.tallest(in: "คက") == "my" && TallLanguage.tallest(in: "ကค") == "my")
        #expect(TallLanguage.tallest(in: "คक") == "hi" && TallLanguage.tallest(in: "कค") == "th")
    }

    @Test func compositionFollowsTheScript() {
        #expect(CompositionLanguage(identifier: "ja-JP") == .japanese && CompositionLanguage(identifier: "en") == .none)
        #expect(CompositionLanguage(identifier: "zh-HK") == .traditionalChinese && CompositionLanguage(identifier: "zh-Hans-HK") == .simplifiedChinese)
    }
}
