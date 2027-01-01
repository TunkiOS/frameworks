import AppKit
import CoreText

/// What a layout manager and string drawing make of tabs and of containers without an end: the characters of each line with the
/// width of its used rectangle, where each glyph is, and the width of `boundingRect(with:options:)`. Every value was
/// recorded with AppKit on macOS 27.0, in Menlo of 10 points.
func runTabLayoutTests() {
    guard let font = NSFont.font(withName: "Menlo-Regular", size: 10) else { return check(false, "Menlo is there") }

    func lay(_ text: String, _ size: CGSize, _ style: NSParagraphStyle? = nil) -> (lines: [String], places: [Int], drawn: CGFloat) {
        var attributes: [NSAttributedString.Key: Any] = [.font: font]
        if let style { attributes[.paragraphStyle] = style }
        let storage = NSTextStorage(string: text, attributes: attributes), manager = NSLayoutManager(), container = NSTextContainer(size: size)
        container.lineFragmentPadding = 0
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)
        manager.ensureLayout(for: container)
        var lines: [String] = []
        manager.enumerateLineFragments(forGlyphRange: NSRange(location: 0, length: Int(manager.numberOfGlyphs))) { _, used, _, range, _ in
            lines.append("\(range.length):\(Int(used.maxX.rounded()))")
        }
        let places = (0..<Int(manager.numberOfGlyphs)).map { Int(manager.location(forGlyphAt: UInt($0)).x) }
        let drawn = NSAttributedString(string: text, attributes: attributes).boundingRect(with: size, options: .usesLineFragmentOrigin).width
        return (lines, places, drawn.rounded())
    }
    func style(_ stops: [(NSTextAlignment, CGFloat)], interval: CGFloat = 0, _ change: (NSMutableParagraphStyle) -> Void = { _ in }) -> NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.tabStops = stops.map { NSTextTab(textAlignment: $0.0, location: $0.1, options: [:]) }
        style.defaultTabInterval = interval
        change(style)
        return style
    }
    func expect(_ got: (lines: [String], places: [Int], drawn: CGFloat), _ lines: [String], _ places: [Int], _ drawn: CGFloat?, _ name: String) {
        check(got.lines == lines && got.places == places && (drawn == nil || got.drawn == drawn), "\(name): \(got)")
    }
    let box = CGSize(width: 100, height: 500), wide = CGSize(width: 200, height: 500)

    expect(lay("ab\tcd\tef\tgh", box), ["11:96"], [0, 6, 12, 28, 34, 40, 56, 62, 68, 84, 90], 96, "the stops a style begins with")
    expect(lay("ab\tcd\tef", box, style([], interval: 40)), ["8:92"], [0, 6, 12, 40, 46, 52, 80, 86], 92, "stops at an interval")
    expect(lay("ab\tcd", box, style([(.right, 80)])), ["5:80"], [0, 6, 12, 67, 73], 80, "a stop that text ends at")
    expect(lay("ab\tcd", box, style([(.center, 60)])), ["5:66"], [0, 6, 12, 53, 60], 66, "a stop that text is centred on")
    expect(lay("ab\tcd", box, style([(.left, 150)])), ["2:12", "1:1", "2:12"], [0, 6, 0, 0, 6], 100, "QUIRK: a tab with no stop on any line is one of its own")
    expect(lay("ab\tcd", box, style([(.right, 130)])), ["2:12", "1:1", "2:12"], [0, 6, 0, 0, 6], 100, "as one that text would end at is")
    expect(lay("ab\tcd", box, style([(.left, 150)]) { $0.lineBreakMode = .byCharWrapping }), ["2:12", "1:1", "2:12"], [0, 6, 0, 0, 6], 100, "and one between lines broken anywhere")
    expect(lay("ab\tcd\te\tf\tg", box, style([])), ["2:12", "1:1", "2:12", "1:1", "1:6", "1:1", "1:6", "1:1", "1:6"],
           [0, 6, 0, 0, 6, 0, 0, 0, 0, 0, 0], nil, "no stops at all")
    expect(lay("\tab", box, style([(.left, 150)])), ["1:1", "2:12"], [0, 0, 6], 100, "a tab that begins the text")
    expect(lay("ab\t", box, style([(.left, 150)])), ["2:12", "1:1"], [0, 6, 0], 100, "and one that ends it")
    expect(lay("a\tb\tc", wide, style([(.left, 80), (.left, 40)])), ["3:86", "2:86"], [0, 6, 80, 0, 80], 86, "QUIRK: stops are looked for in the order they are given in")
    expect(lay("a\tb\tc\td", wide, style([(.left, 40)], interval: 30)), ["7:96"], [0, 6, 40, 46, 60, 66, 90], 106, "QUIRK: an interval is measured from the edge by a layout manager, from the last stop by a string")

    expect(lay("ab cd ef gh ij kl mn op qr", CGSize(width: 50, height: 0)), ["9:50", "9:50", "8:48"],
           (0..<26).map { Int(Double($0 % 9) * 6.0205078125) }, nil, "a container without a height goes on")
    expect(lay("ab cd ef", CGSize(width: 0, height: 50)), ["8:48"], (0..<8).map { Int(Double($0) * 6.0205078125) }, 48, "one without a width does not break")
    expect(lay("ab cd\nef", .zero), ["6:30", "2:12"], [0, 6, 12, 18, 24, 30, 0, 6], 30, "one with neither has the lines of its text")

    for (alignment, name) in [(NSTextAlignment.center, "centred"), (.right, "at the right")] {
        for size in [CGSize.zero, CGSize(width: 0, height: 50), CGSize(width: 1e7, height: 50)] {
            expect(lay("ab cd\nef", size, style([]) { $0.alignment = alignment }), ["6:30", "2:12"], [0, 6, 12, 18, 24, 30, 0, 6], 30,
                   "QUIRK: text \(name) stays at the left in a container \(size.width) points wide")
        }
    }
    expect(lay("ab cd\nef", CGSize(width: 1e6, height: 50), style([]) { $0.alignment = .right }), ["6:1000000", "2:1000000"],
           [999_969, 999_975, 999_981, 999_987, 999_993, 1_000_000, 999_987, 999_993], nil, "and not in one of a tenth of that")
    let hebrew = lay("\u{5D0}\u{5D1}\t\u{5D2}\u{5D3}\t\u{5D4}\u{5D5}", box, style([], interval: 28))
    check(hebrew.lines == ["8:68"] && hebrew.drawn == 68, "the stops an interval makes are on the right of the text in Hebrew: \(hebrew)")

    // Tabs are drawn where they are laid out.
    let bitmap = CGContext(data: nil, width: 100, height: 20, bitsPerComponent: 8, bytesPerRow: 100, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!
    bitmap.setFillColor(gray: 1, alpha: 1)
    bitmap.fill(CGRect(x: 0, y: 0, width: 100, height: 20))
    let storage = NSTextStorage(string: "\tM", attributes: [.font: font, .paragraphStyle: style([(.left, 60)])])
    let manager = NSLayoutManager(), container = NSTextContainer(size: box)
    container.lineFragmentPadding = 0
    manager.addTextContainer(container)
    storage.addLayoutManager(manager)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: bitmap, flipped: true)
    manager.drawGlyphs(forGlyphRange: NSRange(location: 0, length: 2), at: .zero)
    NSGraphicsContext.restoreGraphicsState()
    let bytes = bitmap.data!.assumingMemoryBound(to: UInt8.self)
    let columns = (0..<100).filter { x in (0..<20).contains { bytes[$0 * 100 + x] < 128 } }
    check(columns.first.map { (60...62).contains($0) } == true && columns.last.map { $0 < 67 } == true, "a letter after a tab is drawn at its stop: \(columns)")
}
