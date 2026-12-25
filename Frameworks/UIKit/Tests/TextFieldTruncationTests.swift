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
    runMixedSizeMiddleCutTests()
    runDigitTruncationTests()
    runSecureDiscTests()
    runTextRectangleTests()
    runLineBreakTextTests()
    runTallLetterTests()
    runFontShrinkingTests()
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

// A middle cut of letters of two sizes: the side that is narrower so far takes the next letter. Each ellipsis is as
// large as the first letter it stands for.
@MainActor private func runMixedSizeMiddleCutTests() {
    let ellipsis = "\u{2026}"
    func small(_ text: String) -> NSAttributedString { styled(text, .byTruncatingMiddle) }
    func big(_ text: String) -> NSAttributedString { styled(text, .byTruncatingMiddle, font: large) }
    // Ten small letters before eight large ones.
    let smallFirst = joined(small("abcdefghij"), big("KLMNOPQR"))
    let expected: [(width: CGFloat, text: NSAttributedString, what: String)] = [
        (20, small("a" + ellipsis), "one small letter and a small ellipsis"),
        (52, joined(small("abc" + ellipsis), big("R")), "three small letters, a small ellipsis and a large letter"),
        (90, joined(small("abcde" + ellipsis), big("QR")), "five small letters, a small ellipsis and two large letters"),
    ]
    for (width, text, what) in expected {
        let got = fieldInk(smallFirst, width: width, height: 60)
        check(got == labelInk(text, width: width), "ten small and eight large letters in \(width) points: \(what): ink to \(last(got))")
    }
    // Two large letters before twenty small ones.
    let largeFirst = joined(big("KL"), small("abcdefghijklmnopqrst"))
    check(fieldInk(largeFirst, width: 76, height: 60) == labelInk(joined(big("KL"), small(ellipsis + "qrst")), width: 76), "two large letters, a small ellipsis and four small letters in 76 points")
    check(fieldInk(largeFirst, width: 94, height: 60) == labelInk(joined(big("KL"), small("a" + ellipsis + "pqrst")), width: 94), "two large letters, a small one, the ellipsis and five small letters in 94 points")
    // One small letter before twelve large ones: in 26 points it would fit with its ellipsis, and only the ellipsis is drawn.
    let oneSmall = joined(small("a"), big("KLMNOPQRSTUV"))
    check(fieldInk(oneSmall, width: 26, height: 60) == labelInk(small(ellipsis), width: 26), "one small letter before large ones is left out in 26 points")
    check(fieldInk(oneSmall, width: 60, height: 60) == labelInk(joined(small("a"), big(ellipsis + "UV")), width: 60), "and stays before a large ellipsis and two large letters in 60 points")
}

// Lines with Hebrew letters and digits. The ellipsis that stands for digits is part of their run, which reads left to
// right in a paragraph that runs right to left: it stands at the right of the digits that stay.
@MainActor private func runDigitTruncationTests() {
    let ellipsis = "\u{2026}"
    let hebrew = "\u{5D0}\u{5D1}\u{5D2}\u{5D3}\u{5D4}\u{5D5}\u{5D6}\u{5D7}\u{5D8}\u{5D9}\u{5DB}\u{5DC}\u{5DE}\u{5E0}\u{5E1}\u{5E2}\u{5E4}\u{5E6}\u{5E7}\u{5E8}\u{5E9}\u{5EA}"
    let toLeft = "\u{200F}", toRight = "\u{200E}"
    // The ellipsis held in a run that reads left to right by a mark on either side.
    let held = toRight + ellipsis + toRight
    func columns(_ ink: [Int]) -> String { String(describing: ink.firstIndex { $0 > 0 }) + "..." + String(describing: ink.lastIndex { $0 > 0 }) }

    // Digits first: the line is set against the right edge, ten digits stay and the ellipsis ends the line at the edge.
    let digitsFirst = "12345678901234 " + hebrew
    var got = fieldInk(styled(digitsFirst), width: 100)
    check(got == fieldInk(styled(toLeft + "1234567890" + held), width: 100), "digits before Hebrew letters keep ten digits with the ellipsis at their right: \(columns(got))")
    // Hebrew letters, then digits: the ellipsis follows the digits that stay, to their right.
    let digitsLast = String(hebrew.prefix(4)) + " 12345678901234567890"
    got = fieldInk(styled(digitsLast), width: 100)
    check(got == fieldInk(styled(String(hebrew.prefix(4)) + " 12345" + held), width: 100), "Hebrew letters before digits keep five digits with the ellipsis at their right: \(columns(got))")
    // Hebrew letters, digits and Latin letters, cut after the digits.
    let three = String(hebrew.prefix(3)) + " 12345 abcdefghijklmnop"
    got = fieldInk(styled(three), width: 100)
    check(got == fieldInk(styled(String(hebrew.prefix(3)) + " 12345" + held), width: 100), "Hebrew letters, digits and Latin letters keep the digits with the ellipsis at their right: \(columns(got))")

    // The middle of such lines: the ellipsis joins the digits or Latin letters at either end of what is left out.
    got = fieldInk(styled(digitsLast, .byTruncatingMiddle), width: 100)
    check(got == fieldInk(styled(String(hebrew.prefix(4)) + held + "567890"), width: 100), "a middle cut from Hebrew letters into digits has the ellipsis at the left of the last digits: \(columns(got))")
    got = fieldInk(styled(three, .byTruncatingMiddle), width: 100)
    check(got == fieldInk(styled(String(hebrew.prefix(3)) + " 1" + held + "lmnop"), width: 100), "a middle cut from digits into Latin letters reads left to right: \(columns(got))")
    got = fieldInk(styled(digitsFirst, .byTruncatingMiddle), width: 100)
    check(got == fieldInk(joined(styled(toLeft + "12345" + held), styled(String(hebrew.suffix(5)))), width: 100), "a middle cut from digits into Hebrew letters has the ellipsis at the right of the first digits: \(columns(got))")
}

