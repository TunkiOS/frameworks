import CoreGraphics
import Foundation
import UIKit

// The lines a layout manager makes, in blocks and tables and outside them: their rectangles with the
// spacing in them, the places of their glyphs in text of either direction, what the backgrounds and
// borders paint, and what string drawing makes of such text. What is expected is in `recorded`, written down from the system's UIKit on Mac Catalyst
// 27.0 by the same functions; this file passes against it as well as ours.

private let font = UIFont(name: "Menlo-Regular", size: 10) ?? UIFont.systemFont(ofSize: 10)
private let hebrew = "\u{5D0}\u{5D1}\u{5D2}"
private typealias Style = NSMutableParagraphStyle

private func paragraph(_ text: String, in blocks: [NSTextBlock] = [], font: UIFont = font, _ change: (Style) -> Void = { _ in }) -> NSAttributedString {
    let style = Style()
    style.textBlocks = blocks
    change(style)
    return NSAttributedString(string: text, attributes: [.font: font, .paragraphStyle: style])
}

private func joined(_ parts: NSAttributedString...) -> NSAttributedString {
    let whole = NSMutableAttributedString()
    parts.forEach(whole.append)
    return whole
}

/// Gives a block the same width of each layer on every edge, and colors.
@discardableResult private func layered<Block: NSTextBlock>(_ block: Block, padding: CGFloat = 0, border: CGFloat = 0, margin: CGFloat = 0, width: CGFloat = 0,
                                                           fill: UIColor? = nil, stroke: UIColor? = nil) -> Block {
    block.setWidth(padding, type: .absolute, for: .padding)
    block.setWidth(border, type: .absolute, for: .border)
    block.setWidth(margin, type: .absolute, for: .margin)
    if width > 0 { block.setContentWidth(width, type: .absolute) }
    if let fill { block.backgroundColor = fill }
    if let stroke { block.setBorderColor(stroke) }
    return block
}

private func table(_ columns: Int, _ change: (NSTextTable) -> Void = { _ in }) -> NSTextTable {
    let made = NSTextTable()
    made.numberOfColumns = columns
    change(made)
    return made
}

/// A paragraph in a cell of a table.
private func cell(_ table: NSTextTable, _ row: Int, _ column: Int, _ text: String, rows: Int = 1, columns: Int = 1, _ change: (NSTextTableBlock) -> Void = { _ in }) -> NSAttributedString {
    let block = NSTextTableBlock(table: table, startingRow: row, rowSpan: rows, startingColumn: column, columnSpan: columns)
    change(block)
    return paragraph(text, in: [block])
}

/// A number to a hundredth, without the zeros at its end.
private func short(_ value: CGFloat) -> String {
    let hundredths = (value * 100).rounded() / 100
    return hundredths == hundredths.rounded() ? String(Int(hundredths)) : String(Double(hundredths))
}

private func short(_ rect: CGRect) -> String { [rect.minX, rect.minY, rect.width, rect.height].map(short).joined(separator: " ") }

/// A text laid out in containers of a size, and everything that keeps it.
private struct Laid {
    let storage: NSTextStorage
    let manager = NSLayoutManager()
    let containers: [NSTextContainer]

    init(_ text: NSAttributedString, width: CGFloat, heights: [CGFloat]) {
        storage = NSTextStorage(attributedString: text)
        containers = heights.map { NSTextContainer(size: CGSize(width: width, height: $0)) }
        containers.forEach(manager.addTextContainer)
        storage.addLayoutManager(manager)
        containers.forEach(manager.ensureLayout)
    }

    /// The rectangle of each line, the one it uses, and the places of its glyphs; then the ones of the containers and the extra line.
    var lines: String {
        var made: [String] = []
        manager.enumerateLineFragments(forGlyphRange: NSRange(location: 0, length: Int(manager.numberOfGlyphs))) { rect, used, container, glyphs, _ in
            let page = containers.count > 1 ? "\(containers.firstIndex { $0 === container } ?? -1): " : ""
            let places = (glyphs.location..<NSMaxRange(glyphs)).map { short(manager.location(forGlyphAt: numericCast($0)).x) }
            made.append("\(page)\(short(rect)) | \(short(used)) | \(short(manager.location(forGlyphAt: numericCast(glyphs.location)).y)) | \(places.joined(separator: " "))")
        }
        for container in containers { made.append("used \(short(manager.usedRect(for: container)))") }
        if manager.extraLineFragmentTextContainer != nil { made.append("extra \(short(manager.extraLineFragmentRect)) | \(short(manager.extraLineFragmentUsedRect))") }
        return made.joined(separator: "\n")
    }

    /// The rectangles of one color that the background is made of, in half points, top to bottom.
    func painted(height: Int) -> String {
        let width = Int(containers[0].size.width) * 2, height = height * 2
        var pixels = [UInt8](repeating: 255, count: width * height * 4)
        pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            context.translateBy(x: 0, y: CGFloat(height))
            context.scaleBy(x: 2, y: -2)
            UIGraphicsPushContext(context)
            manager.drawBackground(forGlyphRange: NSRange(location: 0, length: Int(manager.numberOfGlyphs)), at: .zero)
            UIGraphicsPopContext()
        }
        struct Run: Hashable { var from, to: Int, color: Character }
        func color(_ x: Int, _ y: Int) -> Character? {
            let at = (y * width + x) * 4
            switch (pixels[at] > 128, pixels[at + 1] > 128, pixels[at + 2] > 128) {
            case (true, true, true): return nil
            case (true, false, false): return "R"
            case (false, true, false): return "G"
            case (false, false, true): return "B"
            case (true, true, false): return "Y"
            case (false, true, true): return "C"
            case (true, false, true): return "M"
            default: return "K"
            }
        }
        var open: [(run: Run, top: Int)] = [], made: [String] = []
        func half(_ value: Int) -> String { short(CGFloat(value) / 2) }
        for y in 0...height {
            var runs: [Run] = []
            var x = 0
            while y < height, x < width {
                let start = x, this = color(x, y)
                while x < width, color(x, y) == this { x += 1 }
                if let this { runs.append(Run(from: start, to: x, color: this)) }
            }
            for (run, top) in open where !runs.contains(run) { made.append("\(run.color) \(half(run.from))-\(half(run.to)) \(half(top))-\(half(y))") }
            open.removeAll { !runs.contains($0.run) }
            for run in runs where !open.contains(where: { $0.run == run }) { open.append((run, y)) }
        }
        return made.joined(separator: "\n")
    }
}

