import CoreGraphics
import CoreText
import Foundation
import UIKit

// A text field that is not being edited cuts a line too wide for its text rectangle and ends it
// with an ellipsis. Each case draws a field's text into a bitmap and compares the ink of each of
// its columns with that of the expected text drawn by a label in the same rectangle: the columns
// and not the rows, because a line with a mark over a letter is set a few pixels lower by the
// system's drawText(in:) than by its label. The font is Menlo at 14
// points, whose characters and ellipsis are all 8.4287109375 points wide, and the text carries a
// paragraph style that truncates the tail without tightening, so the letters are not squeezed. The
// expectations were recorded from the system's UIKit on Mac Catalyst 27.0, and this file passes
// against it as well as ours.
//
// Which characters stay, and how the ellipsis is written, was read from fields whose every
// character had a color of its own. A line with Hebrew letters is compared with a field whose text
// fits, since a field sets such a line against its right edge and a label does not.

private let font = UIFont(name: "Menlo-Regular", size: 14) ?? UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)

/// The pixels of a bitmap of a size, after drawing.
private func pixels(_ size: CGSize, _ draw: () -> Void) -> [UInt8] {
    let width = Int(size.width.rounded(.up)), height = Int(size.height.rounded(.up))
    var data = [UInt8](repeating: 0, count: width * height * 4)
    data.withUnsafeMutableBytes { buffer in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        UIGraphicsPushContext(context)
        draw()
        UIGraphicsPopContext()
    }
    return data
}

/// The first and last columns with ink.
private func inkColumns(_ data: [UInt8], width: Int) -> ClosedRange<Int>? {
    var first = width, last = -1
    for index in stride(from: 3, to: data.count, by: 4) where data[index] > 0 {
        let x = (index / 4) % width
        first = min(first, x)
        last = max(last, x)
    }
    return last < 0 ? nil : first...last
}

/// The ink in each column, whatever its height: the same for a line drawn higher or lower.
private func columnInk(_ data: [UInt8], width: Int) -> [Int] {
    var sums = [Int](repeating: 0, count: width)
    for index in stride(from: 3, to: data.count, by: 4) { sums[(index / 4) % width] += Int(data[index]) }
    return sums
}

private func attributes(_ alignment: NSTextAlignment = .natural) -> [NSAttributedString.Key: Any] {
    let style = NSMutableParagraphStyle()
    style.lineBreakMode = .byTruncatingTail
    style.allowsDefaultTighteningForTruncation = false
    style.alignment = alignment
    return [.font: font, .foregroundColor: UIColor.black, .paragraphStyle: style]
}

@MainActor private func field(_ text: String, width: CGFloat, alignment: NSTextAlignment = .natural) -> UITextField {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: width, height: 30))
    field.textAlignment = alignment
    field.attributedText = NSAttributedString(string: text, attributes: attributes(alignment))
    field.layoutIfNeeded()
    return field
}

/// What the field draws for its text, and what the expected text looks like in a label that fills the text rectangle
/// and cuts nothing.
@MainActor private func drawn(_ text: String, width: CGFloat, expecting expected: String) -> (field: [Int], expected: [Int]) {
    let field = field(text, width: width)
    let rect = field.textRect(forBounds: field.bounds)
    let got = pixels(field.bounds.size) { field.drawText(in: rect) }
    let label = UILabel(frame: rect)
    label.font = font
    label.textColor = .black
    label.lineBreakMode = .byClipping
    label.text = expected
    let wanted = pixels(field.bounds.size) { label.drawText(in: rect) }
    return (columnInk(got, width: Int(width.rounded(.up))), columnInk(wanted, width: Int(width.rounded(.up))))
}

