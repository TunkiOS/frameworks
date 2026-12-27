import CoreGraphics
import Foundation
import UIKit

// What the control characters of a text do, by themselves and by what the layout manager's delegate has them do, and the
// widths it gives them. What is expected is in `recorded`, written down from the system's UIKit on Mac Catalyst 27.0 by
// the same functions; this file passes against it as well as ours.

private let font = UIFont(name: "Menlo-Regular", size: 10) ?? UIFont.systemFont(ofSize: 10)

private final class Controls: NSObject, NSLayoutManagerDelegate {
    var action: NSLayoutManager.ControlCharacterAction?
    var box = CGRect(x: 0, y: 0, width: 20, height: 10)
    private(set) var asked: [String] = []

    func layoutManager(_ layoutManager: NSLayoutManager, shouldUse action: NSLayoutManager.ControlCharacterAction, forControlCharacterAt charIndex: Int) -> NSLayoutManager.ControlCharacterAction {
        note("\(charIndex) \(action.rawValue)")
        return self.action ?? action
    }

    func layoutManager(_ layoutManager: NSLayoutManager, boundingBoxForControlGlyphAt glyphIndex: Int, for textContainer: NSTextContainer, proposedLineFragment proposedRect: CGRect,
                       glyphPosition: CGPoint, characterIndex charIndex: Int) -> CGRect {
        note("box \(charIndex) \(half(proposedRect.minY)) \(half(proposedRect.width)) \(half(proposedRect.height)) at \(half(glyphPosition.x)) \(half(glyphPosition.y))")
        return box
    }

    private func note(_ line: String) { if !asked.contains(line) { asked.append(line) } }
}

private func half(_ value: CGFloat) -> String { String(Double((value * 2).rounded() / 2)) }

/// The lines, each with its container, its height and where its glyphs start, then the empty line at the end.
private func lines(_ text: String, _ delegate: Controls?, width: CGFloat = 200, heights: [CGFloat] = [500, 500], _ change: (NSMutableParagraphStyle) -> Void = { _ in }) -> String {
    let style = NSMutableParagraphStyle()
    change(style)
    let storage = NSTextStorage(attributedString: NSAttributedString(string: text, attributes: [.font: font, .paragraphStyle: style])), manager = NSLayoutManager()
    let containers = heights.map { NSTextContainer(size: CGSize(width: width, height: $0)) }
    containers.forEach(manager.addTextContainer)
    manager.delegate = delegate
    storage.addLayoutManager(manager)
    manager.ensureLayout(forCharacterRange: NSRange(location: 0, length: storage.length))
    var found: [String] = []
    for (number, container) in containers.enumerated() {
        let glyphs = manager.glyphRange(for: container)
        var at = glyphs.location
        while at < NSMaxRange(glyphs) {
            var line = NSRange()
            let rect = manager.lineFragmentRect(forGlyphAt: at, effectiveRange: &line), used = manager.lineFragmentUsedRect(forGlyphAt: at, effectiveRange: nil)
            guard line.length > 0 else { break }
            found.append("\(number): \(half(rect.minY)) \(half(rect.height)) \(half(used.width)) at "
                + (line.location..<NSMaxRange(line)).map { half(manager.location(forGlyphAt: $0).x) }.joined(separator: " "))
            at = NSMaxRange(line)
        }
    }
    let extra = manager.extraLineFragmentRect
    if extra.height > 0 { found.append("empty \(half(extra.minY))") }
    return found.joined(separator: " | ")
}

/// The characters of the lines of a hyphenated paragraph, each with the width its line uses.
private func hyphenatedLines(_ text: String, _ delegate: Controls, width: CGFloat) -> String {
    let style = NSMutableParagraphStyle()
    style.hyphenationFactor = 1
    let storage = NSTextStorage(attributedString: NSAttributedString(string: text, attributes: [.font: font, .paragraphStyle: style])), manager = NSLayoutManager()
    let container = NSTextContainer(size: CGSize(width: width, height: 500))
    manager.addTextContainer(container)
    manager.delegate = delegate
    storage.addLayoutManager(manager)
    let glyphs = manager.glyphRange(for: container)
    var found: [String] = [], at = glyphs.location
    while at < NSMaxRange(glyphs) {
        var line = NSRange()
        let used = manager.lineFragmentUsedRect(forGlyphAt: at, effectiveRange: &line), characters = manager.characterRange(forGlyphRange: line, actualGlyphRange: nil)
        guard line.length > 0 else { break }
        found.append("\(characters.location)+\(characters.length) \(half(used.width))")
        at = NSMaxRange(line)
    }
    return found.joined(separator: " | ")
}

