import CoreGraphics
import Foundation
import UIKit

// Where laid out text stands at the ends of things: tabs without room on their line, containers without an end, cells of
// more rows than their table, white space at the end of lines that run right to left, letters another font stands in for,
// text views that scroll, and lines cut in cells. What is expected is in `recorded`, written down from the system's UIKit on
// Mac Catalyst 27.0 by the same functions; this file passes against it as well as ours.

private let menlo = UIFont(name: "Menlo-Regular", size: 10) ?? UIFont.systemFont(ofSize: 10)

private func number(_ value: CGFloat) -> String {
    let rounded = (value * 100).rounded() / 100
    return rounded == rounded.rounded() ? "\(Int(rounded))" : "\(rounded)"
}
private func describe(_ rect: CGRect) -> String { [rect.minX, rect.minY, rect.width, rect.height].map(number).joined(separator: " ") }

private func paragraph(_ text: String, blocks: [NSTextBlock] = [], font: UIFont = menlo, _ change: (NSMutableParagraphStyle) -> Void = { _ in }) -> NSAttributedString {
    let style = NSMutableParagraphStyle()
    style.textBlocks = blocks
    change(style)
    return NSAttributedString(string: text, attributes: [.font: font, .paragraphStyle: style])
}

private func joined(_ parts: [NSAttributedString]) -> NSAttributedString {
    let whole = NSMutableAttributedString()
    parts.forEach(whole.append)
    return whole
}

private func cell(_ table: NSTextTable, row: Int = 0, column: Int = 0, rows: Int = 1, padding: CGFloat = 0) -> NSTextTableBlock {
    let block = NSTextTableBlock(table: table, startingRow: row, rowSpan: rows, startingColumn: column, columnSpan: 1)
    if padding > 0 { block.setWidth(padding, type: .absolute, for: .padding) }
    return block
}

private func compare(_ name: String, _ got: String) {
    check(recorded[name] == got, "\(name) is\n\(recorded[name] ?? "not recorded")\nand not\n\(got)")
}

/// A text laid out by a layout manager of its own.
private struct LaidOut {
    let storage: NSTextStorage, manager = NSLayoutManager(), container: NSTextContainer

    init(_ text: NSAttributedString, width: CGFloat, height: CGFloat = 1000) {
        storage = NSTextStorage(attributedString: text)
        container = NSTextContainer(size: CGSize(width: width, height: height))
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)
        manager.ensureLayout(for: container)
    }

    /// The used rectangle, and of each line its characters, rectangle, and baseline; with the places of all its glyphs too.
    func lines(places: Bool = false) -> String {
        var parts = [describe(manager.usedRect(for: container))]
        manager.enumerateLineFragments(forGlyphRange: manager.glyphRange(for: container)) { rect, _, _, glyphs, _ in
            let at = (glyphs.location..<(places ? NSMaxRange(glyphs) : glyphs.location + 1)).map { self.manager.location(forGlyphAt: $0) }
            parts.append("\(glyphs.location)+\(glyphs.length): \(describe(rect)) at \(at.map { number($0.x) }.joined(separator: " ")) on \(number(at[0].y))")
        }
        return parts.joined(separator: " | ")
    }
}

/// The lines TextKit 2 makes of a text, and where each of their characters is.
private func textKit2Lines(_ text: NSAttributedString, width: CGFloat, height: CGFloat = 1000) -> String {
    let content = NSTextContentStorage(), manager = NSTextLayoutManager(), container = NSTextContainer(size: CGSize(width: width, height: height))
    content.addTextLayoutManager(manager)
    manager.textContainer = container
    content.attributedString = text
    manager.ensureLayout(for: manager.documentRange)
    var parts: [String] = []
    manager.enumerateTextLayoutFragments(from: nil, options: [.ensuresLayout]) { fragment in
        for line in fragment.textLineFragments {
            let range = line.characterRange
            parts.append("\(describe(line.typographicBounds)) at " + (0..<range.length).map { number(line.locationForCharacter(at: range.location + $0).x) }.joined(separator: " "))
        }
        return true
    }
    return parts.joined(separator: " | ")
}

/// The rows of pixels that ink is on, and how far it reaches on them, from a drawing at two pixels to a point.
private func ink(width: Int, height: Int, _ draw: () -> Void) -> String {
    var pixels = [UInt8](repeating: 255, count: width * height * 16)
    guard let context = CGContext(data: &pixels, width: width * 2, height: height * 2, bitsPerComponent: 8, bytesPerRow: width * 8, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return "no bitmap" }
    context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    context.fill(CGRect(x: 0, y: 0, width: width * 2, height: height * 2))
    context.translateBy(x: 0, y: CGFloat(height * 2))
    context.scaleBy(x: 2, y: -2)
    UIGraphicsPushContext(context)
    draw()
    UIGraphicsPopContext()
    var parts: [String] = [], open: (top: Int, left: Int, right: Int)?
    for y in 0...(height * 2) {
        let dark = y == height * 2 ? [] : (0..<width * 2).filter { pixels[(y * width * 2 + $0) * 4] < 120 }
        if let left = dark.first, let right = dark.last {
            open = open.map { ($0.top, min($0.left, left), max($0.right, right)) } ?? (y, left, right)
        } else if let row = open {
            parts.append([row.top, y, row.left, row.right + 1].map { number(CGFloat($0) / 2) }.joined(separator: " "))
            open = nil
        }
    }
    return parts.joined(separator: " | ")
}

// MARK: Tabs

/// A tab that has no stop left on its line starts the next one, in both layout managers, in drawn strings and in labels.
@MainActor func runTabStopTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: tab stops, without Menlo") }
    func stops(_ places: [(CGFloat, NSTextAlignment)], interval: CGFloat = 0) -> (NSMutableParagraphStyle) -> Void {
        { style in
            style.tabStops = places.map { NSTextTab(textAlignment: $0.1, location: $0.0) }
            style.defaultTabInterval = interval
        }
    }
    let texts: [(String, NSAttributedString)] = [
        ("words", paragraph("aaaa\tbb\tcc dd")), ("many", paragraph("a\t\t\t\t\t\tb")),
        ("two stops", paragraph("a\tb\tc\td", stops([(40, .left), (80, .right)]))),
        ("a right stop", paragraph("aa\tb ccc\tdddd ee", stops([(80, .right)]))),
        ("a center stop", paragraph("aa\tb ccc dd\tdddd ee", stops([(60, .center)]))),
        ("a far stop", paragraph("aa\tb ccc\tdddd ee", stops([(200, .left)]))),
        ("a stop and an interval", paragraph("aa\tbb\tcc", stops([(40, .left)], interval: 30))),
        ("stops out of order", paragraph("aa\tbb\tcc", stops([(60, .left), (40, .left)]))),
        ("white space", paragraph("aaaa bb cc dd \tx")), ("a line break", paragraph("aaaa bb cc dd\t\nx")),
        ("indents", paragraph("aaaa\tbb\tc dddd\tee\n\tx") { $0.headIndent = 30; $0.firstLineHeadIndent = 10 }),
    ]
    for (name, text) in texts {
        // A stop past the edge that a line ends at is left out.
        for width in [60, 100] as [CGFloat] where width > 60 || !["a right stop", "a center stop", "stops out of order"].contains(name) {
            compare("\(name), \(Int(width))", LaidOut(text, width: width).lines(places: true))
            compare("\(name), \(Int(width)), TextKit 2", textKit2Lines(text, width: width))
            compare("\(name), \(Int(width)), string", describe(text.boundingRect(with: CGSize(width: width, height: 1000), options: .usesLineFragmentOrigin, context: nil))
                    + " | " + ink(width: 110, height: 60) { text.draw(with: CGRect(x: 0, y: 0, width: width, height: 60), options: .usesLineFragmentOrigin, context: nil) })
        }
    }
    let label = UILabel()
    label.numberOfLines = 0
    label.attributedText = texts[2].1
    let sizes = [100, 60].map { label.sizeThatFits(CGSize(width: $0, height: 1000)) } + [label.sizeThatFits(.zero)]
    compare("label", sizes.map { "\(number($0.width)) \(number($0.height))" }.joined(separator: " | "))
}

/// The tabs of paragraphs that run right to left, in letters and in Hebrew: each goes to a stop measured from the right, one with no
/// stop on its line starts the next, or is alone there without a width, and one on a line that is not broken takes no room.
@MainActor func runTurnedTabTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: tabs from right to left, without Menlo") }
    func stops(_ places: [(CGFloat, NSTextAlignment)], interval: CGFloat = 0) -> (NSMutableParagraphStyle) -> Void {
        { style in
            style.tabStops = places.map { NSTextTab(textAlignment: $0.1, location: $0.0) }
            style.defaultTabInterval = interval
        }
    }
    let styles: [(String, (NSMutableParagraphStyle) -> Void)] = [
        ("the default stops", { _ in }), ("a far stop", stops([(200, .left)])), ("a far interval", stops([], interval: 200)), ("an interval", stops([], interval: 28)),
        ("a natural stop and an interval", stops([(40, .natural)], interval: 28)), ("a right stop", stops([(40, .right)])), ("no stops", stops([])),
        ("indents", { stops([], interval: 28)($0); $0.firstLineHeadIndent = 12; $0.headIndent = 12 }),
        ("clipped", { $0.lineBreakMode = .byClipping }), ("clipped, with an indent", { stops([], interval: 28)($0); $0.firstLineHeadIndent = 12; $0.lineBreakMode = .byClipping }),
        ("truncated", { $0.lineBreakMode = .byTruncatingTail }), ("at the left", { $0.alignment = .left }),
    ]
    let texts = ["a\tb\tc\td", "aa\tbb", "ab \t", "\u{5D0}\u{5D1}\t\u{5D2}\u{5D3}\t\u{5D4}\u{5D5}", "aa\t\u{5D0}\u{5D1}"]
    for (name, change) in styles {
        for (number, text) in texts.enumerated() {
            let turned = paragraph(text) { change($0); $0.baseWritingDirection = .rightToLeft }
            for width in [60, 100] as [CGFloat] { compare("right to left, \(name), text \(number), \(Int(width))", LaidOut(turned, width: width).lines(places: true)) }
        }
    }
}

/// Lines with tabs past their end are laid out in a time that goes with their number: thousands of them take no more than
/// a moment, clipped or wrapped.
@MainActor func runManyTabsTests() {
    let text = String(repeating: "abcdefghijklmnopqrst\tuvwxyz\n", count: 6400)
    for (name, change) in [("clipped", { $0.lineBreakMode = .byClipping }), ("wrapped", { $0.tabStops = [] })] as [(String, (NSMutableParagraphStyle) -> Void)] {
        let start = Date()
        let laid = LaidOut(paragraph(text, change), width: 100, height: 0)
        let used = laid.manager.usedRect(for: laid.container).height, time = Date().timeIntervalSince(start)
        check(used > 6400 * 10 && time < 15, "6400 \(name) lines with a tab past their end took \(time) seconds, \(used) points high")
    }
}

// MARK: Containers without an end

