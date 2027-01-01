import UIKit

// Lines of text raised or lowered by a baseline offset, lines of a vertical container in TextKit 2, and the empty line after a last
// break. Every value was recorded with UIKit on Mac Catalyst 27.0.

private let baselineOffset = NSAttributedString.Key("NSBaselineOffset"), verticalForms = NSAttributedString.Key("CTVerticalForms")

private final class TurnedContainer: NSTextContainer {
    var turned = true
    override var layoutOrientation: NSLayoutManager.TextLayoutOrientation { turned ? .vertical : .horizontal }
}

private func text(_ string: String, _ name: String = "Menlo-Regular", _ size: CGFloat = 20, _ added: [NSAttributedString.Key: Any] = [:],
                  _ change: (NSMutableParagraphStyle) -> Void = { _ in }) -> NSAttributedString {
    let style = NSMutableParagraphStyle()
    change(style)
    return NSAttributedString(string: string, attributes: [.font: UIFont(name: name, size: size) ?? UIFont.systemFont(ofSize: size), .paragraphStyle: style].merging(added) { $1 })
}
private func joined(_ parts: NSAttributedString...) -> NSAttributedString {
    let result = NSMutableAttributedString()
    parts.forEach(result.append)
    return result
}
private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 100).rounded() / 100) }
private func box(_ rect: CGRect) -> String { "[\(number(rect.minX)) \(number(rect.minY)) \(number(rect.width)) \(number(rect.height))]" }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

/// The heights of TextKit 1's lines with their glyphs' baselines, and the empty line's.
private func old(_ string: NSAttributedString, turned: Bool = false) -> String {
    let storage = NSTextStorage(attributedString: string), manager = NSLayoutManager(), container = TurnedContainer(size: CGSize(width: 300, height: 0))
    container.turned = turned
    manager.addTextContainer(container)
    storage.addLayoutManager(manager)
    var lines: [String] = []
    manager.enumerateLineFragments(forGlyphRange: manager.glyphRange(for: container)) { rect, _, _, range, _ in
        lines.append(number(rect.height) + ":" + (range.location..<NSMaxRange(range)).map { number(manager.location(forGlyphAt: numericCast($0)).y) }.joined(separator: ","))
    }
    if manager.extraLineFragmentRect.height > 0 { lines.append("empty " + box(manager.extraLineFragmentRect)) }
    return lines.joined(separator: " ")
}

/// TextKit 2's lines with their baselines.
private func new(_ string: NSAttributedString, turned: Bool = false, width: CGFloat = 300) -> String {
    let content = NSTextContentStorage(), manager = NSTextLayoutManager(), container = TurnedContainer(size: CGSize(width: width, height: 0))
    container.turned = turned
    content.addTextLayoutManager(manager)
    manager.textContainer = container
    content.attributedString = string
    var lines: [String] = []
    manager.enumerateTextLayoutFragments(from: nil, options: [.ensuresLayout]) { fragment in
        lines.append(box(fragment.layoutFragmentFrame) + fragment.textLineFragments.map { " " + box($0.typographicBounds) + " at " + number($0.glyphOrigin.y) }.joined())
        return true
    }
    return lines.joined(separator: " | ")
}

/// The rows ink is on in two halves of a picture 60 points wide.
private func ink(_ draw: () -> Void) -> String {
    guard let bitmap = CGContext(data: nil, width: 60, height: 80, bitsPerComponent: 8, bytesPerRow: 60, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0) else { return "none" }
    bitmap.setFillColor(gray: 1, alpha: 1)
    bitmap.fill(CGRect(x: 0, y: 0, width: 60, height: 80))
    bitmap.translateBy(x: 0, y: 80)
    bitmap.scaleBy(x: 1, y: -1)
    UIGraphicsPushContext(bitmap)
    draw()
    UIGraphicsPopContext()
    guard let bytes = bitmap.data?.assumingMemoryBound(to: UInt8.self) else { return "none" }
    return [0..<17, 17..<60].map { columns in
        let rows = (0..<80).filter { row in columns.contains { bytes[row * 60 + $0] < 128 } }
        return "\(rows.first ?? -1)-\(rows.last ?? -1)"
    }.joined(separator: " ")
}