private func compare(_ name: String, _ got: String) {
    check(recorded[name] == got, "\(name) is\n\(recorded[name] ?? "not recorded")\nand not\n\(got)")
}

func runControlCharacterTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: control characters, without Menlo") }
    for unit in [0x09, 0x0B, 0x0C, 0x85, 0x0D, 0x2028, 0x2029, 0x200B, 0x01, 0x7F, 0xAD, 0xFEFF] {
        guard let scalar = Unicode.Scalar(unit) else { continue }
        let delegate = Controls(), name = String(unit, radix: 16), text = "ab\(Character(scalar))cd ef"
        compare("\(name) alone", lines(text, nil))
        compare("\(name) asked", lines(text, delegate))
        compare("\(name) questions", delegate.asked.sorted().joined(separator: ", "))
    }
    compare("form feed in one container", lines("ab\u{0C}cd", nil, heights: [300]).components(separatedBy: " | ")[0])
    for indent in [0, 9, 20, 30] as [CGFloat] { compare("tabs after \(half(indent))", lines("ab\tcd\tef gh ij", nil, width: 110) { ($0.firstLineHeadIndent, $0.headIndent) = (indent, 12) }) }
    compare("form feed at the end", lines("ab\u{0C}", nil))
    compare("form feed in a text view's height", lines("ab\u{0C}cd", nil, heights: [1e7, 500]))
    let actions: [(String, NSLayoutManager.ControlCharacterAction)] = [
        ("nothing", []), ("no advance", .zeroAdvancement), ("white space", .whitespace), ("tab", .horizontalTab), ("line", .lineBreak), ("paragraph", .paragraphBreak), ("container", .containerBreak),
    ]
    for (name, action) in actions {
        let delegate = Controls()
        delegate.action = action
        compare("tab as \(name)", lines("ab\tcd ef", delegate))
        compare("break as \(name)", lines("ab\ncd ef", delegate) { ($0.paragraphSpacing, $0.firstLineHeadIndent) = (7, 9) })
        compare("last break as \(name)", lines("ab\n", delegate))
        compare("break of two as \(name)", lines("ab\r\ncd", delegate))
        compare("form feed as \(name)", lines("ab\u{0C}cd ef", delegate))
        compare("last form feed as \(name)", lines("ab\u{0C}", delegate))
    }
    let boxes: [(String, String, CGFloat, CGFloat)] = [("one", "ab\tcd ef", 20, 200), ("too wide", "ab\tcd ef", 180, 200), ("wrapped", "abc\tdef ghi", 20, 60), ("many", "\t\tab\tcd\t\nq", 20, 100)]
    for (name, text, box, width) in boxes {
        let delegate = Controls()
        (delegate.action, delegate.box) = (.whitespace, CGRect(x: 5, y: -8, width: box, height: 30))
        compare("widths, \(name)", lines(text, delegate, width: width))
        compare("widths, \(name), asked", delegate.asked.filter { $0.hasPrefix("box") }.sorted().joined(separator: ", "))
    }
    // Words are hyphenated beside white space that got its width after the lines before were hyphenated. A line is given by
    // its characters, since the system's hyphen is a glyph and this UIKit's is not.
    let hyphens = Controls()
    (hyphens.action, hyphens.box) = (.whitespace, CGRect(x: 0, y: 0, width: 6, height: 10))
    for (name, text) in [("one a line", "one\tcommunication two\trepresentation three"), ("on later lines", "international\tcommunication representation\trepresentatives organization international communication")] {
        compare("hyphens, \(name)", hyphenatedLines(text, hyphens, width: 100))
    }
}