/// The places of lines: a name, a text, and the size of its containers.
private func lineCases() -> [(String, NSAttributedString, CGFloat, [CGFloat])] {
    let before = paragraph("before\n"), after = paragraph("after")
    func spaced(_ style: Style) { (style.paragraphSpacingBefore, style.paragraphSpacing, style.lineSpacing) = (20, 10, 4) }
    var made: [(String, NSAttributedString, CGFloat, [CGFloat])] = []
    func add(_ name: String, _ text: NSAttributedString, width: CGFloat = 300, heights: [CGFloat] = [10000]) { made.append((name, text, width, heights)) }

    add("spacing", joined(paragraph("aa\n", spaced), paragraph("bbbb bbbb\n", spaced), paragraph("cccc cccc", spaced)), width: 50)
    add("spacing at the end", joined(paragraph("aa\n", spaced), paragraph("b\n", spaced)))
    for (name, alignment) in [("left", NSTextAlignment.left), ("center", .center), ("right", .right)] {
        add("empty line at the end, \(name)", paragraph("aa\n") { ($0.alignment, $0.firstLineHeadIndent, $0.headIndent, $0.tailIndent, $0.lineHeightMultiple) = (alignment, 20, 7, -30, 2) }, width: 100)
    }
    add("spacing over a page", joined(paragraph("aa\n"), paragraph("bb\n"), paragraph("cc\ndd") { $0.paragraphSpacingBefore = 20 }), heights: [25, 100])
    add("spacing that does not fit", joined(paragraph("aa\n"), paragraph("cc\ndd\nee") { $0.paragraphSpacingBefore = 20 }), heights: [25, 25, 100])
    add("wrapped spacing over a page", joined(paragraph("aa\n"), paragraph("aaaa bbbb cccc\nee") { ($0.paragraphSpacingBefore, $0.lineSpacing) = (5, 3) }), width: 50, heights: [30, 100])
    add("empty line on the next page", joined(paragraph("aa\n"), paragraph("bb\n") { $0.paragraphSpacingBefore = 20 }), heights: [42, 100])
    add("empty line without room", paragraph("aa\nbb\n"), heights: [25])
    add("container lower than its line", paragraph("aa\nbb"), heights: [5, 100])
    add("line heights", joined(paragraph("aa\n") { $0.lineHeightMultiple = 2 }, paragraph("bb\n") { $0.maximumLineHeight = 8 }, paragraph("cc\n") { $0.minimumLineHeight = 20 }, paragraph("dd")))
    add("indents", joined(paragraph("aaaa aaaa\n") { ($0.firstLineHeadIndent, $0.headIndent, $0.tailIndent) = (20, 10, -15) }, paragraph("bbb bbb bbb") { ($0.firstLineHeadIndent, $0.tailIndent) = (20, 60) }), width: 80)
    for (name, alignment) in [("left", NSTextAlignment.left), ("center", .center), ("right", .right)] {
        add("space at the end, \(name)", paragraph("aaaa   bb") { $0.alignment = alignment }, width: 50)
        for (mode, breaking) in [("clipped", NSLineBreakMode.byClipping), ("cut at the end", .byTruncatingTail)] {
            add("\(mode), \(name)", joined(paragraph("aaaa bbbb cccc dddd\n") { ($0.alignment, $0.lineBreakMode, $0.allowsDefaultTighteningForTruncation) = (alignment, breaking, false) }, paragraph("bb") { ($0.alignment, $0.lineBreakMode) = (alignment, breaking) }), width: 70)
        }
    }
    add("right to left by its style", joined(paragraph("ii.\n") { $0.baseWritingDirection = .rightToLeft }, paragraph("aaaabbbbcc") { ($0.baseWritingDirection, $0.lineBreakMode) = (.rightToLeft, .byCharWrapping) }), width: 60)
    add("right to left indents", paragraph("aaaabbbbcc") { ($0.baseWritingDirection, $0.lineBreakMode, $0.firstLineHeadIndent, $0.headIndent, $0.tailIndent) = (.rightToLeft, .byCharWrapping, 20, 10, -15) }, width: 80)
    // A font with Hebrew letters of its own, so that no other font stands in for it.
    let hebrewFont = UIFont(name: "ArialMT", size: 10) ?? font
    add("Hebrew with space at the end", paragraph("\(hebrew)\(hebrew)   \(hebrew)", font: hebrewFont) { $0.alignment = .right }, width: 60)
    add("Hebrew", paragraph("\(hebrew) ii.", font: hebrewFont), width: 100)
    add("Hebrew, left to right by its style", paragraph("\(hebrew) ii.", font: hebrewFont) { $0.baseWritingDirection = .leftToRight }, width: 100)

    add("block", joined(before, paragraph("one two three\n", in: [layered(NSTextBlock(), padding: 2, border: 3, margin: 5, width: 50)]), after))
    add("block without a width", joined(before, paragraph("ab\n", in: [NSTextBlock()]), after))
    add("wide block", paragraph("ab\n", in: [layered(NSTextBlock(), padding: 2, border: 3, margin: 5, width: 5000)]))
    let half = NSTextBlock()
    half.setContentWidth(50, type: .percentage)
    half.setWidth(10, type: .percentage, for: .padding)
    add("block in percent", joined(before, paragraph("ab\n", in: [half]), after))
    let outer = layered(NSTextBlock(), padding: 1, border: 2, margin: 4, width: 100), inner = layered(NSTextBlock(), padding: 3, border: 1, margin: 2, width: 60)
    add("blocks in a block", joined(before, paragraph("one\n", in: [outer]), paragraph("two two two\n", in: [outer, inner]), paragraph("three\n", in: [outer]), after))
    for (name, place) in [("top", NSTextBlock.VerticalAlignment.top), ("middle", .middle), ("bottom", .bottom)] {
        let tall = layered(NSTextBlock(), padding: 2, width: 60)
        tall.setValue(50, type: .absolute, for: .height)
        tall.verticalAlignment = place
        add("tall block, \(name)", joined(before, paragraph("ab\n", in: [tall]), after))
    }
    func apart(_ style: Style) { (style.lineSpacing, style.paragraphSpacing) = (4, 10) }
    add("spacing in the layers of a block", joined(paragraph("aa\n", in: [layered(NSTextBlock(), padding: 12, width: 60)], apart), after))
    add("spacing in a block", joined(paragraph("aa\n", in: [outer], spaced), paragraph("bb\n", in: [outer], spaced), after))
    add("block of a right to left paragraph", paragraph("ii.\n", in: [layered(NSTextBlock(), padding: 2, width: 60)]) { $0.baseWritingDirection = .rightToLeft })
    add("blocks on pages", joined(before, paragraph("one two three\n", in: [layered(NSTextBlock(), padding: 2, width: 40)]), after), heights: [40, 100])

    let plain = table(2)
    add("table", joined(before, cell(plain, 0, 0, "a\n"), cell(plain, 0, 1, "b\n"), cell(plain, 1, 0, "c\n"), cell(plain, 1, 1, "d\nd\n"), after))
    let wide = table(3)
    add("cells with widths", joined(cell(wide, 0, 0, "a\n") { layered($0, padding: 2, width: 50) }, cell(wide, 0, 1, "b\n"), cell(wide, 0, 2, "c\n") { $0.setContentWidth(25, type: .percentage) }, after))
    add("cells wider than there is room for", joined(cell(wide, 0, 0, "a\n") { layered($0, width: 300) }, cell(wide, 0, 1, "b\n") { layered($0, width: 100) }, cell(wide, 0, 2, "c\n"), after))
    add("cells of several columns and rows", joined(cell(wide, 0, 0, "a\n", rows: 2), cell(wide, 0, 1, "b\n", columns: 2), cell(wide, 1, 1, "c\n"), cell(wide, 1, 2, "d\n"), after))
    add("tall cell of several rows", joined(cell(plain, 0, 0, "a\na\na\na\n", rows: 2), cell(plain, 0, 1, "b\n"), cell(plain, 1, 1, "c\n") { $0.verticalAlignment = .bottom }, after))
    add("spacing in a cell", joined(paragraph("a\n", in: [layered(NSTextTableBlock(table: plain, startingRow: 0, rowSpan: 1, startingColumn: 0, columnSpan: 1), padding: 3)], apart), cell(plain, 0, 1, "b\n") { $0.verticalAlignment = .bottom }, after))
    let layers = table(2) { layered($0, padding: 1, border: 2, margin: 4, width: 150) }
    add("table with layers", joined(before, cell(layers, 0, 0, "a\n") { layered($0, padding: 3) }, cell(layers, 0, 1, "b\n") { layered($0, border: 1, margin: 1) }, after))
    let shared = table(2) { $0.collapsesBorders = true }
    add("shared borders", joined(before, cell(shared, 0, 0, "a\n") { layered($0, padding: 2, border: 2, margin: 7) }, cell(shared, 0, 1, "b\n") { layered($0, padding: 2, border: 2) }, cell(shared, 1, 0, "c\n") { layered($0, border: 4) }, cell(shared, 1, 1, "d\n"), after))
    let within = table(2)
    let nested = NSTextTableBlock(table: plain, startingRow: 0, rowSpan: 1, startingColumn: 0, columnSpan: 1)
    func deep(_ column: Int, _ text: String) -> NSAttributedString { paragraph(text, in: [nested, NSTextTableBlock(table: within, startingRow: 0, rowSpan: 1, startingColumn: column, columnSpan: 1)]) }
    add("table in a cell", joined(deep(0, "a\n"), deep(1, "b\n"), cell(plain, 0, 1, "c\n"), after))
    for (name, place) in [("middle", NSTextBlock.VerticalAlignment.middle), ("bottom", .bottom)] {
        add("cells at the \(name)", joined(cell(plain, 0, 0, "a\na\na\n"), cell(plain, 0, 1, "b\n") { $0.verticalAlignment = place }, after))
    }
    add("block on the next page", joined(before, paragraph("one two three\n", in: [layered(NSTextBlock(), padding: 2, width: 40)]), after), heights: [30, 100])
    add("rows on pages", joined(before, cell(plain, 0, 0, "a\n"), cell(plain, 0, 1, "b\n"), cell(plain, 1, 0, "c\n"), cell(plain, 1, 1, "d\nd\n"), after), heights: [30, 100])
    return made
}

