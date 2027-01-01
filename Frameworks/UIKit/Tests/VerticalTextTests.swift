import UIKit

// Lines of a container whose layout orientation is vertical, and the leading of a font on a line its paragraph's style makes
// taller or lower. Every value was recorded with UIKit on Mac Catalyst 27.0.

private final class VerticalContainer: NSTextContainer {
    override var layoutOrientation: NSLayoutManager.TextLayoutOrientation { .vertical }
}

private let verticalForms = NSAttributedString.Key("CTVerticalForms")

private func text(_ string: String, _ font: String, _ size: CGFloat, forms: Int? = nil) -> NSAttributedString {
    var attributes: [NSAttributedString.Key: Any] = [.font: UIFont(name: font, size: size) ?? UIFont.systemFont(ofSize: size)]
    if let forms { attributes[verticalForms] = forms }
    return NSAttributedString(string: string, attributes: attributes)
}

private func joined(_ parts: NSAttributedString...) -> NSAttributedString {
    let result = NSMutableAttributedString()
    parts.forEach(result.append)
    return result
}

private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 100).rounded() / 100) }

/// The height of each line with the places of its glyphs.
private func lines(_ string: NSAttributedString, in container: NSTextContainer) -> (String, NSLayoutManager, NSTextStorage) {
    let storage = NSTextStorage(attributedString: string), manager = NSLayoutManager()
    container.lineFragmentPadding = 0
    manager.addTextContainer(container)
    storage.addLayoutManager(manager)
    manager.ensureLayout(for: container)
    var lines: [String] = []
    manager.enumerateLineFragments(forGlyphRange: manager.glyphRange(for: container)) { rect, _, _, range, _ in
        let places = (range.location..<NSMaxRange(range)).map { manager.location(forGlyphAt: $0) }
        lines.append(number(rect.height) + ": " + places.map { "\(number($0.x)),\(number($0.y))" }.joined(separator: " "))
    }
    return (lines.joined(separator: " | "), manager, storage)
}

/// The rows of half points ink is on, and the columns.
private func ink(of manager: NSLayoutManager, in container: NSTextContainer) -> (rows: ClosedRange<Double>, columns: ClosedRange<Double>)? {
    guard let bitmap = CGContext(data: nil, width: 200, height: 200, bitsPerComponent: 8, bytesPerRow: 200, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0) else { return nil }
    bitmap.setFillColor(gray: 1, alpha: 1)
    bitmap.fill(CGRect(x: 0, y: 0, width: 200, height: 200))
    bitmap.translateBy(x: 0, y: 200)
    bitmap.scaleBy(x: 2, y: -2)
    UIGraphicsPushContext(bitmap)
    manager.drawGlyphs(forGlyphRange: manager.glyphRange(for: container), at: .zero)
    UIGraphicsPopContext()
    guard let bytes = bitmap.data?.assumingMemoryBound(to: UInt8.self) else { return nil }
    let dark = (0..<40000).filter { bytes[$0] < 128 }
    guard let rows = dark.map({ $0 / 200 }).min().map({ Double($0) / 2 }), let end = dark.map({ $0 / 200 }).max().map({ Double($0) / 2 }),
          let left = dark.map({ $0 % 200 }).min().map({ Double($0) / 2 }), let right = dark.map({ $0 % 200 }).max().map({ Double($0) / 2 }) else { return nil }
    return (rows...end, left...right)
}