@MainActor func runRaisedLineTests() {
    func raised(_ string: String, by offset: Double, _ name: String = "Menlo-Regular", _ size: CGFloat = 20) -> NSAttributedString { text(string, name, size, [baselineOffset: offset]) }
    for turned in [false, true] {
        let way = turned ? " in a vertical line" : ""
        func both(_ string: NSAttributedString) -> String { old(string, turned: turned) + " / " + new(string, turned: turned) }
        func mixed(_ offset: Double, _ name: String = "Menlo-Regular") -> NSAttributedString { joined(text("a", name), raised("b", by: offset, name)) }
        let wanted = !turned ? ["29:24,19 / [5 0 24.08 29] [0 0 24.08 29] at 24", "26.5:21.5,19 / [5 0 24.08 26.5] [0 0 24.08 26.5] at 21.5", "36:31,19 / [5 0 24.08 36] [0 0 24.08 36] at 31", "29:19,24 / [5 0 24.08 29] [0 0 24.08 29] at 19", "27.85:23,18 / [5 0 18.88 27.85] [0 0 18.88 27.85] at 23", "35:23,18 / [5 0 24.42 35] [0 0 24.42 35] at 23", "35:18,23 / [5 0 24.42 35] [0 0 24.42 35] at 18", "29:19,19 / [5 0 24.08 24] [0 0 24.08 24] at 24", "26:9,21 / [5 0 18.06 26] [0 0 18.06 26] at 21", "25:19,23 / [5 0 18.06 25] [0 0 18.06 25] at 19", "24:19,19 24:19 / [5 0 12.04 24] [0 0 12.04 24] at 19 | [5 24 12.04 24] [0 0 12.04 24] at 19", "29:24,19,24 empty [0 29 300 24] / [5 0 24.08 53] [0 0 24.08 29] at 24 [0 29 0 24] at 24"]
            : ["31:19,14 / [5 0 24.08 29] [0 0 24.08 29] at 17", "31:19,16.5 / [5 0 24.08 26.5] [0 0 24.08 26.5] at 14.5", "36:24,12 / [5 0 24.08 36] [0 0 24.08 36] at 24", "36:19,24 / [5 0 24.08 29] [0 0 24.08 29] at 12", "29.85:18,13 / [5 0 18.88 27.85] [0 0 18.88 27.85] at 16", "25:15,10 / [5 0 24.42 35] [0 0 24.42 35] at 15", "25:10,15 / [5 0 24.42 35] [0 0 24.42 35] at 10", "26:14,14 / [5 0 24.08 24] [0 0 24.08 24] at 17", "34:6,22 / [5 0 18.06 29] [0 0 18.06 29] at 17", "31:19,19 / [5 0 18.06 24] [0 0 18.06 24] at 12", "31:19,12 31:19 / [5 0 12.04 24] [0 0 12.04 24] at 12 | [5 24 12.04 24] [0 0 12.04 24] at 12", "31:19,14,12 empty [0 31 300 24] / [5 0 24.08 53] [0 0 24.08 29] at 17 [0 29 0 24] at 17"]
        expect("a raised letter" + way, both(mixed(5)), wanted[0])
        expect("one raised by half points" + way, both(mixed(2.5)), wanted[1])
        expect("one raised further" + way, both(mixed(12)), wanted[2])
        expect("a lowered letter" + way, both(mixed(-5)), wanted[3])
        expect("Times New Roman" + way, both(mixed(5, "TimesNewRomanPSMT")), wanted[4])
        expect("Hiragino Sans" + way, both(mixed(5, "HiraginoSans-W3")), wanted[5])
        expect("Hiragino Sans lowered" + way, both(mixed(-5, "HiraginoSans-W3")), wanted[6])
        expect("a line raised whole" + way, both(raised("ab", by: 5)), wanted[7])
        expect("a small letter raised" + way, both(joined(raised("a", by: 12, "Menlo-Regular", 10), text("b"))), wanted[8])
        expect("a small one lowered" + way, both(joined(text("a"), raised("b", by: -4, "Menlo-Regular", 10))), wanted[9])
        expect("a raised break" + way, both(joined(text("a"), raised("\n", by: 5), text("b"))), wanted[10])
        expect("a raised end" + way, both(joined(text("a"), raised(" \n", by: 5))), wanted[11])
    }
    // Drawn strings, labels and text views.
    func measured(_ string: NSAttributedString) -> String {
        let room = CGSize(width: 500, height: 500), label = UILabel(), view = UITextView()
        label.attributedText = string
        view.attributedText = string
        return [box(string.boundingRect(with: room, options: [.usesLineFragmentOrigin], context: nil)), box(string.boundingRect(with: room, options: [], context: nil)),
                box(string.boundingRect(with: room, options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)), number(label.sizeThatFits(room).height),
                number(view.sizeThatFits(room).height), ink { string.draw(at: CGPoint(x: 5, y: 10)) }].joined(separator: " ")
    }
    expect("a drawn string with a raised letter", measured(joined(text("x"), raised("x", by: 5))), "[0 0 24.08 29] [0 -5 24.08 29] [0 0 24.08 29] 29 45 23-33 18-28")
    expect("with a lowered one", measured(joined(text("x"), raised("x", by: -5))), "[0 0 24.08 29] [0 -10 24.08 29] [0 0 24.08 29] 29 45 18-28 23-33")
    expect("one raised whole", measured(raised("xx", by: 5)), "[0 0 24.08 29] [0 -5 24.08 29] [0 0 24.08 24] 29 40 18-28 18-28")
    expect("one lowered whole", measured(raised("xx", by: -5)), "[0 0 24.08 29] [0 -10 24.08 29] [0 0 24.08 29] 29 45 23-33 23-33")
    expect("one with a raised small letter", measured(joined(text("x"), raised("x", by: 8, "Menlo-Regular", 10))), "[0 0 18.06 24] [0 -5 18.06 24] [0 0 18.06 24] 24 40 18-28 15-20")
    expect("one with a second line raised", measured(joined(text("x\n"), raised("x", by: 5))), "[0 0 12.04 53] [0 -5 12.04 24] [0 0 12.04 48] 24 64 18-52 -1--1")
}