/// What the background paints: a name, a text, and the height to look at.
private func paintedCases() -> [(String, NSAttributedString, Int)] {
    let red = UIColor(red: 1, green: 0, blue: 0, alpha: 1), green = UIColor(red: 0, green: 1, blue: 0, alpha: 1), blue = UIColor(red: 0, green: 0, blue: 1, alpha: 1), cyan = UIColor(red: 0, green: 1, blue: 1, alpha: 1)
    var made: [(String, NSAttributedString, Int)] = []
    made.append(("block", joined(paragraph("before\n"), paragraph("ab\n", in: [layered(NSTextBlock(), padding: 2, border: 3, margin: 5, width: 50, fill: red, stroke: blue)]), paragraph("after")), 80))
    made.append(("border without a color", paragraph("ab\n", in: [layered(NSTextBlock(), border: 3, width: 50, fill: red)]), 40))
    let outer = layered(NSTextBlock(), padding: 4, width: 100, fill: red), inner = layered(NSTextBlock(), border: 2, width: 50, fill: green, stroke: blue)
    made.append(("block in a block", joined(paragraph("a\n", in: [outer]), paragraph("b\n", in: [outer, inner])), 60))
    let grid = table(2) { layered($0, padding: 2, border: 1, fill: red, stroke: blue) }
    made.append(("table", joined(cell(grid, 0, 0, "a\n") { $0.backgroundColor = green }, cell(grid, 0, 1, "b\nb\n") { layered($0, border: 1, margin: 1, stroke: cyan) }), 60))
    let shared = table(2) { $0.collapsesBorders = true }
    made.append(("shared borders", joined(cell(shared, 0, 0, "a\n") { layered($0, border: 2, stroke: blue) }, cell(shared, 0, 1, "b\n") { layered($0, border: 2, fill: green, stroke: red) }), 40))
    let hiding = table(2) { $0.hidesEmptyCells = true }
    made.append(("empty cells", joined(cell(hiding, 0, 0, "\n") { $0.backgroundColor = green }, cell(hiding, 0, 1, "b\n") { $0.backgroundColor = red }), 40))
    let marked = NSMutableAttributedString(attributedString: joined(paragraph("aaaa aaaa\n") { ($0.lineSpacing, $0.paragraphSpacing) = (4, 6) }, paragraph("bbbb") { $0.paragraphSpacingBefore = 5 }))
    marked.addAttribute(NSAttributedString.Key("NSBackgroundColor"), value: red, range: NSRange(location: 2, length: 10))
    made.append(("text over lines", marked, 80))
    return made
}

/// The texts whose measure and drawing as strings are compared: a name, the text, and the sizes they are measured in.
private func stringCases() -> [(String, NSAttributedString, [CGSize])] {
    let red = UIColor(red: 1, green: 0, blue: 0, alpha: 1), blue = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
    let grid = table(2), painted = table(2) { layered($0, border: 2, fill: red, stroke: blue) }
    let plain = layered(NSTextBlock(), width: 50), colored = layered(NSTextBlock(), padding: 2, border: 3, margin: 1, width: 50, fill: red, stroke: blue)
    let sizes = [CGSize(width: 200, height: 1000), CGSize(width: 200, height: 25), CGSize(width: 200, height: 34)]
    return [
        ("block", paragraph("one two\n", in: [layered(NSTextBlock(), padding: 2, border: 1, margin: 2, width: 50)]), [sizes[0]]),
        ("table", joined(cell(grid, 0, 0, "a\n"), cell(grid, 0, 1, "b\nb\n"), paragraph("after")), [sizes[0], CGSize(width: 200, height: 12)]),
        ("lines around a block", joined(paragraph("before\n"), paragraph("one\ntwo\nthree\n", in: [plain]), paragraph("after")), sizes),
        ("lines after a block", joined(paragraph("one two three four\n", in: [plain]), paragraph("after")), sizes),
        ("colored block", joined(paragraph("before\n"), paragraph("ab\n", in: [colored]), paragraph("after")), [sizes[0], sizes[1]]),
        ("colored table", joined(cell(painted, 0, 0, "a\n") { layered($0, padding: 1, border: 1, fill: red, stroke: blue) }, cell(painted, 0, 1, "b\n") { $0.backgroundColor = blue }, paragraph("after")), [sizes[0]]),
    ]
}

/// The bands of rows a drawing colors, each with the first and last columns it colors, in half points, and whether there is any color but gray.
private func drawn(_ draw: () -> Void) -> String {
    let width = 480, height = 260
    var pixels = [UInt8](repeating: 255, count: width * height * 4)
    pixels.withUnsafeMutableBytes { buffer in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 2, y: -2)
        UIGraphicsPushContext(context)
        draw()
        UIGraphicsPopContext()
    }
    var bands: [(top: Int, bottom: Int, left: Int, right: Int)] = [], isColored = false
    for y in 0..<height {
        let row = (0..<width).filter { x in
            let at = (y * width + x) * 4, (r, g, b) = (Int(pixels[at]), Int(pixels[at + 1]), Int(pixels[at + 2]))
            if max(r, g, b) - min(r, g, b) > 60 { isColored = true }
            return r + g + b < 450
        }
        guard let left = row.first, let right = row.last else { continue }
        if let last = bands.last, last.bottom == y { bands[bands.count - 1] = (last.top, y + 1, min(last.left, left), max(last.right, right + 1)) } else { bands.append((y, y + 1, left, right + 1)) }
    }
    let text = bands.map { band in [band.top, band.bottom, band.left, band.right].map { short(CGFloat($0) / 2) }.joined(separator: " ") }.joined(separator: " | ")
    return text + (isColored ? " in color" : "")
}