@MainActor func runTextFieldTruncationTests() {
    let alphabet = "abcdefghijklmnopqrstuvwxyz"
    let ellipsis = "\u{2026}"

    // The letters that stay in fields of these widths.
    let cases: [(width: CGFloat, kept: Int)] = [(10, 0), (17, 1), (25, 1), (26, 2), (50, 4), (60, 6), (68, 7), (76, 8), (100, 10)]
    for (width, kept) in cases {
        let (got, wanted) = drawn(alphabet, width: width, expecting: String(alphabet.prefix(kept)) + ellipsis)
        check(got == wanted, "26 letters in \(width) points keep \(kept) before the ellipsis: ink to column \(String(describing: got.lastIndex { $0 > 0 })), expected \(String(describing: wanted.lastIndex { $0 > 0 }))")
        check(got.contains { $0 > 0 }, "something is drawn in \(width) points")
    }

    // A line that fits is whole, also when it fills the rectangle to the pixel.
    let whole = drawn(alphabet, width: 220, expecting: alphabet)
    check(whole.field == whole.expected, "a line that fits is drawn whole")
    let exact = drawn("abcdefgh", width: 68, expecting: "abcdefgh")
    check(exact.field == exact.expected, "eight letters fit in 68 points")

    // White space before the ellipsis is left out; a letter after it keeps the spaces.
    let spaced = drawn("abcd  efghijkl", width: 60, expecting: "abcd" + ellipsis)
    check(spaced.field == spaced.expected, "white space before the ellipsis is not drawn")
    let letter = drawn("abcd  efghijkl", width: 68, expecting: "abcd  e" + ellipsis)
    check(letter.field == letter.expected, "the spaces stay before a letter that is kept")

    // A letter is not split from its mark.
    let marked = drawn("abcde\u{301}fghijkl", width: 60, expecting: "abcde\u{301}f" + ellipsis)
    check(marked.field == marked.expected, "a letter and its mark count as one")
    let narrower = drawn("abcde\u{301}fghijkl", width: 52, expecting: "abcde\u{301}" + ellipsis)
    check(narrower.field == narrower.expected, "the mark stays with its letter at the cut")

    // A line of twenty thousand letters with a mark each is cut as wide as a short one: ten letters and the ellipsis.
    // Its columns are not compared: the system's picture of so long a line is not that of the short one.
    let long = field(String(repeating: "a\u{301}", count: 20000), width: 100)
    let longInk = inkColumns(pixels(long.bounds.size) { long.drawText(in: long.textRect(forBounds: long.bounds)) }, width: 100)
    check(longInk.map { $0.lowerBound <= 1 && abs($0.upperBound - 91) <= 1 } ?? false, "a very long line is cut where a short one is: \(String(describing: longInk))")

    // The cut line is placed by the alignment: ten letters and the ellipsis are 92.7 points of the 100.
    for (alignment, columns) in [(NSTextAlignment.left, 0...91), (.center, 3...95), (.right, 7...98)] {
        let aligned = field(alphabet, width: 100, alignment: alignment)
        let rect = aligned.textRect(forBounds: aligned.bounds)
        let ink = inkColumns(pixels(aligned.bounds.size) { aligned.drawText(in: rect) }, width: 100)
        check(ink.map { abs($0.lowerBound - columns.lowerBound) <= 1 && abs($0.upperBound - columns.upperBound) <= 1 } ?? false,
              "a cut line, alignment \(alignment.rawValue): \(String(describing: ink))")
    }

    // A placeholder is cut too.
    let empty = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 30))
    empty.attributedPlaceholder = NSAttributedString(string: alphabet, attributes: attributes())
    empty.layoutIfNeeded()
    let placeholder = inkColumns(pixels(empty.bounds.size) { empty.drawPlaceholder(in: empty.textRect(forBounds: empty.bounds)) }, width: 100)
    check(placeholder.map { $0.lowerBound <= 1 && abs($0.upperBound - 91) <= 1 } ?? false, "a placeholder too wide is cut: \(String(describing: placeholder))")

    runLineBreakModeTests()
    runMixedAttributeTruncationTests()
    runRightToLeftTruncationTests()
    runSecureTruncationTests()
}

private let large = UIFont(name: "Menlo-Regular", size: 28) ?? UIFont.monospacedSystemFont(ofSize: 28, weight: .regular)