// A field for secure entry draws a disc for each UTF-16 unit of its text, at the size of the font of the character it
// hides and with that character's other attributes. The discs are as far apart as the system font sets its U+2981:
// 8.94 points at 14 points and 17.31 at 28, whatever font the text is in.
@MainActor private func runSecureDiscTests() {
    func secure(_ text: NSAttributedString, width: CGFloat) -> [UInt8] {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: width, height: 60))
        field.isSecureTextEntry = true
        field.attributedText = text
        field.layoutIfNeeded()
        return pixels(field.bounds.size) { field.drawText(in: field.textRect(forBounds: field.bounds)) }
    }
    /// The runs of columns with ink, each with the number of rows its ink spans and whether it is more red than blue.
    func blobs(_ data: [UInt8], width: Int) -> [(from: Int, to: Int, rows: Int, red: Bool)] {
        var found: [(from: Int, to: Int, rows: Int, red: Bool)] = []
        var start = -1, top = Int.max, bottom = -1, red = 0, blue = 0
        for x in 0...width {
            var ink = false
            if x < width {
                for y in 0..<(data.count / 4 / width) where data[(y * width + x) * 4 + 3] > 40 {
                    ink = true
                    top = min(top, y)
                    bottom = max(bottom, y)
                    red += Int(data[(y * width + x) * 4])
                    blue += Int(data[(y * width + x) * 4 + 2])
                }
            }
            if ink, start < 0 { start = x }
            if !ink, start >= 0 {
                found.append((start, x - 1, bottom - top + 1, red > blue))
                (start, top, bottom, red, blue) = (-1, Int.max, -1, 0, 0)
            }
        }
        return found
    }
    func discs(_ text: NSAttributedString, width: CGFloat = 200) -> [(from: Int, to: Int, rows: Int, red: Bool)] { blobs(secure(text, width: width), width: Int(width)) }
    func pitch(_ discs: [(from: Int, to: Int, rows: Int, red: Bool)]) -> Double {
        discs.count > 1 ? Double(discs[discs.count - 1].from - discs[0].from) / Double(discs.count - 1) : 0
    }
    func described(_ discs: [(from: Int, to: Int, rows: Int, red: Bool)]) -> String { discs.map { "\($0.from)-\($0.to)x\($0.rows)" }.joined(separator: " ") }

    // Ten letters of Menlo at 14 points: ten discs 4 points across, the first 2.4 points in, 8.94 points apart.
    var got = discs(styled("abcdefghij"))
    check(got.count == 10 && (1...3).contains(got.first?.from ?? -1) && abs((got.last?.to ?? 0) - 86) <= 1 && abs(pitch(got) - 8.94) < 0.13,
          "ten letters are ten discs 8.94 points apart: \(described(got))")
    check(got.allSatisfy { (3...5).contains($0.to - $0.from + 1) && (3...5).contains($0.rows) }, "each four points across and high: \(described(got))")
    // Across the line the font the letters are in does not matter, only its size.
    let helvetica = discs(styled("abcdefghij", font: UIFont(name: "Helvetica", size: 14) ?? font))
    check(helvetica.map { $0.from } == got.map { $0.from } && helvetica.map { $0.to } == got.map { $0.to }, "letters of Helvetica give the same discs across: \(described(helvetica))")
    // From top to bottom it does: the line of discs is centered as one as high as the hidden font's ascent and
    // descent, each taken to a whole point (16 for Menlo at 14 points, 14 for Helvetica, 15 for Times New Roman,
    // 47 for Zapfino), with its top moved down to a whole pixel. The rows with ink in a field 60 points high:
    func rows(_ text: NSAttributedString) -> String { inkRows(secure(text, width: 200), width: 200).map { "\($0.lowerBound)...\($0.upperBound)" } ?? "none" }
    for (name, small, big) in [("Menlo-Regular", "29...33", "28...36"), ("Helvetica", "30...34", "30...38"), ("TimesNewRomanPSMT", "30...34", "29...37"),
                               ("Courier", "30...34", "30...38"), ("Verdana", "29...33", "27...35"), ("Zapfino", "14...18", "0...5")] {
        guard let hidden = UIFont(name: name, size: 14) else { continue }
        check(rows(styled("abcdef", font: hidden)) == small, "the discs of \(name) at 14 points are on rows \(small): \(rows(styled("abcdef", font: hidden)))")
        check(rows(styled("abcdef", font: hidden.withSize(28))) == big, "and at 28 points on rows \(big): \(rows(styled("abcdef", font: hidden.withSize(28))))")
    }
    // The same holds at other sizes, among them those where one and a fifth of the size is more than the ascent and
    // the descent of the system font, whose U+2981 the discs are, each taken to a whole point.
    for (name, expected) in [
        ("Menlo-Regular", [(16, "28...33"), (20, "28...34"), (21, "28...34"), (25, "29...36"), (26, "28...36"), (30, "29...37"), (35, "28...38"), (40, "28...39"), (45, "28...41"), (46, "27...40"), (47, "27...40"), (48, "27...40")]),
        ("Helvetica", [(16, "29...34"), (20, "30...36"), (21, "30...36"), (25, "31...38"), (26, "30...38"), (30, "31...39"), (35, "31...41"), (40, "31...42"), (45, "32...45"), (46, "31...44"), (47, "31...44"), (48, "31...44")]),
        ("TimesNewRomanPSMT", [(16, "29...34"), (20, "29...35"), (21, "28...34"), (25, "30...37"), (26, "29...37"), (30, "30...38"), (35, "29...39"), (40, "29...40"), (45, "29...42"), (46, "29...42"), (47, "28...41"), (48, "29...42")]),
    ] as [(String, [(CGFloat, String)])] {
        for (size, expectedRows) in expected {
            guard let hidden = UIFont(name: name, size: size) else { check(false, "the font \(name) is installed"); continue }
            check(rows(styled("abcdef", font: hidden)) == expectedRows, "the discs of \(name) at \(size) points are on rows \(expectedRows): \(rows(styled("abcdef", font: hidden)))")
        }
    }
    // The first character's font says where the line is; larger discs after it stand on the same baseline.
    if let zapfino = UIFont(name: "Zapfino", size: 14), let helvetica = UIFont(name: "Helvetica", size: 14) {
        check(rows(joined(styled("abc", font: zapfino), styled("def"))) == "14...18", "Zapfino first puts the discs high: \(rows(joined(styled("abc", font: zapfino), styled("def"))))")
        check(rows(joined(styled("abc"), styled("def", font: zapfino))) == "29...33", "Menlo first does not: \(rows(joined(styled("abc"), styled("def", font: zapfino))))")
        check(rows(joined(styled("abc", font: helvetica), styled("DEF", font: large))) == "37...47", "large discs after small ones of Helvetica: \(rows(joined(styled("abc", font: helvetica), styled("DEF", font: large))))")
    }
    got = discs(styled("abcdefghij", font: large))
    check(got.count == 10 && (3...5).contains(got.first?.from ?? -1) && abs((got.last?.to ?? 0) - 167) <= 1 && abs(pitch(got) - 17.31) < 0.13,
          "letters at 28 points give discs 17.31 points apart: \(described(got))")
    check(got.allSatisfy { (7...9).contains($0.to - $0.from + 1) }, "each eight points across: \(described(got))")
    // Each disc keeps the size and the color of its character: the large ones start where three small ones end.
    got = discs(joined(styled("abc", color: .red), styled("DEF", font: large, color: .blue)))
    check(got.count == 6 && got.prefix(3).allSatisfy { $0.red && $0.to - $0.from < 6 } && got.suffix(3).allSatisfy { !$0.red && $0.to - $0.from >= 6 },
          "three small red discs and three large blue ones: \(described(got))")
    check(got.count == 6 && abs(got[2].from - got[0].from - 18) <= 1 && abs(got[3].from - 31) <= 1 && abs(got[5].to - 73) <= 1, "set one after the other: \(described(got))")
    // A disc for each UTF-16 unit: a letter, a combining mark and the two halves of an emoji make four.
    got = discs(styled("e\u{301}\u{1F600}"))
    check(got.count == 4 && abs(pitch(got) - 8.94) < 0.4, "a letter with a mark and an emoji are four discs: \(described(got))")
    // Hebrew letters give discs from the left.
    got = discs(styled("\u{5D0}\u{5D1}\u{5D2}"))
    check(got.count == 3 && (1...3).contains(got.first?.from ?? -1) && abs((got.last?.to ?? 0) - 24) <= 1, "Hebrew letters are discs at the left: \(described(got))")
    // Kerning stays with the discs.
    let kerned = NSMutableAttributedString(attributedString: styled("abcde"))
    kerned.addAttribute(.kern, value: 5, range: NSRange(location: 0, length: 5))
    got = discs(kerned)
    check(got.count == 5 && abs(pitch(got) - 13.94) < 0.26, "kerned letters give discs five points further apart: \(described(got))")
    // A line of discs too wide is cut as its paragraph style says, with an ellipsis of three small dots.
    let long = "abcdefghijklmnopqrstuvwxyz"
    for (width, kept) in [(50, 4), (100, 9), (130, 13)] as [(CGFloat, Int)] {
        got = discs(styled(long), width: width)
        check(got.count == kept + 3 && got.prefix(kept).allSatisfy { $0.rows >= 3 } && got.suffix(3).allSatisfy { $0.rows <= 2 } && (got.last?.to ?? 999) < Int(width),
              "26 letters in \(width) points are \(kept) discs and an ellipsis: \(described(got))")
    }
    got = discs(styled(long, .byTruncatingHead), width: 100)
    check(got.count == 12 && got.prefix(3).allSatisfy { $0.rows <= 2 } && got.suffix(9).allSatisfy { $0.rows >= 3 }, "and an ellipsis before nine discs where the style cuts the head: \(described(got))")
    got = discs(styled(long, .byTruncatingMiddle), width: 105)
    check(got.count == 13 && got.prefix(5).allSatisfy { $0.rows >= 3 } && got[5...7].allSatisfy { $0.rows <= 2 } && got.suffix(5).allSatisfy { $0.rows >= 3 },
          "and five discs, an ellipsis and five discs in 105 points where it cuts the middle: \(described(got))")
}