/// A container of no height, or of no width, has no end there.
@MainActor func runEndlessContainerTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: containers without an end, without Menlo") }
    let text = paragraph("aaaa bbbb cccc dddd eeee ffff\ngg\nhh")
    for (width, height) in [(100, 0), (0, 30), (0, 0), (100, -1)] as [(CGFloat, CGFloat)] {
        let name = "\(Int(width)) by \(Int(height))"
        compare("\(name)", LaidOut(text, width: width, height: height).lines())
        if height >= 0 { compare("\(name), TextKit 2", textKit2Lines(text, width: width, height: height)) }
        compare("\(name), center", LaidOut(paragraph("aaaa bbbb cccc\ngg") { $0.alignment = .center }, width: width, height: height).lines())
        compare("\(name), right", LaidOut(paragraph("aaaa bbbb cccc\ngg") { $0.alignment = .right }, width: width, height: height).lines())
    }
    for size in [CGSize(width: 100, height: 0), CGSize(width: 0, height: 30), .zero, CGSize(width: 100, height: 30)] {
        let container = NSTextContainer(size: size)
        let proposed = [CGRect(x: 0, y: 0, width: 1e7, height: 11), CGRect(x: 20, y: 25, width: 50, height: 11), CGRect(x: 0, y: 40, width: 100, height: 11)]
        compare("lines of \(number(size.width)) by \(number(size.height))", proposed.map {
            describe(container.lineFragmentRect(forProposedRect: $0, at: 0, writingDirection: .leftToRight, remaining: nil))
        }.joined(separator: " | "))
    }
}

// MARK: Cells of more rows than their table

/// A cell that asks for more rows than follow it reaches over the text below as far as it needs, and its row stays as high as the others make it.
@MainActor func runTableRowSpanTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: cells of more rows than their table, without Menlo") }
    func lines(_ count: Int) -> String { String(repeating: "a\n", count: count) }
    typealias Cell = (row: Int, column: Int, rows: Int, lines: Int, padding: CGFloat)
    let tables: [(String, [Cell])] = [
        ("four lines over three rows, one line", [(0, 0, 3, 4, 0), (0, 1, 1, 1, 0)]), ("one line, three lines over two rows", [(0, 0, 1, 1, 0), (0, 1, 2, 3, 0)]),
        ("one line, three padded lines over two rows", [(0, 0, 1, 1, 0), (0, 1, 2, 3, 2)]), ("three lines, one over three rows", [(0, 0, 1, 3, 0), (0, 1, 3, 1, 0)]),
        ("four lines over three rows", [(0, 0, 3, 4, 0)]), ("four lines over two rows, two over three", [(0, 0, 2, 4, 0), (0, 1, 3, 2, 0)]),
        ("five lines over three rows, one and two", [(0, 0, 3, 5, 0), (0, 1, 1, 1, 0), (1, 1, 1, 2, 0)]),
        ("four padded lines over three rows, one line", [(0, 0, 3, 4, 3), (0, 1, 1, 1, 0)]),
    ]
    for (name, cells) in tables {
        let table = NSTextTable()
        table.numberOfColumns = 2
        let text = joined(cells.map { paragraph(lines($0.lines), blocks: [cell(table, row: $0.row, column: $0.column, rows: $0.rows, padding: $0.padding)]) } + [paragraph("after\nmore")])
        compare(name, LaidOut(text, width: 100).lines())
    }
}

// MARK: White space at the end of a line that runs right to left

/// The white space at the end of a wrapped line of letters that run left to right is on their right, in a paragraph that runs right to left.
@MainActor func runTurnedLineEndTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: ends of lines that run right to left, without Menlo") }
    let texts = [("letters", "llll llll ll llll llll"), ("letters and figures", "llll llll 22 llll llll"), ("letters, then Hebrew", "llll llll ll llll \u{5D0}\u{5D1}\u{5D2}"), ("two paragraphs", "llll llll ll llll\nllll llll ll llll")]
    for (name, text) in texts {
        for (side, alignment) in [("natural", NSTextAlignment.natural), ("center", .center)] {
            let text = paragraph(text) { $0.baseWritingDirection = .rightToLeft; $0.alignment = alignment }
            let laidOut = LaidOut(text, width: 100)
            compare("turned \(name), \(side), ink", ink(width: 100, height: 50) { laidOut.manager.drawGlyphs(forGlyphRange: laidOut.manager.glyphRange(for: laidOut.container), at: .zero) })
        }
    }
    let laidOut = LaidOut(paragraph("llll llll ll llll llll") { $0.baseWritingDirection = .rightToLeft }, width: 100)
    compare("turned places", (0..<13).map { number(laidOut.manager.location(forGlyphAt: $0).x) }.joined(separator: " "))
}

// MARK: Letters another font stands in for

/// A line is as high as the fonts that draw it, where the text was there before its layout manager, and as those it names elsewhere.
@MainActor func runStandInLineTests() {
    guard let helvetica = UIFont(name: "Helvetica", size: 20) else { return print("not run: fonts that stand in, without Helvetica") }
    let words = ["H", "H\u{6F22}", "\u{6F22}", "H\u{3042}", "H\u{1F600}", "H\u{639}", "\u{6F22}\nH"]
    for (index, word) in words.enumerated() {
        let text = paragraph(word, font: helvetica)
        compare("stand-in \(index)", LaidOut(text, width: 200).lines())
        compare("stand-in \(index), TextKit 2", textKit2Lines(text, width: 200))
        compare("stand-in \(index), string", "\(number(text.size().height))")
    }
    for (name, change) in [
        ("insertion", { $0.replaceCharacters(in: NSRange(location: 1, length: 0), with: "x") }), ("replacement", { $0.replaceCharacters(in: NSRange(location: 1, length: 1), with: "\u{5B57}") }),
        ("deletion", { $0.replaceCharacters(in: NSRange(location: 0, length: 1), with: "") }), ("color", { $0.addAttribute(.foregroundColor, value: UIColor.red, range: NSRange(location: 0, length: 2)) }),
        ("new text", { $0.setAttributedString(paragraph("\u{6F22}\n\u{6F22}", font: helvetica)) }),
    ] as [(String, (NSTextStorage) -> Void)] {
        let laidOut = LaidOut(paragraph("H\u{6F22}\n\u{6F22}", font: helvetica), width: 200)
        change(laidOut.storage)
        compare("stand-in, \(name)", laidOut.lines())
    }
    for usesTextKit2 in [false, true] {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        if !usesTextKit2 { _ = view.layoutManager }
        view.attributedText = paragraph("H\u{6F22}\n\u{6F22}", font: helvetica)
        compare("stand-in, text view, TextKit \(usesTextKit2 ? 2 : 1)", number(view.sizeThatFits(CGSize(width: 200, height: 1000)).height))
    }
}

// MARK: Text views that scroll

/// What a text view's layout manager says its text uses, while it scrolls and while it does not.
@MainActor func runScrollingTextUsedRectTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: used rectangles of text views, without Menlo") }
    func used(_ text: NSAttributedString, _ change: (UITextView) -> Void = { _ in }) -> String {
        let view = UITextView(usingTextLayoutManager: false)
        view.frame = CGRect(x: 0, y: 0, width: 110, height: 200)
        view.attributedText = text
        change(view)
        view.layoutManager.ensureLayout(for: view.textContainer)
        return describe(view.layoutManager.usedRect(for: view.textContainer))
    }
    let block = NSTextBlock()
    block.setContentWidth(50, type: .absolute)
    block.setWidth(2, type: .absolute, for: .padding)
    compare("used", used(paragraph("ab")))
    compare("used, still", used(paragraph("ab")) { $0.isScrollEnabled = false })
    compare("used, still and scrolling again", used(paragraph("ab")) { $0.isScrollEnabled = false; $0.isScrollEnabled = true })
    compare("used, a number of lines", used(paragraph("ab")) { $0.textContainer.maximumNumberOfLines = 10 })
    compare("used, spaces between", used(paragraph("ab\ncd") { $0.paragraphSpacing = 7; $0.paragraphSpacingBefore = 5; $0.lineSpacing = 3 }))
    compare("used, a block", used(joined([paragraph("x\n"), paragraph("aa\n", blocks: [block]), paragraph("x")])))
    // A view of no width has a container of none, whose lines have no end. (The system says 0.001 for a while after `sizeThatFits`, until
    // it is asked to lay out the text.)
    compare("used, no size", used(paragraph("ab cd\ne")) { $0.frame = .zero })
    compare("used, no size and still", used(paragraph("ab cd\ne")) { $0.frame = .zero; $0.isScrollEnabled = false })
    compare("used, wider", used(paragraph("ab")) { $0.frame.size.width = 160; $0.layoutIfNeeded() })
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 110, height: 200))
    view.attributedText = paragraph("ab")
    compare("fits", "\(number(view.sizeThatFits(CGSize(width: 110, height: 1000)).width))")
    _ = view.layoutManager
    compare("fits, TextKit 1", "\(number(view.sizeThatFits(CGSize(width: 110, height: 1000)).width))")
}

// MARK: Lines cut in cells

/// A cell alone in its row that a height cuts ends in an ellipsis, as a block does.
@MainActor func runCellTruncationTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: lines cut in cells, without Menlo") }
    for height in [11, 14, 20, 23, 32, 41, 56] as [CGFloat] {
        let table = NSTextTable()
        table.numberOfColumns = 1
        let single = cell(table)
        single.setContentWidth(40, type: .absolute)
        let text = joined([paragraph("aa bb cc dd ee ff gg hh\n", blocks: [single]), paragraph("Z")])
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .truncatesLastVisibleLine]
        compare("cut cell, \(Int(height))", describe(text.boundingRect(with: CGSize(width: 90, height: height), options: options, context: nil)) + " | "
                + ink(width: 90, height: 70) { text.draw(with: CGRect(x: 0, y: 0, width: 90, height: height), options: options, context: nil) })
    }
}

// MARK: Lines set by their paragraph's style

/// The line heights, line spacing and paragraph spacing of a style in drawn strings and labels.
@MainActor func runStyledLineTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil, let helvetica = UIFont(name: "Helvetica", size: 15) else { return print("not run: lines set by their style, without Menlo and Helvetica") }
    let styles: [(String, (NSMutableParagraphStyle) -> Void)] = [
        ("minimum", { $0.minimumLineHeight = 20 }), ("maximum", { $0.maximumLineHeight = 8 }), ("multiple", { $0.lineHeightMultiple = 1.5 }),
        ("small multiple", { $0.lineHeightMultiple = 0.5 }), ("multiple and maximum", { $0.lineHeightMultiple = 2; $0.maximumLineHeight = 15 }),
        ("before", { $0.paragraphSpacingBefore = 5 }), ("after", { $0.paragraphSpacing = 7 }), ("less after", { $0.paragraphSpacing = -3 }),
        ("all", { $0.lineHeightMultiple = 1.5; $0.lineSpacing = 4; $0.paragraphSpacing = 6; $0.paragraphSpacingBefore = 3 }),
    ]
    for (name, change) in styles {
        for (index, string) in ["ab", "ab\ncd\n", "aa bb cc dd\nee"].enumerated() {
            let text = paragraph(string, change)
            let size = text.size(), room = CGSize(width: 40, height: 1000)
            compare("\(name) \(index)", "\(number(size.width)) \(number(size.height)) | " + describe(text.boundingRect(with: room, options: .usesLineFragmentOrigin, context: nil)) + " | "
                    + describe(text.boundingRect(with: room, options: [], context: nil)))
            compare("\(name) \(index), ink", ink(width: 60, height: 90) { text.draw(with: CGRect(x: 0, y: 0, width: 40, height: 90), options: .usesLineFragmentOrigin, context: nil) })
            compare("\(name) \(index), label", [0, 1, 2].map { lines in
                let label = UILabel()
                label.numberOfLines = lines
                label.attributedText = text
                let fitting = label.sizeThatFits(room)
                label.frame = CGRect(origin: .zero, size: fitting)
                return "\(number(fitting.width)) \(number(fitting.height)): " + ink(width: 70, height: 90) { label.drawText(in: label.bounds) }
            }.joined(separator: " || "))
        }
        compare("\(name), Helvetica", number(paragraph("ab\ncd", font: helvetica, change).size().height))
        let body = paragraph("ab\ncd", font: .preferredFont(forTextStyle: .body), change)
        compare("\(name), body", "\(number(body.size().height)) | " + number(body.boundingRect(with: CGSize(width: 100, height: 1000), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height))
    }
    let wide = paragraph("aaaa bbbb cccc")
    compare("cut at the width", ink(width: 60, height: 30) { wide.draw(with: CGRect(x: 0, y: 15, width: 40, height: 30), options: [], context: nil) })
}