/// Text with a paragraph style of a line break mode that does not tighten.
private func styled(_ text: String, _ mode: NSLineBreakMode = .byTruncatingTail, font: UIFont = font, color: UIColor = .black) -> NSAttributedString {
    let style = NSMutableParagraphStyle()
    style.lineBreakMode = mode
    style.allowsDefaultTighteningForTruncation = false
    return NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color, .paragraphStyle: style])
}

private func joined(_ parts: NSAttributedString...) -> NSAttributedString {
    let whole = NSMutableAttributedString()
    parts.forEach(whole.append)
    return whole
}

/// The pixels a field of a size draws for its text.
@MainActor private func fieldPixels(_ text: NSAttributedString, width: CGFloat, height: CGFloat = 30, alignment: NSTextAlignment? = nil) -> [UInt8] {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: width, height: height))
    field.attributedText = text
    if let alignment { field.textAlignment = alignment }
    field.layoutIfNeeded()
    return pixels(field.bounds.size) { field.drawText(in: field.textRect(forBounds: field.bounds)) }
}

/// The ink of each column a field draws for its text.
@MainActor private func fieldInk(_ text: NSAttributedString, width: CGFloat, height: CGFloat = 30, alignment: NSTextAlignment? = nil) -> [Int] {
    columnInk(fieldPixels(text, width: width, height: height, alignment: alignment), width: Int(width.rounded(.up)))
}

/// The ink of each column of text a label draws from the left edge of a bitmap of a width, never cut. The label is
/// wider than any of the lines, so that the bitmap's edge is all that clips one.
@MainActor private func labelInk(_ text: NSAttributedString, width: CGFloat) -> [Int] {
    let clipped = NSMutableAttributedString(attributedString: text)
    let style = NSMutableParagraphStyle()
    style.lineBreakMode = .byClipping
    clipped.addAttribute(.paragraphStyle, value: style, range: NSRange(location: 0, length: clipped.length))
    let rect = CGRect(x: 0, y: 0, width: 400, height: 60)
    let label = UILabel(frame: rect)
    label.lineBreakMode = .byClipping
    label.attributedText = clipped
    return columnInk(pixels(CGSize(width: width, height: rect.height)) { label.drawText(in: rect) }, width: Int(width.rounded(.up)))
}

private func last(_ ink: [Int]) -> String { String(describing: ink.lastIndex { $0 > 0 }) }