/// The first and last rows with ink.
private func inkRows(_ data: [UInt8], width: Int) -> ClosedRange<Int>? {
    var first = Int.max, last = -1
    for index in stride(from: 3, to: data.count, by: 4) where data[index] > 0 {
        let y = (index / 4) / width
        first = min(first, y)
        last = max(last, y)
    }
    return last < 0 ? nil : first...last
}

// drawText(in:) sets the line for the field's own text rectangle, moved to the origin. The rectangle it is given says
// only whether the line is drawn: when it is not empty and touches the line's place.
@MainActor private func runTextRectangleTests() {
    func field(_ text: String, border: UITextField.BorderStyle = .none, alignment: NSTextAlignment = .left) -> UITextField {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 40))
        field.borderStyle = border
        field.attributedText = styled(text)
        field.textAlignment = alignment
        field.layoutIfNeeded()
        return field
    }
    // The bitmap has 20 points around the field.
    func box(_ field: UITextField, _ rect: CGRect) -> (columns: ClosedRange<Int>?, rows: ClosedRange<Int>?) {
        let data = pixels(CGSize(width: 140, height: 80)) {
            UIGraphicsGetCurrentContext()?.translateBy(x: 20, y: 20)
            field.drawText(in: rect)
        }
        return (inkColumns(data, width: 140), inkRows(data, width: 140))
    }
    func same(_ a: (columns: ClosedRange<Int>?, rows: ClosedRange<Int>?), _ b: (columns: ClosedRange<Int>?, rows: ClosedRange<Int>?)) -> Bool { a.columns == b.columns && a.rows == b.rows }
    let alphabet = "abcdefghijklmnopqrstuvwxyz"
    let whole = CGRect(x: 0, y: 0, width: 100, height: 40)

    // A field without a border: the line cut to ten letters and the ellipsis, wherever the rectangle is.
    let plain = field(alphabet)
    let full = box(plain, whole)
    check(full.columns.map { abs($0.lowerBound - 21) <= 1 && abs($0.upperBound - 111) <= 1 } ?? false, "the cut line starts at the origin: \(String(describing: full.columns))")
    for rect in [CGRect(x: 10, y: 5, width: 80, height: 30), CGRect(x: 30, y: 0, width: 100, height: 40), CGRect(x: 0, y: 0, width: 50, height: 40), CGRect(x: 0, y: 0, width: 200, height: 40),
                 CGRect(x: 0, y: 0, width: 100, height: 10), CGRect(x: 0, y: 0, width: 100, height: 80), CGRect(x: 0, y: 0, width: 1, height: 1), CGRect(x: -20, y: -10, width: 100, height: 40)] {
        check(same(box(plain, rect), full), "the line is drawn in the same place for the rectangle \(rect)")
    }
    // An empty rectangle, and one below the line's place, draw nothing.
    for rect in [CGRect.zero, CGRect(x: 0, y: 0, width: 0, height: 40), CGRect(x: 0, y: 0, width: 100, height: 0), CGRect(x: 0, y: 20, width: 100, height: 40)] {
        check(box(plain, rect).columns == nil, "nothing is drawn for the rectangle \(rect)")
    }
    // Three letters at the left end 25 points across: a rectangle that starts past them draws nothing.
    let short = field("abc")
    let shortFull = box(short, whole)
    check(shortFull.columns.map { abs($0.lowerBound - 21) <= 1 && abs($0.upperBound - 43) <= 1 } ?? false, "three letters at the left: \(String(describing: shortFull.columns))")
    check(same(box(short, CGRect(x: 10, y: 5, width: 80, height: 30)), shortFull), "three letters are drawn for a rectangle that touches them")
    check(box(short, CGRect(x: 30, y: 0, width: 100, height: 40)).columns == nil, "and not for one that starts past them")
    // Three letters at the right start 74 points across.
    let right = field("abc", alignment: .right)
    let rightFull = box(right, whole)
    check(rightFull.columns.map { abs($0.lowerBound - 95) <= 1 && abs($0.upperBound - 118) <= 1 } ?? false, "three letters at the right: \(String(describing: rightFull.columns))")
    check(same(box(right, CGRect(x: 30, y: 0, width: 100, height: 40)), rightFull), "letters at the right are drawn for a rectangle over the right half")
    check(box(right, CGRect(x: 0, y: 0, width: 50, height: 40)).columns == nil, "and not for one over the left half")

    // A rounded border leaves a text rectangle of 86 by 36 points at 7 and 2. The line still starts at the origin, is
    // cut for 86 points to nine letters and the ellipsis, and is centered in 36 points: two points higher.
    let rounded = field(alphabet, border: .roundedRect)
    check(rounded.textRect(forBounds: rounded.bounds) == CGRect(x: 7, y: 2, width: 86, height: 36), "the text rectangle of a rounded field: \(rounded.textRect(forBounds: rounded.bounds))")
    let roundedFull = box(rounded, rounded.textRect(forBounds: rounded.bounds))
    check(roundedFull.columns.map { abs($0.lowerBound - 21) <= 1 && abs($0.upperBound - 103) <= 1 } ?? false, "the line of a rounded field starts at the origin and is cut for its text rectangle: \(String(describing: roundedFull.columns))")
    check(roundedFull.rows.flatMap { rows in full.rows.map { $0.lowerBound - rows.lowerBound == 2 } } ?? false, "and is centered in the text rectangle's height: \(String(describing: roundedFull.rows)) \(String(describing: full.rows))")
    check(same(box(rounded, whole), roundedFull), "whatever rectangle it is given")
}

