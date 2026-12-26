import CoreGraphics
import Foundation
import UIKit

// Lines of paragraphs that run right to left by their style, with letters alone or with Hebrew: the places
// of their glyphs, the glyph under a point, selections and the insertion point, in text views with either
// layout manager; and the insertion point of a TextKit 2 text view on empty lines with spacing. What is
// expected is in `recorded`, written down from the system's UIKit on Mac Catalyst 27.0 by the same
// functions; this file passes against it as well as ours.

private let font = UIFont(name: "Menlo-Regular", size: 10) ?? UIFont.systemFont(ofSize: 10)
private let hebrew = "\u{5D0}\u{5D1}\u{5D2}"

private func paragraph(_ text: String, _ change: (NSMutableParagraphStyle) -> Void) -> NSAttributedString {
    let style = NSMutableParagraphStyle()
    change(style)
    return NSAttributedString(string: text, attributes: [.font: font, .paragraphStyle: style])
}

private func tenth(_ value: CGFloat) -> String { String(Double((value * 10).rounded() / 10)) }

/// Whether two texts have the same words, the numbers in them not more than half a point apart.
private func compare(_ name: String, _ got: String, _ recorded: [String: String]) {
    guard let expected = recorded[name] else { return check(false, "nothing is recorded for \(name)") }
    let (one, other) = (got.split(separator: " "), expected.split(separator: " "))
    let near = one.count == other.count && zip(one, other).allSatisfy { pair in
        if let left = Double(pair.0), let right = Double(pair.1) { return abs(left - right) <= 0.5 }
        return pair.0 == pair.1
    }
    check(near, "\(name) is\n\(expected)\nand not\n\(got)")
}

/// The places and the hits of a text's glyphs in a container 100 points wide.
private func glyphs(_ text: NSAttributedString) -> String {
    let storage = NSTextStorage(attributedString: text), manager = NSLayoutManager(), container = NSTextContainer(size: CGSize(width: 100, height: 1000))
    manager.addTextContainer(container)
    storage.addLayoutManager(manager)
    manager.ensureLayout(for: container)
    func bounds(_ range: NSRange) -> String {
        let rect = manager.boundingRect(forGlyphRange: range, in: container)
        return "\(tenth(rect.minX)) \(tenth(rect.width))"
    }
    let each = (0..<text.length).map { bounds(NSRange(location: $0, length: 1)) }
    let hits = [2.0, 98].map { x -> String in
        var part: CGFloat = 0
        let glyph = manager.glyphIndex(for: CGPoint(x: x, y: 5), in: container, fractionOfDistanceThroughGlyph: &part)
        return "\(glyph) \(tenth(part))"
    }
    return "\(each.joined(separator: " | ")) whole \(bounds(NSRange(location: 0, length: text.length))) hits \(hits.joined(separator: " | "))"
}

@MainActor private func view(_ text: NSAttributedString, usesTextKit2: Bool) -> UITextView {
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 100, height: 300))
    if !usesTextKit2 { _ = view.layoutManager }
    view.attributedText = text
    view.layoutIfNeeded()
    return view
}

@MainActor private func carets(_ view: UITextView) -> [CGRect] {
    (0...view.textStorage.length).compactMap { view.position(from: view.beginningOfDocument, offset: $0).map { view.caretRect(for: $0) } }
}

/// The left end and the width of what a selection covers on each line.
@MainActor private func selected(_ view: UITextView, _ from: Int, _ to: Int) -> String {
    guard let start = view.position(from: view.beginningOfDocument, offset: from), let end = view.position(from: view.beginningOfDocument, offset: to),
          let range = view.textRange(from: start, to: end) else { return "none" }
    return view.selectionRects(for: range).map(\.rect).filter { $0.width > 0 }.map { "\(tenth($0.minX)) \(tenth($0.width))" }.joined(separator: " | ")
}

/// The left and right ends of a selection on each of the first lines, 11 points high, whatever rectangles make it up.
@MainActor private func selectedRows(_ view: UITextView, _ from: Int, _ to: Int) -> String {
    guard let start = view.position(from: view.beginningOfDocument, offset: from), let end = view.position(from: view.beginningOfDocument, offset: to),
          let range = view.textRange(from: start, to: end) else { return "none" }
    let rects = view.selectionRects(for: range).map(\.rect).filter { $0.width > 0 }
    return (0..<3).map { row -> String in
        let middle = view.textContainerInset.top + CGFloat(row) * 11 + 5.5, here = rects.filter { $0.minY < middle && $0.maxY > middle }
        guard let left = here.map(\.minX).min(), let right = here.map(\.maxX).max() else { return "none" }
        return "\(tenth(left)) \(tenth(right))"
    }.joined(separator: " / ")
}