// The line break mode of the text's paragraph style says how a line too wide is drawn.
@MainActor private func runLineBreakModeTests() {
    let alphabet = "abcdefghijklmnopqrstuvwxyz"
    let ellipsis = "\u{2026}"

    // A style that clips: the whole line, as far as the bitmap goes, and no ellipsis.
    for width in [50, 76, 100] as [CGFloat] {
        let got = fieldInk(styled(alphabet, .byClipping), width: width)
        check(got == labelInk(styled(alphabet), width: width), "a clipping style leaves the line whole in \(width) points: ink to \(last(got))")
    }

    // The letters that stay after an ellipsis at the head.
    let heads: [(width: CGFloat, kept: Int)] = [(10, 0), (17, 1), (25, 1), (26, 2), (50, 4), (60, 6), (68, 7), (76, 8), (84, 8), (93, 10), (100, 10), (110, 12)]
    for (width, kept) in heads {
        let got = fieldInk(styled(alphabet, .byTruncatingHead), width: width)
        check(got == labelInk(styled(ellipsis + String(alphabet.suffix(kept))), width: width), "a head cut in \(width) points keeps \(kept): ink to \(last(got))")
    }

    // The letters that stay around an ellipsis in the middle: none after it where none fits before it.
    let middles: [(width: CGFloat, head: Int, tail: Int)] = [(10, 0, 0), (17, 0, 0), (25, 0, 0), (26, 1, 1), (50, 2, 2), (60, 3, 3), (68, 3, 4), (76, 4, 4),
                                                            (84, 4, 4), (93, 5, 5), (100, 5, 5), (110, 6, 6)]
    for (width, head, tail) in middles {
        let got = fieldInk(styled(alphabet, .byTruncatingMiddle), width: width)
        let expected = String(alphabet.prefix(head)) + ellipsis + String(alphabet.suffix(tail))
        check(got == labelInk(styled(expected), width: width), "a middle cut in \(width) points keeps \(head) and \(tail): ink to \(last(got))")
    }

    // White space next to the ellipsis is left out, and the room it leaves goes to the letters after the ellipsis.
    let spaced: [(text: String, mode: NSLineBreakMode, width: CGFloat, expected: String)] = [
        ("abcdefgh  ijkl", .byTruncatingHead, 60, ellipsis + "ijkl"), ("abcdefgh  ijkl", .byTruncatingHead, 68, ellipsis + "h  ijkl"),
        ("abcdefghijk  l", .byTruncatingHead, 60, ellipsis + "ijk  l"),
        ("ab  cdefghij  kl", .byTruncatingMiddle, 60, "ab" + ellipsis + "kl"), ("ab  cdefghij  kl", .byTruncatingMiddle, 68, "ab" + ellipsis + "j  kl"),
        ("abcdefghijk  l", .byTruncatingMiddle, 60, "abc" + ellipsis + "l"), ("abcdefghijk  l", .byTruncatingMiddle, 68, "abc" + ellipsis + "k  l"),
    ]
    for (text, mode, width, expected) in spaced {
        let got = fieldInk(styled(text, mode), width: width)
        check(got == labelInk(styled(expected), width: width), "\(text) cut by mode \(mode.rawValue) in \(width) points is \(expected): ink to \(last(got))")
    }

    // The style of the first character decides, whatever the rest carries: it becomes the style of the whole text.
    let twoStyles = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 30))
    twoStyles.textAlignment = .right
    let centered = NSMutableParagraphStyle()
    centered.lineBreakMode = .byTruncatingHead
    centered.alignment = .center
    centered.lineSpacing = 3
    twoStyles.attributedText = joined(NSAttributedString(string: "abcd", attributes: [.paragraphStyle: centered]), styled("efgh"), NSAttributedString(string: "ijkl"))
    var range = NSRange()
    var read = twoStyles.attributedText?.attribute(.paragraphStyle, at: 0, longestEffectiveRange: &range, in: NSRange(location: 0, length: 12)) as? NSParagraphStyle
    check(range == NSRange(location: 0, length: 12) && read?.lineBreakMode == .byTruncatingHead && read?.alignment == .center && read?.lineSpacing == 3,
          "the first character's paragraph style is that of the whole text: \(range)")
    check(twoStyles.textAlignment == .center, "and the field's alignment is read from it")
    // A new alignment goes into that style and leaves the rest of it.
    twoStyles.textAlignment = .left
    read = twoStyles.attributedText?.attribute(.paragraphStyle, at: 0, longestEffectiveRange: &range, in: NSRange(location: 0, length: 12)) as? NSParagraphStyle
    check(range == NSRange(location: 0, length: 12) && read?.lineBreakMode == .byTruncatingHead && read?.alignment == .left && read?.lineSpacing == 3,
          "a new alignment keeps the style's line break mode")
    // Text without a style has the field's alignment again.
    twoStyles.textAlignment = .center
    twoStyles.text = "plain"
    check(twoStyles.textAlignment == .center, "plain text is aligned as the field was last told")
    let unstyledFirst = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 30))
    unstyledFirst.textAlignment = .right
    unstyledFirst.attributedText = joined(NSAttributedString(string: "abcd"), NSAttributedString(string: "efgh", attributes: [.paragraphStyle: centered]))
    read = unstyledFirst.attributedText?.attribute(.paragraphStyle, at: 0, longestEffectiveRange: &range, in: NSRange(location: 0, length: 8)) as? NSParagraphStyle
    check(range == NSRange(location: 0, length: 8) && read?.lineBreakMode == .byTruncatingTail && read?.alignment == .right,
          "a first character without a style gives the whole text the field's")
    let clipFirst = NSMutableAttributedString(attributedString: styled(alphabet))
    clipFirst.setAttributes(styled("a", .byClipping).attributes(at: 0, effectiveRange: nil), range: NSRange(location: 0, length: 1))
    check(fieldInk(clipFirst, width: 100) == labelInk(styled(alphabet), width: 100), "a first character that clips leaves the line whole")
    let clipRest = NSMutableAttributedString(attributedString: styled(alphabet, .byClipping))
    clipRest.setAttributes(styled("a").attributes(at: 0, effectiveRange: nil), range: NSRange(location: 0, length: 1))
    check(fieldInk(clipRest, width: 100) == labelInk(styled("abcdefghij" + ellipsis), width: 100), "a first character that truncates the tail has the line cut there")
    let headFirst = NSMutableAttributedString(attributedString: styled(alphabet))
    headFirst.setAttributes(styled("a", .byTruncatingHead).attributes(at: 0, effectiveRange: nil), range: NSRange(location: 0, length: 1))
    check(fieldInk(headFirst, width: 100) == labelInk(styled(ellipsis + "qrstuvwxyz"), width: 100), "a first character that truncates the head has the line cut there")

    // A style that wraps: the line is broken and nothing is cut. A field 30 points tall has room for one line of
    // 16.3 points, one 80 points tall for the three there are, which share their columns.
    for mode in [NSLineBreakMode.byWordWrapping, .byCharWrapping] {
        let one = fieldInk(styled(alphabet, mode), width: 100)
        check(one == labelInk(styled("abcdefghijk"), width: 100), "a wrapping style \(mode.rawValue) draws the first line of two whole: ink to \(last(one))")
        let three = fieldInk(styled(alphabet, mode), width: 100, height: 80)
        let lines = ["abcdefghijk", "lmnopqrstuv", "wxyz"].map { labelInk(styled($0), width: 100) }
        check(three == (0..<100).map { lines[0][$0] + lines[1][$0] + lines[2][$0] }, "a wrapping style \(mode.rawValue) draws three lines in 80 points")
        let fits = fieldInk(styled("abcd", mode), width: 100)
        check(fits == labelInk(styled("abcd"), width: 100), "a line that fits is drawn alike with a wrapping style \(mode.rawValue)")
    }
    let words = fieldInk(styled("abcd efgh ijkl mnop", .byWordWrapping), width: 100)
    check(words == labelInk(styled("abcd efgh"), width: 100), "words wrap before the one that does not fit: ink to \(last(words))")
    // The first of the lines is set by the field's alignment.
    for (alignment, columns) in [(NSTextAlignment.right, 25...98), (.center, 13...86)] {
        let ink = inkColumns(fieldPixels(styled("abcd efgh ijkl mnop", .byWordWrapping), width: 100, alignment: alignment), width: 100)
        check(ink.map { abs($0.lowerBound - columns.lowerBound) <= 1 && abs($0.upperBound - columns.upperBound) <= 1 } ?? false,
              "a wrapped line, alignment \(alignment.rawValue): \(String(describing: ink))")
    }
}

