import Foundation
import UIFoundation

// Text lists, as the system's on macOS 27.0.1 and Mac Catalyst 27.0.

func runTextListTests() {
    let list = NSTextList(markerFormat: "{decimal}", options: 1, startingItemNumber: 3)
    check(list.markerFormat == "{decimal}" && list.listOptions == 1 && list.startingItemNumber == 3 && list.isOrdered, "a list keeps what it was made with")
    check(NSTextList(markerFormat: "{decimal}", options: 0).startingItemNumber == 1, "a list starts at 1 unless told otherwise")
    check(!NSTextList.includesTextListMarkers, "QUIRK: markers are not in the text")

    let markers: [(String, Int, String)] = [
        ("{decimal}.", 3, "3."), ("({decimal})", 2, "(2)"), ("{octal}", 8, "10"), ("{lower-hexadecimal}", 30, "1e"), ("{upper-hexadecimal}", 30, "1E"),
        ("{lower-alpha}", 3, "c"), ("{upper-latin}", 26, "Z"), ("{lower-roman}", 4, "iv"), ("{upper-roman}", 1994, "MCMXCIV"),
        ("{disc}", 9, "\u{2022}"), ("{circle}", 1, "\u{25E6}"), ("{square}", 1, "\u{25AA}"), ("{box}", 1, "\u{25AB}"), ("{check}", 1, "\u{2713}"),
        ("{diamond}", 1, "\u{25C6}"), ("{hyphen}", 1, "\u{2043}"), ("plain", 2, "plain"),
        // QUIRK: letters start again after z, and the characters before a stand for 0 and under.
        ("{lower-alpha}", 27, "a"), ("{lower-alpha}", 4000, "v"), ("{lower-alpha}", 0, "`"), ("{upper-alpha}", -1, "?"),
        // QUIRK: Roman numerals start again after 3999, where 4000 has none, and 0 and under are in decimal.
        ("{lower-roman}", 3999, "mmmcmxcix"), ("{lower-roman}", 4000, ""), ("{lower-roman}", 4001, "i"), ("{lower-roman}", 5000, "m"),
        ("{upper-roman}", 8000, ""), ("{upper-roman}", 12345, "CCCXLV"), ("{lower-roman}", Int.max, "mmmdcccvii"),
        ("{lower-roman}", 0, "0"), ("{lower-roman}", -4001, "-4001"), ("{upper-roman}", 848, "DCCCXLVIII"),
        // QUIRK: a negative number's bits.
        ("{lower-hexadecimal}", -1, "ffffffffffffffff"), ("{octal}", -1, "1777777777777777777777"),
        // QUIRK: a token that names no style numbers in decimal, and one that is not closed takes the rest of the format.
        ("({unknown})", 2, "(2)"), ("{}", 2, "2"), ("{Disc}", 2, "2"), ("x{decimal", 2, "x2"), ("}{decimal}", 2, "}2"),
        // Every token is replaced.
        ("a{decimal}b{disc}", 2, "a2b\u{2022}"), ("{none}", 2, ""), ("", 2, ""),
    ]
    for (format, number, expected) in markers {
        let marker = NSTextList(markerFormat: format, options: 0).marker(forItemNumber: number)
        check(marker == expected, "\(format) of item \(number) is \(expected): \(marker)")
    }
    for format in ["{decimal}", "{octal}", "{lower-roman}", "{upper-alpha}", "{lower-latin}", "{unknown}", "{disc}{decimal}"] { check(NSTextList(markerFormat: format, options: 0).isOrdered, "\(format) is ordered") }
    for format in ["{disc}", "{square}", "{hyphen}", "{none}", "", "plain"] { check(!NSTextList(markerFormat: format, options: 0).isOrdered, "\(format) is not ordered") }

    for (made, text) in [(NSTextList(markerFormat: "{decimal}", options: 1), "format <{decimal}> options 0x1"), (NSTextList(markerFormat: "a{decimal}.", options: 0), "format <a{decimal}.>"),
                         (list, "format <{decimal}> options 0x1 start at 3")] {
        let found = made.description.replacingOccurrences(of: "NSTextList 0x[0-9a-f]+", with: "NSTextList P", options: .regularExpression)
        check(found == "NSTextList P " + text, "a list is described by its \(text): \(found)")
    }

    // QUIRK: a copy is another list with the same values, and lists are equal to themselves only.
    let copy = list.copy() as? NSTextList
    check(copy !== list && copy?.isEqual(list) == false, "a copy is another list, not equal to the first")
    check(copy?.markerFormat == "{decimal}" && copy?.listOptions == 1 && copy?.startingItemNumber == 3, "with the same values")

    let full = archived(list)
    check(Set(full.keys) == ["NSMarkerFormat", "NSMarkerTextAttachment", "NSOptions", "NSStart"], "the archive's keys: \(full.keys.sorted())")
    check(full["NSMarkerFormat"] as? String == "{decimal}" && full["NSMarkerTextAttachment"] is NSNull && full["NSOptions"] as? Int == 1 && full["NSStart"] as? Int == 3,
          "the archive's values: \(full)")
    check(Set(archived(NSTextList(markerFormat: "{disc}", options: 0)).keys) == ["NSMarkerFormat", "NSMarkerTextAttachment"], "the options and the start are left out when they are the defaults")
    let read = roundTrip(list)
    check(read?.markerFormat == "{decimal}" && read?.listOptions == 1 && read?.startingItemNumber == 3, "a list reads back")
    check(roundTrip(NSTextList(markerFormat: "{disc}", options: 0))?.startingItemNumber == 1, "a list without a start in its archive starts at 1")
}