@MainActor func runTurnedLineTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: lines that run right to left, without Menlo") }
    for text in ["abcd", "ab\ncd"] {
        let name = text.replacingOccurrences(of: "\n", with: "/")
        for (side, alignment) in [("natural", NSTextAlignment.natural), ("left", .left)] {
            let turned = paragraph(text) { ($0.baseWritingDirection, $0.alignment) = (.rightToLeft, alignment) }
            compare("\(name), \(side), glyphs", glyphs(turned), recorded)
            for (manager, usesTextKit2) in [("TextKit 1", false), ("TextKit 2", true)] {
                let view = view(turned, usesTextKit2: usesTextKit2)
                compare("\(name), \(side), \(manager), selected", "\(selected(view, 0, 2)) | \(selected(view, text.utf16.count - 1, text.utf16.count))", recorded)
            }
        }
    }
    let turned: (NSMutableParagraphStyle) -> Void = { $0.baseWritingDirection = .rightToLeft }
    let selections: [(String, String, (NSMutableParagraphStyle) -> Void)] = [
        ("letters right to left", "ab\ncd\nef", turned), ("Hebrew right to left", "\u{5D0}\u{5D1}\n\u{5D2}\u{5D3}\n\u{5D0}\u{5D1}", turned),
        ("centered", "ab\ncd\nef", { $0.alignment = .center }), ("at the right", "ab\ncd\nef", { $0.alignment = .right }), ("indented", "ab\ncd\nef", { $0.firstLineHeadIndent = 10 }),
        ("wrapped and centered", "aaaa bbbb cccc dddd eeee", { $0.alignment = .center }),
    ]
    for (name, text, change) in selections {
        for (manager, usesTextKit2) in [("TextKit 1", false), ("TextKit 2", true)] {
            let view = view(paragraph(text, change), usesTextKit2: usesTextKit2), length = text.utf16.count
            compare("\(name), \(manager), selected lines", [(0, length), (1, length - 1), (2, 4)].map { selectedRows(view, $0, $1) }.joined(separator: " | "), recorded)
        }
    }
    let texts: [(String, String, NSWritingDirection)] = [
        ("letters", "abcd", .rightToLeft), ("lines of letters", "ab\ncd", .rightToLeft), ("letters around Hebrew", "ab \(hebrew) cd", .rightToLeft),
        ("letters after Hebrew", "\(hebrew) ab", .rightToLeft), ("letters and spaces", "ab cd  \nef", .rightToLeft), ("letters after Hebrew by the text", "\(hebrew) ab", .natural),
        ("Hebrew after letters", "ab \(hebrew)", .natural), ("Hebrew turned left to right", hebrew, .leftToRight),
    ]
    for (name, text, direction) in texts {
        for (manager, usesTextKit2) in [("TextKit 1", false), ("TextKit 2", true)] {
            let view = view(paragraph(text) { $0.baseWritingDirection = direction }, usesTextKit2: usesTextKit2)
            compare("\(name), \(manager), insertion points", carets(view).map { tenth($0.minX) }.joined(separator: " "), recorded)
        }
    }
    for text in ["aa\n", "aa\nbb\n", "aaaa bbbb cccc dddd\n", "aa\naaaa bbbb cccc dddd\n", "aa\n\nbb", "\n\n"] {
        let name = text.replacingOccurrences(of: "\n", with: "/")
        for (spacing, change) in [("before", { $0.paragraphSpacingBefore = 20 }), ("lines", { $0.lineSpacing = 4 }),
                                  ("all", { ($0.paragraphSpacingBefore, $0.lineSpacing, $0.paragraphSpacing) = (20, 4, 10) })] as [(String, (NSMutableParagraphStyle) -> Void)] {
            let last = carets(view(paragraph(text, change), usesTextKit2: true)).suffix(3)
            compare("\(name), spaced \(spacing), last insertion points", last.map { "\(tenth($0.minY)) \(tenth($0.height))" }.joined(separator: " | "), recorded)
        }
    }
}