// Text whose attributes change near the cut: Menlo at 14 points beside Menlo at 28, whose characters are 16.857 points wide.
@MainActor private func runMixedAttributeTruncationTests() {
    let ellipsis = "\u{2026}"
    let small = "abcdefghij", capitals = "KLMNOP"
    func cut(_ count: Int, _ width: CGFloat) -> [Int] { fieldInk(joined(styled(String(small.prefix(count))), styled(capitals, font: large)), width: width, height: 60) }

    // The ellipsis is written as the first character left out is: small after nine small letters of ten, large after all ten.
    // The room kept for it is that of one written as the first character past the edge is, so ten small letters and large
    // ones in 100 points keep nine, though a tenth fits beside its small ellipsis, and in 90 points eight.
    check(cut(10, 100) == labelInk(styled("abcdefghi" + ellipsis), width: 100), "ten small letters before large ones keep nine and a small ellipsis in 100 points")
    check(cut(10, 90) == labelInk(styled("abcdefgh" + ellipsis), width: 90), "and eight in 90 points")
    check(cut(10, 80) == labelInk(styled("abcdefgh" + ellipsis), width: 80), "and eight in 80 points")
    check(cut(10, 104) == labelInk(joined(styled(small), styled(ellipsis, font: large)), width: 104), "and all ten with a large ellipsis in 104 points")
    check(cut(10, 120) == labelInk(joined(styled(small), styled("K" + ellipsis, font: large)), width: 120), "and a large letter more in 120 points")
    check(cut(9, 80) == labelInk(styled("abcdefg" + ellipsis), width: 80), "nine small letters before large ones keep seven in 80 points")
    check(cut(9, 100) == labelInk(joined(styled("abcdefghi"), styled(ellipsis, font: large)), width: 100), "and all nine with a large ellipsis in 100 points")
    check(cut(6, 80) == labelInk(joined(styled("abcdef"), styled(ellipsis, font: large)), width: 80), "six small letters and a large ellipsis in 80 points")
    check(cut(6, 100) == labelInk(joined(styled("abcdef"), styled("K" + ellipsis, font: large)), width: 100), "six small letters, a large one and its ellipsis in 100 points")

    // Large letters first.
    let largeFirst = joined(styled("ABCD", font: large), styled("abcdefghijklmnopqrstuvwxyz"))
    check(fieldInk(largeFirst, width: 100, height: 60) == labelInk(joined(styled("ABCD", font: large), styled("ab" + ellipsis)), width: 100), "four large letters, two small ones and a small ellipsis")
    check(fieldInk(largeFirst, width: 70, height: 60) == labelInk(styled("ABC" + ellipsis, font: large), width: 70), "three large letters and a large ellipsis")

    // One large letter among small ones: the ellipsis that stands for it is large.
    let oneLarge = joined(styled("abcde"), styled("K", font: large), styled("fghijklmn"))
    check(fieldInk(oneLarge, width: 62, height: 60) == labelInk(joined(styled("abcde"), styled(ellipsis, font: large)), width: 62), "a large ellipsis stands for a large letter")
    check(fieldInk(oneLarge, width: 70, height: 60) == labelInk(joined(styled("abcde"), styled("K", font: large), styled(ellipsis)), width: 70), "a small ellipsis after the large letter")

    // The ellipsis takes its color too: blue after ten red letters before blue ones, red after ten red letters of eleven.
    func colors(_ red: Int) -> (red: ClosedRange<Int>?, blue: ClosedRange<Int>?) {
        let text = joined(styled(String("abcdefghijkl".prefix(red)), color: .red), styled("KLMNOPQRST", color: .blue))
        let data = fieldPixels(text, width: 100)
        var reds: [Int] = [], blues: [Int] = []
        for index in stride(from: 0, to: data.count, by: 4) where data[index + 3] > 100 {
            if data[index] > data[index + 2] { reds.append((index / 4) % 100) } else { blues.append((index / 4) % 100) }
        }
        return (reds.min().flatMap { low in reds.max().map { low...$0 } }, blues.min().flatMap { low in blues.max().map { low...$0 } })
    }
    let tenRed = colors(10), elevenRed = colors(11)
    check(tenRed.blue.map { $0.lowerBound >= 84 && $0.upperBound >= 89 } ?? false && tenRed.red.map { $0.upperBound <= 83 } ?? false,
          "the ellipsis after ten red letters is blue: \(tenRed)")
    check(elevenRed.blue == nil && elevenRed.red.map { $0.upperBound >= 89 } ?? false, "the ellipsis for an eleventh red letter is red: \(elevenRed)")

    // A cut at the head or in the middle: the ellipsis is written as the first character left out is.
    let headLarge = joined(styled("ABCDEFGH", .byTruncatingHead, font: large), styled("abcdefghijklmnopqrstuvwxyz", .byTruncatingHead))
    check(fieldInk(headLarge, width: 100, height: 60) == labelInk(joined(styled(ellipsis, font: large), styled("rstuvwxyz")), width: 100), "a large ellipsis at the head and nine small letters")
    let middleLarge = joined(styled("KLMNOPQR", .byTruncatingMiddle, font: large), styled("abcdefghij", .byTruncatingMiddle))
    check(fieldInk(middleLarge, width: 100, height: 60) == labelInk(joined(styled("KL" + ellipsis, font: large), styled("fghij")), width: 100), "two large letters, a large ellipsis and five small letters")
    check(fieldInk(middleLarge, width: 110, height: 60) == labelInk(joined(styled("KL" + ellipsis, font: large), styled("defghij")), width: 110), "and seven small letters in 110 points")
    let middleInside = joined(styled("abc", .byTruncatingMiddle), styled("KLMNOPQR", .byTruncatingMiddle, font: large), styled("defghij", .byTruncatingMiddle))
    check(fieldInk(middleInside, width: 70, height: 60) == labelInk(joined(styled("abc"), styled(ellipsis, font: large), styled("hij")), width: 70), "a large ellipsis between small letters")
}