@MainActor func runModernVerticalTextTests() {
    for (name, size, wanted) in [("Menlo-Regular", 11, "[5 0 13.25 13] [0 0 13.25 13] at 6"), ("Menlo-Regular", 20, "[5 0 24.08 24] [0 0 24.08 24] at 12"), ("Helvetica", 13, "[5 0 14.46 16] [0 0 14.46 16] at 8"), ("TimesNewRomanPSMT", 20, "[5 0 18.88 22.85] [0 0 18.88 22.85] at 11"), ("Georgia", 17, "[5 0 18.09 20] [0 0 18.09 20] at 10"),
                                 ("HiraginoSans-W3", 13, "[5 0 15.87 20.5] [0 0 15.87 20.5] at 7"), ("HiraginoSans-W3", 20, "[5 0 24.42 30] [0 0 24.42 30] at 10"), ("PingFangSC-Regular", 20, "[5 0 22.92 20] [0 0 22.92 20] at 10")] as [(String, CGFloat, String)] {
        expect("\(name) of \(Int(size)) points in a vertical container of TextKit 2", new(text("ab", name, size), turned: true), wanted)
    }
    expect("a Han letter in Menlo", new(text("a漢"), turned: true), "[5 0 32.04 24] [0 0 32.04 24] at 12")
    expect("one in Times New Roman", new(text("漢", "TimesNewRomanPSMT"), turned: true), "[5 0 20 22.85] [0 0 20 22.85] at 11")
    expect("two fonts", new(joined(text("a"), text("漢", "HiraginoSans-W3")), turned: true), "[5 0 32.04 32] [0 0 32.04 32] at 12")
    expect("paragraphs that wrap", new(text("abc def ghi\njk"), turned: true, width: 100), "[5 0 90 48] [0 0 90 24] at 12 [0 24 36.12 24] at 12 | [5 48 24.08 24] [0 0 24.08 24] at 12")
    expect("a multiple of the line's height", new(text("ab") { $0.lineHeightMultiple = 1.5 } , turned: true), "[5 0 24.08 36] [0 0 24.08 36] at 24")
    expect("spacings", new(text("ab\nc") { $0.paragraphSpacing = 7; $0.paragraphSpacingBefore = 3; $0.lineSpacing = 2 }, turned: true), "[5 0 24.08 31] [0 0 24.08 24] at 12 | [5 31 12.04 29] [0 5 12.04 24] at 12")
    expect("horizontal forms asked for", new(text("a漢", "PingFangSC-Regular", 20, [verticalForms: 0]), turned: true), "[5 0 31.19 20] [0 0 31.19 20] at 10")
    expect("vertical forms in horizontal lines", new(text("a漢", "PingFangSC-Regular", 20, [verticalForms: 1])), "[5 0 40 20] [0 0 40 20] at 10")
    expect("those of a font without them", new(text("a漢", "Menlo-Regular", 20, [verticalForms: 1])), "[5 0 40 24] [0 0 40 24] at 19")
    // TextKit 1's Han letters in serif fonts are in Songti, whose middle is elsewhere.
    for (name, size, wanted) in [("Georgia", 11, "17:11,7 14:7"), ("Georgia", 20, "30:19,12 24:12"), ("TimesNewRomanPSMT", 9, "13.38:8,5 10:5"), ("TimesNewRomanPSMT", 20, "30.85:19,12 24:12"), ("Palatino-Roman", 40, "68:42,27 48:24"), ("Helvetica", 20, "31:19,12 20:10")] as [(String, CGFloat, String)] {
        expect("a Han letter in \(name) of \(Int(size)) points", old(text("a漢", name, size), turned: true) + " " + old(text("漢", name, size), turned: true), wanted)
    }
}

