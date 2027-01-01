import UIKit

// A text view as text input: where the insertion point is and moves to, the character next to it, what is at a point, the rectangles
// of ranges, and the way paragraphs run, in text of both directions and with characters of several units, with either layout manager.
// Every value was recorded with UIKit on Mac Catalyst 27.0.

private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 2).rounded() / 2) }
private func box(_ rect: CGRect) -> String { rect.isNull ? "none" : "[\(number(rect.minX)) \(number(rect.minY)) \(number(rect.width)) \(number(rect.height))]" }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

@MainActor private func view(_ text: String, old: Bool, width: CGFloat = 160) -> UITextView {
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: width, height: 200))
    view.font = UIFont(name: "Helvetica", size: 20)
    view.text = text
    if old { _ = view.layoutManager }
    return view
}

private extension UITextView {
    func at(_ offset: Int) -> UITextPosition { position(from: beginningOfDocument, offset: offset)! }
    func place(_ position: UITextPosition?) -> String { position.map { "\(offset(from: beginningOfDocument, to: $0))" } ?? "none" }
    func span(_ range: UITextRange?) -> String { range.map { place($0.start) + "-" + place($0.end) } ?? "none" }
    func part(_ from: Int, _ to: Int) -> UITextRange { textRange(from: at(from), to: at(to))! }

    var carets: String { (0...textStorage.length).map { number(caretRect(for: at($0)).minX) + "/" + number(caretRect(for: at($0)).minY) }.joined(separator: " ") }
    func moves(_ directions: [UITextLayoutDirection]) -> String {
        (0...textStorage.length).map { offset in directions.map { place(position(from: at(offset), in: $0, offset: 1)) }.joined(separator: ",") }.joined(separator: " ")
    }
    func hits(_ points: [(CGFloat, CGFloat)]) -> String {
        points.map { place(closestPosition(to: CGPoint(x: $0.0, y: $0.1))) + ":" + span(characterRange(at: CGPoint(x: $0.0, y: $0.1))) }.joined(separator: " ")
    }
    func rects(_ from: Int, _ to: Int) -> String {
        box(firstRect(for: part(from, to))) + " " + selectionRects(for: part(from, to)).map { box($0.rect) + ($0.containsStart ? "s" : "") + ($0.containsEnd ? "e" : "") + ($0.writingDirection == .rightToLeft ? "<" : "") }.joined()
    }
}

