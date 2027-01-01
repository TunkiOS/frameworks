import UIKit

// What a layout manager answers about glyphs, lines and places in text of both directions, marks and pictures of several characters.
// Every value was recorded with UIKit on Mac Catalyst 27.0.

private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 100).rounded() / 100) }
private func box(_ rect: CGRect) -> String { "[\(number(rect.minX)) \(number(rect.minY)) \(number(rect.width)) \(number(rect.height))]" }
private func span(_ range: NSRange) -> String { "\(range.location)+\(range.length)" }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }
/// A place in memory as the numbers the framework's header has it hold, signed or not.
private func typed<T>(_ memory: UnsafeMutableRawPointer, _ type: T.Type = T.self) -> UnsafeMutablePointer<T> { memory.assumingMemoryBound(to: type) }

private final class Laid {
    let storage: NSTextStorage, manager = NSLayoutManager(), container = NSTextContainer(size: CGSize(width: 150, height: 1000))
    init(_ string: String) {
        storage = NSTextStorage(string: string, attributes: [.font: UIFont(name: "Helvetica", size: 20)!])
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)
    }

    /// For each character its glyph's kind, whether it is shown, and the run of glyphs it stands evenly in.
    var glyphs: String {
        (0..<storage.length).map { index in
            let place = NSNumber(value: index)
            let outside = manager.drawsOutsideLineFragment(forGlyphAt: numericCast(place.intValue)) ? "!" : ""
            return "\(manager.propertyForGlyph(at: numericCast(index)).rawValue)\(manager.notShownAttribute(forGlyphAt: numericCast(index)) ? "-" : "")\(outside)"
        }.joined(separator: " ")
    }
    var runs: String { (0..<storage.length).map { span(manager.range(ofNominallySpacedGlyphsContaining: numericCast($0))) }.joined(separator: " ") }

    /// The glyphs of characters, the characters of glyphs, and the boxes around them.
    func part(_ location: Int, _ length: Int) -> String {
        let range = NSRange(location: location, length: length)
        var characters = NSRange(), boxes: [String] = []
        let glyphs = manager.glyphRange(forCharacterRange: range, actualCharacterRange: &characters)
        manager.enumerateEnclosingRects(forGlyphRange: glyphs, withinSelectedGlyphRange: NSRange(location: NSNotFound, length: 0), in: container) { rect, _ in boxes.append(box(rect)) }
        return "\(span(glyphs)) \(span(characters)) \(span(manager.characterRange(forGlyphRange: range, actualGlyphRange: nil))) \(box(manager.boundingRect(forGlyphRange: glyphs, in: container))) \(boxes.joined())"
    }

    /// What is at a point, and in a box that starts there.
    func hit(_ x: CGFloat, _ y: CGFloat) -> String {
        var through: CGFloat = 0, between: CGFloat = 0
        let point = CGPoint(x: x, y: y)
        let glyph = manager.glyphIndex(for: point, in: container, fractionOfDistanceThroughGlyph: &through)
        let character = manager.characterIndex(for: point, in: container, fractionOfDistanceBetweenInsertionPoints: &between)
        return "\(glyph) \(number(through)) \(character) \(number(between)) " + span(manager.glyphRange(forBoundingRect: CGRect(x: x, y: y, width: 30, height: 20), in: container))
    }

    /// The places for the insertion point on the line of a character.
    func insertions(_ at: Int, others: Bool, shown: Bool) -> String {
        var places = [CGFloat](repeating: -1, count: 100), indexes = [Int](repeating: -1, count: 100)
        let count = places.withUnsafeMutableBufferPointer { places in
            indexes.withUnsafeMutableBytes { indexes in
                Int(manager.getLineFragmentInsertionPoints(forCharacterAt: numericCast(at), alternatePositions: others, inDisplayOrder: shown, positions: places.baseAddress!,
                                                           characterIndexes: typed(indexes.baseAddress!)))
            }
        }
        return (0..<count).map { "\(indexes[$0]):\(number(places[$0]))" }.joined(separator: " ")
    }
}