@MainActor func runLastLineTests() {
    func both(_ string: NSAttributedString) -> String {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        view.attributedText = string
        return old(string) + " / " + new(string) + " / " + box(view.caretRect(for: view.endOfDocument)) + " " + number(view.sizeThatFits(CGSize(width: 300, height: 900)).height)
    }
    expect("the empty line after a small break", both(joined(text("a", "Menlo-Regular", 40), text("\n"))), "46:37,37 empty [0 46 300 24] / [5 0 24.08 92] [0 0 24.08 46] at 37 [0 46 0 46] at 37 / [5 53 1 25.5] 86")
    expect("after a large one", both(joined(text("a"), text("\n", "Menlo-Regular", 40))), "24:19,19 empty [0 24 300 46] / [5 0 12.04 48] [0 0 12.04 24] at 19 [0 24 0 24] at 19 / [5 31 1 47.5] 86")
    expect("after one of another font", both(joined(text("a"), text("\n", "HiraginoSans-W3"))), "24:19,19 empty [0 24 300 30] / [5 0 12.04 48] [0 0 12.04 24] at 19 [0 24 0 24] at 19 / [5 31 1 32] 70.5")
    expect("with a multiple", both(text("a\n") { $0.lineHeightMultiple = 2 }), "48:43,43 empty [0 48 300 48] / [5 0 12.04 96] [0 0 12.04 48] at 43 [0 48 0 48] at 43 / [5 55 1 49.5] 112")
    expect("with a minimum", both(text("a\n") { $0.minimumLineHeight = 50 }), "50:45,45 empty [0 50 300 50] / [5 0 12.04 100] [0 0 12.04 50] at 45 [0 50 0 50] at 45 / [5 57 1 51.5] 116")
    expect("with a maximum", both(text("a\n") { $0.maximumLineHeight = 10 }), "10:5,5 empty [0 10 300 10] / [5 0 12.04 20] [0 0 12.04 10] at 5 [0 10 0 10] at 5 / [5 17 1 11.5] 36")
    // The end of the document comes once more.
    func segments(_ string: String, _ range: Range<Int>, _ type: NSTextLayoutManager.SegmentType = .standard) -> String {
        let content = NSTextContentStorage(), manager = NSTextLayoutManager()
        content.addTextLayoutManager(manager)
        manager.textContainer = NSTextContainer(size: CGSize(width: 100, height: 0))
        content.attributedString = text(string)
        let start = manager.documentRange.location
        guard let from = content.location(start, offsetBy: range.lowerBound), let to = content.location(start, offsetBy: range.upperBound), let asked = NSTextRange(location: from, end: to) else { return "none" }
        var found: [String] = []
        manager.enumerateTextSegments(in: asked, type: type, options: []) { range, rect, baseline, _ in
            let place = range.map { "\(content.offset(from: start, to: $0.location))-\(content.offset(from: start, to: $0.endLocation))" } ?? "nil"
            found.append("\(place) \(box(rect)) \(number(baseline))")
            return true
        }
        return found.joined(separator: " | ")
    }
    expect("the segments of a whole line", segments("abc", 0..<3), "0-3 [5 0 36.12 24] 19 | 0-3 [5 0 36.12 24] 19")
    expect("of a part up to the end", segments("abc", 1..<3), "1-3 [17.04 0 24.08 24] 19 | 1-3 [17.04 0 24.08 24] 19")
    expect("of one before it", segments("abc", 0..<2), "0-2 [5 0 24.08 24] 19")
    expect("of text that wraps", segments("abc def ghi", 0..<11), "0-8 [5 0 96.33 24] 19 | 8-11 [5 24 36.12 24] 19 | 8-11 [5 24 36.12 24] 19")
    expect("of text that ends in a break", segments("ab\n", 0..<3), "0-3 [5 0 24.08 24] 19 | 3-3 [5 24 0 24] 19")
    expect("of a selection", segments("abc", 0..<3, .selection), "0-3 [5 0 36.12 24] 19")
}