/// A label takes the line break mode of its text's first paragraph style, and the last of several lines that clip reaches the end of the room.
@MainActor func runLabelLineBreakTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: a label's line break mode, without Menlo") }
    let modes: [NSLineBreakMode] = [.byWordWrapping, .byCharWrapping, .byClipping]
    for mode in modes {
        for lines in [0, 1, 2] {
            for string in ["aaaa bbbb cccc dddd", "aa\nbb\ncc"] {
                let label = UILabel()
                label.numberOfLines = lines
                label.attributedText = paragraph(string) { $0.lineBreakMode = mode }
                let fitting = label.sizeThatFits(CGSize(width: 40, height: 1000))
                label.frame = CGRect(x: 0, y: 0, width: 40, height: fitting.height)
                compare("mode \(mode.rawValue), \(lines) lines, \(string.count)", "\(label.lineBreakMode.rawValue) | \(number(fitting.width)) \(number(fitting.height)) | " + ink(width: 60, height: 60) { label.drawText(in: label.bounds) })
            }
        }
    }
    let label = UILabel()
    label.attributedText = NSAttributedString(string: "a", attributes: [.font: menlo])
    compare("mode without a style", "\(label.lineBreakMode.rawValue)")
    label.lineBreakMode = .byTruncatingHead
    label.attributedText = paragraph("a")
    label.text = "b"
    compare("mode after text", "\(label.lineBreakMode.rawValue)")
}