// Lines with letters that run right to left. The characters left out are the last ones read, and the ellipsis
// stands where the first of them began: at the left end of Hebrew letters.
@MainActor private func runRightToLeftTruncationTests() {
    let ellipsis = "\u{2026}"
    let hebrew = "\u{5D0}\u{5D1}\u{5D2}\u{5D3}\u{5D4}\u{5D5}\u{5D6}\u{5D7}\u{5D8}\u{5D9}\u{5DB}\u{5DC}\u{5DE}\u{5E0}\u{5E1}\u{5E2}\u{5E4}\u{5E6}\u{5E7}\u{5E8}\u{5E9}\u{5EA}"
    let line = hebrew + String(hebrew.prefix(10))
    let toLeft = "\u{200F}", toRight = "\u{200E}"
    // Menlo has no Hebrew letters, so they are drawn in a font that has, and so is the ellipsis that stands for one.
    let menlo = CTFontCreateWithName("Menlo-Regular" as CFString, 14, nil)
    let other = CTFontCreateForString(menlo, hebrew as CFString, CFRange(location: 0, length: 1))
    let substitute = UIFont(name: CTFontCopyPostScriptName(other) as String, size: 14) ?? font
    check(substitute.fontName != font.fontName, "Hebrew letters are drawn in another font than Menlo: \(substitute.fontName)")
    func hebrewEllipsis(_ mark: String = "") -> NSAttributedString { styled(ellipsis + mark, font: substitute) }
    func columns(_ ink: [Int]) -> ClosedRange<Int>? { ink.firstIndex { $0 > 0 }.flatMap { low in ink.lastIndex { $0 > 0 }.map { low...$0 } } }
    func near(_ ink: [Int], _ expected: ClosedRange<Int>) -> Bool {
        columns(ink).map { abs($0.lowerBound - expected.lowerBound) <= 1 && abs($0.upperBound - expected.upperBound) <= 1 } ?? false
    }

    // A line that starts with a Hebrew letter is set against the right edge by a natural alignment.
    check(near(fieldInk(styled(String(hebrew.prefix(5))), width: 100), 58...98), "five Hebrew letters stand at the right")
    check(near(fieldInk(styled(String(hebrew.prefix(5))), width: 100, alignment: .left), 1...40), "and at the left when the alignment says so")
    check(near(fieldInk(styled("abc " + String(hebrew.prefix(3))), width: 100), 1...57), "a line that starts with Latin letters stands at the left")

    // 32 Hebrew letters: the first ones read stay, with the ellipsis at their left.
    for (width, kept) in [(60, 6), (100, 10), (120, 13)] as [(CGFloat, Int)] {
        let got = fieldInk(styled(line), width: width)
        check(got == fieldInk(joined(styled(String(line.prefix(kept))), hebrewEllipsis()), width: width), "Hebrew letters in \(width) points keep \(kept): \(String(describing: columns(got)))")
    }
    for (alignment, expected) in [(NSTextAlignment.left, 0...91), (.center, 4...94), (.right, 7...98), (.natural, 7...98)] {
        check(near(fieldInk(styled(line), width: 100, alignment: alignment), expected), "a cut Hebrew line, alignment \(alignment.rawValue)")
    }

    // Latin letters, 22 Hebrew ones and Latin letters again. The ellipsis stands between the Latin and the Hebrew
    // letters while the cut is among the Hebrew ones: a mark after it makes the expected text read so.
    let mixed = "abc " + hebrew + " def"
    for (width, kept) in [(60, 2), (100, 6), (150, 12), (220, 21)] as [(CGFloat, Int)] {
        let got = fieldInk(styled(mixed), width: width)
        check(got == fieldInk(joined(styled("abc " + String(hebrew.prefix(kept))), hebrewEllipsis(toLeft)), width: width),
              "Latin, then Hebrew letters in \(width) points keep \(kept) Hebrew ones: \(String(describing: columns(got)))")
    }
    check(fieldInk(styled(mixed), width: 40) == labelInk(styled("abc" + ellipsis), width: 40), "a cut before the Hebrew letters")
    check(fieldInk(styled(mixed), width: 260) == fieldInk(styled(mixed, .byClipping), width: 260), "the mixed line whole")

    // Hebrew letters first: the paragraph runs right to left, and the ellipsis follows the Latin letters it cuts.
    let hebrewFirst = String(hebrew.prefix(6)) + " abcdefghijklmnop"
    check(fieldInk(styled(hebrewFirst), width: 100) == fieldInk(styled(String(hebrew.prefix(6)) + " abc" + ellipsis + toRight), width: 100),
          "Hebrew, then Latin letters in 100 points keep three Latin ones")
    check(fieldInk(styled(hebrewFirst), width: 150) == fieldInk(styled(String(hebrew.prefix(6)) + " abcdefghi" + ellipsis + toRight), width: 150),
          "and nine in 150 points")
    check(fieldInk(styled(hebrewFirst), width: 60) == fieldInk(styled(String(hebrew.prefix(6)) + ellipsis), width: 60), "and none in 60 points")

    // Hebrew letters between Latin ones.
    let between = "abcdef " + String(hebrew.prefix(4)) + " ghijklmnopqrstu"
    check(fieldInk(styled(between), width: 100) == fieldInk(joined(styled("abcdef " + String(hebrew.prefix(3))), hebrewEllipsis(toLeft)), width: 100),
          "a cut among Hebrew letters between Latin ones")
    check(fieldInk(styled(between), width: 150) == fieldInk(styled("abcdef " + String(hebrew.prefix(4)) + " ghij" + ellipsis), width: 150),
          "a cut among the Latin letters after them")
    check(fieldInk(styled(between), width: 60) == labelInk(styled("abcdef" + ellipsis), width: 60), "a cut before them")

    // The head and the middle of a Hebrew line.
    check(fieldInk(styled(line, .byTruncatingHead), width: 100) == fieldInk(joined(hebrewEllipsis(), styled(String(line.suffix(10)))), width: 100), "a Hebrew line cut at its head")
    check(fieldInk(styled(line, .byTruncatingMiddle), width: 100) == fieldInk(joined(styled(String(line.prefix(5))), hebrewEllipsis(), styled(String(line.suffix(5)))), width: 100),
          "a Hebrew line cut in its middle")
}

// A field for secure entry cuts its line of bullets too.
@MainActor private func runSecureTruncationTests() {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 30))
    field.isSecureTextEntry = true
    field.font = font
    field.text = String(repeating: "abcdefghijklmnopqrstuvwxyz", count: 2)
    field.layoutIfNeeded()
    let ink = inkColumns(pixels(field.bounds.size) { field.drawText(in: field.textRect(forBounds: field.bounds)) }, width: 100)
    // The system tightens this plain text, so its last column is 94, ours 91.
    check(ink.map { $0.lowerBound <= 3 && (88...95).contains($0.upperBound) } ?? false, "52 bullets are cut short of the edge: \(String(describing: ink))")
}