private let recorded = [
    #"abcd, natural, glyphs"#: "70.9 6.0 | 76.9 6.0 | 83.0 6.0 | 89.0 6.0 whole 70.9 24.1 hits 0 0.0 | 3 1.0",
    #"abcd, natural, TextKit 1, selected"#: "71.0 12.0 | 89.0 6.0",
    #"abcd, natural, TextKit 2, selected"#: "71.0 12.0 | 89.0 6.0",
    #"abcd, left, glyphs"#: "5.0 6.0 | 11.0 6.0 | 17.0 6.0 | 23.1 6.0 whole 5.0 24.1 hits 0 0.0 | 3 1.0",
    #"abcd, left, TextKit 1, selected"#: "5.0 12.0 | 23.0 6.0",
    #"abcd, left, TextKit 2, selected"#: "5.0 12.0 | 23.0 6.0",
    #"ab/cd, natural, glyphs"#: "83.0 6.0 | 89.0 6.0 | 95.0 0.0 | 83.0 6.0 | 89.0 6.0 whole 5.0 90.0 hits 0 0.0 | 1 1.0",
    #"ab/cd, natural, TextKit 1, selected"#: "83.0 12.0 | 89.0 6.0",
    #"ab/cd, natural, TextKit 2, selected"#: "83.0 12.0 | 89.0 6.0",
    #"ab/cd, left, glyphs"#: "5.0 6.0 | 11.0 6.0 | 17.0 78.0 | 5.0 6.0 | 11.0 6.0 whole 5.0 90.0 hits 0 0.0 | 1 1.0",
    #"ab/cd, left, TextKit 1, selected"#: "5.0 12.0 | 11.0 6.0",
    #"ab/cd, left, TextKit 2, selected"#: "5.0 12.0 | 11.0 6.0",
    #"letters right to left, TextKit 1, selected lines"#: "83.0 95.0 / 5.0 95.0 / 5.0 95.0 | 89.0 95.0 / 5.0 95.0 / 5.0 89.0 | none / 5.0 89.0 / none",
    #"letters right to left, TextKit 2, selected lines"#: "5.0 95.0 / 5.0 95.0 / 83.0 95.0 | 5.0 95.0 / 5.0 95.0 / 83.0 89.0 | 5.0 83.0 / 83.0 89.0 / none",
    #"Hebrew right to left, TextKit 1, selected lines"#: "5.0 95.0 / 5.0 95.0 / 83.0 95.0 | 5.0 89.0 / 5.0 95.0 / 89.0 95.0 | none / 89.0 95.0 / none",
    #"Hebrew right to left, TextKit 2, selected lines"#: "5.0 95.0 / 5.0 95.0 / 83.0 95.0 | 5.0 89.0 / 5.0 95.0 / 89.0 95.0 | 5.0 83.0 / 89.0 95.0 / none",
    #"centered, TextKit 1, selected lines"#: "44.0 95.0 / 5.0 95.0 / 5.0 56.0 | 50.0 95.0 / 5.0 95.0 / 5.0 50.0 | 56.0 95.0 / 5.0 50.0 / none",
    #"centered, TextKit 2, selected lines"#: "44.0 95.0 / 5.0 95.0 / 5.0 56.0 | 50.0 95.0 / 5.0 95.0 / 5.0 50.0 | 56.0 95.0 / 5.0 50.0 / none",
    #"at the right, TextKit 1, selected lines"#: "83.0 95.0 / 5.0 95.0 / 5.0 95.0 | 89.0 95.0 / 5.0 95.0 / 5.0 89.0 | none / 5.0 89.0 / none",
    #"at the right, TextKit 2, selected lines"#: "83.0 95.0 / 5.0 95.0 / 5.0 95.0 | 89.0 95.0 / 5.0 95.0 / 5.0 89.0 | none / 5.0 89.0 / none",
    #"indented, TextKit 1, selected lines"#: "15.0 95.0 / 5.0 95.0 / 5.0 27.0 | 21.0 95.0 / 5.0 95.0 / 5.0 21.0 | 27.0 95.0 / 5.0 21.0 / none",
    #"indented, TextKit 2, selected lines"#: "15.0 95.0 / 5.0 95.0 / 5.0 27.0 | 21.0 95.0 / 5.0 95.0 / 5.0 21.0 | 27.0 95.0 / 5.0 21.0 / none",
    #"wrapped and centered, TextKit 1, selected lines"#: "8.0 95.0 / 5.0 77.0 / none | 14.0 95.0 / 5.0 71.0 / none | 20.0 32.0 / none / none",
    #"wrapped and centered, TextKit 2, selected lines"#: "8.0 95.0 / 5.0 77.0 / none | 14.0 95.0 / 5.0 71.0 / none | 20.0 32.0 / none / none",
    #"letters, TextKit 1, insertion points"#: "71.0 77.0 83.0 89.0 95.0",
    #"letters, TextKit 2, insertion points"#: "95.0 77.0 83.0 89.0 95.0",
    #"lines of letters, TextKit 1, insertion points"#: "83.0 89.0 95.0 83.0 89.0 95.0",
    #"lines of letters, TextKit 2, insertion points"#: "95.0 89.0 95.0 95.0 89.0 95.0",
    #"letters around Hebrew, TextKit 1, insertion points"#: "95.0 89.0 83.0 77.0 71.0 65.0 59.0 53.0 47.0 41.0",
    #"letters around Hebrew, TextKit 2, insertion points"#: "95.0 89.0 83.0 77.0 71.0 65.0 59.0 53.0 47.0 53.0",
    #"letters after Hebrew, TextKit 1, insertion points"#: "95.0 89.0 83.0 77.0 71.0 65.0 59.0",
    #"letters after Hebrew, TextKit 2, insertion points"#: "95.0 89.0 83.0 77.0 71.0 65.0 71.0",
    #"letters and spaces, TextKit 1, insertion points"#: "95.0 71.0 77.0 83.0 89.0 65.0 59.0 53.0 83.0 89.0 95.0",
    #"letters and spaces, TextKit 2, insertion points"#: "95.0 71.0 77.0 83.0 89.0 65.0 59.0 53.0 95.0 89.0 95.0",
    #"letters after Hebrew by the text, TextKit 1, insertion points"#: "41.0 35.0 29.0 23.0 17.0 11.0 5.0",
    #"letters after Hebrew by the text, TextKit 2, insertion points"#: "95.0 89.0 83.0 77.0 71.0 65.0 71.0",
    #"Hebrew after letters, TextKit 1, insertion points"#: "5.0 11.0 17.0 23.0 35.0 29.0 41.0",
    #"Hebrew after letters, TextKit 2, insertion points"#: "5.0 11.0 17.0 23.0 35.0 29.0 23.0",
    #"Hebrew turned left to right, TextKit 1, insertion points"#: "5.0 17.0 11.0 23.0",
    #"Hebrew turned left to right, TextKit 2, insertion points"#: "5.0 17.0 11.0 5.0",
    #"aa/, spaced before, last insertion points"#: "7.0 12.5 | 7.0 12.5 | 38.0 12.5",
    #"aa/, spaced lines, last insertion points"#: "7.0 12.5 | 7.0 12.5 | 18.0 12.5",
    #"aa/, spaced all, last insertion points"#: "7.0 12.5 | 7.0 12.5 | 48.0 12.5",
    #"aa/bb/, spaced before, last insertion points"#: "38.0 12.5 | 38.0 12.5 | 69.0 12.5",
    #"aa/bb/, spaced lines, last insertion points"#: "22.0 12.5 | 22.0 12.5 | 33.0 16.5",
    #"aa/bb/, spaced all, last insertion points"#: "52.0 12.5 | 52.0 12.5 | 93.0 16.5",
    #"aaaa bbbb cccc dddd/, spaced before, last insertion points"#: "18.0 12.5 | 18.0 12.5 | 49.0 12.5",
    #"aaaa bbbb cccc dddd/, spaced lines, last insertion points"#: "22.0 12.5 | 22.0 12.5 | 33.0 12.5",
    #"aaaa bbbb cccc dddd/, spaced all, last insertion points"#: "22.0 12.5 | 22.0 12.5 | 63.0 12.5",
    #"aa/aaaa bbbb cccc dddd/, spaced before, last insertion points"#: "49.0 12.5 | 49.0 12.5 | 80.0 12.5",
    #"aa/aaaa bbbb cccc dddd/, spaced lines, last insertion points"#: "37.0 12.5 | 37.0 12.5 | 48.0 16.5",
    #"aa/aaaa bbbb cccc dddd/, spaced all, last insertion points"#: "67.0 12.5 | 67.0 12.5 | 108.0 16.5",
    #"aa//bb, spaced before, last insertion points"#: "69.0 12.5 | 69.0 12.5 | 69.0 12.5",
    #"aa//bb, spaced lines, last insertion points"#: "37.0 12.5 | 37.0 12.5 | 37.0 12.5",
    #"aa//bb, spaced all, last insertion points"#: "97.0 12.5 | 97.0 12.5 | 97.0 12.5",
    #"//, spaced before, last insertion points"#: "7.0 12.5 | 38.0 12.5 | 69.0 12.5",
    #"//, spaced lines, last insertion points"#: "7.0 12.5 | 18.0 16.5 | 33.0 16.5",
    #"//, spaced all, last insertion points"#: "7.0 12.5 | 48.0 16.5 | 93.0 16.5",
]