/// What string drawing makes of a text with blocks.
@MainActor private func compareStrings() {
    for (name, text, sizes) in stringCases() {
        for size in sizes {
            let room = "\(short(size.width)) by \(short(size.height))"
            for (kind, options) in [("in lines", NSStringDrawingOptions.usesLineFragmentOrigin), ("cut", [.usesLineFragmentOrigin, .truncatesLastVisibleLine]), ("on a baseline", [])] {
                compare("measured \(kind) in \(room): \(name)", short(text.boundingRect(with: size, options: options, context: nil)), recorded)
                // The system draws no line of a colored block that is cut, though it counts it in the bounds.
                if kind == "cut", name == "colored block" { continue }
                let context = NSStringDrawingContext()
                let ink = drawn { text.draw(with: CGRect(origin: CGPoint(x: 10, y: 20), size: size), options: options, context: context) }
                compare("drawn \(kind) in \(room): \(name)", "\(ink) bounds \(short(context.totalBounds))", recorded, within: 0.5)
            }
            compare("drawn in \(room): \(name)", drawn { text.draw(in: CGRect(origin: CGPoint(x: 10, y: 20), size: size)) }, recorded, within: 0.5)
        }
        compare("drawn at a point: \(name)", drawn { text.draw(at: CGPoint(x: 10, y: 20)) }, recorded, within: 0.5)
        compare("size: \(name)", "\(short(text.size().width)) \(short(text.size().height))", recorded)
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        (label.attributedText, label.numberOfLines) = (text, 0)
        if !name.hasPrefix("colored") { compare("label's own size: \(name)", "\(short(label.intrinsicContentSize.width)) \(short(label.intrinsicContentSize.height))", recorded, within: 0.5) }
        for (lines, height) in [(0, 100), (0, 30), (1, 100)] as [(Int, CGFloat)] where !name.hasPrefix("colored") {
            label.numberOfLines = lines
            compare("label of \(lines) lines \(short(height)) high: \(name)", drawn { label.drawText(in: CGRect(x: 0, y: 0, width: 200, height: height)) }, recorded, within: 0.5)
        }
    }
}

private func compare(_ name: String, _ got: String, _ recorded: [String: String], within tolerance: CGFloat? = nil) {
    guard let expected = recorded[name] else { return check(false, "nothing is recorded for \(name)") }
    let near = got == expected || zip(got.split(separator: "\n"), expected.split(separator: "\n")).allSatisfy { isNear($0, $1, within: tolerance) } && got.split(separator: "\n").count == expected.split(separator: "\n").count
    check(near, "\(name) is\n\(expected)\nand not\n\(got)")
}

/// Whether two lines have the same words, the numbers in them not more than a tolerance apart: 0.02, or 0.5 for spans.
private func isNear(_ one: Substring, _ other: Substring, within tolerance: CGFloat?) -> Bool {
    // The edges of what is painted are to half a point.
    let tolerance = tolerance ?? (one.contains("-") && !one.contains("|") ? 0.5 : 0.02)
    let (one, other) = (one.split(separator: " "), other.split(separator: " "))
    return one.count == other.count && zip(one, other).allSatisfy { pair in
        if let left = Double(pair.0), let right = Double(pair.1) { return abs(left - right) <= tolerance }
        let ends = [pair.0, pair.1].map { $0.split(separator: "-").compactMap { Double($0) } }
        if ends[0].count == 2, ends[1].count == 2 { return zip(ends[0], ends[1]).allSatisfy { abs($0 - $1) <= tolerance } }
        return pair.0 == pair.1
    }
}

@MainActor func runTextBlockLayoutTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: the layout of blocks, without Menlo") }
    for (name, text, width, heights) in lineCases() { compare("lines: \(name)", Laid(text, width: width, heights: heights).lines, recorded) }
    for (name, text, height) in paintedCases() { compare("painted: \(name)", Laid(text, width: 120, heights: [10000]).painted(height: height), recorded) }
    compareStrings()
}