private let recorded = [
    "9 alone": "0: 0.0 11.0 68.0 at 5.0 11.0 17.0 33.0 39.0 45.0 51.0 57.0",
    "9 asked": "0: 0.0 11.0 68.0 at 5.0 11.0 17.0 33.0 39.0 45.0 51.0 57.0",
    "9 questions": "2 4",
    "b alone": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "b asked": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "b questions": "2 8",
    "c alone": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 1: 0.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "c asked": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 1: 0.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "c questions": "2 40",
    "85 alone": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "85 asked": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "85 questions": "2 8",
    "d alone": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "d asked": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "d questions": "2 24",
    "2028 alone": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "2028 asked": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "2028 questions": "2 8",
    "2029 alone": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "2029 asked": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "2029 questions": "2 24",
    "200b alone": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "200b asked": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "200b questions": "2 1",
    "1 alone": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "1 asked": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "1 questions": "2 1",
    "7f alone": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "7f asked": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "7f questions": "2 1",
    "ad alone": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "ad asked": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "ad questions": "2 1",
    "feff alone": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "feff asked": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "feff questions": "2 1",
    "form feed in one container": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0",
    "tabs after 0.0": "0: 0.0 11.0 102.0 at 5.0 11.0 17.0 33.0 39.0 45.0 61.0 67.0 73.0 79.0 85.0 91.0 | 0: 11.0 11.0 22.0 at 17.0 23.0",
    "tabs after 9.0": "0: 0.0 11.0 93.0 at 14.0 20.0 26.0 33.0 39.0 45.0 61.0 67.0 73.0 79.0 85.0 91.0 | 0: 11.0 11.0 22.0 at 17.0 23.0",
    "tabs after 20.0": "0: 0.0 11.0 90.0 at 25.0 31.0 37.0 61.0 67.0 73.0 89.0 95.0 101.0 | 0: 11.0 11.0 40.0 at 17.0 23.0 29.0 35.0 41.0",
    "tabs after 30.0": "0: 0.0 11.0 80.0 at 35.0 41.0 47.0 61.0 67.0 73.0 89.0 95.0 101.0 | 0: 11.0 11.0 40.0 at 17.0 23.0 29.0 35.0 41.0",
    "form feed at the end": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | empty 0.0",
    "tab as nothing": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "break as nothing": "0: 0.0 11.0 52.0 at 14.0 20.0 26.0 26.0 32.0 38.0 44.0 50.0",
    "last break as nothing": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0",
    "break of two as nothing": "0: 0.0 11.0 34.0 at 5.0 11.0 17.0 17.0 17.0 23.0",
    "tab as no advance": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "break as no advance": "0: 0.0 11.0 52.0 at 14.0 20.0 26.0 26.0 32.0 38.0 44.0 50.0",
    "last break as no advance": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0",
    "break of two as no advance": "0: 0.0 11.0 34.0 at 5.0 11.0 17.0 17.0 17.0 23.0",
    "tab as white space": "0: 0.0 11.0 72.0 at 5.0 11.0 17.0 37.0 43.0 49.0 55.0 61.0",
    "break as white space": "0: 0.0 11.0 72.0 at 14.0 20.0 26.0 46.0 52.0 58.0 64.0 70.0",
    "last break as white space": "0: 0.0 11.0 42.0 at 5.0 11.0 17.0",
    "break of two as white space": "0: 0.0 11.0 74.0 at 5.0 11.0 17.0 37.0 57.0 63.0",
    "tab as tab": "0: 0.0 11.0 68.0 at 5.0 11.0 17.0 33.0 39.0 45.0 51.0 57.0",
    "break as tab": "0: 0.0 11.0 59.0 at 14.0 20.0 26.0 33.0 39.0 45.0 51.0 57.0",
    "last break as tab": "0: 0.0 11.0 38.0 at 5.0 11.0 17.0",
    "break of two as tab": "0: 0.0 11.0 78.0 at 5.0 11.0 17.0 33.0 61.0 67.0",
    "tab as line": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "break as line": "0: 0.0 11.0 22.0 at 14.0 20.0 26.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "last break as line": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | empty 11.0",
    "break of two as line": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 17.0 | 0: 11.0 11.0 22.0 at 5.0 11.0",
    "tab as paragraph": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "break as paragraph": "0: 0.0 11.0 52.0 at 14.0 20.0 26.0 26.0 32.0 38.0 44.0 50.0",
    "last break as paragraph": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0",
    "break of two as paragraph": "0: 0.0 11.0 34.0 at 5.0 11.0 17.0 17.0 17.0 23.0",
    "tab as container": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "break as container": "0: 0.0 11.0 22.0 at 14.0 20.0 26.0 | 1: 0.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "last break as container": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | empty 0.0",
    "break of two as container": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 17.0 | 1: 0.0 11.0 22.0 at 5.0 11.0",
    "widths, one": "0: 0.0 11.0 72.0 at 5.0 11.0 17.0 37.0 43.0 49.0 55.0 61.0",
    "widths, one, asked": "box 2 0.0 200.0 11.0 at 12.0 0.0",
    "widths, too wide": "0: 0.0 11.0 22.0 at 5.0 11.0 | 0: 11.0 11.0 190.0 at 5.0 | 0: 22.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "widths, too wide, asked": "box 2 0.0 200.0 11.0 at 12.0 0.0, box 2 11.0 200.0 11.0 at 0.0 11.0",
    "widths, wrapped": "0: 0.0 11.0 48.0 at 5.0 11.0 17.0 23.0 | 0: 11.0 11.0 52.0 at 5.0 11.0 17.0 23.0 29.0 35.0 41.0",
    "widths, wrapped, asked": "box 3 0.0 60.0 11.0 at 18.0 0.0",
    "widths, many": "0: 0.0 11.0 94.0 at 5.0 25.0 45.0 51.0 57.0 77.0 83.0 | 0: 11.0 11.0 56.0 at 5.0 25.0 45.0",
    "widths, many, asked": "box 0 0.0 100.0 11.0 at 0.0 0.0, box 1 0.0 100.0 11.0 at 20.0 0.0, box 4 0.0 100.0 11.0 at 52.0 0.0, box 7 0.0 100.0 11.0 at 84.0 0.0, box 7 11.0 100.0 11.0 at 0.0 11.0, box 8 11.0 100.0 11.0 at 20.0 11.0",
    "form feed in a text view's height": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 22.0 at 5.0 11.0",
    "form feed as nothing": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "last form feed as nothing": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0",
    "form feed as no advance": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "last form feed as no advance": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0",
    "form feed as white space": "0: 0.0 11.0 72.0 at 5.0 11.0 17.0 37.0 43.0 49.0 55.0 61.0",
    "last form feed as white space": "0: 0.0 11.0 42.0 at 5.0 11.0 17.0",
    "form feed as tab": "0: 0.0 11.0 68.0 at 5.0 11.0 17.0 33.0 39.0 45.0 51.0 57.0",
    "last form feed as tab": "0: 0.0 11.0 38.0 at 5.0 11.0 17.0",
    "form feed as line": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 0: 11.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "last form feed as line": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | empty 11.0",
    "form feed as paragraph": "0: 0.0 11.0 52.0 at 5.0 11.0 17.0 17.0 23.0 29.0 35.0 41.0",
    "last form feed as paragraph": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0",
    "form feed as container": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | 1: 0.0 11.0 40.0 at 5.0 11.0 17.0 23.0 29.0",
    "last form feed as container": "0: 0.0 11.0 22.0 at 5.0 11.0 17.0 | empty 0.0",
    "hyphens, one a line": "0+13 94.5 | 13+12 88.0 | 25+12 82.0 | 37+5 40.0",
    "hyphens, on later lines": "0+14 94.5 | 14+14 94.5 | 28+14 94.5 | 42+11 82.0 | 53+12 88.5 | 65+9 70.0 | 74+12 82.0 | 86+13 88.5",
]