@MainActor func runTextViewInputTests() {
    let three = "\u{5d0}\u{5d1}\u{5d2}"
    let texts = [
        ("letters", "Hello world, this is some text.\nSecond line!  ok"), ("both directions", "abc \(three) def \(three)\(three) ghi jkl mno"),
        ("a paragraph that runs right to left", "\(three) \(three)\(three) \(three) abc \(three) \(three)\(three)\n\(three)"),
        ("pictures", "a\u{1f468}\u{200d}\u{1f469}\u{200d}\u{1f467}b e\u{301}x ffi \u{1f1eb}\u{1f1f7}c d"), ("a break at the end", "abc\n"), ("nothing", ""),
    ]
    let points: [(CGFloat, CGFloat)] = [(5, 10), (30, 20), (60, 20), (100, 40), (159, 20), (40, 60), (20, 500)]
    for old in [false, true] {
        for ((name, text), (carets, moves, hits)) in zip(texts, !old ? [("5/7 19.5/7 30.5/7 35/7 39.5/7 50.5/7 56/7 70.5/7 81.5/7 88.5/7 93/7 104/7 109.5/7 115/7 120.5/7 131.5/7 136/7 146/7 5/31 9.5/31 19.5/31 25/31 35/31 46/31 63/31 74/31 79.5/31 85/31 96/31 106/31 111.5/31 117.5/31 5/55 18.5/55 29.5/55 39.5/55 50.5/55 61.5/55 73/55 78.5/55 83/55 87.5/55 98.5/55 109.5/55 115/55 120.5/55 126/55 137.5/55 147.5/55", "0,1,0,18 0,2,0,20 1,3,0,22 2,4,0,22 3,5,0,22 4,6,0,23 5,7,0,24 6,8,0,25 7,9,0,26 8,10,0,27 9,11,0,28 10,12,0,29 11,13,0,30 12,14,0,31 13,15,0,31 14,16,0,31 15,17,0,31 16,18,0,31 17,19,0,32 18,20,0,32 19,21,1,33 20,22,1,34 21,23,3,35 22,24,5,36 23,25,6,37 24,26,7,38 25,27,8,39 26,28,8,40 27,29,10,42 28,30,11,43 29,31,12,43 30,32,13,44 31,33,18,48 32,34,20,48 33,35,21,48 34,36,22,48 35,37,23,48 36,38,24,48 37,39,25,48 38,40,26,48 39,41,27,48 40,42,27,48 41,43,28,48 42,44,30,48 43,45,31,48 44,46,31,48 45,47,31,48 46,48,31,48 47,48,31,48", "0:none 2:1-2 6:5-6 28:27-28 18:17-18 35:34-35 48:47-48"), ("5/7 16/7 27/7 37/7 43/7 62.5/7 51.5/7 75.5/7 81/7 92/7 103.5/7 109/7 5/31 57.5/31 46.5/31 37.5/31 25/31 13.5/31 70.5/31 76/31 87/31 98/31 102.5/31 108/31 112.5/31 122.5/31 127/31 5/55 21.5/55 33/55 44/55", "0,1,0,12 0,2,0,17 1,3,0,16 2,4,0,15 3,5,0,14 4,6,0,13 5,7,0,14 6,8,0,19 7,9,0,19 8,10,0,20 9,11,0,22 10,12,0,23 11,13,0,27 12,14,5,30 13,15,4,30 14,16,3,29 15,17,2,28 16,18,1,28 17,19,7,30 18,20,7,30 19,21,9,30 20,22,10,30 21,23,10,30 22,24,11,30 23,25,12,30 24,26,12,30 25,27,12,30 26,28,12,30 27,29,16,30 28,30,15,30 29,30,14,30", "0:none 2:1-2 5:4-5 21:20-21 12:11-12 30:29-30 30:29-30"), ("155/7 142/7 131/7 122.5/7 116.5/7 104/7 92.5/7 84/7 71/7 60/7 51.5/7 46/7 33/7 21.5/7 13/7 155/31 134/31 145/31 123/31 117/31 104.5/31 93/31 84.5/31 79/31 66/31 55/31 46/31 33.5/31 22/31 13.5/31 155/55 142/55 131/55 122.5/55", "1,0,0,15 2,0,0,17 3,1,0,16 4,2,0,18 5,3,0,19 6,4,0,20 7,5,0,21 8,6,0,22 9,7,0,24 10,8,0,25 11,9,0,25 12,10,0,26 13,11,0,27 14,12,0,28 15,13,0,29 16,14,0,30 17,15,2,32 18,16,1,31 19,17,3,33 20,18,4,33 21,19,5,33 22,20,6,33 23,21,7,33 24,22,7,33 25,23,8,33 26,24,10,33 27,25,11,33 28,26,12,33 29,27,13,33 30,28,14,33 31,29,15,33 32,30,17,33 33,31,16,33 33,32,18,33", "15:14-15 12:11-12 9:8-9 20:19-20 0:none 33:32-33 33:32-33"), ("5/7 16/7 16/7 16/7 16/7 16/7 16/7 16/7 16/7 39/7 50/7 56/7 56/7 67/7 77/7 82.5/7 88/7 93/7 98/7 103.5/7 103.5/7 103.5/7 103.5/7 126.5/7 136.5/7 142/7 153.5/7", "0,1,0,26 0,9,0,26 1,9,0,26 1,9,0,26 1,9,0,26 1,9,0,26 1,9,0,26 1,9,0,26 1,9,0,26 1,10,0,26 9,11,0,26 10,13,0,26 11,13,0,26 11,14,0,26 13,15,0,26 14,16,0,26 15,17,0,26 16,18,0,26 17,19,0,26 18,23,0,26 19,23,0,26 19,23,0,26 19,23,0,26 19,24,0,26 23,25,0,26 24,26,0,26 25,26,0,26", "0:none 9:1-9 11:10-11 26:25-26 26:25-26 26:25-26 26:25-26"), ("5/7 16/7 27/7 37/7 5/31", "0,1,0,4 0,2,0,4 1,3,0,4 2,4,0,4 3,4,0,4", "0:none 2:1-2 3:2-3 4:3-4 3:2-3 4:3-4 4:3-4"), ("5/7", "0,0,0,0", "0:none 0:none 0:none 0:none 0:none 0:none 0:none")]
                                                         : [("5/7 19.5/7 30.5/7 35/7 39.5/7 50.5/7 56/7 70.5/7 81.5/7 88.5/7 93/7 104/7 109.5/7 115/7 120.5/7 131.5/7 136/7 146/7 5/31 9.5/31 19.5/31 25/31 35/31 46/31 63/31 74/31 79.5/31 85/31 96/31 106/31 111.5/31 117.5/31 5/55 18.5/55 29.5/55 39.5/55 50.5/55 61.5/55 73/55 78.5/55 83/55 87.5/55 98.5/55 109.5/55 115/55 120.5/55 126/55 137.5/55 147.5/55", "0,1,0,18 0,2,1,20 1,3,2,22 2,4,3,22 3,5,4,22 4,6,5,23 5,7,6,24 6,8,7,25 7,9,8,26 8,10,9,27 9,11,10,28 10,12,11,29 11,13,12,30 12,14,13,31 13,15,14,31 14,16,15,31 15,17,16,31 16,18,17,31 17,19,0,32 18,20,0,32 19,21,1,33 20,22,1,34 21,23,3,35 22,24,5,36 23,25,6,37 24,26,7,38 25,27,8,39 26,28,8,40 27,29,10,42 28,30,11,43 29,31,12,43 30,32,13,44 31,33,18,48 32,34,20,48 33,35,21,48 34,36,22,48 35,37,23,48 36,38,24,48 37,39,25,48 38,40,26,48 39,41,27,48 40,42,27,48 41,43,28,48 42,44,30,48 43,45,31,48 44,46,31,48 45,47,31,48 46,48,31,48 47,48,31,48", "0:none 2:1-2 6:5-6 28:27-28 18:17-18 35:34-35 48:47-48"), ("5/7 16/7 27/7 37/7 43/7 62.5/7 51.5/7 75.5/7 81/7 92/7 103.5/7 109/7 5/31 57.5/31 46.5/31 37.5/31 25/31 13.5/31 70.5/31 76/31 87/31 98/31 102.5/31 108/31 112.5/31 122.5/31 127/31 5/55 21.5/55 33/55 44/55", "0,1,0,12 0,2,1,17 1,3,2,16 2,4,3,15 3,5,4,14 4,6,5,13 5,7,6,14 6,8,7,19 7,9,8,19 8,10,9,20 9,11,10,22 10,12,11,23 11,13,0,27 12,14,5,30 13,15,4,30 14,16,3,29 15,17,2,28 16,18,1,28 17,19,7,30 18,20,7,30 19,21,9,30 20,22,10,30 21,23,10,30 22,24,11,30 23,25,12,30 24,26,12,30 25,27,12,30 26,28,12,30 27,29,16,30 28,30,15,30 29,30,14,30", "0:none 2:1-2 5:4-5 21:20-21 12:11-12 30:29-30 30:29-30"), ("147/7 134/7 123/7 114/7 108.5/7 96/7 84.5/7 76/7 63/7 52/7 43.5/7 37.5/7 25/7 13.5/7 5/7 146.5/31 125.5/31 136.5/31 114/31 108.5/31 96/31 84.5/31 76/31 70.5/31 57.5/31 46.5/31 37.5/31 25/31 13.5/31 5/31 37.5/55 25/55 13.5/55 5/55", "1,0,0,15 2,0,1,17 3,1,2,16 4,2,3,18 5,3,4,19 6,4,5,20 7,5,6,21 8,6,7,22 9,7,8,24 10,8,9,24 11,9,10,25 12,10,11,26 13,11,12,27 14,12,13,28 15,13,14,29 16,14,0,30 17,15,2,30 18,16,1,30 19,17,3,30 20,18,4,30 21,19,5,30 22,20,6,30 23,21,7,30 24,22,7,30 25,23,8,30 26,24,10,30 27,25,11,30 28,26,12,31 29,27,13,32 30,28,14,33 31,29,26,33 32,30,27,33 33,31,28,33 33,32,29,33", "14:13-14 12:11-12 8:7-8 20:19-20 0:none 30:29-30 33:32-33"), ("5/7 16/7 39/7 39/7 39/7 39/7 39/7 39/7 39/7 39/7 50/7 56/7 67/7 67/7 77/7 82.5/7 88/7 93/7 98/7 103.5/7 126.5/7 126.5/7 126.5/7 126.5/7 136.5/7 142/7 153.5/7", "0,1,0,26 0,9,1,26 1,9,9,26 1,9,9,26 1,9,9,26 1,9,9,26 1,9,9,26 1,9,9,26 1,9,9,26 1,10,9,26 9,11,10,26 10,13,11,26 11,13,13,26 11,14,13,26 13,15,14,26 14,16,15,26 15,17,16,26 16,18,17,26 17,19,18,26 18,23,19,26 19,23,23,26 19,23,23,26 19,23,23,26 19,24,23,26 23,25,24,26 24,26,25,26 25,26,26,26", "0:none 9:1-9 11:10-11 26:25-26 26:25-26 26:25-26 26:25-26"), ("5/7 16/7 27/7 37/7 5/31", "0,1,0,4 0,2,1,4 1,3,2,4 2,4,3,4 3,4,0,4", "0:none 2:1-2 3:2-3 4:3-4 3:2-3 4:3-4 4:3-4"), ("5/7", "0,0,0,0", "0:none 0:none 0:none 0:none 0:none 0:none 0:none")]) {
            let view = view(text, old: old), which = "\(name) with TextKit \(old ? 1 : 2)"
            expect("the insertion points of \(which)", view.carets, carets)
            expect("moving left, right, up and down in \(which)", view.moves([.left, .right, .up, .down]), moves)
            expect("what is at points of \(which)", view.hits(points), hits)
        }
    }
    for ((name, text), (none, first, all, middle, end)) in zip(texts, [("[5 8 0 24] [5 8 0 24]se", "[5 7 14.5 25.5] [5 7 14.5 25.5]se", "[5 7 150 25] [5 7 150 25]s[5 32 150 24][5 56 142.5 24.5]e", "[35 7 120 25] [35 7 120 25]s[5 32 14.5 24.5]e", "[147.5 56 0 24] [147.5 56 0 24]se"), ("[5 8 0 24] [5 8 0 24]se", "[5 7 11 25.5] [5 7 11 25.5]se", "[5 7 150 25] [5 7 150 25]s[5 32 150 24][5 56 39 24.5]e", "[37 7 118 25] [37 7 118 25]s[5 32 82 24.5]e", "[44 56 0 24] [44 56 0 24]se"), ("[155 8 0 24] [155 8 0 24]se<", "[142 7 13 25.5] [142 7 13 25.5]se<", "[5 7 150 25] [5 7 150 25]s<[5 32 8.5 24]<[13.5 32 141.5 24]<[122.5 56 32.5 24.5]e<", "[5 7 117.5 25] [5 7 117.5 25]s<[104.5 32 50.5 24.5]e<", "[122.5 56 0 24] [122.5 56 0 24]se<"), ("[5 8 0 24] [5 8 0 24]se", "[5 7 11 25.5] [5 7 11 25.5]se", "[5 7 148.5 25.5] [5 7 148.5 25.5]se", "[16 7 87.5 25.5] [16 7 87.5 25.5]se", "[153.5 8 0 24] [153.5 8 0 24]se"), ("[5 8 0 24] [5 8 0 24]se", "[5 7 11 25.5] [5 7 11 25.5]se", "[5 7 150 25.5] [5 7 150 25.5]se", "[37 7 118 25.5] [37 7 118 25.5]se", "[5 32 0 24] [5 32 0 24]se")]) {
        let length = text.utf16.count, view = view(text, old: false)
        expect("the rectangles of an empty range of \(name)", view.rects(0, 0), none)
        expect("of a character of \(name)", view.rects(0, 1), first)
        expect("of all \(name)", view.rects(0, length), all)
        expect("of a part of \(name)", view.rects(min(3, length), min(20, length)), middle)
        expect("of the end of \(name)", view.rects(length, length), end)
    }
    expect("the rectangles of whole lines with TextKit 1", view(texts[0].1, old: true).rects(0, texts[0].1.utf16.count), "[5 7 150 49] [5 7 150 49][5 56 142.5 24.5][5.5 7 0 25.5]s[148.5 55 0 25.5]e")
    expect("of an empty range with TextKit 1", view(texts[0].1, old: true).rects(0, 0), "[5 8 0 24] [5 8 0 24]")
    // The unit next to a place, one even of a character that has more.
    let pictures = view(texts[3].1, old: false)
    expect("the units next to places", [0, 1, 2, 3, 26].map { offset in
        ([.left, .right, .up, .down] as [UITextLayoutDirection]).map { pictures.span(pictures.characterRange(byExtending: pictures.at(offset), in: $0)) }.joined(separator: ",")
    }.joined(separator: " "), "0-0,0-1,0-1,0-1 0-1,1-2,1-2,1-2 1-2,2-3,2-3,2-3 2-3,3-4,3-4,3-4 25-26,26-26,26-26,26-26")
    // The way paragraphs run is their style's.
    let lines = view("ab\ncd\nef", old: false)
    func style(_ view: UITextView) -> String {
        (0..<view.textStorage.length).map { (view.textStorage.attribute(NSAttributedString.Key("NSParagraphStyle"), at: $0, effectiveRange: nil) as? NSParagraphStyle).map { "\($0.baseWritingDirection.rawValue)" } ?? "none" }.joined(separator: " ")
    }
    expect("the direction at first", "\(lines.baseWritingDirection(for: lines.at(0), in: .forward).rawValue) \(style(lines))", "-1 none none none none none none none none")
    lines.setBaseWritingDirection(.rightToLeft, for: lines.part(1, 4))
    expect("the styles of two paragraphs turned", style(lines), "1 1 1 1 1 1 none none")
    lines.setBaseWritingDirection(.leftToRight, for: lines.part(0, 8))
    expect("and of all turned back", "\(lines.baseWritingDirection(for: lines.at(4), in: .forward).rawValue) \(style(lines))", "0 0 0 0 0 0 0 0 0")
    let empty = view("", old: false)
    empty.setBaseWritingDirection(.rightToLeft, for: empty.part(0, 0))
    expect("the direction of no text", "\(empty.baseWritingDirection(for: empty.at(0), in: .forward).rawValue)", "1")
}