@MainActor func runVerticalTextTests() {
    let hiragino = "HiraginoSans-W3", menlo = "Menlo-Regular", size = CGSize(width: 200, height: 0)
    func expect(_ string: NSAttributedString, _ wanted: String, _ name: String, horizontal: Bool = false) {
        let container = horizontal ? NSTextContainer(size: size) : VerticalContainer(size: size)
        let got = lines(string, in: container).0
        check(got == wanted, "QUIRK: \(name): \(got), not \(wanted)")
    }
    // A font for vertical text has its characters in the middle of lines as high as it is.
    expect(text("漢「a", hiragino, 20), "20: 0,10 20,10 40,10", "Japanese in a vertical line")
    expect(text("漢", hiragino, 13), "14: 0,7", "at 13 points")
    expect(text("漢", hiragino, 10.5), "10: 0,5", "at 10.5")
    expect(text("漢", "PingFangSC-Regular", 24), "24: 0,12", "and Chinese")
    // Any other has its baseline under the middle, and lines so much higher.
    expect(text("ab", menlo, 10), "14: 0,9 6.02,9", "Menlo of 10 points")
    expect(text("ab", menlo, 20), "31: 0,19 12.04,19", "of 20")
    expect(text("ab", menlo, 40), "60: 0,37 24.08,37", "of 40")
    expect(text("ab", "Helvetica", 13), "21: 0,13 7.23,13", "Helvetica")
    expect(text("ab", "HelveticaNeue", 24), "37.67: 0,23 12.89,23", "a font with a leading")
    expect(text("ab", "Zapfino", 24), "85: 0,45 17.1,45", "one with much under its baseline")
    expect(joined(text("ab", menlo, 10), text("漢「", hiragino, 20)), "20: 0,13 6.02,13 12.04,10 32.04,10", "both on a line")
    expect(joined(text("ab", menlo, 20), text("漢", hiragino, 30)), "34: 0,22 12.04,22 24.08,15", "the same of other sizes")
    expect(text("漢a", menlo, 20), "31: 0,12 20,19", "a character another font stands in for")
    // Breaks.
    expect(text("a\n\nb\n", menlo, 20), "31: 0,19 12.04,12 | 24: 0,24 | 31: 0,19 12.04,12", "a break is in the middle, and an empty line as in horizontal text")
    let narrow = VerticalContainer(size: CGSize(width: 60, height: 0))
    let wrapped = lines(text("漢字漢字、漢", hiragino, 20), in: narrow)
    check(wrapped.0 == "20: 0,10 20,10 40,10 | 20: 0,10 20,10 40,10" && wrapped.1.usedRect(for: narrow) == CGRect(x: 0, y: 0, width: 60, height: 40), "lines of a vertical layout are under one another: \(wrapped.0)")
    let ending = VerticalContainer(size: CGSize(width: 60, height: 0)), ended = lines(text("a\n", menlo, 20), in: ending)
    check(ended.1.extraLineFragmentRect == CGRect(x: 0, y: 31, width: 60, height: 24) && ended.1.usedRect(for: ending).height == 55, "QUIRK: the line after a last break is as in horizontal text: \(ended.1.extraLineFragmentRect)")
    // What the text asks for itself.
    expect(text("漢「a", hiragino, 20, forms: 0), "38: 0,18 20,18 40,18", "horizontal forms in a vertical line")
    expect(joined(text("漢", hiragino, 20, forms: 0), text("「a", hiragino, 20, forms: 1)), "38: 0,18 20,10 40,10", "both forms")
    expect(text("漢「a", hiragino, 20, forms: 1), "20: 0,10 20,10 40,10", "vertical forms in horizontal text", horizontal: true)
    expect(text("ab", menlo, 20, forms: 1), "24: 0,19 12.04,19", "which a font without them has none of", horizontal: true)
    expect(joined(text("ab", menlo, 20), text("漢", hiragino, 30, forms: 1)), "34: 0,19 12.04,19 24.08,19", "with both on a horizontal line", horizontal: true)

    // Where they are drawn: a bracket lies at the top of its place in horizontal text, and at the right edge turned back.
    func rows(_ string: NSAttributedString, _ container: NSTextContainer, _ wanted: (ClosedRange<Double>, ClosedRange<Double>), _ name: String) {
        let laid = lines(string, in: container)
        guard let found = ink(of: laid.1, in: container) else { return check(false, "\(name) is drawn") }
        let near = zip([found.rows.lowerBound, found.rows.upperBound, found.columns.lowerBound, found.columns.upperBound],
                       [wanted.0.lowerBound, wanted.0.upperBound, wanted.1.lowerBound, wanted.1.upperBound]).allSatisfy { abs($0 - $1) <= 0.5 }
        check(near, "\(name): \(found)")
    }
    rows(text("漢「a", hiragino, 20), VerticalContainer(size: size), (0.5...18.5, 0.5...49.5), "the characters stand turned in a vertical line")
    rows(text("ab", menlo, 20), VerticalContainer(size: size), (3.5...19, 1...22.5), "letters lie along it")
    rows(text("漢「a", hiragino, 20, forms: 0), VerticalContainer(size: size), (1...19, 1...49.5), "horizontal forms lie too")
    rows(text("漢「a", hiragino, 20), NSTextContainer(size: size), (1...19, 1...49.5), "a font's leading is under its text")
}

@MainActor func runLeadingStyleTests() {
    func heights(_ font: String, _ change: (NSMutableParagraphStyle) -> Void) -> [String] {
        let style = NSMutableParagraphStyle()
        change(style)
        let string = NSMutableAttributedString(attributedString: text("ab\ncd", font, 20))
        string.addAttribute(.paragraphStyle, value: style, range: NSRange(location: 0, length: 5))
        let found = lines(string, in: NSTextContainer(size: CGSize(width: 200, height: 0)))
        var first = NSRange()
        let rect = found.1.lineFragmentRect(forGlyphAt: 0, effectiveRange: &first)
        let old = number(rect.height) + "/" + number(found.1.location(forGlyphAt: 0).y)
        let content = NSTextContentStorage(), manager = NSTextLayoutManager(), container = NSTextContainer(size: CGSize(width: 200, height: 0))
        container.lineFragmentPadding = 0
        manager.textContainer = container
        content.addTextLayoutManager(manager)
        content.attributedString = string
        manager.ensureLayout(for: manager.documentRange)
        var new = ""
        manager.enumerateTextLayoutFragments(from: nil, options: []) { fragment in
            if let line = fragment.textLineFragments.first { new = number(line.typographicBounds.height) + "/" + number(line.glyphOrigin.y) }
            return false
        }
        return [old, new]
    }
    func expect(_ font: String, _ wanted: String, _ name: String, _ change: (NSMutableParagraphStyle) -> Void) {
        let got = heights(font, change)
        check(got == [wanted, wanted], "QUIRK: \(font), \(name): \(got), not \(wanted)")
    }
    expect("HiraginoSans-W3", "30/18", "plain") { _ in }
    expect("HiraginoSans-W3", "50/38", "a multiple of two leaves the leading as it is") { $0.lineHeightMultiple = 2 }
    expect("HiraginoSans-W3", "20/8", "and one of a half") { $0.lineHeightMultiple = 0.5 }
    expect("HiraginoSans-W3", "50/38", "a minimum is without it") { $0.minimumLineHeight = 40 }
    expect("HiraginoSans-W3", "25/13", "as is a maximum") { $0.maximumLineHeight = 15 }
    expect("HiraginoSans-W3", "40/28", "and a fixed height") { ($0.minimumLineHeight, $0.maximumLineHeight) = (30, 30) }
    expect("HelveticaNeue", "46.56/42", "a multiple") { $0.lineHeightMultiple = 2 }
    expect("HelveticaNeue", "15.56/11", "a maximum") { $0.maximumLineHeight = 15 }
    expect("TimesNewRomanPSMT", "40.85/36", "a minimum") { $0.minimumLineHeight = 40 }
}
