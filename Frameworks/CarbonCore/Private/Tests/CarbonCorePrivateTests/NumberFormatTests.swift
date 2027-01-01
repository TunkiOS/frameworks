import GraphiteCore
import Testing
@testable import CarbonCorePrivate

/// Formats for numbers. The examples are those of Inside Macintosh: Text, "Using Number Format Specification Strings".
struct NumberFormatTests {

    let symbols = NumberParts.roman

    private func format(_ text: String) -> NumberFormat { NumberFormat.parse(MacRoman.encode(text)!, symbols).format! }

    private func shown(_ value: Double, _ text: String) -> String { MacRoman.decode(format(text).text(for: value, symbols).text) }

    @Test(arguments: [
        ("###,###.##;-###,###.##;0", 123456.78, "123,456.78"), ("###,###.0##,###", 1234, "1,234.0"), ("###,###.0##,###", 3.141592, "3.141,592"),
        ("###;(000);^^^", -1, "(001)"), ("###.###", 1.234999, "1.235"), ("###'CR';###'DB';''zero''", 1, "1CR"), ("###'CR';###'DB';''zero''", -1, "1DB"),
        ("###'CR';###'DB';''zero''", 0, "'zero'"), ("##%", 0.1, "10%"), ("+###", 13, "+13"), ("-###", -243, "-243"), ("##%", 0.14, "14%"),
        ("##.####E+0", 1234.4, "1.2344E+3"), ("#.#E-#", 0.0012, "1.2E-3"),
        ("[###' Million '###' Thousand '###]", 300, "[300]"), ("[###' Million '###' Thousand '###]", 3_210_432, "[3 Million 210 Thousand 432]"),
        ("###'my'###", 1, "1"), ("###'my'###", 123, "123"), ("###'my'###", 1234, "1my234"),
        ("0.###'my'###", 0.1, "0.1"), ("0.###'my'###", 0.123, "0.123"), ("0.###'my'###", 0.1234, "0.123my4"),
    ])
    func documentedExamples(format: String, value: Double, text: String) { #expect(shown(value, format) == text) }

    @Test func signs() {
        // A negative number in a format for all has its sign first.
        #expect(shown(-5, "(###)") == "-(5)")
        #expect(shown(-5, "+###") == "-5")
        #expect(shown(5, "-###") == "5")
        #expect(shown(-5, "###;-###") == "-5")
    }

    @Test func zeros() {
        #expect(shown(0, "###") == "0")
        #expect(shown(0, "###.00") == ".00")
        #expect(shown(0, "###;(###)") == "0")
        #expect(shown(0, "##.#E+0") == "0E+0")
        #expect(shown(0.004, "###.##") == "0")
        #expect(shown(0.5, "###.##") == ".5")
        #expect(shown(1, "###.##") == "1")
    }

    @Test func paddingKeepsColumns() {
        let space = "\u{A0}"
        #expect(shown(1, "^^^,^^^") == String(repeating: space, count: 6) + "1")
        #expect(shown(1234, "^^^,^^^") == space + space + "1,234")
        #expect(shown(7, "000,000") == "000,007")
    }

    @Test func tooManyDigits() {
        #expect(format("###.###").text(for: 1234.56789, symbols).result == .overflow)
        #expect(format("###").text(for: 999.7, symbols).result == .overflow)
        #expect(format("###").text(for: .infinity, symbols).result == .overflow)
        #expect(format("#.#E+#").text(for: 1e12, symbols).result == .overflow)
        #expect(shown(9.96, "#.#E+#") == "1E+1")
    }

    @Test(arguments: [
        ("", NumberFormatResult.emptyFormat), ("#.#.#", .extraDecimalPoint), ("#%%", .extraPercent), ("#E+#E+#", .extraExponent), ("#;#;#;#", .extraSeparator),
        ("#'abc", .missingLiteral), ("#\\", .missingLiteral), ("#abc", .spuriousCharacters), (";", .notAFormat), ("#", .done),
    ])
    func problemsOfFormats(text: String, result: NumberFormatResult) { #expect(NumberFormat.parse(Array(text.utf8), symbols).result == result) }

    @Test func badParts() {
        var parts = symbols
        parts.characters[NumberParts.Part.decimalPoint.rawValue - 1] = parts.characters[NumberParts.Part.thousands.rawValue - 1]
        #expect(NumberFormat.parse(Array("#".utf8), parts).result == .badParts)
        #expect(format("#").text(for: 1, parts).result == .badParts)
        #expect(format("#").value(of: Array("1".utf8), parts).result == .badParts)
    }

    @Test(arguments: ["###,###.##;-###,###.##;0", "###'CR';(^^^)", "+0.0#E+00%", "#.#E-#", "'it\\'s '#", "\\'#"])
    func formatsAsText(text: String) throws {
        let format = format(text)
        #expect(String(decoding: format.text(symbols).text, as: UTF8.self) == text)
        #expect(NumberFormat(bytes: try #require(format.bytes)) == format)
    }

    @Test func literalsNextToEachOther() {
        // They become one, which means the same.
        let format = format("['it\\'s '#]")
        #expect(String(decoding: format.text(symbols).text, as: UTF8.self) == "'[it\\'s '#]")
        #expect(self.format("'[it\\'s '#]") == format)
    }

    @Test func placesOfParts() {
        let (text, places, result) = format("#.0;(#);0").text(symbols)
        #expect(result == .done && places.map { String(decoding: text[$0], as: UTF8.self) } == ["#.0", "(#)", "0"])
        #expect(format("#.0").text(symbols).places == [0 ..< 3, 3 ..< 3, 3 ..< 3])
        // Another country's characters.
        var danish = symbols
        danish.characters[NumberParts.Part.decimalPoint.rawValue - 1] = UInt16(UInt8(ascii: ","))
        danish.characters[NumberParts.Part.thousands.rawValue - 1] = UInt16(UInt8(ascii: "."))
        #expect(String(decoding: format("###,###.##").text(danish).text, as: UTF8.self) == "###.###,##")
        #expect(String(decoding: format("###,###.##").text(for: 1234.5, danish).text, as: UTF8.self) == "1.234,5")
        #expect(format("###,###.##").value(of: Array("1.234,5".utf8), danish) == (1234.5, .done))
    }

    @Test func layoutInMemory() {
        #expect(NumberFormat(bytes: []) == nil && NumberFormat(bytes: [4]) == nil && NumberFormat(bytes: [1, 3, 1]) == nil && NumberFormat(bytes: [1, 1, 99]) == nil)
        let long = NumberFormat(parts: [[.digit(.nothing), .literal([UInt8](repeating: 0x61, count: 200))]])
        #expect(NumberFormat(bytes: long.bytes!) == long)
        #expect(NumberFormat(parts: [[.literal([UInt8](repeating: 0x61, count: 253))]]).bytes == nil)
    }

    @Test(arguments: [
        ("###,###.##;(###,###.##)", "1,234.5", 1234.5, NumberFormatResult.done), ("###,###.##;(###,###.##)", "(1,234.5)", -1234.5, .done),
        ("###,###.##;(###,###.##)", "1234.50", 1234.5, .bestGuess), ("###,###.##;(###,###.##)", "(1234.5)", -1234.5, .bestGuess),
        ("###", "-12", -12, .done), ("##%", "14%", 0.14, .done), ("##.####E+0", "1.2344E+3", 1234.4, .done), ("#.#E-#", "1.2E-3", 0.0012, .done), ("#.#E-#", "1.2E3", 1200, .done),
        ("###'CR';###'DB';''zero''", "11DB", -11, .done), ("###'CR';###'DB';''zero''", "'zero'", 0, .done), ("[###' Million '###' Thousand '###]", "[3 Million 210 Thousand 432]", 3_210_432, .done),
        ("###", "1x2", 12, .spuriousCharacters), ("#.##", "1.2.3", 1.23, .extraDecimalPoint), ("##%", "1%%", 0.01, .extraPercent), ("##", "123", 123, .overflow),
        ("###", "", 0, .outOfStep), ("###", "-", 0, .outOfStep),
    ])
    func readingNumbers(format: String, text: String, value: Double, result: NumberFormatResult) {
        #expect(self.format(format).value(of: Array(text.utf8), symbols) == (value, result))
    }
}