func runGlyphQuestionTests() {
    let three = "\u{5d0}\u{5d1}\u{5d2}"
    let texts = [
        ("plain", "Hello world, this is some text\nSecond line\n\nLast"), ("mixed", "abc \(three) def \(three)\(three) ghi jkl mno"),
        ("turned", "\(three) \(three)\(three) \(three) abc \(three) \(three)\(three)\n\(three)"),
        ("pictures", "a\u{1f468}\u{200d}\u{1f469}\u{200d}\u{1f467}b e\u{301}x ffi \u{1f1eb}\u{1f1f7}c"), ("break", "abc\n"),
    ].map { ($0.0, Laid($0.1)) }
    for ((name, laid), (glyphs, runs)) in zip(texts, [("0 0 0 0 0 4 0 0 0 0 0 0 4 0 0 0 0 4 0 0 4 0 0 0 0 4 0 0 0 0 2- 0 0 0 0 0 0 4 0 0 0 0 2- 2- 0 0 0 0", "0+13 0+13 0+13 0+13 0+13 0+13 0+13 0+13 0+13 0+13 0+13 0+13 0+13 13+13 13+13 13+13 13+13 13+13 13+13 13+13 13+13 13+13 13+13 13+13 13+13 13+13 26+4 26+4 26+4 26+4 30+1 31+11 31+11 31+11 31+11 31+11 31+11 31+11 31+11 31+11 31+11 31+11 42+1 43+1 44+4 44+4 44+4 44+4"), ("0! 0! 0! 4! 0! 0! 0! 4! 0! 0! 0! 4! 0! 0! 0! 0! 0! 0! 4! 0! 0! 0! 4! 0! 0! 0! 4! 0! 0! 0!", "0+4 0+4 0+4 0+4 4+1 5+1 6+1 7+4 7+4 7+4 7+4 11+1 12+1 13+1 14+1 15+1 16+1 17+1 18+8 18+8 18+8 18+8 18+8 18+8 18+8 18+8 26+1 27+3 27+3 27+3"), ("0! 0! 0! 4! 0! 0! 0! 0! 0! 0! 4! 0! 0! 0! 4! 0! 0! 0! 4! 0! 0! 0! 4! 0! 0! 0! 0! 0! 0! 2- 0! 0! 0!", "0+1 1+1 2+1 3+1 4+1 5+1 6+1 7+1 8+1 9+1 10+1 11+1 12+1 13+1 14+1 15+3 15+3 15+3 18+1 19+1 20+1 21+1 22+1 23+1 24+1 25+1 26+1 27+1 28+1 29+1 30+1 31+1 32+1"), ("0 0 1- 1- 1- 1- 1- 1- 1- 0 4 0 1- 0 4 0 0 1- 4 0 1- 1- 1- 0", "0+1 1+1 2+1 3+1 4+1 5+1 6+1 7+1 8+1 9+3 9+3 9+3 12+1 13+4 13+4 13+4 13+4 17+1 18+1 19+1 20+1 21+1 22+1 23+1"), ("0 0 0 2-", "0+3 0+3 0+3 3+1")]) {
        expect("the glyphs of \(name) text", laid.glyphs, glyphs)
        expect("the runs of \(name) text", laid.runs, runs)
    }
    let parts: [[(Int, Int, String)]] = [
        [(0, 0, "0+0 0+0 0+0 [5 0 0 24] [5 0 0 24]"), (3, 6, "3+6 3+6 3+6 [35.01 0 53.35 24] [35.01 0 53.35 24]"), (48, 0, "48+0 48+0 48+0 [42.8 120 0 24] [42.8 120 0 24]"), (47, 1, "47+1 47+1 47+1 [37.25 120 5.56 24] [37.25 120 5.56 24]")], [(0, 1, "0+1 0+1 0+1 [-14.01 -3.43 47.93 32.05] [5 0 11.12 24]"), (2, 3, "2+3 2+3 2+3 [8.23 -4.25 87.2 37.99] [27.25 0 15.56 24][62.61 0 12.9 24]"), (4, 12, "4+12 4+12 4+12 [3.46 -4.25 141.54 61.99] [42.8 0 102.2 24][24.8 24 45.61 24]")], [(0, 0, "0+0 0+0 0+0 [108.67 0 0 24] [108.67 0 0 24]"), (1, 1, "1+1 1+1 1+1 [63.16 -4.25 54.17 37.99] [84.51 0 11.26 24]"), (2, 3, "2+3 2+3 2+3 [36.16 -4.25 72.63 37.99] [57.51 0 27 24]"), (14, 6, "14+6 14+6 14+6 [3.46 19.75 100.97 37.99] [24.8 24 56.26 24]")],
        [(0, 1, "0+1 0+1 0+1 [5 0 11.12 29] [5 0 11.12 29]"), (2, 3, "1+8 1+8 1+8 [16.12 0 23 29] [16.12 0 23 29]"), (3, 0, "9+0 9+0 3+0 [39.12 0 0 29] [39.12 0 0 29]"), (4, 12, "1+15 1+15 1+15 [16.12 0 71.92 29] [16.12 0 71.92 29]")], [(0, 4, "0+4 0+4 0+4 [0 0 145 48] [5 0 140 24]"), (3, 1, "3+1 3+1 3+1 [0 0 145 48] [37.25 0 107.75 24]"), (4, 0, "4+0 4+0 4+0 [5 24 0 24] [5 24 0 24]")],
    ]
    for ((name, laid), parts) in zip(texts, parts) { for (location, length, wanted) in parts { expect("\(length) from \(location) of \(name) text", laid.part(location, length), wanted) } }
    let hits: [[String]] = [["0 0 0 0 0+13", "1 0.95 1 0.95 0+26", "6 0.27 6 0.27 0+26", "25 1 25 1 0+0", "47 1 47 1 0+0"], ["0 0 0 0 0+12", "2 0.28 2 0.28 0+27", "5 0.23 5 0.23 0+27", "26 1 26 1 0+0", "29 1 29 1 0+0"], ["0 0 0 0 0+11", "7 0.6 7 0.6 0+23", "4 0.81 4 0.81 0+23", "11 0 11 0 0+0", "32 1 32 1 0+0"], ["0 0 0 0 0+24", "1 0.6 1 0.6 0+24", "11 0.38 11 0.38 0+24", "23 1 23 1 0+0", "23 1 23 1 0+0"], ["0 0 0 0 0+4", "2 0.28 2 0.28 0+4", "3 1 3 1 0+4", "3 1 3 1 0+0", "3 1 3 1 0+0"]]
    for ((name, laid), hits) in zip(texts, hits) {
        for ((x, y), wanted) in zip([(-5, -5), (30, 10), (60, 12), (170, 40), (20, 500)] as [(CGFloat, CGFloat)], hits) { expect("what is at \(number(x)), \(number(y)) in \(name) text", laid.hit(x, y), wanted) }
    }
    for ((name, laid), (plain, others, shown)) in zip(texts, [("0:5 1:19.44 2:30.57 3:35.01 4:39.45 5:50.58 6:56.13 7:70.58 8:81.7 9:88.36 10:92.8 11:103.93 12:109.48 13:115.04", "", "0:5 1:19.44 2:30.57 3:35.01 4:39.45 5:50.58 6:56.13 7:70.58 8:81.7 9:88.36 10:92.8 11:103.93 12:109.48 13:115.04"), ("0:5 1:16.12 2:27.25 3:37.25 4:42.8 5:62.61 6:51.35 7:75.51 8:81.06 9:92.19 10:103.31 11:108.87 12:114.42", "4:75.51 7:42.8", "0:5 1:16.12 2:27.25 3:37.25 4:42.8 6:51.35 5:62.61 7:75.51 8:81.06 9:92.19 10:103.31 11:108.87 12:114.42"), ("0:108.67 1:95.77 2:84.51 3:75.97 4:70.41 5:57.51 6:46.25 7:37.71 8:24.8 9:13.54 10:5 11:5", "", "11:5 10:5 9:13.54 8:24.8 7:37.71 6:46.25 5:57.51 4:70.41 3:75.97 2:84.51 1:95.77 0:108.67"), ("0:5 1:16.12 9:39.12 10:50.25 11:55.8 13:66.93 14:76.93 15:82.48 16:88.04 17:93.04 18:98.04 19:103.6 23:126.6 24:136.6", "", "0:5 1:16.12 9:39.12 10:50.25 11:55.8 13:66.93 14:76.93 15:82.48 16:88.04 17:93.04 18:98.04 19:103.6 23:126.6 24:136.6"), ("0:5 1:16.12 2:27.25 3:37.25", "", "0:5 1:16.12 2:27.25 3:37.25")]) {
        expect("the insertion points of \(name) text", laid.insertions(0, others: false, shown: false), plain)
        expect("their other places in \(name) text", laid.insertions(0, others: true, shown: false), others)
        expect("the insertion points of \(name) text as shown", laid.insertions(0, others: false, shown: true), shown)
    }
}