private let recorded = [
    "lines: spacing": """
        0 0 50 25 | 0 0 22.04 15 | 9 | 5 11.02 17.04
        0 25 50 35 | 0 45 40.1 15 | 29 | 5 11.02 17.04 23.06 29.08
        0 60 50 25 | 0 60 34.08 15 | 9 | 5 11.02 17.04 23.06 29.08
        0 85 50 35 | 0 105 40.1 15 | 29 | 5 11.02 17.04 23.06 29.08
        0 120 50 11 | 0 120 34.08 11 | 9 | 5 11.02 17.04 23.06
        used 0 0 40.1 131
        """,
    "lines: spacing at the end": """
        0 0 300 25 | 0 0 22.04 15 | 9 | 5 11.02 17.04
        0 25 300 45 | 0 45 16.02 15 | 29 | 5 11.02
        used 0 0 22.04 101
        extra 0 70 300 31 | 0 90 10 11
        """,
    "lines: empty line at the end, left": """
        0 0 100 22 | 20 0 22.04 22 | 20 | 25 31.02 37.04
        used 20 0 22.04 44
        extra 0 22 100 22 | 20 22 10 22
        """,
    "lines: empty line at the end, center": """
        0 0 100 22 | 33.98 0 22.04 22 | 20 | 38.98 45 51.02
        used 33.98 0 22.04 44
        extra 0 22 100 22 | 40 22 10 22
        """,
    "lines: empty line at the end, right": """
        0 0 100 22 | 47.96 0 22.04 22 | 20 | 52.96 58.98 65
        used 47.96 0 22.04 44
        extra 0 22 100 22 | 60 22 10 22
        """,
    "lines: spacing over a page": """
        0: 0 0 300 11 | 0 0 22.04 11 | 9 | 5 11.02 17.04
        0: 0 11 300 11 | 0 11 22.04 11 | 9 | 5 11.02 17.04
        1: 0 0 300 11 | 0 0 22.04 11 | 9 | 5 11.02 17.04
        1: 0 11 300 31 | 0 31 22.04 11 | 29 | 5 11.02
        used 0 0 22.04 22
        used 0 0 22.04 42
        """,
    "lines: spacing that does not fit": """
        0: 0 0 300 11 | 0 0 22.04 11 | 9 | 5 11.02 17.04
        1: 0 0 300 11 | 0 0 22.04 11 | 9 | 5 11.02 17.04
        2: 0 0 300 11 | 0 0 22.04 11 | 9 | 5 11.02 17.04
        2: 0 11 300 31 | 0 31 22.04 11 | 29 | 5 11.02
        used 0 0 22.04 11
        used 0 0 22.04 11
        used 0 0 22.04 42
        """,
    "lines: wrapped spacing over a page": """
        0: 0 0 50 11 | 0 0 22.04 11 | 9 | 5 11.02 17.04
        0: 0 11 50 19 | 0 16 40.1 14 | 14 | 5 11.02 17.04 23.06 29.08
        1: 0 0 50 14 | 0 0 40.1 14 | 9 | 5 11.02 17.04 23.06 29.08
        1: 0 14 50 14 | 0 14 34.08 14 | 9 | 5 11.02 17.04 23.06 29.08
        1: 0 28 50 16 | 0 33 22.04 11 | 14 | 5 11.02
        used 0 0 40.1 30
        used 0 0 40.1 44
        """,
    "lines: empty line on the next page": """
        0: 0 0 300 11 | 0 0 22.04 11 | 9 | 5 11.02 17.04
        0: 0 11 300 31 | 0 31 22.04 11 | 29 | 5 11.02 17.04
        used 0 0 22.04 42
        used 0 0 10 11
        extra 0 0 300 11 | 0 0 10 11
        """,
    "lines: empty line without room": """
        0 0 300 11 | 0 0 22.04 11 | 9 | 5 11.02 17.04
        0 11 300 11 | 0 11 22.04 11 | 9 | 5 11.02 17.04
        used 0 0 22.04 22
        """,
    "lines: container lower than its line": """
        0: 0 0 300 11 | 0 0 22.04 11 | 9 | 5 11.02 17.04
        1: 0 0 300 11 | 0 0 22.04 11 | 9 | 5 11.02
        used 0 0 22.04 11
        used 0 0 22.04 11
        """,
    "lines: line heights": """
        0 0 300 22 | 0 0 22.04 22 | 20 | 5 11.02 17.04
        0 22 300 8 | 0 22 22.04 8 | 6 | 5 11.02 17.04
        0 30 300 20 | 0 30 22.04 20 | 18 | 5 11.02 17.04
        0 50 300 11 | 0 50 22.04 11 | 9 | 5 11.02
        used 0 0 22.04 61
        """,
    "lines: indents": """
        0 0 80 11 | 20 0 40.1 11 | 9 | 25 31.02 37.04 43.06 49.08
        0 11 80 11 | 10 11 34.08 11 | 9 | 15 21.02 27.04 33.06 39.08
        0 22 80 11 | 20 22 34.08 11 | 9 | 25 31.02 37.04 43.06
        0 33 80 11 | 0 33 52.14 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        used 0 0 60.1 44
        """,
    "lines: space at the end, left": """
        0 0 50 11 | 0 0 50 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        0 11 50 11 | 0 11 22.04 11 | 9 | 5 11.02
        used 0 0 50 22
        """,
    "lines: clipped, left": """
        0 0 70 11 | 0 0 70 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12 47.14 53.16 59.18 65.21 71.23 77.25 83.27 89.29 95.31 101.33 107.35 113.37 65
        0 11 70 11 | 0 11 22.04 11 | 9 | 5 11.02
        used 0 0 70 22
        """,
    "lines: cut at the end, left": """
        0 0 70 11 | 0 0 64.18 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12 47.14 53.16 59.18 59.18 59.18 59.18 59.18 59.18 59.18 59.18 59.18 59.18 59.18
        0 11 70 11 | 0 11 22.04 11 | 9 | 5 11.02
        used 0 0 64.18 22
        """,
    "lines: space at the end, center": """
        0 0 50 11 | 7.96 0 42.04 11 | 9 | 12.96 18.98 25 31.02 37.04 43.06 45
        0 11 50 11 | 13.98 11 22.04 11 | 9 | 18.98 25
        used 7.96 0 42.04 22
        """,
    "lines: clipped, center": """
        0 0 70 11 | 0 0 70 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12 47.14 53.16 59.18 65.21 71.23 77.25 83.27 89.29 95.31 101.33 107.35 113.37 65
        0 11 70 11 | 23.98 11 22.04 11 | 9 | 28.98 35
        used 0 0 70 22
        """,
    "lines: cut at the end, center": """
        0 0 70 11 | 2.91 0 64.18 11 | 9 | 7.91 13.93 19.95 25.97 31.99 38.01 44.03 50.05 56.07 62.09 62.09 62.09 62.09 62.09 62.09 62.09 62.09 62.09 62.09 62.09
        0 11 70 11 | 23.98 11 22.04 11 | 9 | 28.98 35
        used 2.91 0 64.18 22
        """,
    "lines: space at the end, right": """
        0 0 50 11 | 15.92 0 34.08 11 | 9 | 20.92 26.94 32.96 38.98 45 45 45
        0 11 50 11 | 27.96 11 22.04 11 | 9 | 32.96 38.98
        used 15.92 0 34.08 22
        """,
    "lines: clipped, right": """
        0 0 70 11 | 0 0 70 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12 47.14 53.16 59.18 65.21 71.23 77.25 83.27 89.29 95.31 101.33 107.35 113.37 65
        0 11 70 11 | 47.96 11 22.04 11 | 9 | 52.96 58.98
        used 0 0 70 22
        """,
    "lines: cut at the end, right": """
        0 0 70 11 | 5.82 0 64.18 11 | 9 | 10.82 16.84 22.86 28.88 34.9 40.92 46.94 52.96 58.98 65 65 65 65 65 65 65 65 65 65 65
        0 11 70 11 | 47.96 11 22.04 11 | 9 | 52.96 58.98
        used 5.82 0 64.18 22
        """,
    "lines: right to left by its style": """
        0 0 60 11 | 31.94 0 28.06 11 | 9 | 42.96 48.98 36.94 36.94
        0 11 60 11 | 1.84 11 58.16 11 | 9 | 6.84 12.86 18.88 24.9 30.92 36.94 42.96 48.98
        0 22 60 11 | 37.96 22 22.04 11 | 9 | 42.96 48.98
        used 1.84 0 58.16 33
        """,
    "lines: right to left indents": """
        0 0 80 11 | 19.9 0 40.1 11 | 9 | 24.9 30.92 36.94 42.96 48.98
        0 11 80 11 | 29.9 11 40.1 11 | 9 | 34.9 40.92 46.94 52.96 58.98
        used 19.9 0 50.1 22
        """,
    "lines: Hebrew with space at the end": """
        0 0 60 11.33 | 11.59 0 48.41 11.33 | 9 | 49.37 43.95 39.96 34.33 28.91 24.92 22.14 19.37 16.59
        0 11.33 60 11.33 | 34.96 11.33 25.04 11.33 | 9 | 49.37 43.95 39.96
        used 11.59 0 48.41 22.65
        """,
    "lines: Hebrew": """
        0 0 100 11.33 | 0 0 35.04 11.33 | 9 | 24.41 18.99 15 12.22 7.78 10 5
        used 0 0 35.04 11.33
        """,
    "lines: Hebrew, left to right by its style": """
        0 0 100 11.33 | 0 0 35.04 11.33 | 9 | 14.41 8.99 5 20.04 22.82 25.04 27.26
        used 0 0 35.04 11.33
        """,
    "lines: block": """
        0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        10 21 60 11 | 10 21 58.16 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12 47.14
        10 32 60 11 | 10 32 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1
        0 53 300 11 | 0 53 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 68.16 64
        """,
    "lines: block without a width": """
        0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        0 11 10 11 | 0 11 10 11 | 9 | 5
        0 22 10 11 | 0 22 10 11 | 9 | 5 5
        0 33 300 11 | 0 33 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 46.12 44
        """,
    "lines: wide block": """
        10 10 280 11 | 10 10 22.04 11 | 9 | 5 11.02 17.04
        used 0 0 295 42
        extra 0 31 300 11 | 0 31 10 11
        """,
    "lines: block in percent": """
        0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        29 40 155 11 | 29 40 22.04 11 | 9 | 5 11.02 17.04
        0 80 300 11 | 0 80 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 51.04 91
        """,
    "lines: blocks in a block": """
        0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        7 18 110 11 | 7 18 28.06 11 | 9 | 5 11.02 17.04 23.06
        13 35 70 11 | 13 35 58.16 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12 47.14
        13 46 70 11 | 13 46 28.06 11 | 9 | 5 11.02 17.04 23.06
        7 63 110 11 | 7 63 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1
        0 81 300 11 | 0 81 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 71.16 92
        """,
    "lines: tall block, top": """
        0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        2 13 70 11 | 2 13 22.04 11 | 9 | 5 11.02 17.04
        0 65 300 11 | 0 65 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 46.12 76
        """,
    "lines: tall block, middle": """
        0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        2 32.5 70 11 | 2 32.5 22.04 11 | 9 | 5 11.02 17.04
        0 65 300 11 | 0 65 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 46.12 76
        """,
    "lines: tall block, bottom": """
        0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        2 52 70 11 | 2 52 22.04 11 | 9 | 5 11.02 17.04
        0 65 300 11 | 0 65 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 46.12 76
        """,
    "lines: spacing in the layers of a block": """
        12 12 70 25 | 12 12 22.04 15 | 9 | 5 11.02 17.04
        0 39 300 11 | 0 39 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 89 50
        """,
    "lines: spacing in a block": """
        7 7 110 45 | 7 27 22.04 15 | 29 | 5 11.02 17.04
        7 52 110 45 | 7 72 22.04 15 | 29 | 5 11.02 17.04
        0 97 300 11 | 0 97 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 119 108
        """,
    "lines: block of a right to left paragraph": """
        2 2 70 11 | 43.94 2 28.06 11 | 9 | 52.96 58.98 46.94 46.94
        used 5 0 295 26
        extra 0 15 300 11 | 290 15 10 11
        """,
    "lines: blocks on pages": """
        0: 0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        0: 2 13 50 11 | 2 13 34.08 11 | 9 | 5 11.02 17.04 23.06
        0: 2 24 50 11 | 2 24 34.08 11 | 9 | 5 11.02 17.04 23.06
        0: 2 35 50 11 | 2 35 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1
        1: 0 0 300 11 | 0 0 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 49 48
        used 0 0 40.1 11
        """,
    "lines: table": """
        0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        0 11 155 11 | 0 11 16.02 11 | 9 | 5 11.02
        145 11 155 11 | 145 11 16.02 11 | 9 | 5 11.02
        0 22 155 11 | 0 22 16.02 11 | 9 | 5 11.02
        145 22 155 11 | 145 22 16.02 11 | 9 | 5 11.02
        145 33 155 11 | 145 33 16.02 11 | 9 | 5 11.02
        0 44 300 11 | 0 44 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 161.02 55
        """,
    "lines: cells with widths": """
        2 2 60 11 | 2 2 16.02 11 | 9 | 5 11.02
        54 0 173 11 | 54 0 16.02 11 | 9 | 5 11.02
        217 0 83 11 | 217 0 16.02 11 | 9 | 5 11.02
        0 15 300 11 | 0 15 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 295 26
        """,
    "lines: cells wider than there is room for": """
        0 0 226 11 | 0 0 16.02 11 | 9 | 5 11.02
        216 0 82 11 | 216 0 16.02 11 | 9 | 5 11.02
        288 0 11 11 | 288 0 11 11 | 9 | 5 6
        0 11 300 11 | 0 11 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 299 22
        """,
    "lines: cells of several columns and rows": """
        0 0 106 11 | 0 0 16.02 11 | 9 | 5 11.02
        96 0 203 11 | 96 0 16.02 11 | 9 | 5 11.02
        96 11 106 11 | 96 11 16.02 11 | 9 | 5 11.02
        192 11 106 11 | 192 11 16.02 11 | 9 | 5 11.02
        0 22 300 11 | 0 22 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 294 33
        """,
    "lines: tall cell of several rows": """
        0 0 155 11 | 0 0 16.02 11 | 9 | 5 11.02
        0 11 155 11 | 0 11 16.02 11 | 9 | 5 11.02
        0 22 155 11 | 0 22 16.02 11 | 9 | 5 11.02
        0 33 155 11 | 0 33 16.02 11 | 9 | 5 11.02
        145 0 155 11 | 145 0 16.02 11 | 9 | 5 11.02
        145 33 155 11 | 145 33 16.02 11 | 9 | 5 11.02
        0 44 300 11 | 0 44 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 295 55
        """,
    "lines: spacing in a cell": """
        3 3 149 25 | 3 3 16.02 15 | 9 | 5 11.02
        145 10 155 11 | 145 10 16.02 11 | 9 | 5 11.02
        0 21 300 11 | 0 21 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 295 32
        """,
    "lines: table with layers": """
        0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        10 21 72 11 | 10 21 16.02 11 | 9 | 5 11.02
        77 20 74 11 | 77 20 16.02 11 | 9 | 5 11.02
        0 35 300 11 | 0 35 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 93.02 46
        """,
    "lines: shared borders": """
        0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        3.5 14.5 149 11 | 3.5 14.5 16.02 11 | 9 | 5 11.02
        148.5 14.5 149 11 | 148.5 14.5 16.02 11 | 9 | 5 11.02
        2.5 30.5 151 11 | 2.5 30.5 16.02 11 | 9 | 5 11.02
        145.5 28.5 154.5 11 | 145.5 28.5 16.02 11 | 9 | 5 11.02
        0 43.5 300 11 | 0 43.5 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 164.52 54.5
        """,
    "lines: table in a cell": """
        0 0 82 11 | 0 0 16.02 11 | 9 | 5 11.02
        72 0 82 11 | 72 0 16.02 11 | 9 | 5 11.02
        145 0 155 11 | 145 0 16.02 11 | 9 | 5 11.02
        0 11 300 11 | 0 11 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 295 22
        """,
    "lines: cells at the middle": """
        0 0 155 11 | 0 0 16.02 11 | 9 | 5 11.02
        0 11 155 11 | 0 11 16.02 11 | 9 | 5 11.02
        0 22 155 11 | 0 22 16.02 11 | 9 | 5 11.02
        145 11 155 11 | 145 11 16.02 11 | 9 | 5 11.02
        0 33 300 11 | 0 33 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 295 44
        """,
    "lines: cells at the bottom": """
        0 0 155 11 | 0 0 16.02 11 | 9 | 5 11.02
        0 11 155 11 | 0 11 16.02 11 | 9 | 5 11.02
        0 22 155 11 | 0 22 16.02 11 | 9 | 5 11.02
        145 22 155 11 | 145 22 16.02 11 | 9 | 5 11.02
        0 33 300 11 | 0 33 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 295 44
        """,
    "lines: block on the next page": """
        0: 0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        1: 2 2 50 11 | 2 2 34.08 11 | 9 | 5 11.02 17.04 23.06
        1: 2 13 50 11 | 2 13 34.08 11 | 9 | 5 11.02 17.04 23.06
        1: 2 24 50 11 | 2 24 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1
        1: 0 37 300 11 | 0 37 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 46.12 11
        used 0 0 49 48
        """,
    "lines: rows on pages": """
        0: 0 0 300 11 | 0 0 46.12 11 | 9 | 5 11.02 17.04 23.06 29.08 35.1 41.12
        0: 0 11 155 11 | 0 11 16.02 11 | 9 | 5 11.02
        0: 145 11 155 11 | 145 11 16.02 11 | 9 | 5 11.02
        1: 0 0 155 11 | 0 0 16.02 11 | 9 | 5 11.02
        1: 145 0 155 11 | 145 0 16.02 11 | 9 | 5 11.02
        1: 145 11 155 11 | 145 11 16.02 11 | 9 | 5 11.02
        1: 0 22 300 11 | 0 22 40.1 11 | 9 | 5 11.02 17.04 23.06 29.08
        used 0 0 295 22
        used 0 0 295 33
        """,
    "painted: block": """
        R 5-75 11-16
        B 10-70 16-19
        B 10-13 19-34
        R 13-67 19-34
        B 67-70 19-34
        R 5-10 16-37
        R 70-75 16-37
        B 10-70 34-37
        R 5-75 37-42
        """,
    "painted: border without a color": """
        R 5-61 0-17
        """,
    "painted: block in a block": """
        R 5-113 0-15
        B 9-63 15-17
        B 9-11 17-28
        G 11-61 17-28
        B 61-63 17-28
        R 5-9 15-30
        R 63-113 15-30
        B 9-63 28-30
        R 5-113 30-32
        """,
    "painted: table": """
        B 5-115 0-1
        R 6-114 1-3
        R 60-114 3-4
        C 61-111 4-5
        C 61-62 5-27
        R 62-110 5-27
        C 110-111 5-27
        R 60-61 4-28
        R 111-114 4-28
        C 61-111 27-28
        R 6-8 3-29
        G 8-60 3-29
        R 60-114 28-29
        B 5-6 1-31
        B 114-115 1-31
        R 6-114 29-31
        B 5-115 31-32
        """,
    "painted: shared borders": """
        B 4.5-59.5 0-1.5
        R 59.5-116.5 0-1.5
        B 4.5-6.5 1.5-12.5
        R 59.5-61.5 1.5-12.5
        G 61.5-114.5 1.5-12.5
        R 114.5-116.5 1.5-12.5
        B 4.5-59.5 12.5-14.5
        R 59.5-116.5 12.5-14.5
        """,
    "painted: empty cells": """
        R 60-115 0-11
        """,
    "painted: text over lines": """
        R 17-115 0-21
        R 5-17.5 21-37
        """,
    "measured in lines in 200 by 1000: block": """
        0 0 60 32
        """,
    "drawn in lines in 200 by 1000: block": """
        27 34 15.5 56.5 bounds 0 0 60 32
        """,
    "measured cut in 200 by 1000: block": """
        0 0 60 32
        """,
    "drawn cut in 200 by 1000: block": """
        27 34 15.5 56.5 bounds 0 0 60 32
        """,
    "measured on a baseline in 200 by 1000: block": """
        0 -2 42.14 11
        """,
    "drawn on a baseline in 200 by 1000: block": """
        13 20 10.5 51.5 bounds 0 -2 42.14 11
        """,
    "drawn in 200 by 1000: block": """
        27 34 15.5 56.5
        """,
    "drawn at a point: block": """
        27 34 15.5 56.5
        """,
    "size: block": """
        60 32
        """,
    "label's own size: block": """
        60 32
        """,
    "label of 0 lines 100 high: block": """
        41 48 5.5 46.5
        """,
    "label of 0 lines 30 high: block": """
        11.5 18.5 5.5 46.5
        """,
    "label of 1 lines 100 high: block": """
        41 48 5.5 46.5
        """,
    "measured in lines in 200 by 1000: table": """
        0 0 200 33
        """,
    "drawn in lines in 200 by 1000: table": """
        21 29 10.5 115.5 | 32 40 111 115.5 | 43 51 10.5 39.5 bounds 0 0 200 33
        """,
    "measured cut in 200 by 1000: table": """
        0 0 200 33
        """,
    "drawn cut in 200 by 1000: table": """
        21 29 10.5 115.5 | 32 40 111 115.5 | 43 51 10.5 39.5 bounds 0 0 200 33
        """,
    "measured on a baseline in 200 by 1000: table": """
        0 -2 6.02 11
        """,
    "drawn on a baseline in 200 by 1000: table": """
        14.5 20 10.5 15.5 bounds 0 -2 6.02 11
        """,
    "drawn in 200 by 1000: table": """
        21 29 10.5 115.5 | 32 40 111 115.5 | 43 51 10.5 39.5
        """,
    "measured in lines in 200 by 12: table": """
        0 0 200 33
        """,
    "drawn in lines in 200 by 12: table": """
        21 29 10.5 115.5 bounds 0 0 200 22
        """,
    "measured cut in 200 by 12: table": """
        0 0 200 22
        """,
    "drawn cut in 200 by 12: table": """
        21 29 10.5 115.5 bounds 0 0 200 22
        """,
    "measured on a baseline in 200 by 12: table": """
        0 -2 6.02 11
        """,
    "drawn on a baseline in 200 by 12: table": """
        14.5 20 10.5 15.5 bounds 0 -2 6.02 11
        """,
    "drawn in 200 by 12: table": """
        21 29 10.5 115.5
        """,
    "drawn at a point: table": """
        23.5 29 10.5 15.5 | 43 51 10.5 39.5
        """,
    "size: table": """
        10000000 33
        """,
    "label's own size: table": """
        30.5 44
        """,
    "label of 0 lines 100 high: table": """
        35 42.5 0.5 105.5 | 46 53.5 101 105.5 | 57 64.5 0.5 29.5
        """,
    "label of 0 lines 30 high: table": """
        5.5 13 0.5 105.5 | 16.5 24 101 105.5
        """,
    "label of 1 lines 100 high: table": """
        48 53.5 0.5 5
        """,
    "measured in lines in 200 by 1000: lines around a block": """
        0 0 50 55
        """,
    "drawn in lines in 200 by 1000: lines around a block": """
        21 29 11 45.5 | 34.5 40 10.5 27.5 | 44 51 10.5 27.5 | 54 62 10.5 39.5 | 65 73 10.5 39.5 bounds 0 0 50 55
        """,
    "measured cut in 200 by 1000: lines around a block": """
        0 0 50 55
        """,
    "drawn cut in 200 by 1000: lines around a block": """
        21 29 11 45.5 | 34.5 40 10.5 27.5 | 44 51 10.5 27.5 | 54 62 10.5 39.5 | 65 73 10.5 39.5 bounds 0 0 50 55
        """,
    "measured on a baseline in 200 by 1000: lines around a block": """
        0 -2 36.12 11
        """,
    "drawn on a baseline in 200 by 1000: lines around a block": """
        12 20 11 45.5 bounds 0 -2 36.12 11
        """,
    "drawn in 200 by 1000: lines around a block": """
        21 29 11 45.5 | 34.5 40 10.5 27.5 | 44 51 10.5 27.5 | 54 62 10.5 39.5 | 65 73 10.5 39.5
        """,
    "measured in lines in 200 by 25: lines around a block": """
        0 0 50 55
        """,
    "drawn in lines in 200 by 25: lines around a block": """
        21 29 11 45.5 bounds 0 0 36.12 11
        """,
    "measured cut in 200 by 25: lines around a block": """
        0 0 36.12 11
        """,
    "drawn cut in 200 by 25: lines around a block": """
        21 29 11 45.5 bounds 0 0 36.12 11
        """,
    "measured on a baseline in 200 by 25: lines around a block": """
        0 -2 36.12 11
        """,
    "drawn on a baseline in 200 by 25: lines around a block": """
        12 20 11 45.5 bounds 0 -2 36.12 11
        """,
    "drawn in 200 by 25: lines around a block": """
        21 29 11 45.5 | 34.5 40 10.5 27.5 | 44 45 12 13
        """,
    "measured in lines in 200 by 34: lines around a block": """
        0 0 50 55
        """,
    "drawn in lines in 200 by 34: lines around a block": """
        21 29 11 45.5 | 34.5 40 10.5 27.5 | 44 51 10.5 27.5 bounds 0 0 50 44
        """,
    "measured cut in 200 by 34: lines around a block": """
        0 0 50 44
        """,
    "drawn cut in 200 by 34: lines around a block": """
        21 29 11 45.5 | 34.5 40 10.5 27.5 | 44 51 10.5 27.5 bounds 0 0 50 44
        """,
    "measured on a baseline in 200 by 34: lines around a block": """
        0 -2 36.12 11
        """,
    "drawn on a baseline in 200 by 34: lines around a block": """
        12 20 11 45.5 bounds 0 -2 36.12 11
        """,
    "drawn in 200 by 34: lines around a block": """
        21 29 11 45.5 | 34.5 40 10.5 27.5 | 44 51 10.5 27.5
        """,
    "drawn at a point: lines around a block": """
        21 29 11 45.5 | 34.5 40 10.5 27.5 | 44 51 10.5 27.5 | 54 62 10.5 39.5 | 65 73 10.5 39.5
        """,
    "size: lines around a block": """
        50 55
        """,
    "label's own size: lines around a block": """
        50 55
        """,
    "label of 0 lines 100 high: lines around a block": """
        24 31.5 1 35.5 | 37 42.5 0.5 17.5 | 46.5 53.5 0.5 17.5 | 57 64.5 0.5 29.5 | 68 75.5 0.5 29.5
        """,
    "label of 0 lines 30 high: lines around a block": """
        11 18.5 1 35.5
        """,
    "label of 1 lines 100 high: lines around a block": """
        46 53.5 1 35.5
        """,
    "measured in lines in 200 by 1000: lines after a block": """
        0 0 50 44
        """,
    "drawn in lines in 200 by 1000: lines after a block": """
        22 29 10.5 51.5 | 32 40 10.5 39.5 | 43 51 11 33.5 | 54 62 10.5 39.5 bounds 0 0 50 44
        """,
    "measured cut in 200 by 1000: lines after a block": """
        0 0 50 44
        """,
    "drawn cut in 200 by 1000: lines after a block": """
        22 29 10.5 51.5 | 32 40 10.5 39.5 | 43 51 11 33.5 | 54 62 10.5 39.5 bounds 0 0 50 44
        """,
    "measured on a baseline in 200 by 1000: lines after a block": """
        0 -2 108.37 11
        """,
    "drawn on a baseline in 200 by 1000: lines after a block": """
        12 20 10.5 118 bounds 0 -2 108.37 11
        """,
    "drawn in 200 by 1000: lines after a block": """
        22 29 10.5 51.5 | 32 40 10.5 39.5 | 43 51 11 33.5 | 54 62 10.5 39.5
        """,
    "measured in lines in 200 by 25: lines after a block": """
        0 0 50 44
        """,
    "drawn in lines in 200 by 25: lines after a block": """
        22 29 10.5 51.5 | 32 40 10.5 39.5 | 43 45 12.5 15.5 bounds 0 0 50 33
        """,
    "measured cut in 200 by 25: lines after a block": """
        0 0 50 33
        """,
    "drawn cut in 200 by 25: lines after a block": """
        22 29 10.5 51.5 | 32 40 10.5 39.5 | 43 45 12.5 15.5 bounds 0 0 50 33
        """,
    "measured on a baseline in 200 by 25: lines after a block": """
        0 -2 108.37 11
        """,
    "drawn on a baseline in 200 by 25: lines after a block": """
        12 20 10.5 118 bounds 0 -2 108.37 11
        """,
    "drawn in 200 by 25: lines after a block": """
        22 29 10.5 51.5 | 32 40 10.5 39.5 | 43 45 12.5 15.5
        """,
    "measured in lines in 200 by 34: lines after a block": """
        0 0 50 44
        """,
    "drawn in lines in 200 by 34: lines after a block": """
        22 29 10.5 51.5 | 32 40 10.5 39.5 | 43 51 11 33.5 bounds 0 0 50 33
        """,
    "measured cut in 200 by 34: lines after a block": """
        0 0 50 33
        """,
    "drawn cut in 200 by 34: lines after a block": """
        22 29 10.5 51.5 | 32 40 10.5 39.5 | 43 51 11 33.5 bounds 0 0 50 33
        """,
    "measured on a baseline in 200 by 34: lines after a block": """
        0 -2 108.37 11
        """,
    "drawn on a baseline in 200 by 34: lines after a block": """
        12 20 10.5 118 bounds 0 -2 108.37 11
        """,
    "drawn in 200 by 34: lines after a block": """
        22 29 10.5 51.5 | 32 40 10.5 39.5 | 43 51 11 33.5
        """,
    "drawn at a point: lines after a block": """
        22 29 10.5 51.5 | 32 40 10.5 39.5 | 43 51 11 33.5 | 54 62 10.5 39.5
        """,
    "size: lines after a block": """
        50 44
        """,
    "label's own size: lines after a block": """
        50 44
        """,
    "label of 0 lines 100 high: lines after a block": """
        30 37 0.5 41.5 | 40.5 48 0.5 29.5 | 51.5 59 1 23.5 | 62.5 70 0.5 29.5
        """,
    "label of 0 lines 30 high: lines after a block": """
        0.5 7.5 0.5 41.5 | 11 18.5 0.5 29.5 | 22 29.5 1 23.5
        """,
    "label of 1 lines 100 high: lines after a block": """
        46.5 53.5 0.5 41.5
        """,
    "measured in lines in 200 by 1000: colored block": """
        0 0 62 45
        """,
    "drawn in lines in 200 by 1000: colored block": """
        21 29 11 45.5 | 38 46 16.5 27.5 | 55 63 10.5 39.5 bounds 0 0 62 45
        """,
    "measured cut in 200 by 1000: colored block": """
        0 0 62 45
        """,
    "measured on a baseline in 200 by 1000: colored block": """
        0 -2 36.12 11
        """,
    "drawn on a baseline in 200 by 1000: colored block": """
        12 20 11 45.5 bounds 0 -2 36.12 11
        """,
    "drawn in 200 by 1000: colored block": """
        21 29 11 45.5 | 38 46 16.5 27.5 | 55 63 10.5 39.5
        """,
    "measured in lines in 200 by 25: colored block": """
        0 0 62 45
        """,
    "drawn in lines in 200 by 25: colored block": """
        21 29 11 45.5 | 38 45 16.5 27.5 bounds 0 0 62 34
        """,
    "measured cut in 200 by 25: colored block": """
        0 0 62 34
        """,
    "measured on a baseline in 200 by 25: colored block": """
        0 -2 36.12 11
        """,
    "drawn on a baseline in 200 by 25: colored block": """
        12 20 11 45.5 bounds 0 -2 36.12 11
        """,
    "drawn in 200 by 25: colored block": """
        21 29 11 45.5 | 38 45 16.5 27.5
        """,
    "drawn at a point: colored block": """
        21 29 11 45.5 | 38 46 16.5 27.5 | 55 63 10.5 39.5
        """,
    "size: colored block": """
        62 45
        """,
    "measured in lines in 200 by 1000: colored table": """
        0 0 200 28
        """,
    "drawn in lines in 200 by 1000: colored table": """
        23 33 14.5 115.5 | 38 46 10.5 39.5 bounds 0 0 200 28
        """,
    "measured cut in 200 by 1000: colored table": """
        0 0 200 28
        """,
    "drawn cut in 200 by 1000: colored table": """
        23 33 14.5 115.5 | 38 46 10.5 39.5 bounds 0 0 200 28
        """,
    "measured on a baseline in 200 by 1000: colored table": """
        0 -2 6.02 11
        """,
    "drawn on a baseline in 200 by 1000: colored table": """
        14.5 20 10.5 15.5 bounds 0 -2 6.02 11
        """,
    "drawn in 200 by 1000: colored table": """
        23 33 14.5 115.5 | 38 46 10.5 39.5
        """,
    "drawn at a point: colored table": """
        27.5 33 14.5 19.5 | 38 46 10.5 39.5
        """,
    "size: colored table": """
        10000000 28
        """,
]