// A field keeps its text on one line: a line break in text it is given becomes a space.
@MainActor private func runLineBreakTextTests() {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 40))
    for (given, kept) in [("abc\ndef", "abc def"), ("abc\rdef", "abc def"), ("abc\r\ndef", "abc def"), ("abc\n", "abc "), ("\nabc", " abc"), ("a\n\nb", "a  b"),
                          ("abc\u{2028}def", "abc\u{2028}def"), ("abc\u{2029}def", "abc\u{2029}def"), ("ab\tcd", "ab\tcd")] {
        field.text = given
        check(field.text == kept, "the text \(given.debugDescription) is kept as \(kept.debugDescription): \((field.text ?? "nil").debugDescription)")
        field.attributedText = styled(given)
        check(field.text == kept && field.attributedText?.string == kept, "and so is attributed text: \((field.text ?? "nil").debugDescription)")
    }
    // The line is drawn as the one with the space is.
    let got = fieldInk(styled("abc\ndef"), width: 100, height: 40)
    check(got == labelInk(styled("abc def"), width: 100), "a line feed is drawn as a space: ink to \(last(got))")
    let cut = fieldInk(styled("abcdefgh\nijklmnopqrstuvwxyz"), width: 100, height: 40)
    check(cut == labelInk(styled("abcdefgh i\u{2026}"), width: 100), "and the line is cut as one line: ink to \(last(cut))")
}