private let recorded: [String: String] = [
    "words, 60": "0 0 56.06 33 | 0+7: 0 0 60 11 at 5 11.02 17.04 23.06 29.08 33 39.02 on 9 | 7+4: 0 11 60 11 at 5 33 39.02 45.04 on 9 | 11+2: 0 22 60 11 at 5 11.02 on 9",
    "words, 60, TextKit 2": "0 0 40.04 11 at 0 6.02 12.04 18.06 24.08 28 34.02 | 0 11 46.06 11 at 0 28 34.02 40.04 | 0 22 12.04 11 at 0 6.02",
    "words, 60, string": "0 0 56 22 | 1.5 9 0.5 39.5 | 12.5 20 1 29",
    "words, 100": "0 0 96.1 11 | 0+13: 0 0 100 11 at 5 11.02 17.04 23.06 29.08 33 39.02 45.04 61 67.02 73.04 79.06 85.08 on 9",
    "words, 100, TextKit 2": "0 0 86.1 11 at 0 6.02 12.04 18.06 24.08 28 34.02 40.04 56 62.02 68.04 74.06 80.08",
    "words, 100, string": "0 0 86.1 11 | 1.5 9 0.5 85",
    "many, 60": "0 0 44.02 66 | 0+2: 0 0 60 11 at 5 11.02 on 9 | 2+1: 0 11 60 11 at 5 on 9 | 3+1: 0 22 60 11 at 5 on 9 | 4+1: 0 33 60 11 at 5 on 9 | 5+1: 0 44 60 11 at 5 on 9 | 6+2: 0 55 60 11 at 5 33 on 9",
    "many, 60, TextKit 2": "0 0 28 11 at 0 6.02 | 0 11 28 11 at 0 | 0 22 28 11 at 0 | 0 33 28 11 at 0 | 0 44 28 11 at 0 | 0 55 34.02 11 at 0 28",
    "many, 60, string": "0 0 56 44 | 3.5 9 0.5 5 | 34.5 42 1 5.5",
    "many, 100": "0 0 94 33 | 0+4: 0 0 100 11 at 5 11.02 33 61 on 9 | 4+3: 0 11 100 11 at 5 33 61 on 9 | 7+1: 0 22 100 11 at 5 on 9",
    "many, 100, TextKit 2": "0 0 84 11 at 0 6.02 28 56 | 0 11 84 11 at 0 28 56 | 0 22 6.02 11 at 0",
    "many, 100, string": "0 0 90.02 22 | 3.5 9 0.5 5 | 12.5 20 85 89.5",
    "two stops, 60": "0 0 56.02 33 | 0+3: 0 0 60 11 at 5 11.02 45 on 9 | 3+2: 0 11 60 11 at 5 45 on 9 | 5+2: 0 22 60 11 at 5 45 on 9",
    "two stops, 60, TextKit 2": "0 0 46.02 11 at 0 6.02 40 | 0 11 46.02 11 at 0 40 | 0 22 46.02 11 at 0 40",
    "two stops, 60, string": "0 0 46.02 33 | 1.5 9 0.5 45.5 | 14.5 20 41 45 | 23.5 31 40.5 45",
    "two stops, 100": "0 0 90 22 | 0+5: 0 0 100 11 at 5 11.02 45 51.02 78.98 on 9 | 5+2: 0 11 100 11 at 5 45 on 9",
    "two stops, 100, TextKit 2": "0 0 80 11 at 0 6.02 40 46.02 73.98 | 0 11 46.02 11 at 0 40",
    "two stops, 100, string": "0 0 80 22 | 1.5 9 0.5 79 | 12.5 20 40.5 45",
    "a right stop, 100": "0 0 90 22 | 0+8: 0 0 100 11 at 5 11.02 17.04 54.9 60.92 66.94 72.96 78.98 on 9 | 8+8: 0 11 100 11 at 5 42.86 48.88 54.9 60.92 66.94 72.96 78.98 on 9",
    "a right stop, 100, TextKit 2": "0 0 80 11 at 0 6.02 12.04 49.9 55.92 61.94 67.96 73.98 | 0 11 80 11 at 0 37.86 43.88 49.9 55.92 61.94 67.96 73.98",
    "a right stop, 100, string": "0 0 80 22 | 1.5 9 0.5 79 | 12.5 20 38.5 79.5",
    "a center stop, 100": "0 0 94.08 22 | 0+11: 0 0 100 11 at 5 11.02 17.04 40.92 46.94 52.96 58.98 65 71.02 77.04 83.06 on 9 | 11+8: 0 11 100 11 at 5 43.93 49.95 55.97 61.99 68.01 74.03 80.05 on 9",
    "a center stop, 100, TextKit 2": "0 0 84.08 11 at 0 6.02 12.04 35.92 41.94 47.96 53.98 60 66.02 72.04 78.06 | 0 11 81.07 11 at 0 38.93 44.95 50.97 56.99 63.01 69.03 75.05",
    "a center stop, 100, string": "0 0 84.08 22 | 1.5 9 0.5 83 | 12.5 20 39.5 80.5",
    "a far stop, 60": "0 0 52.14 55 | 0+2: 0 0 60 11 at 5 11.02 on 9 | 2+1: 0 11 60 11 at 5 on 9 | 3+5: 0 22 60 11 at 5 11.02 17.04 23.06 29.08 on 9 | 8+1: 0 33 60 11 at 5 on 9 | 9+7: 0 44 60 11 at 5 11.02 17.04 23.06 29.08 35.1 41.12 on 9",
    "a far stop, 60, TextKit 2": "0 0 12.04 11 at 0 6.02 | 0 11 50 11 at 0 | 0 22 30.1 11 at 0 6.02 12.04 18.06 24.08 | 0 33 50 11 at 0 | 0 44 42.14 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12",
    "a far stop, 60, string": "0 0 60 55 | 3.5 9 0.5 11 | 23.5 31 1 29 | 45.5 53 0.5 41.5",
    "a far stop, 100": "0 0 52.14 55 | 0+2: 0 0 100 11 at 5 11.02 on 9 | 2+1: 0 11 100 11 at 5 on 9 | 3+5: 0 22 100 11 at 5 11.02 17.04 23.06 29.08 on 9 | 8+1: 0 33 100 11 at 5 on 9 | 9+7: 0 44 100 11 at 5 11.02 17.04 23.06 29.08 35.1 41.12 on 9",
    "a far stop, 100, TextKit 2": "0 0 12.04 11 at 0 6.02 | 0 11 90 11 at 0 | 0 22 30.1 11 at 0 6.02 12.04 18.06 24.08 | 0 33 90 11 at 0 | 0 44 42.14 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12",
    "a far stop, 100, string": "0 0 100 55 | 3.5 9 0.5 11 | 23.5 31 1 29 | 45.5 53 0.5 41.5",
    "a stop and an interval, 60": "0 0 50 33 | 0+3: 0 0 60 11 at 5 11.02 17.04 on 9 | 3+3: 0 11 60 11 at 5 11.02 17.04 on 9 | 6+2: 0 22 60 11 at 5 11.02 on 9",
    "a stop and an interval, 60, TextKit 2": "0 0 40 11 at 0 6.02 12.04 | 0 11 40 11 at 0 6.02 12.04 | 0 22 12.04 11 at 0 6.02",
    "a stop and an interval, 60, string": "0 0 52.04 22 | 1.5 9 0.5 51.5 | 14.5 20 41 51",
    "a stop and an interval, 100": "0 0 82.04 11 | 0+8: 0 0 100 11 at 5 11.02 17.04 45 51.02 57.04 65 71.02 on 9",
    "a stop and an interval, 100, TextKit 2": "0 0 82.04 11 at 0 6.02 12.04 40 46.02 52.04 70 76.02",
    "a stop and an interval, 100, string": "0 0 82.04 11 | 1.5 9 0.5 81",
    "stops out of order, 100": "0 0 82.04 22 | 0+5: 0 0 100 11 at 5 11.02 17.04 65 71.02 on 9 | 5+3: 0 11 100 11 at 5 65 71.02 on 9",
    "stops out of order, 100, TextKit 2": "0 0 72.04 11 at 0 6.02 12.04 60 66.02 | 0 11 72.04 11 at 0 60 66.02",
    "stops out of order, 100, string": "0 0 72.04 22 | 1.5 9 0.5 71.5 | 14.5 20 61 71",
    "white space, 60": "0 0 58.16 33 | 0+8: 0 0 60 11 at 5 11.02 17.04 23.06 29.08 35.1 41.12 47.14 on 9 | 8+6: 0 11 60 11 at 5 11.02 17.04 23.06 29.08 35.1 on 9 | 14+2: 0 22 60 11 at 5 33 on 9",
    "white space, 60, TextKit 2": "0 0 48.16 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12 42.14 | 0 11 36.12 11 at 0 6.02 12.04 18.06 24.08 30.1 | 0 22 34.02 11 at 0 28",
    "white space, 60, string": "0 0 56 33 | 1.5 9 0.5 41.5 | 12.5 20 1 29 | 25.5 31 0.5 5.5",
    "white space, 100": "0 0 94.29 22 | 0+14: 0 0 100 11 at 5 11.02 17.04 23.06 29.08 35.1 41.12 47.14 53.16 59.18 65.21 71.23 77.25 83.27 on 9 | 14+2: 0 11 100 11 at 5 33 on 9",
    "white space, 100, TextKit 2": "0 0 84.29 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12 42.14 48.16 54.18 60.21 66.23 72.25 78.27 | 0 11 34.02 11 at 0 28",
    "white space, 100, string": "0 0 84.29 22 | 1.5 9 0.5 77 | 14.5 20 28.5 33.5",
    "a line break, 60": "0 0 58.16 44 | 0+8: 0 0 60 11 at 5 11.02 17.04 23.06 29.08 35.1 41.12 47.14 on 9 | 8+5: 0 11 60 11 at 5 11.02 17.04 23.06 29.08 on 9 | 13+2: 0 22 60 11 at 5 33 on 9 | 15+1: 0 33 60 11 at 5 on 9",
    "a line break, 60, TextKit 2": "0 0 48.16 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12 42.14 | 0 11 30.1 11 at 0 6.02 12.04 18.06 24.08 | 0 22 28 11 at 0 28 | 0 0 6.02 11 at 0",
    "a line break, 60, string": "0 0 56 33 | 1.5 9 0.5 41.5 | 12.5 20 1 29 | 25.5 31 0.5 5.5",
    "a line break, 100": "0 0 94 22 | 0+15: 0 0 100 11 at 5 11.02 17.04 23.06 29.08 35.1 41.12 47.14 53.16 59.18 65.21 71.23 77.25 83.27 89 on 9 | 15+1: 0 11 100 11 at 5 on 9",
    "a line break, 100, TextKit 2": "0 0 84 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12 42.14 48.16 54.18 60.21 66.23 72.25 78.27 84 | 0 0 6.02 11 at 0",
    "a line break, 100, string": "0 0 84 22 | 1.5 9 0.5 77 | 14.5 20 0.5 5.5",
    "indents, 60": "10 0 48.06 110 | 0+4: 0 0 60 11 at 15 21.02 27.04 33.06 on 9 | 4+1: 0 11 60 11 at 35 on 9 | 5+2: 0 22 60 11 at 35 41.02 on 9 | 7+1: 0 33 60 11 at 35 on 9 | 8+2: 0 44 60 11 at 35 41.02 on 9 | 10+3: 0 55 60 11 at 35 41.02 47.04 on 9 | 13+1: 0 66 60 11 at 35 on 9 | 14+1: 0 77 60 11 at 35 on 9 | 15+3: 0 88 60 11 at 35 41.02 47.04 on 9 | 18+2: 0 99 60 11 at 15 33 on 9",
    "indents, 60, TextKit 2": "0 0 24.08 11 at 0 6.02 12.04 18.06 | 20 11 20 11 at 0 | 20 22 12.04 11 at 0 6.02 | 20 33 20 11 at 0 | 20 44 12.04 11 at 0 6.02 | 20 55 18.06 11 at 0 6.02 12.04 | 20 66 6.02 11 at 0 | 20 77 20 11 at 0 | 20 88 12.04 11 at 0 6.02 12.04 | 0 0 34.02 11 at 0 18",
    "indents, 60, string": "0 0 46 66 | 3.5 9 10.5 33 | 12.5 20 31 41.5 | 25.5 31 31 35 | 34.5 42 30.5 53 | 47.5 53 30.5 41.5",
    "indents, 100": "10 0 84 44 | 0+8: 0 0 100 11 at 15 21.02 27.04 33.06 39.08 61 67.02 73.04 on 9 | 8+7: 0 11 100 11 at 35 41.02 47.04 53.06 59.08 65.1 71.12 on 9 | 15+3: 0 22 100 11 at 35 41.02 47.04 on 9 | 18+2: 0 33 100 11 at 15 33 on 9",
    "indents, 100, TextKit 2": "0 0 74 11 at 0 6.02 12.04 18.06 24.08 46 52.02 58.04 | 20 11 54 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12 | 20 22 12.04 11 at 0 6.02 12.04 | 0 0 34.02 11 at 0 18",
    "indents, 100, string": "0 0 86.04 33 | 1.5 9 10.5 89 | 12.5 20 30.5 67.5 | 25.5 31 28.5 33.5",
    "label": "80 22 | 46.5 33 | 80 22",
    "right to left, the default stops, text 0, 60": "22 0 38 33 | 0+3: 0 0 60 11 at 48.98 33.02 27 on 9 | 3+2: 0 11 60 11 at 33.02 27 on 9 | 5+2: 0 22 60 11 at 33.02 27 on 9",
    "right to left, the default stops, text 0, 100": "6 0 94 11 | 0+7: 0 0 100 11 at 88.98 73.02 67 45.02 39 17.02 11 on 9",
    "right to left, the default stops, text 1, 60": "22 0 38 11 | 0+5: 0 0 60 11 at 42.96 48.98 39.04 27 33.02 on 9",
    "right to left, the default stops, text 1, 100": "62 0 38 11 | 0+5: 0 0 100 11 at 82.96 88.98 79.04 67 73.02 on 9",
    "right to left, the default stops, text 2, 60": "22 0 38 11 | 0+4: 0 0 60 11 at 42.96 48.98 36.94 27 on 9",
    "right to left, the default stops, text 2, 100": "62 0 38 11 | 0+4: 0 0 100 11 at 82.96 88.98 76.94 67 on 9",
    "right to left, the default stops, text 3, 60": "22 0 38 24 | 0+5: 0 0 60 12 at 49 43 39 33 27 on 9 | 5+3: 0 12 60 12 at 39 33 27 on 9",
    "right to left, the default stops, text 3, 100": "34 0 66 12 | 0+8: 0 0 100 12 at 89 83 79 73 67 51 45 39 on 9",
    "right to left, the default stops, text 4, 60": "22 0 38 12 | 0+5: 0 0 60 12 at 42.96 48.98 39 33 27 on 9",
    "right to left, the default stops, text 4, 100": "62 0 38 12 | 0+5: 0 0 100 12 at 82.96 88.98 79 73 67 on 9",
    "right to left, a far stop, text 0, 60": "43.98 0 16.02 77 | 0+1: 0 0 60 11 at 48.98 on 9 | 1+1: 0 11 60 11 at 55 on 9 | 2+1: 0 22 60 11 at 48.98 on 9 | 3+1: 0 33 60 11 at 55 on 9 | 4+1: 0 44 60 11 at 48.98 on 9 | 5+1: 0 55 60 11 at 55 on 9 | 6+1: 0 66 60 11 at 48.98 on 9",
    "right to left, a far stop, text 0, 100": "83.98 0 16.02 77 | 0+1: 0 0 100 11 at 88.98 on 9 | 1+1: 0 11 100 11 at 95 on 9 | 2+1: 0 22 100 11 at 88.98 on 9 | 3+1: 0 33 100 11 at 95 on 9 | 4+1: 0 44 100 11 at 88.98 on 9 | 5+1: 0 55 100 11 at 95 on 9 | 6+1: 0 66 100 11 at 88.98 on 9",
    "right to left, a far stop, text 1, 60": "37.96 0 22.04 33 | 0+2: 0 0 60 11 at 42.96 48.98 on 9 | 2+1: 0 11 60 11 at 55 on 9 | 3+2: 0 22 60 11 at 42.96 48.98 on 9",
    "right to left, a far stop, text 1, 100": "77.96 0 22.04 33 | 0+2: 0 0 100 11 at 82.96 88.98 on 9 | 2+1: 0 11 100 11 at 95 on 9 | 3+2: 0 22 100 11 at 82.96 88.98 on 9",
    "right to left, a far stop, text 2, 60": "31.94 0 28.06 22 | 0+3: 0 0 60 11 at 42.96 48.98 36.94 on 9 | 3+1: 0 11 60 11 at 55 on 9",
    "right to left, a far stop, text 2, 100": "71.94 0 28.06 22 | 0+3: 0 0 100 11 at 82.96 88.98 76.94 on 9 | 3+1: 0 11 100 11 at 95 on 9",
    "right to left, a far stop, text 3, 60": "38 0 22 55 | 0+2: 0 0 60 11 at 49 43 on 8 | 2+1: 0 11 60 11 at 55 on 9 | 3+2: 0 22 60 11 at 49 43 on 8 | 5+1: 0 33 60 11 at 55 on 9 | 6+2: 0 44 60 11 at 49 43 on 8",
    "right to left, a far stop, text 3, 100": "78 0 22 55 | 0+2: 0 0 100 11 at 89 83 on 8 | 2+1: 0 11 100 11 at 95 on 9 | 3+2: 0 22 100 11 at 89 83 on 8 | 5+1: 0 33 100 11 at 95 on 9 | 6+2: 0 44 100 11 at 89 83 on 8",
    "right to left, a far stop, text 4, 60": "37.96 0 22.04 33 | 0+2: 0 0 60 11 at 42.96 48.98 on 9 | 2+1: 0 11 60 11 at 55 on 9 | 3+2: 0 22 60 11 at 49 43 on 8",
    "right to left, a far stop, text 4, 100": "77.96 0 22.04 33 | 0+2: 0 0 100 11 at 82.96 88.98 on 9 | 2+1: 0 11 100 11 at 95 on 9 | 3+2: 0 22 100 11 at 89 83 on 8",
    "right to left, a far interval, text 0, 60": "43.98 0 16.02 77 | 0+1: 0 0 60 11 at 48.98 on 9 | 1+1: 0 11 60 11 at 55 on 9 | 2+1: 0 22 60 11 at 48.98 on 9 | 3+1: 0 33 60 11 at 55 on 9 | 4+1: 0 44 60 11 at 48.98 on 9 | 5+1: 0 55 60 11 at 55 on 9 | 6+1: 0 66 60 11 at 48.98 on 9",
    "right to left, a far interval, text 0, 100": "83.98 0 16.02 77 | 0+1: 0 0 100 11 at 88.98 on 9 | 1+1: 0 11 100 11 at 95 on 9 | 2+1: 0 22 100 11 at 88.98 on 9 | 3+1: 0 33 100 11 at 95 on 9 | 4+1: 0 44 100 11 at 88.98 on 9 | 5+1: 0 55 100 11 at 95 on 9 | 6+1: 0 66 100 11 at 88.98 on 9",
    "right to left, a far interval, text 1, 60": "37.96 0 22.04 33 | 0+2: 0 0 60 11 at 42.96 48.98 on 9 | 2+1: 0 11 60 11 at 55 on 9 | 3+2: 0 22 60 11 at 42.96 48.98 on 9",
    "right to left, a far interval, text 1, 100": "77.96 0 22.04 33 | 0+2: 0 0 100 11 at 82.96 88.98 on 9 | 2+1: 0 11 100 11 at 95 on 9 | 3+2: 0 22 100 11 at 82.96 88.98 on 9",
    "right to left, a far interval, text 2, 60": "31.94 0 28.06 22 | 0+3: 0 0 60 11 at 42.96 48.98 36.94 on 9 | 3+1: 0 11 60 11 at 55 on 9",
    "right to left, a far interval, text 2, 100": "71.94 0 28.06 22 | 0+3: 0 0 100 11 at 82.96 88.98 76.94 on 9 | 3+1: 0 11 100 11 at 95 on 9",
    "right to left, a far interval, text 3, 60": "38 0 22 55 | 0+2: 0 0 60 11 at 49 43 on 8 | 2+1: 0 11 60 11 at 55 on 9 | 3+2: 0 22 60 11 at 49 43 on 8 | 5+1: 0 33 60 11 at 55 on 9 | 6+2: 0 44 60 11 at 49 43 on 8",
    "right to left, a far interval, text 3, 100": "78 0 22 55 | 0+2: 0 0 100 11 at 89 83 on 8 | 2+1: 0 11 100 11 at 95 on 9 | 3+2: 0 22 100 11 at 89 83 on 8 | 5+1: 0 33 100 11 at 95 on 9 | 6+2: 0 44 100 11 at 89 83 on 8",
    "right to left, a far interval, text 4, 60": "37.96 0 22.04 33 | 0+2: 0 0 60 11 at 42.96 48.98 on 9 | 2+1: 0 11 60 11 at 55 on 9 | 3+2: 0 22 60 11 at 49 43 on 8",
    "right to left, a far interval, text 4, 100": "77.96 0 22.04 33 | 0+2: 0 0 100 11 at 82.96 88.98 on 9 | 2+1: 0 11 100 11 at 95 on 9 | 3+2: 0 22 100 11 at 89 83 on 8",
    "right to left, an interval, text 0, 60": "15.98 0 44.02 33 | 0+3: 0 0 60 11 at 48.98 27 20.98 on 9 | 3+2: 0 11 60 11 at 27 20.98 on 9 | 5+2: 0 22 60 11 at 27 20.98 on 9",
    "right to left, an interval, text 0, 100": "6 0 94 22 | 0+6: 0 0 100 11 at 88.98 67 60.98 39 32.98 11 on 9 | 6+1: 0 11 100 11 at 88.98 on 9",
    "right to left, an interval, text 1, 60": "9.96 0 50.04 11 | 0+5: 0 0 60 11 at 42.96 48.98 27 14.96 20.98 on 9",
    "right to left, an interval, text 1, 100": "49.96 0 50.04 11 | 0+5: 0 0 100 11 at 82.96 88.98 67 54.96 60.98 on 9",
    "right to left, an interval, text 2, 60": "22 0 38 11 | 0+4: 0 0 60 11 at 42.96 48.98 36.94 27 on 9",
    "right to left, an interval, text 2, 100": "62 0 38 11 | 0+4: 0 0 100 11 at 82.96 88.98 76.94 67 on 9",
    "right to left, an interval, text 3, 60": "10 0 50 24 | 0+5: 0 0 60 12 at 49 43 27 21 15 on 9 | 5+3: 0 12 60 12 at 27 21 15 on 9",
    "right to left, an interval, text 3, 100": "22 0 78 12 | 0+8: 0 0 100 12 at 89 83 67 61 55 39 33 27 on 9",
    "right to left, an interval, text 4, 60": "10 0 50 12 | 0+5: 0 0 60 12 at 42.96 48.98 27 21 15 on 9",
    "right to left, an interval, text 4, 100": "50 0 50 12 | 0+5: 0 0 100 12 at 82.96 88.98 67 61 55 on 9",
    "right to left, a natural stop and an interval, text 0, 60": "3.98 0 56.02 33 | 0+3: 0 0 60 11 at 48.98 15 8.98 on 9 | 3+2: 0 11 60 11 at 15 8.98 on 9 | 5+2: 0 22 60 11 at 15 8.98 on 9",
    "right to left, a natural stop and an interval, text 0, 100": "6 0 94 22 | 0+6: 0 0 100 11 at 88.98 55 48.98 39 32.98 11 on 9 | 6+1: 0 11 100 11 at 88.98 on 9",
    "right to left, a natural stop and an interval, text 1, 60": "10 0 50 22 | 0+3: 0 0 60 11 at 42.96 48.98 15 on 9 | 3+2: 0 11 60 11 at 42.96 48.98 on 9",
    "right to left, a natural stop and an interval, text 1, 100": "37.96 0 62.04 11 | 0+5: 0 0 100 11 at 82.96 88.98 55 42.96 48.98 on 9",
    "right to left, a natural stop and an interval, text 2, 60": "10 0 50 11 | 0+4: 0 0 60 11 at 42.96 48.98 36.94 15 on 9",
    "right to left, a natural stop and an interval, text 2, 100": "50 0 50 11 | 0+4: 0 0 100 11 at 82.96 88.98 76.94 55 on 9",
    "right to left, a natural stop and an interval, text 3, 60": "10 0 50 35 | 0+3: 0 0 60 12 at 49 43 15 on 9 | 3+3: 0 12 60 12 at 49 43 15 on 9 | 6+2: 0 24 60 11 at 49 43 on 8",
    "right to left, a natural stop and an interval, text 3, 100": "22 0 78 12 | 0+8: 0 0 100 12 at 89 83 55 49 43 39 33 27 on 9",
    "right to left, a natural stop and an interval, text 4, 60": "10 0 50 22 | 0+3: 0 0 60 11 at 42.96 48.98 15 on 9 | 3+2: 0 11 60 11 at 49 43 on 8",
    "right to left, a natural stop and an interval, text 4, 100": "38 0 62 12 | 0+5: 0 0 100 12 at 82.96 88.98 55 49 43 on 9",
    "right to left, a right stop, text 0, 60": "3.98 0 56.02 33 | 0+3: 0 0 60 11 at 48.98 15 8.98 on 9 | 3+2: 0 11 60 11 at 15 8.98 on 9 | 5+2: 0 22 60 11 at 15 8.98 on 9",
    "right to left, a right stop, text 0, 100": "43.98 0 56.02 33 | 0+3: 0 0 100 11 at 88.98 55 48.98 on 9 | 3+2: 0 11 100 11 at 55 48.98 on 9 | 5+2: 0 22 100 11 at 55 48.98 on 9",
    "right to left, a right stop, text 1, 60": "10 0 50 22 | 0+3: 0 0 60 11 at 42.96 48.98 15 on 9 | 3+2: 0 11 60 11 at 42.96 48.98 on 9",
    "right to left, a right stop, text 1, 100": "37.96 0 62.04 11 | 0+5: 0 0 100 11 at 82.96 88.98 55 42.96 48.98 on 9",
    "right to left, a right stop, text 2, 60": "10 0 50 11 | 0+4: 0 0 60 11 at 42.96 48.98 36.94 15 on 9",
    "right to left, a right stop, text 2, 100": "50 0 50 11 | 0+4: 0 0 100 11 at 82.96 88.98 76.94 55 on 9",
    "right to left, a right stop, text 3, 60": "10 0 50 35 | 0+3: 0 0 60 12 at 49 43 15 on 9 | 3+3: 0 12 60 12 at 49 43 15 on 9 | 6+2: 0 24 60 11 at 49 43 on 8",
    "right to left, a right stop, text 3, 100": "38 0 62 24 | 0+5: 0 0 100 12 at 89 83 55 49 43 on 9 | 5+3: 0 12 100 12 at 55 49 43 on 9",
    "right to left, a right stop, text 4, 60": "10 0 50 22 | 0+3: 0 0 60 11 at 42.96 48.98 15 on 9 | 3+2: 0 11 60 11 at 49 43 on 8",
    "right to left, a right stop, text 4, 100": "38 0 62 12 | 0+5: 0 0 100 12 at 82.96 88.98 55 49 43 on 9",
    "right to left, no stops, text 0, 60": "43.98 0 16.02 77 | 0+1: 0 0 60 11 at 48.98 on 9 | 1+1: 0 11 60 11 at 55 on 9 | 2+1: 0 22 60 11 at 48.98 on 9 | 3+1: 0 33 60 11 at 55 on 9 | 4+1: 0 44 60 11 at 48.98 on 9 | 5+1: 0 55 60 11 at 55 on 9 | 6+1: 0 66 60 11 at 48.98 on 9",
    "right to left, no stops, text 0, 100": "83.98 0 16.02 77 | 0+1: 0 0 100 11 at 88.98 on 9 | 1+1: 0 11 100 11 at 95 on 9 | 2+1: 0 22 100 11 at 88.98 on 9 | 3+1: 0 33 100 11 at 95 on 9 | 4+1: 0 44 100 11 at 88.98 on 9 | 5+1: 0 55 100 11 at 95 on 9 | 6+1: 0 66 100 11 at 88.98 on 9",
    "right to left, no stops, text 1, 60": "37.96 0 22.04 33 | 0+2: 0 0 60 11 at 42.96 48.98 on 9 | 2+1: 0 11 60 11 at 55 on 9 | 3+2: 0 22 60 11 at 42.96 48.98 on 9",
    "right to left, no stops, text 1, 100": "77.96 0 22.04 33 | 0+2: 0 0 100 11 at 82.96 88.98 on 9 | 2+1: 0 11 100 11 at 95 on 9 | 3+2: 0 22 100 11 at 82.96 88.98 on 9",
    "right to left, no stops, text 2, 60": "31.94 0 28.06 22 | 0+3: 0 0 60 11 at 42.96 48.98 36.94 on 9 | 3+1: 0 11 60 11 at 55 on 9",
    "right to left, no stops, text 2, 100": "71.94 0 28.06 22 | 0+3: 0 0 100 11 at 82.96 88.98 76.94 on 9 | 3+1: 0 11 100 11 at 95 on 9",
    "right to left, no stops, text 3, 60": "38 0 22 55 | 0+2: 0 0 60 11 at 49 43 on 8 | 2+1: 0 11 60 11 at 55 on 9 | 3+2: 0 22 60 11 at 49 43 on 8 | 5+1: 0 33 60 11 at 55 on 9 | 6+2: 0 44 60 11 at 49 43 on 8",
    "right to left, no stops, text 3, 100": "78 0 22 55 | 0+2: 0 0 100 11 at 89 83 on 8 | 2+1: 0 11 100 11 at 95 on 9 | 3+2: 0 22 100 11 at 89 83 on 8 | 5+1: 0 33 100 11 at 95 on 9 | 6+2: 0 44 100 11 at 89 83 on 8",
    "right to left, no stops, text 4, 60": "37.96 0 22.04 33 | 0+2: 0 0 60 11 at 42.96 48.98 on 9 | 2+1: 0 11 60 11 at 55 on 9 | 3+2: 0 22 60 11 at 49 43 on 8",
    "right to left, no stops, text 4, 100": "77.96 0 22.04 33 | 0+2: 0 0 100 11 at 82.96 88.98 on 9 | 2+1: 0 11 100 11 at 95 on 9 | 3+2: 0 22 100 11 at 89 83 on 8",
    "right to left, indents, text 0, 60": "15.98 0 32.02 33 | 0+3: 0 0 60 11 at 36.98 27 20.98 on 9 | 3+2: 0 11 60 11 at 27 20.98 on 9 | 5+2: 0 22 60 11 at 27 20.98 on 9",
    "right to left, indents, text 0, 100": "27.98 0 60.02 22 | 0+5: 0 0 100 11 at 76.98 67 60.98 39 32.98 on 9 | 5+2: 0 11 100 11 at 67 60.98 on 9",
    "right to left, indents, text 1, 60": "9.96 0 38.04 11 | 0+5: 0 0 60 11 at 30.96 36.98 27 14.96 20.98 on 9",
    "right to left, indents, text 1, 100": "49.96 0 38.04 11 | 0+5: 0 0 100 11 at 70.96 76.98 67 54.96 60.98 on 9",
    "right to left, indents, text 2, 60": "19.94 0 28.06 22 | 0+3: 0 0 60 11 at 30.96 36.98 24.94 on 9 | 3+1: 0 11 60 11 at 27 on 9",
    "right to left, indents, text 2, 100": "34 0 54 11 | 0+4: 0 0 100 11 at 70.96 76.98 64.94 39 on 9",
    "right to left, indents, text 3, 60": "10 0 38 24 | 0+5: 0 0 60 12 at 37 31 27 21 15 on 9 | 5+3: 0 12 60 12 at 27 21 15 on 9",
    "right to left, indents, text 3, 100": "22 0 66 12 | 0+8: 0 0 100 12 at 77 71 67 61 55 39 33 27 on 9",
    "right to left, indents, text 4, 60": "10 0 38 12 | 0+5: 0 0 60 12 at 30.96 36.98 27 21 15 on 9",
    "right to left, indents, text 4, 100": "50 0 38 12 | 0+5: 0 0 100 12 at 70.96 76.98 67 61 55 on 9",
    "right to left, clipped, text 0, 60": "9.96 0 50.04 11 | 0+7: 0 0 60 11 at 48.98 33.02 27 27 20.98 20.98 14.96 on 9",
    "right to left, clipped, text 0, 100": "6 0 94 11 | 0+7: 0 0 100 11 at 88.98 73.02 67 45.02 39 17.02 11 on 9",
    "right to left, clipped, text 1, 60": "22 0 38 11 | 0+5: 0 0 60 11 at 42.96 48.98 39.04 27 33.02 on 9",
    "right to left, clipped, text 1, 100": "62 0 38 11 | 0+5: 0 0 100 11 at 82.96 88.98 79.04 67 73.02 on 9",
    "right to left, clipped, text 2, 60": "22 0 38 11 | 0+4: 0 0 60 11 at 42.96 48.98 36.94 27 on 9",
    "right to left, clipped, text 2, 100": "62 0 38 11 | 0+4: 0 0 100 11 at 82.96 88.98 76.94 67 on 9",
    "right to left, clipped, text 3, 60": "10 0 50 12 | 0+8: 0 0 60 12 at 49 43 39 33 27 27 21 15 on 9",
    "right to left, clipped, text 3, 100": "34 0 66 12 | 0+8: 0 0 100 12 at 89 83 79 73 67 51 45 39 on 9",
    "right to left, clipped, text 4, 60": "22 0 38 12 | 0+5: 0 0 60 12 at 42.96 48.98 39 33 27 on 9",
    "right to left, clipped, text 4, 100": "62 0 38 12 | 0+5: 0 0 100 12 at 82.96 88.98 79 73 67 on 9",
    "right to left, clipped, with an indent, text 0, 60": "3.94 0 44.06 11 | 0+7: 0 0 60 11 at 36.98 27 20.98 20.98 14.96 14.96 8.94 on 9",
    "right to left, clipped, with an indent, text 0, 100": "21.96 0 66.04 11 | 0+7: 0 0 100 11 at 76.98 67 60.98 39 32.98 32.98 26.96 on 9",
    "right to left, clipped, with an indent, text 1, 60": "9.96 0 38.04 11 | 0+5: 0 0 60 11 at 30.96 36.98 27 14.96 20.98 on 9",
    "right to left, clipped, with an indent, text 1, 100": "49.96 0 38.04 11 | 0+5: 0 0 100 11 at 70.96 76.98 67 54.96 60.98 on 9",
    "right to left, clipped, with an indent, text 2, 60": "19.94 0 28.06 11 | 0+4: 0 0 60 11 at 30.96 36.98 24.94 24.94 on 9",
    "right to left, clipped, with an indent, text 2, 100": "34 0 54 11 | 0+4: 0 0 100 11 at 70.96 76.98 64.94 39 on 9",
    "right to left, clipped, with an indent, text 3, 60": "0 0 48 12 | 0+8: 0 0 60 12 at 39 33 29 23 17 17 11 5 on 9",
    "right to left, clipped, with an indent, text 3, 100": "22 0 66 12 | 0+8: 0 0 100 12 at 77 71 67 61 55 39 33 27 on 9",
    "right to left, clipped, with an indent, text 4, 60": "10 0 38 12 | 0+5: 0 0 60 12 at 30.96 36.98 27 21 15 on 9",
    "right to left, clipped, with an indent, text 4, 100": "50 0 38 12 | 0+5: 0 0 100 12 at 70.96 76.98 67 61 55 on 9",
    "right to left, truncated, text 0, 60": "9.96 0 50.04 11 | 0+7: 0 0 60 11 at 48.98 33.02 27 27 20.98 20.98 14.96 on 9",
    "right to left, truncated, text 0, 100": "6 0 94 11 | 0+7: 0 0 100 11 at 88.98 73.02 67 45.02 39 17.02 11 on 9",
    "right to left, truncated, text 1, 60": "22 0 38 11 | 0+5: 0 0 60 11 at 42.96 48.98 39.04 27 33.02 on 9",
    "right to left, truncated, text 1, 100": "62 0 38 11 | 0+5: 0 0 100 11 at 82.96 88.98 79.04 67 73.02 on 9",
    "right to left, truncated, text 2, 60": "22 0 38 11 | 0+4: 0 0 60 11 at 42.96 48.98 36.94 27 on 9",
    "right to left, truncated, text 2, 100": "62 0 38 11 | 0+4: 0 0 100 11 at 82.96 88.98 76.94 67 on 9",
    "right to left, truncated, text 3, 60": "10 0 50 12 | 0+8: 0 0 60 12 at 49 43 39 33 27 27 21 15 on 9",
    "right to left, truncated, text 3, 100": "34 0 66 12 | 0+8: 0 0 100 12 at 89 83 79 73 67 51 45 39 on 9",
    "right to left, truncated, text 4, 60": "22 0 38 12 | 0+5: 0 0 60 12 at 42.96 48.98 39 33 27 on 9",
    "right to left, truncated, text 4, 100": "62 0 38 12 | 0+5: 0 0 100 12 at 82.96 88.98 79 73 67 on 9",
    "right to left, at the left, text 0, 60": "0 0 38 33 | 0+3: 0 0 60 11 at 26.98 11.02 5 on 9 | 3+2: 0 11 60 11 at 11.02 5 on 9 | 5+2: 0 22 60 11 at 11.02 5 on 9",
    "right to left, at the left, text 0, 100": "0 0 94 11 | 0+7: 0 0 100 11 at 82.98 67.02 61 39.02 33 11.02 5 on 9",
    "right to left, at the left, text 1, 60": "0 0 38 11 | 0+5: 0 0 60 11 at 20.96 26.98 17.04 5 11.02 on 9",
    "right to left, at the left, text 1, 100": "0 0 38 11 | 0+5: 0 0 100 11 at 20.96 26.98 17.04 5 11.02 on 9",
    "right to left, at the left, text 2, 60": "0 0 38 11 | 0+4: 0 0 60 11 at 20.96 26.98 14.94 5 on 9",
    "right to left, at the left, text 2, 100": "0 0 38 11 | 0+4: 0 0 100 11 at 20.96 26.98 14.94 5 on 9",
    "right to left, at the left, text 3, 60": "0 0 38 24 | 0+5: 0 0 60 12 at 27 21 17 11 5 on 9 | 5+3: 0 12 60 12 at 17 11 5 on 9",
    "right to left, at the left, text 3, 100": "0 0 66 12 | 0+8: 0 0 100 12 at 55 49 45 39 33 17 11 5 on 9",
    "right to left, at the left, text 4, 60": "0 0 38 12 | 0+5: 0 0 60 12 at 20.96 26.98 17 11 5 on 9",
    "right to left, at the left, text 4, 100": "0 0 38 12 | 0+5: 0 0 100 12 at 20.96 26.98 17 11 5 on 9",
    "100 by 0": "0 0 100 44 | 0+15: 0 0 100 11 at 5 on 9 | 15+15: 0 11 100 11 at 5 on 9 | 30+3: 0 22 100 11 at 5 on 9 | 33+2: 0 33 100 11 at 5 on 9",
    "100 by 0, TextKit 2": "0 0 90 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12 42.14 48.16 54.18 60.21 66.23 72.25 78.27 84.29 | 0 11 84.29 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12 42.14 48.16 54.18 60.21 66.23 72.25 78.27 84.29 | 0 0 12.04 11 at 0 6.02 12.04 | 0 0 12.04 11 at 0 6.02",
    "100 by 0, center": "2.86 0 94.29 22 | 0+15: 0 0 100 11 at 7.86 on 9 | 15+2: 0 11 100 11 at 43.98 on 9",
    "100 by 0, right": "5.71 0 94.29 22 | 0+15: 0 0 100 11 at 10.71 on 9 | 15+2: 0 11 100 11 at 82.96 on 9",
    "0 by 30": "0 0 184.59 22 | 0+30: 0 0 10000000 11 at 5 on 9 | 30+3: 0 11 10000000 11 at 5 on 9",
    "0 by 30, TextKit 2": "0 0 174.59 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12 42.14 48.16 54.18 60.21 66.23 72.25 78.27 84.29 90.31 96.33 102.35 108.37 114.39 120.41 126.43 132.45 138.47 144.49 150.51 156.53 162.55 168.57 174.59 | 0 0 12.04 11 at 0 6.02 12.04",
    "0 by 30, center": "0 0 94.29 22 | 0+15: 0 0 10000000 11 at 5 on 9 | 15+2: 0 11 10000000 11 at 5 on 9",
    "0 by 30, right": "0 0 94.29 22 | 0+15: 0 0 10000000 11 at 5 on 9 | 15+2: 0 11 10000000 11 at 5 on 9",
    "0 by 0": "0 0 184.59 33 | 0+30: 0 0 10000000 11 at 5 on 9 | 30+3: 0 11 10000000 11 at 5 on 9 | 33+2: 0 22 10000000 11 at 5 on 9",
    "0 by 0, TextKit 2": "0 0 174.59 11 at 0 6.02 12.04 18.06 24.08 30.1 36.12 42.14 48.16 54.18 60.21 66.23 72.25 78.27 84.29 90.31 96.33 102.35 108.37 114.39 120.41 126.43 132.45 138.47 144.49 150.51 156.53 162.55 168.57 174.59 | 0 0 12.04 11 at 0 6.02 12.04 | 0 0 12.04 11 at 0 6.02",
    "0 by 0, center": "0 0 94.29 22 | 0+15: 0 0 10000000 11 at 5 on 9 | 15+2: 0 11 10000000 11 at 5 on 9",
    "0 by 0, right": "0 0 94.29 22 | 0+15: 0 0 10000000 11 at 5 on 9 | 15+2: 0 11 10000000 11 at 5 on 9",
    "100 by -1": "0 0 100 44 | 0+15: 0 0 100 11 at 5 on 9 | 15+15: 0 11 100 11 at 5 on 9 | 30+3: 0 22 100 11 at 5 on 9 | 33+2: 0 33 100 11 at 5 on 9",
    "100 by -1, center": "2.86 0 94.29 22 | 0+15: 0 0 100 11 at 7.86 on 9 | 15+2: 0 11 100 11 at 43.98 on 9",
    "100 by -1, right": "5.71 0 94.29 22 | 0+15: 0 0 100 11 at 10.71 on 9 | 15+2: 0 11 100 11 at 82.96 on 9",
    "lines of 100 by 0": "0 0 100 11 | 20 25 50 11 | 0 40 100 11",
    "lines of 0 by 30": "0 0 10000000 11 | 0 0 0 0 | 0 0 0 0",
    "lines of 0 by 0": "0 0 10000000 11 | 20 25 50 11 | 0 40 100 11",
    "lines of 100 by 30": "0 0 100 11 | 0 0 0 0 | 0 0 0 0",
    "four lines over three rows, one line": "0 0 95 44 | 0+2: 0 0 55 11 at 5 on 9 | 2+2: 0 11 55 11 at 5 on 9 | 4+2: 0 22 55 11 at 5 on 9 | 6+2: 0 33 55 11 at 5 on 9 | 8+2: 45 0 55 11 at 5 on 9 | 10+6: 0 11 100 11 at 5 on 9 | 16+4: 0 22 100 11 at 5 on 9",
    "one line, three lines over two rows": "0 0 95 55 | 0+2: 0 0 55 11 at 5 on 9 | 2+2: 45 0 55 11 at 5 on 9 | 4+2: 45 11 55 11 at 5 on 9 | 6+2: 45 22 55 11 at 5 on 9 | 8+6: 0 33 100 11 at 5 on 9 | 14+4: 0 44 100 11 at 5 on 9",
    "one line, three padded lines over two rows": "0 0 95 59 | 0+2: 0 0 55 11 at 5 on 9 | 2+2: 47 2 51 11 at 5 on 9 | 4+2: 47 13 51 11 at 5 on 9 | 6+2: 47 24 51 11 at 5 on 9 | 8+6: 0 37 100 11 at 5 on 9 | 14+4: 0 48 100 11 at 5 on 9",
    "three lines, one over three rows": "0 0 95 33 | 0+2: 0 0 55 11 at 5 on 9 | 2+2: 0 11 55 11 at 5 on 9 | 4+2: 0 22 55 11 at 5 on 9 | 6+2: 45 0 55 11 at 5 on 9 | 8+6: 0 11 100 11 at 5 on 9 | 14+4: 0 22 100 11 at 5 on 9",
    "four lines over three rows": "0 0 95 66 | 0+2: 0 0 100 11 at 5 on 9 | 2+2: 0 11 100 11 at 5 on 9 | 4+2: 0 22 100 11 at 5 on 9 | 6+2: 0 33 100 11 at 5 on 9 | 8+6: 0 44 100 11 at 5 on 9 | 14+4: 0 55 100 11 at 5 on 9",
    "four lines over two rows, two over three": "0 0 95 44 | 0+2: 0 0 55 11 at 5 on 9 | 2+2: 0 11 55 11 at 5 on 9 | 4+2: 0 22 55 11 at 5 on 9 | 6+2: 0 33 55 11 at 5 on 9 | 8+2: 45 0 55 11 at 5 on 9 | 10+2: 45 11 55 11 at 5 on 9 | 12+6: 0 22 100 11 at 5 on 9 | 18+4: 0 33 100 11 at 5 on 9",
    "five lines over three rows, one and two": "0 0 95 55 | 0+2: 0 0 55 11 at 5 on 9 | 2+2: 0 11 55 11 at 5 on 9 | 4+2: 0 22 55 11 at 5 on 9 | 6+2: 0 33 55 11 at 5 on 9 | 8+2: 0 44 55 11 at 5 on 9 | 10+2: 45 0 55 11 at 5 on 9 | 12+2: 45 11 55 11 at 5 on 9 | 14+2: 45 22 55 11 at 5 on 9 | 16+6: 0 33 100 11 at 5 on 9 | 22+4: 0 44 100 11 at 5 on 9",
    "four padded lines over three rows, one line": "0 0 95 50 | 0+2: 3 3 49 11 at 5 on 9 | 2+2: 3 14 49 11 at 5 on 9 | 4+2: 3 25 49 11 at 5 on 9 | 6+2: 3 36 49 11 at 5 on 9 | 8+2: 45 0 55 11 at 5 on 9 | 10+6: 0 11 100 11 at 5 on 9 | 16+4: 0 22 100 11 at 5 on 9",
    "turned letters, natural, ink": "1.5 9 17.5 88 | 12.5 20 42 94",
    "turned letters, center, ink": "1.5 9 9 79.5 | 12.5 20 24 76.5",
    "turned letters and figures, natural, ink": "1.5 9 17.5 88 | 12.5 20 42 94",
    "turned letters and figures, center, ink": "1.5 9 9 79 | 12.5 20 24 76.5",
    "turned letters, then Hebrew, natural, ink": "1.5 9 24 94 | 12.5 20 48 94",
    "turned letters, then Hebrew, center, ink": "1.5 9 15 85.5 | 12.5 20 27 73.5",
    "turned two paragraphs, natural, ink": "1.5 9 17.5 88 | 12.5 20 72 94 | 23.5 31 17.5 88 | 34.5 42 72 94",
    "turned two paragraphs, center, ink": "1.5 9 9 79.5 | 12.5 20 39 61.5 | 23.5 31 9 79.5 | 34.5 42 39 61.5",
    "turned places": "16.73 22.75 28.77 34.79 40.82 46.84 52.86 58.88 64.9 70.92 76.94 82.96 88.98",
    "stand-in 0": "0 0 24.44 24 | 0+1: 0 0 200 24 at 5 on 19",
    "stand-in 0, TextKit 2": "0 0 14.44 24 at 0",
    "stand-in 0, string": "24",
    "stand-in 1": "0 0 44.44 28 | 0+2: 0 0 200 28 at 5 on 21",
    "stand-in 1, TextKit 2": "0 0 34.44 24 at 0 14.44",
    "stand-in 1, string": "24",
    "stand-in 2": "0 0 30 28 | 0+1: 0 0 200 28 at 5 on 21",
    "stand-in 2, TextKit 2": "0 0 20 24 at 0",
    "stand-in 2, string": "24",
    "stand-in 3": "0 0 44.44 31 | 0+2: 0 0 200 31 at 5 on 19",
    "stand-in 3, TextKit 2": "0 0 34.44 24 at 0 14.44",
    "stand-in 3, string": "24",
    "stand-in 4": "0 0 47.44 29 | 0+3: 0 0 200 29 at 5 on 22",
    "stand-in 4, TextKit 2": "0 0 37.44 24 at 0 14.44 0",
    "stand-in 4, string": "24",
    "stand-in 5": "0 0 36.13 28.71 | 0+2: 0 0 200 28.71 at 5 on 19",
    "stand-in 5, TextKit 2": "0 0 26.13 24 at 0 14.44",
    "stand-in 5, string": "24",
    "stand-in 6": "0 0 30 52 | 0+2: 0 0 200 28 at 5 on 21 | 2+1: 0 28 200 24 at 5 on 19",
    "stand-in 6, TextKit 2": "0 0 20 24 at 0 20 | 0 0 14.44 24 at 0",
    "stand-in 6, string": "48",
    "stand-in, insertion": "0 0 54.44 56 | 0+4: 0 0 200 28 at 5 on 21 | 4+1: 0 28 200 28 at 5 on 21",
    "stand-in, replacement": "0 0 44.44 56 | 0+3: 0 0 200 28 at 5 on 21 | 3+1: 0 28 200 28 at 5 on 21",
    "stand-in, deletion": "0 0 30 56 | 0+2: 0 0 200 28 at 5 on 21 | 2+1: 0 28 200 28 at 5 on 21",
    "stand-in, color": "0 0 44.44 56 | 0+3: 0 0 200 28 at 5 on 21 | 3+1: 0 28 200 28 at 5 on 21",
    "stand-in, new text": "0 0 30 48 | 0+2: 0 0 200 24 at 5 on 19 | 2+1: 0 24 200 24 at 5 on 19",
    "stand-in, text view, TextKit 1": "64",
    "stand-in, text view, TextKit 2": "64",
    "used": "0 0 110 11",
    "used, still": "0 0 22.04 11",
    "used, still and scrolling again": "0 0 110 11",
    "used, a number of lines": "0 0 22.04 11",
    "used, spaces between": "0 0 110 37",
    "used, a block": "0 0 24.04 37",
    "used, no size": "0 0 10000000 22",
    "used, no size and still": "0 0 40.1 22",
    "used, wider": "0 0 160 11",
    "fits": "22.5",
    "fits, TextKit 1": "110",
    "cut cell, 11": "0 0 36.12 11 | 1.5 9 0.5 35.5",
    "cut cell, 14": "0 0 36.12 22 | 1.5 9 0.5 29.5 | 12.5 14 22 29",
    "cut cell, 20": "0 0 36.12 22 | 1.5 9 0.5 29.5 | 12.5 20 1 35.5",
    "cut cell, 23": "0 0 36.12 33 | 1.5 9 0.5 29.5 | 12.5 20 1 29",
    "cut cell, 32": "0 0 36.12 33 | 1.5 9 0.5 29.5 | 12.5 20 1 29 | 23.5 31 0.5 35.5",
    "cut cell, 41": "0 0 40 44 | 1.5 9 0.5 29.5 | 12.5 20 1 29 | 23.5 31 0.5 29 | 34.5 41 0.5 29",
    "cut cell, 56": "0 0 40 55 | 1.5 9 0.5 29.5 | 12.5 20 1 29 | 23.5 31 0.5 29 | 34.5 44 0.5 29 | 45.5 53 0.5 5.5",
    "minimum 0": "12.04 20 | 0 0 12.04 20 | 0 -2 12.04 20",
    "minimum 0, ink": "10.5 18 0.5 11.5",
    "minimum 0, label": "12.5 20: 10.5 18 0.5 11.5 || 12.5 20: 10.5 18 0.5 11.5 || 12.5 20: 10.5 18 0.5 11.5",
    "minimum 1": "12.04 60 | 0 0 12.04 60 | 0 -2 12.04 20",
    "minimum 1, ink": "10.5 18 0.5 11.5 | 30.5 38 1 11",
    "minimum 1, label": "12.5 60: 10.5 18 0.5 11.5 | 30.5 38 1 11 || 12.5 20: 10.5 18 0.5 11.5 || 12.5 40: 10.5 18 0.5 11.5 | 30.5 38 1 11",
    "minimum 2": "66.23 40 | 0 0 36.12 60 | 0 -2 40 20",
    "minimum 2, ink": "10.5 18 0.5 29.5 | 30.5 38 1 29 | 52.5 58 0.5 11.5",
    "minimum 2, label": "36.5 60: 10.5 18 0.5 29.5 | 30.5 38 1 29 | 52.5 58 0.5 11.5 || 66.5 20: 10.5 18 0.5 65 || 36.5 40: 10.5 18 0.5 29.5 | 30.5 38 1 29",
    "minimum, Helvetica": "40",
    "minimum, body": "42.02 | 44",
    "maximum 0": "12.04 8 | 0 0 12.04 8 | 0 -2 12.04 8",
    "maximum 0, ink": "0 6 0.5 11.5",
    "maximum 0, label": "12.5 8: 0 6 0.5 11.5 || 12.5 8: 0 6 0.5 11.5 || 12.5 8: 0 6 0.5 11.5",
    "maximum 1": "12.04 24 | 0 0 12.04 24 | 0 -2 12.04 8",
    "maximum 1, ink": "0 6 0.5 11.5 | 6.5 14 1 11",
    "maximum 1, label": "12.5 24: 0 6 0.5 11.5 | 6.5 14 1 11 || 12.5 8: 0 6 0.5 11.5 || 12.5 16: 0 6 0.5 11.5 | 6.5 14 1 11",
    "maximum 2": "66.23 16 | 0 0 36.12 24 | 0 -2 40 8",
    "maximum 2, ink": "0 6 0.5 29.5 | 6.5 14 1 29 | 16.5 22 0.5 11.5",
    "maximum 2, label": "36.5 24: 0 6 0.5 29.5 | 6.5 14 1 29 | 16.5 22 0.5 11.5 || 66.5 8: 0 6 0.5 65 || 36.5 16: 0 6 0.5 29.5 | 6.5 14 1 29",
    "maximum, Helvetica": "16",
    "maximum, body": "17.98 | 19.96",
    "multiple 0": "12.04 16.5 | 0 0 12.04 16.5 | 0 -2 12.04 16.5",
    "multiple 0, ink": "7 14.5 0.5 11.5",
    "multiple 0, label": "12.5 16.5: 7 14.5 0.5 11.5 || 12.5 16.5: 7 14.5 0.5 11.5 || 12.5 16.5: 7 14.5 0.5 11.5",
    "multiple 1": "12.04 49.5 | 0 0 12.04 49.5 | 0 -2 12.04 16.5",
    "multiple 1, ink": "7 14.5 0.5 11.5 | 23.5 31 1 11",
    "multiple 1, label": "12.5 49.5: 7 14.5 0.5 11.5 | 23.5 31 1 11 || 12.5 16.5: 7 14.5 0.5 11.5 || 12.5 33: 7 14.5 0.5 11.5 | 23.5 31 1 11",
    "multiple 2": "66.23 33 | 0 0 36.12 49.5 | 0 -2 40 16.5",
    "multiple 2, ink": "7 14.5 0.5 29.5 | 23.5 31 1 29 | 42 47.5 0.5 11.5",
    "multiple 2, label": "36.5 49.5: 7 14.5 0.5 29.5 | 23.5 31 1 29 | 42 47.5 0.5 11.5 || 66.5 16.5: 7 14.5 0.5 65 || 36.5 33: 7 14.5 0.5 29.5 | 23.5 31 1 29",
    "multiple, Helvetica": "54",
    "multiple, body": "62.04 | 64.02",
    "small multiple 0": "12.04 5.5 | 0 0 12.04 5.5 | 0 -2 12.04 5.5",
    "small multiple 0, ink": "0 3.5 0.5 11.5",
    "small multiple 0, label": "12.5 5.5: 0 3.5 0.5 11.5 || 12.5 5.5: 0 3.5 0.5 11.5 || 12.5 5.5: 0 3.5 0.5 11.5",
    "small multiple 1": "12.04 16.5 | 0 0 12.04 16.5 | 0 -2 12.04 5.5",
    "small multiple 1, ink": "0 9 0.5 11.5",
    "small multiple 1, label": "12.5 16.5: 0 9 0.5 11.5 || 12.5 5.5: 0 3.5 0.5 11.5 || 12.5 11: 0 9 0.5 11.5",
    "small multiple 2": "66.23 11 | 0 0 36.12 16.5 | 0 -2 40 5.5",
    "small multiple 2, ink": "0 14.5 0.5 29.5",
    "small multiple 2, label": "36.5 16.5: 0 14.5 0.5 29.5 || 66.5 5.5: 0 3.5 0.5 65 || 36.5 11: 0 9 0.5 29.5",
    "small multiple, Helvetica": "18",
    "small multiple, body": "22 | 23.98",
    "multiple and maximum 0": "12.04 15 | 0 0 12.04 15 | 0 -2 12.04 15",
    "multiple and maximum 0, ink": "5.5 13 0.5 11.5",
    "multiple and maximum 0, label": "12.5 15: 5.5 13 0.5 11.5 || 12.5 15: 5.5 13 0.5 11.5 || 12.5 15: 5.5 13 0.5 11.5",
    "multiple and maximum 1": "12.04 45 | 0 0 12.04 45 | 0 -2 12.04 15",
    "multiple and maximum 1, ink": "5.5 13 0.5 11.5 | 20.5 28 1 11",
    "multiple and maximum 1, label": "12.5 45: 5.5 13 0.5 11.5 | 20.5 28 1 11 || 12.5 15: 5.5 13 0.5 11.5 || 12.5 30: 5.5 13 0.5 11.5 | 20.5 28 1 11",
    "multiple and maximum 2": "66.23 30 | 0 0 36.12 45 | 0 -2 40 15",
    "multiple and maximum 2, ink": "5.5 13 0.5 29.5 | 20.5 28 1 29 | 37.5 43 0.5 11.5",
    "multiple and maximum 2, label": "36.5 45: 5.5 13 0.5 29.5 | 20.5 28 1 29 | 37.5 43 0.5 11.5 || 66.5 15: 5.5 13 0.5 65 || 36.5 30: 5.5 13 0.5 29.5 | 20.5 28 1 29",
    "multiple and maximum, Helvetica": "30",
    "multiple and maximum, body": "31.98 | 33.96",
    "before 0": "12.04 11 | 0 0 12.04 11 | 0 -2 12.04 11",
    "before 0, ink": "1.5 9 0.5 11.5",
    "before 0, label": "12.5 11: 1.5 9 0.5 11.5 || 12.5 11: 1.5 9 0.5 11.5 || 12.5 11: 1.5 9 0.5 11.5",
    "before 1": "12.04 43 | 0 0 12.04 43 | 0 -2 12.04 11",
    "before 1, ink": "1.5 9 0.5 11.5 | 17.5 25 1 11",
    "before 1, label": "12.5 43: 1.5 9 0.5 11.5 | 17.5 25 1 11 || 12.5 11: 1.5 9 0.5 11.5 || 12.5 27: 1.5 9 0.5 11.5 | 17.5 25 1 11",
    "before 2": "66.23 27 | 0 0 36.12 38 | 0 -2 40 11",
    "before 2, ink": "1.5 9 0.5 29.5 | 12.5 20 1 29 | 30.5 36 0.5 11.5",
    "before 2, label": "36.5 38: 1.5 9 0.5 29.5 | 12.5 20 1 29 | 30.5 36 0.5 11.5 || 66.5 11: 1.5 9 0.5 65 || 36.5 22: 1.5 9 0.5 29.5 | 12.5 20 1 29",
    "before, Helvetica": "41",
    "before, body": "47.02 | 49",
    "after 0": "12.04 11 | 0 0 12.04 11 | 0 -2 12.04 11",
    "after 0, ink": "1.5 9 0.5 11.5",
    "after 0, label": "12.5 11: 1.5 9 0.5 11.5 || 12.5 11: 1.5 9 0.5 11.5 || 12.5 11: 1.5 9 0.5 11.5",
    "after 1": "12.04 47 | 0 0 12.04 47 | 0 -2 12.04 11",
    "after 1, ink": "1.5 9 0.5 11.5 | 19.5 27 1 11",
    "after 1, label": "12.5 47: 1.5 9 0.5 11.5 | 19.5 27 1 11 || 12.5 11: 1.5 9 0.5 11.5 || 12.5 29: 1.5 9 0.5 11.5 | 19.5 27 1 11",
    "after 2": "66.23 29 | 0 0 36.12 40 | 0 -2 40 11",
    "after 2, ink": "1.5 9 0.5 29.5 | 12.5 20 1 29 | 32.5 38 0.5 11.5",
    "after 2, label": "36.5 40: 1.5 9 0.5 29.5 | 12.5 20 1 29 | 32.5 38 0.5 11.5 || 66.5 11: 1.5 9 0.5 65 || 36.5 22: 1.5 9 0.5 29.5 | 12.5 20 1 29",
    "after, Helvetica": "43",
    "after, body": "49.02 | 51",
    "less after 0": "12.04 11 | 0 0 12.04 11 | 0 -2 12.04 11",
    "less after 0, ink": "1.5 9 0.5 11.5",
    "less after 0, label": "12.5 11: 1.5 9 0.5 11.5 || 12.5 11: 1.5 9 0.5 11.5 || 12.5 11: 1.5 9 0.5 11.5",
    "less after 1": "12.04 27 | 0 0 12.04 27 | 0 -2 12.04 11",
    "less after 1, ink": "1.5 9 0.5 11.5 | 9.5 17 1 11",
    "less after 1, label": "12.5 27: 1.5 9 0.5 11.5 | 9.5 17 1 11 || 12.5 11: 1.5 9 0.5 11.5 || 12.5 19: 1.5 9 0.5 11.5 | 9.5 17 1 11",
    "less after 2": "66.23 19 | 0 0 36.12 30 | 0 -2 40 11",
    "less after 2, ink": "1.5 9 0.5 29.5 | 12.5 20 1 29 | 22.5 28 0.5 11.5",
    "less after 2, label": "36.5 30: 1.5 9 0.5 29.5 | 12.5 20 1 29 | 22.5 28 0.5 11.5 || 66.5 11: 1.5 9 0.5 65 || 36.5 22: 1.5 9 0.5 29.5 | 12.5 20 1 29",
    "less after, Helvetica": "33",
    "less after, body": "39.02 | 41",
    "all 0": "12.04 16.5 | 0 0 12.04 16.5 | 0 -2 12.04 16.5",
    "all 0, ink": "7 14.5 0.5 11.5",
    "all 0, label": "12.5 16.5: 7 14.5 0.5 11.5 || 12.5 16.5: 7 14.5 0.5 11.5 || 12.5 16.5: 7 14.5 0.5 11.5",
    "all 1": "12.04 75.5 | 0 0 12.04 75.5 | 0 -2 12.04 16.5",
    "all 1, ink": "7 14.5 0.5 11.5 | 36.5 44 1 11",
    "all 1, label": "12.5 75.5: 7 14.5 0.5 11.5 | 36.5 44 1 11 || 12.5 16.5: 7 14.5 0.5 11.5 || 12.5 46: 7 14.5 0.5 11.5 | 36.5 44 1 11",
    "all 2": "66.23 46 | 0 0 36.12 66.5 | 0 -2 40 16.5",
    "all 2, ink": "7 14.5 0.5 29.5 | 27.5 35 1 29 | 59 64.5 0.5 11.5",
    "all 2, label": "36.5 66.5: 7 14.5 0.5 29.5 | 27.5 35 1 29 | 59 64.5 0.5 11.5 || 66.5 16.5: 7 14.5 0.5 65 || 36.5 37: 7 14.5 0.5 29.5 | 27.5 35 1 29",
    "all, Helvetica": "67",
    "all, body": "73.06 | 77.02",
    "cut at the width": "7.5 15 0.5 40",
    "mode 0, 0 lines, 19": "0 | 30.5 44 | 3.5 9 0.5 23 | 12.5 20 1 23.5 | 25.5 31 1 23 | 34.5 42 0.5 23",
    "mode 0, 0 lines, 8": "0 | 12.5 33 | 3.5 9 0.5 11 | 12.5 20 1 11.5 | 25.5 31 1 11",
    "mode 0, 1 lines, 19": "0 | 114.5 11 | 1.5 9 0.5 40",
    "mode 0, 1 lines, 8": "0 | 12.5 11 | 3.5 9 0.5 11",
    "mode 0, 2 lines, 19": "0 | 30.5 22 | 3.5 9 0.5 23 | 12.5 20 1 23.5",
    "mode 0, 2 lines, 8": "0 | 12.5 22 | 3.5 9 0.5 11 | 12.5 20 1 11.5",
    "mode 1, 0 lines, 19": "1 | 36.5 44 | 1.5 9 0.5 35.5 | 12.5 20 1 35 | 23.5 31 1 35 | 34.5 42 0.5 5",
    "mode 1, 0 lines, 8": "1 | 12.5 33 | 3.5 9 0.5 11 | 12.5 20 1 11.5 | 25.5 31 1 11",
    "mode 1, 1 lines, 19": "1 | 114.5 11 | 1.5 9 0.5 35.5",
    "mode 1, 1 lines, 8": "1 | 12.5 11 | 3.5 9 0.5 11",
    "mode 1, 2 lines, 19": "1 | 36.5 22 | 1.5 9 0.5 35.5 | 12.5 20 1 35",
    "mode 1, 2 lines, 8": "1 | 12.5 22 | 3.5 9 0.5 11 | 12.5 20 1 11.5",
    "mode 2, 0 lines, 19": "2 | 30.5 44 | 3.5 9 0.5 23 | 12.5 20 1 23.5 | 25.5 31 1 23 | 34.5 42 0.5 23",
    "mode 2, 0 lines, 8": "2 | 12.5 33 | 3.5 9 0.5 11 | 12.5 20 1 11.5 | 25.5 31 1 11",
    "mode 2, 1 lines, 19": "2 | 114.5 11 | 1.5 9 0.5 40",
    "mode 2, 1 lines, 8": "2 | 12.5 11 | 3.5 9 0.5 11",
    "mode 2, 2 lines, 19": "2 | 40 22 | 3.5 9 0.5 23 | 12.5 20 1 40",
    "mode 2, 2 lines, 8": "2 | 12.5 22 | 3.5 9 0.5 11 | 12.5 20 1 11.5",
    "mode without a style": "4",
    "mode after text": "0",
]
