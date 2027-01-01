import UIKit

// Tabs with text too long to end at their stop in TextKit 1, where the text runs right to left; stops past the edge; lines that are
// clipped; and lines of characters without a width. Every value was recorded with UIKit on Mac Catalyst 27.0.

private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 100).rounded() / 100) }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

/// Each line's characters, used part and the places of its glyphs, in 20-point Helvetica.
private func lines(_ string: String, width: CGFloat, _ change: (NSMutableParagraphStyle) -> Void) -> String {
    let style = NSMutableParagraphStyle()
    change(style)
    let storage = NSTextStorage(string: string, attributes: [.font: UIFont(name: "Helvetica", size: 20)!, .paragraphStyle: style])
    let manager = NSLayoutManager(), container = NSTextContainer(size: CGSize(width: width, height: 1000))
    container.lineFragmentPadding = 0
    manager.addTextContainer(container)
    storage.addLayoutManager(manager)
    var found: [String] = []
    manager.enumerateLineFragments(forGlyphRange: manager.glyphRange(for: container)) { _, used, _, range, _ in
        found.append("\(number(used.minX))+\(number(used.width)): " + (range.location..<NSMaxRange(range)).map { number(manager.location(forGlyphAt: numericCast($0)).x) }.joined(separator: " "))
    }
    return found.joined(separator: " | ")
}

func runOverlongTabTests() {
    let two = "\u{5d0}\u{5d1}"
    func stops(_ style: NSMutableParagraphStyle, _ places: [(NSTextAlignment, CGFloat)]) {
        style.tabStops = places.map { NSTextTab(textAlignment: $0.0, location: $0.1, options: [:]) }
        style.defaultTabInterval = 0
    }
    // To the twelve stops a paragraph starts with, and to one of its own.
    for (name, string, wanted) in [
        ("short", "\(two)\t\(two)", "151.68+48.32: 187.1 175.84 175.84 162.94 151.68"), ("letters of the other direction", "ab\tcd", "156.63+43.37: 177.75 188.88 177.75 156.63 166.63"), ("long", "\(two)\t\(two)\(two)\(two)\(two)", "79.2+120.8: 187.1 175.84 175.84 162.94 151.68 138.78 127.52 114.62 103.36 90.46 79.2"),
        ("two tabs", "\(two)\t\(two)\t\(two)", "127.52+72.48: 187.1 175.84 175.84 162.94 151.68 151.68 138.78 127.52"), ("a tab before the text", "\t\(two)", "172+28: 196.16 183.26 172"),
        ("more lines", "\(two)\t\(two)\(two) \(two)\(two) \(two)\(two) \(two)\(two) \(two)\(two)", "14.21+185.79: 187.1 175.84 175.84 162.94 151.68 138.78 127.52 121.96 109.06 97.8 84.9 73.64 68.09 55.19 43.93 31.03 19.77 14.21 | 97.8+102.2: 187.1 175.84 162.94 151.68 146.12 133.22 121.96 109.06 97.8"),
    ] { expect("text after a tab, \(name)", lines(string, width: 200) { $0.baseWritingDirection = .rightToLeft }, wanted) }
    for (place, string, wanted) in [
        (60, "\(two)\t\(two)", "140+60: 187.1 175.84 164.16 151.26 140"), (60, "\(two)\t\(two)\(two)", "127.52+72.48: 187.1 175.84 175.84 162.94 151.68 138.78 127.52"), (60, "\t\(two)\(two)\(two)", "127.52+72.48: 200 187.1 175.84 162.94 151.68 138.78 127.52"), (120, "\(two)\t\(two)\(two)\t\(two)", "80+120: 187.1 175.84 128.32 115.42 104.16 91.26 80 | 80+120: 104.16 91.26 80"),
        (60, "\(two)\t\(two)\(two) \(two)\(two) \(two)\(two)", "19.77+180.23: 187.1 175.84 175.84 162.94 151.68 138.78 127.52 121.96 109.06 97.8 84.9 73.64 68.09 55.19 43.93 31.03 19.77"), (190, "\(two)\t\(two)\(two) \(two)\(two)", "10+190: 187.1 175.84 112.2 99.3 88.04 75.14 63.88 58.32 45.42 34.16 21.26 10"),
    ] as [(CGFloat, String, String)] {
        expect("text of \(string.utf16.count) after a tab to \(number(place))", lines(string, width: 200) {
            $0.baseWritingDirection = .rightToLeft
            stops($0, [(.left, place)])
        }, wanted)
    }
    // A stop past the edge has room for what ends at it there, or none.
    for (alignment, place, wanted) in [(.right, 190, "0+190: 0 11.12 22.25 129.95 139.95 151.07 162.2 167.75 178.88"), (.right, 201, "0+22.25: 0 11.12 | 0+1: 0 | 0+60.05: 0 10 21.12 32.25 37.8 48.93"), (.right, 250, "0+22.25: 0 11.12 | 0+1: 0 | 0+60.05: 0 10 21.12 32.25 37.8 48.93"), (.center, 190, "0+190: 0 11.12 22.25 | 0+60.05: 0 10 21.12 32.25 37.8 48.93"), (.center, 210, "0+22.25: 0 11.12 | 0+1: 0 | 0+60.05: 0 10 21.12 32.25 37.8 48.93"), (.center, 400, "0+22.25: 0 11.12 | 0+1: 0 | 0+60.05: 0 10 21.12 32.25 37.8 48.93")] as [(NSTextAlignment, CGFloat, String)] {
        expect("a stop of kind \(alignment.rawValue) at \(number(place))", lines("ab\tcdefgh", width: 200) { stops($0, [(alignment, place)]) }, wanted)
    }
    // A line that is clipped runs out of the container on the side its text goes to.
    for (tail, wanted) in [(0, "0+100: 132.06 120.8 107.9 96.64 83.74 72.48 59.58 48.32 35.42 24.16 11.26 0"), (-50, "50+50: 182.06 170.8 157.9 146.64 133.74 122.48 109.58 98.32 85.42 74.16 61.26 50"), (80, "20+80: 152.06 140.8 127.9 116.64 103.74 92.48 79.58 68.32 55.42 44.16 31.26 20")] as [(CGFloat, String)] {
        expect("a clipped line with a tail indent of \(number(tail))", lines(String(repeating: two, count: 6), width: 100) {
            ($0.baseWritingDirection, $0.lineBreakMode, $0.tailIndent) = (.rightToLeft, .byClipping, tail)
        }, wanted)
    }
    // What has no width has a used part of a point, where the line has that much left.
    expect("a space without a width", lines("\u{200b}", width: 200) { _ in }, "0+1: 0")
    expect("a tab without a stop", lines("a\tb", width: 200) { stops($0, []) }, "0+11.12: 0 | 0+1: 0 | 0+11.12: 0")
    expect("one in the middle", lines("a\tb", width: 200) { stops($0, []); $0.alignment = .center }, "94.44+11.12: 94.44 | 100+1: 100 | 94.44+11.12: 94.44")
    expect("one at the right", lines("a\tb", width: 200) { stops($0, []); $0.alignment = .right }, "188.88+11.12: 188.88 | 0+0: 200 | 188.88+11.12: 188.88")
    expect("one where the text runs to the left", lines("\u{5d0}\t\u{5d0}", width: 200) { stops($0, []); $0.baseWritingDirection = .rightToLeft }, "187.1+12.9: 187.1 | 0+0: 200 | 187.1+12.9: 187.1")
}