// The line is centered as one of the height of its first character's font, and its baseline is the ascent of the
// whole line below that place's top.
@MainActor private func runTallLetterTests() {
    func rows(_ text: NSAttributedString, font: UIFont? = nil) -> ClosedRange<Int>? {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 300, height: 80))
        if let font { field.font = font }
        field.attributedText = text
        field.layoutIfNeeded()
        return inkRows(pixels(CGSize(width: 300, height: 120)) { field.drawText(in: field.textRect(forBounds: field.bounds)) }, width: 300)
    }
    // Letters of 28 points in a field whose font is the system font at 17 are where a field of their own font has them.
    let tall = rows(styled("bbbb", font: large))
    check(tall != nil && tall == rows(styled("bbbb", font: large), font: large), "letters taller than the field's font are centered by their own: \(String(describing: tall))")
    check(tall.map { abs($0.lowerBound - 28) <= 1 && abs($0.upperBound - 49) <= 1 } ?? false, "28-point letters in a field 80 points high: \(String(describing: tall))")
    let small = rows(styled("bbbb"))
    check(small != nil && small == rows(styled("bbbb"), font: large), "letters smaller than the field's font too: \(String(describing: small))")
    // A small first letter: the place is that of a small line, and the large letters stand 8.5 points lower.
    let smallFirst = rows(joined(styled("b"), styled("bbb", font: large)))
    check(smallFirst.flatMap { mixed in tall.map { (8...9).contains(mixed.lowerBound - $0.lowerBound) } } ?? false, "large letters after a small one stand lower: \(String(describing: smallFirst))")
    // A large first letter: the line is where the large letters alone are, whatever follows.
    check(rows(joined(styled("b", font: large), styled("bbb"))) == tall, "small letters after a large one leave it where it was")
    check(rows(joined(styled("b", font: large), styled("b"), styled("bb", font: large))) == tall, "also between large ones")
}

// A field that adjusts its font size takes the largest size at which its text and 13 points fit the text rectangle.
@MainActor private func runFontShrinkingTests() {
    let letters = String(repeating: "h", count: 18)
    func field(_ width: CGFloat, minimum: CGFloat = 0, size: CGFloat = 14, border: UITextField.BorderStyle = .none, attributed: NSAttributedString? = nil,
               secure: Bool = false) -> UITextField {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: width, height: 30))
        field.isSecureTextEntry = secure
        field.adjustsFontSizeToFitWidth = true
        field.minimumFontSize = minimum
        field.font = UIFont(name: "Menlo-Regular", size: size) ?? .monospacedSystemFont(ofSize: size, weight: .regular)
        field.borderStyle = border
        if let attributed { field.attributedText = attributed } else { field.text = letters }
        field.layoutIfNeeded()
        return field
    }
    func size(_ field: UITextField) -> CGFloat { field.font?.pointSize ?? 0 }
    check(UITextField().minimumFontSize == 14 && UITextField().adjustsFontSizeToFitWidth == false, "a new field does not shrink its font, and would to no less than 14 points")

    // Eighteen letters at 14 points are 151.72 points wide: taken up to 152, they need 165.
    check(size(field(165)) == 14, "the font stays where the text and 13 points fit: \(size(field(165)))")
    check(size(field(164.5)) == 13, "and is a point smaller where they do not: \(size(field(164.5)))")
    check(size(field(154)) == 13 && size(field(153.5)) == 12, "13 points need 154 points of room: \(size(field(154))) \(size(field(153.5)))")
    check(size(field(100)) == 8 && size(field(60)) == 4, "the sizes are whole points apart: \(size(field(100))) \(size(field(60)))")
    // The shrunk font is the field's font and that of its attributed text, and the line is drawn in it.
    let shrunk = field(160)
    check(shrunk.font?.fontName == font.fontName, "the shrunk font is the same face: \(shrunk.font?.fontName ?? "nil")")
    check((shrunk.attributedText?.attribute(.font, at: 0, effectiveRange: nil) as? UIFont)?.pointSize == 13, "the attributed text carries the shrunk font")
    check(shrunk.text == letters, "the text stays")
    let drawn = inkColumns(pixels(shrunk.bounds.size) { shrunk.drawText(in: shrunk.textRect(forBounds: shrunk.bounds)) }, width: 160)
    check(drawn.map { $0.lowerBound <= 2 && abs($0.upperBound - 139) <= 2 } ?? false, "eighteen letters at 13 points are drawn whole: \(String(describing: drawn))")
    // A wider field, or one that no longer adjusts, has its font back.
    shrunk.frame = CGRect(x: 0, y: 0, width: 200, height: 30)
    shrunk.layoutIfNeeded()
    check(size(shrunk) == 14, "a field made wide enough has its font back: \(size(shrunk))")
    shrunk.frame = CGRect(x: 0, y: 0, width: 120, height: 30)
    shrunk.layoutIfNeeded()
    check(size(shrunk) == 9, "and shrinks again when it is made narrow: \(size(shrunk))")
    shrunk.text = "hh"
    shrunk.layoutIfNeeded()
    check(size(shrunk) == 14, "shorter text that fits has the font back: \(size(shrunk))")
    shrunk.text = letters
    shrunk.font = UIFont(name: "Menlo-Regular", size: 20)
    check(size(shrunk) == 20, "a new font is the field's until it is laid out: \(size(shrunk))")
    shrunk.layoutIfNeeded()
    check(size(shrunk) == 9, "and is shrunk from its own size then: \(size(shrunk))")
    // A field that stops adjusting keeps the shrunk font as its own, until it is given one.
    shrunk.adjustsFontSizeToFitWidth = false
    shrunk.layoutIfNeeded()
    check(size(shrunk) == 9, "a field that no longer adjusts keeps the shrunk font: \(size(shrunk))")
    shrunk.text = "hhhh"
    shrunk.layoutIfNeeded()
    check(size(shrunk) == 9 && (shrunk.attributedText?.attribute(.font, at: 0, effectiveRange: nil) as? UIFont)?.pointSize == 9, "also for text set later: \(size(shrunk))")
    shrunk.font = font
    shrunk.layoutIfNeeded()
    check(size(shrunk) == 14, "and has the font it is given then: \(size(shrunk))")

    // The minimum: the font goes no lower, also where the text does not fit at it. A minimum of zero that nothing
    // fits, and a minimum above the font's size, leave the font alone.
    check(size(field(100, minimum: 7)) == 8 && size(field(60, minimum: 7)) == 7 && size(field(30, minimum: 7)) == 7, "the font shrinks to its minimum and no further: \(size(field(60, minimum: 7)))")
    check(size(field(80, minimum: 7.5)) == 7.5, "a minimum between whole steps is taken after them: \(size(field(80, minimum: 7.5)))")
    check(size(field(10)) == 14, "with a minimum of zero and no size that fits the font stays: \(size(field(10)))")
    check(size(field(60, minimum: 20)) == 14, "a minimum above the font's size leaves it alone: \(size(field(60, minimum: 20)))")
    check(size(field(160, size: 14.5)) == 13.5, "the steps start from the font's own size: \(size(field(160, size: 14.5)))")
    // A field goes on from the size its font is at, not from the font it was given. Each step changes the minimum,
    // the width or the text and lays the field out again.
    func after(_ field: UITextField, minimum: CGFloat? = nil, width: CGFloat? = nil, text: String? = nil) -> CGFloat {
        if let minimum { field.minimumFontSize = minimum }
        if let width { field.frame = CGRect(x: 0, y: 0, width: width, height: 30) }
        if let text { field.text = text }
        field.setNeedsLayout()
        field.layoutIfNeeded()
        return size(field)
    }
    // Too wide, with the minimum raised above the 8 points the font is at: the font stays.
    var refit = field(100, minimum: 7)
    var sizes = [after(refit, minimum: 10, width: 90), after(refit, width: 120), after(refit, width: 300), after(refit, width: 100)]
    check(sizes == [8, 10, 14, 10], "a minimum raised above the shrunk size leaves it in a narrower field, and counts again once the font has grown: \(sizes)")
    sizes = [after(field(100, minimum: 7), minimum: 10, width: 99), after(field(100, minimum: 7), minimum: 9, width: 90), after(field(100, minimum: 7), minimum: 20, width: 90)]
    check(sizes == [8, 8, 8], "whatever the minimum above it: \(sizes)")
    check(after(field(100, minimum: 7), minimum: 10, text: letters + "h") == 8, "and under longer text: \(after(field(100, minimum: 7), minimum: 10, text: letters + "h"))")
    sizes = [after(field(100, minimum: 7), minimum: 8, width: 90), after(field(100, minimum: 7), minimum: 7.5, width: 90), after(field(100, minimum: 7), width: 90)]
    check(sizes == [8, 7.5, 7], "a minimum at or below it is gone down to: \(sizes)")
    // A minimum of zero: down by whole points to the first size that fits, and no change where none does.
    sizes = [after(field(100, minimum: 7), minimum: 0, width: 90), after(field(100, minimum: 7), minimum: 0, width: 36), after(field(100, minimum: 7), minimum: 0, width: 24),
             after(field(100, minimum: 7), minimum: 0, width: 23), after(field(100, minimum: 7), minimum: 0, width: 20)]
    check(sizes == [7, 2, 1, 8, 8], "with a minimum of zero the shrunk font goes down while a size fits and stays when none does: \(sizes)")
    check(size(field(36)) == 2 && size(field(24)) == 1 && size(field(20)) == 14, "as the given font does: \(size(field(36))) \(size(field(24))) \(size(field(20)))")
    // A line exactly as wide as the room stays as it is; one narrower grows, to no less than the minimum.
    sizes = [after(field(100, minimum: 7), minimum: 10), after(field(105, minimum: 7), minimum: 10), after(field(105, minimum: 7), minimum: 10, width: 100),
             after(field(105, minimum: 7), minimum: 10, width: 100.5)]
    check(sizes == [8, 10, 8, 10], "eighteen letters at 8 points with their margin fill 100 points: the minimum is taken in a wider field only: \(sizes)")
    refit = field(105, minimum: 7)
    sizes = [after(refit, minimum: 12), after(refit, width: 150), after(refit, width: 160), after(refit, width: 170), after(refit, minimum: 7, width: 105)]
    check(sizes == [12, 12, 13, 14, 8], "from the minimum the font grows by whole points while the line fits, and shrinks from where it is: \(sizes)")
    sizes = [after(field(100, minimum: 7), minimum: 0, width: 110), after(field(100, minimum: 7), minimum: 0, width: 115), after(field(100, minimum: 7), minimum: 8, width: 115)]
    check(sizes == [8, 9, 9], "a shrunk font grows a point where the next size fits: \(sizes)")
    sizes = [after(field(100, minimum: 7), minimum: 10, text: String(letters.dropLast())), after(field(100, minimum: 7), minimum: 10, text: String(letters.dropLast(6))),
             after(field(100, minimum: 7), minimum: 10, text: String(letters.dropLast(8)))]
    check(sizes == [10, 12, 14], "shorter text lets it grow too: \(sizes)")
    // A minimum above the given font's size is taken by a shrunk font with room to grow, and is the font's size from
    // then on; a font that was never shrunk is left alone.
    refit = field(100, minimum: 7)
    sizes = [after(refit, minimum: 20, width: 110), after(refit, width: 300), after(refit, minimum: 25), after(refit, width: 100), after(refit, minimum: 7), after(refit, width: 300)]
    check(sizes == [20, 20, 20, 20, 8, 14], "a minimum of 20 is taken over a given size of 14 and kept until the line is too wide for it: \(sizes)")
    check(after(field(100, minimum: 7), minimum: 20, width: 300) == 20, "also where the given size would fit: \(after(field(100, minimum: 7), minimum: 20, width: 300))")
    check(size(field(100, minimum: 20)) == 14 && after(field(100, minimum: 20), text: "hhh") == 14, "a font never shrunk does not take it")
    // The steps up are whole points from the size the font is at, and the last one ends at the given size.
    refit = field(100, minimum: 7, size: 14.5)
    sizes = [size(refit), after(refit, width: 95), after(refit, width: 90), after(refit, width: 112), after(refit, width: 168), after(refit, width: 172)]
    check(sizes == [7.5, 7.5, 7, 9, 14, 14.5], "from 14.5 points down to 7.5 and 7, and up from 7 to 9, 14 and 14.5: \(sizes)")
    // A field that adjusts again grows from the font it kept.
    refit = field(100, minimum: 7)
    refit.adjustsFontSizeToFitWidth = false
    sizes = [after(refit, width: 300)]
    refit.adjustsFontSizeToFitWidth = true
    sizes.append(after(refit))
    check(sizes == [8, 14], "a field that adjusts again has its font back where it fits: \(sizes)")
    // A secure field measures the discs it draws: eighteen at 14 points are 160.95 points wide, at 8 points 97.88
    // and at 7 points 85.89, where the letters are 151.72, 86.70 and 75.86.
    sizes = [size(field(174, secure: true)), size(field(173.5, secure: true)), size(field(111, minimum: 7, secure: true)), size(field(110.5, minimum: 7, secure: true)),
             size(field(100, minimum: 7, secure: true)), size(field(99, minimum: 7, secure: true)), size(field(98.5, minimum: 5, secure: true))]
    check(sizes == [14, 13, 8, 7, 7, 7, 6], "a secure field shrinks its font for its discs: \(sizes)")
    refit = field(100, minimum: 7)
    sizes = [size(refit)]
    refit.isSecureTextEntry = true
    sizes.append(after(refit))
    refit.isSecureTextEntry = false
    sizes.append(after(refit))
    check(sizes == [8, 7, 8], "and again when it becomes secure or stops being so: \(sizes)")
    // The room is the text rectangle's: a rounded border takes 14 points of it.
    check(size(field(179, border: .roundedRect)) == 14 && size(field(178.5, border: .roundedRect)) == 13, "a rounded field needs 14 points more: \(size(field(179, border: .roundedRect))) \(size(field(178.5, border: .roundedRect)))")
    // Text with attributes: its width is not taken up to a whole point, and fonts of its own stay while it fits.
    check(size(field(165, attributed: styled(letters))) == 14 && size(field(164.5, attributed: styled(letters))) == 13, "attributed text at 14 points needs 164.72 points")
    check(size(field(154, attributed: styled(letters))) == 13 && size(field(153.5, attributed: styled(letters))) == 12, "and 153.88 at 13: \(size(field(153.5, attributed: styled(letters))))")
    func fontSizes(_ field: UITextField) -> [CGFloat] {
        var sizes: [CGFloat] = []
        field.attributedText?.enumerateAttribute(.font, in: NSRange(location: 0, length: field.attributedText?.length ?? 0)) { value, _, _ in sizes.append((value as? UIFont)?.pointSize ?? 0) }
        return sizes
    }
    check(fontSizes(field(316.5, attributed: styled(letters, font: large))) == [28], "attributed text in a larger font keeps it while it fits: \(fontSizes(field(316.5, attributed: styled(letters, font: large))))")
    check(fontSizes(field(316, attributed: styled(letters, font: large))) == [14], "and is set in the field's font when it does not: \(fontSizes(field(316, attributed: styled(letters, font: large))))")
    check(fontSizes(field(160, attributed: styled(letters, font: large))) == [13], "at the size that fits: \(fontSizes(field(160, attributed: styled(letters, font: large))))")
}
