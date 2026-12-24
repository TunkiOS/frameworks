import CoreGraphics
import Foundation
import UIKit

// Where string drawing puts a naturally aligned line, with and without the option that resolves the
// alignment from the base writing direction. Every expectation was recorded from the system's UIKit on
// Mac Catalyst 27.0 by drawing into a gray bitmap and reading the columns that hold ink, and this file
// passes against it as well as ours. The program's own layout direction is left to right.

/// The columns that hold ink after drawing into a bitmap 400 points wide, moved left by `shift`; `rows`
/// keeps the drawing to a band of rows.
private func inkColumns(shift: CGFloat = 0, rows: ClosedRange<Int>? = nil, _ draw: () -> Void) -> ClosedRange<Int>? {
    let width = 400, height = 60
    var pixels = [UInt8](repeating: 255, count: width * height)
    return pixels.withUnsafeMutableBytes { buffer -> ClosedRange<Int>? in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return nil }
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        if let rows { context.clip(to: CGRect(x: 0, y: rows.lowerBound, width: width, height: rows.count)) }
        context.translateBy(x: -shift, y: 0)
        UIGraphicsPushContext(context)
        draw()
        UIGraphicsPopContext()
        let bytes = buffer.bindMemory(to: UInt8.self)
        var first = width, last = -1
        for y in 0..<height {
            for x in 0..<width where bytes[y * width + x] < 128 {
                first = min(first, x)
                last = max(last, x)
            }
        }
        return last < 0 ? nil : first...last
    }
}

private let hebrew = "\u{5D0}\u{5D1}\u{5D2}"
private let lineFragments = NSStringDrawingOptions.usesLineFragmentOrigin
/// The resolving option by its number: its name needs iOS 26, and these tests are built for iOS 18.
private let resolving = NSStringDrawingOptions(rawValue: 1 << 9)

private func attributes(_ alignment: NSTextAlignment? = nil, _ direction: NSWritingDirection = .natural) -> [NSAttributedString.Key: Any] {
    var made: [NSAttributedString.Key: Any] = [.font: UIFont(name: "Helvetica", size: 12) ?? UIFont.systemFont(ofSize: 12)]
    if let alignment {
        let style = NSMutableParagraphStyle()
        style.alignment = alignment
        style.baseWritingDirection = direction
        made[.paragraphStyle] = style
    }
    return made
}

/// The ink of text drawn in a rectangle 200 points wide at the left of the bitmap.
private func drawn(_ text: String, _ attributes: [NSAttributedString.Key: Any], _ options: NSStringDrawingOptions) -> ClosedRange<Int>? {
    inkColumns { (text as NSString).draw(with: CGRect(x: 0, y: 5, width: 200, height: 50), options: options, attributes: attributes, context: nil) }
}

private func isAtLeft(_ ink: ClosedRange<Int>?) -> Bool { ink.map { $0.lowerBound <= 3 && $0.upperBound < 100 } ?? false }
private func isAtRight(_ ink: ClosedRange<Int>?) -> Bool { ink.map { $0.upperBound >= 196 && $0.upperBound <= 200 && $0.lowerBound > 100 } ?? false }

func runNaturalAlignmentDrawingTests() {
    if #available(iOS 26.0, *) {
        check(NSStringDrawingOptions.optionsResolvesNaturalAlignmentWithBaseWritingDirection == resolving, "the option's number")
    }

    // Without the option a natural alignment is at the left whatever the text.
    for text in ["abc", hebrew, "\(hebrew) abc"] {
        check(isAtLeft(drawn(text, attributes(), lineFragments)), "no option, no style: \(text)")
        check(isAtLeft(drawn(text, attributes(.natural, .rightToLeft), lineFragments)), "no option, right to left: \(text)")
        check(isAtLeft(inkColumns { (text as NSString).draw(in: CGRect(x: 0, y: 5, width: 200, height: 50), withAttributes: attributes()) }), "draw(in:): \(text)")
    }

    // With it, the paragraph style's direction decides.
    let both: NSStringDrawingOptions = [lineFragments, resolving]
    check(isAtRight(drawn("abc", attributes(.natural, .rightToLeft), both)), "right to left by style")
    check(isAtLeft(drawn(hebrew, attributes(.natural, .leftToRight), both)), "left to right by style")
    check(isAtRight(drawn("abc", attributes(.justified, .rightToLeft), both)), "a justified paragraph's last line follows the direction")
    check(isAtLeft(drawn("abc", attributes(.left, .rightToLeft), both)), "a left alignment stays")
    check(inkColumns { ("abc" as NSString).draw(with: CGRect(x: 0, y: 5, width: 200, height: 50), options: both, attributes: attributes(.center, .rightToLeft), context: nil) }
        .map { $0.lowerBound > 80 && $0.upperBound < 120 } == true, "a centered alignment stays")
    check(isAtRight(inkColumns { NSAttributedString(string: "abc", attributes: attributes(.natural, .rightToLeft))
        .draw(with: CGRect(x: 0, y: 5, width: 200, height: 50), options: both, context: nil) }), "attributed strings resolve too")

    // A style that leaves the direction open takes it from the first strong character outside an isolate.
    let rightToLeft = [hebrew, "\(hebrew) abc", "123 \(hebrew)", "(\(hebrew))", "\u{200F}abc", "\u{61C}abc", "\u{645}\u{631}\u{62D}",
                       "\u{780}\u{781}", "\u{7C1}", "\u{FB2A}", "\u{1E900}\u{1E901}", "\u{2066}abc\u{2069} \(hebrew)"]
    for text in rightToLeft {
        check(isAtRight(drawn(text, attributes(), both)), "runs right to left: \(text.unicodeScalars.map { String($0.value, radix: 16) })")
        check(isAtRight(drawn(text, attributes(.natural), both)), "runs right to left with a style: \(text.unicodeScalars.map { String($0.value, radix: 16) })")
    }
    let leftToRight = ["abc", "abc \(hebrew)", "123", "!!!", "\u{661}\u{662}\u{663}", "\u{200E}\(hebrew)", "\u{5B0}abc", "\u{202B}abc",
                       "\u{2067}abc\u{2069}", "\u{2067}\(hebrew)\u{2069} abc"]
    for text in leftToRight {
        check(isAtLeft(drawn(text, attributes(), both)), "runs left to right: \(text.unicodeScalars.map { String($0.value, radix: 16) })")
    }
    // Strong is what the Unicode Character Database classes L, R and AL, whatever kind of character it is:
    // digits, punctuation and symbols of left-to-right scripts run left to right, the digits of a
    // right-to-left script and an Arabic sign of class AL run right to left, and modifier letters and
    // Greek acrophonic numbers decide nothing. A code point with no character has its block's default
    // class: U+0378 runs left to right, U+05FF right to left, and U+20C5 decides nothing.
    let strongLeft = ["\u{966}\u{967}", "\u{9E6}", "\u{E51}", "\u{964}", "\u{3200}", "\u{1369}", "\u{55A}", "\u{378}"]
    for first in strongLeft {
        check(isAtLeft(drawn("\(first) \(hebrew)", attributes(), both)), "left to right before Hebrew: \(first.unicodeScalars.map { String($0.value, radix: 16) })")
    }
    for first in ["\u{10A40}", "\u{608}", "\u{5FF}"] {
        check(isAtRight(drawn("\(first) abc", attributes(), both)), "right to left before Latin: \(first.unicodeScalars.map { String($0.value, radix: 16) })")
    }
    for first in ["\u{2B9}\u{2B9}", "\u{2C6}", "\u{10140}", "\u{20C5}"] {
        let name = first.unicodeScalars.map { String($0.value, radix: 16) }
        check(isAtRight(drawn("\(first) \(hebrew)", attributes(), both)), "decides nothing before Hebrew: \(name)")
        check(isAtLeft(drawn("\(first) abc", attributes(), both)), "decides nothing before Latin: \(name)")
    }
    check(isAtRight(drawn(hebrew, attributes(.justified), both)), "a justified paragraph with an open direction")
    // Spaces before the first letter sit at the right of a right-to-left line, so the ink ends short of the edge.
    check(drawn("  \(hebrew)", attributes(), both).map { $0.lowerBound > 150 } == true, "spaces first")

    // Each paragraph has its own direction; a line separator does not start a paragraph.
    for text in ["abc\n\(hebrew)", "\(hebrew)\nabc", "\(hebrew)\r\nabc", "\(hebrew)\u{2029}abc"] {
        let ink = drawn(text, attributes(), both)
        check(ink.map { $0.lowerBound <= 3 && $0.upperBound >= 196 } == true, "two paragraphs, two directions: \(String(describing: ink))")
    }
    check(isAtRight(drawn("\(hebrew)\u{2028}abc", attributes(), both)), "a line separator keeps the paragraph")
    check(isAtRight(drawn("\n\(hebrew)", attributes(), both)), "an empty paragraph first")

    // Wrapped lines: natural ones all go to the right; a justified paragraph's last line does.
    let words = (0..<6).map { index in String((0..<3).compactMap { Unicode.Scalar(0x5D0 + index * 3 + $0) }.map(Character.init)) }.joined(separator: " ")
    let narrow = CGRect(x: 50, y: 5, width: 60, height: 50)
    func lastRow(_ alignment: NSTextAlignment, _ options: NSStringDrawingOptions) -> ClosedRange<Int>? {
        inkColumns(rows: 33...46) { (words as NSString).draw(with: narrow, options: options, attributes: attributes(alignment), context: nil) }
    }
    func firstRow(_ alignment: NSTextAlignment, _ options: NSStringDrawingOptions) -> ClosedRange<Int>? {
        inkColumns(rows: 5...18) { (words as NSString).draw(with: narrow, options: options, attributes: attributes(alignment), context: nil) }
    }
    check(firstRow(.natural, lineFragments).map { $0.lowerBound <= 52 && $0.upperBound < 100 } == true, "wrapped, no option: the first line is at the left")
    check(firstRow(.natural, both).map { $0.upperBound >= 106 && $0.lowerBound > 60 } == true, "wrapped: the first line is at the right")
    check(lastRow(.natural, both).map { $0.upperBound >= 106 && $0.lowerBound > 60 } == true, "wrapped: the last line is at the right")
    check(firstRow(.justified, both).map { $0.lowerBound <= 52 && $0.upperBound >= 106 } == true, "justified: the first line fills the width")
    check(lastRow(.justified, lineFragments).map { $0.lowerBound <= 52 && $0.upperBound < 100 } == true, "justified, no option: the last line is at the left")
    check(lastRow(.justified, both).map { $0.upperBound >= 106 && $0.lowerBound > 60 } == true, "justified: the last line is at the right")

    // Without the line fragment origin option the one line is aligned in the rectangle's width, and
    // the option resolves a natural alignment there too; a rectangle without a width aligns nothing.
    func single(_ alignment: NSTextAlignment, _ direction: NSWritingDirection, width: CGFloat, _ options: NSStringDrawingOptions) -> ClosedRange<Int>? {
        inkColumns { ("abc" as NSString).draw(with: CGRect(x: 50, y: 20, width: width, height: 50), options: options, attributes: attributes(alignment, direction), context: nil) }
    }
    func starts(_ ink: ClosedRange<Int>?, near column: Int) -> Bool { ink.map { abs($0.lowerBound - column) <= 2 } ?? false }
    check(starts(single(.left, .natural, width: 200, []), near: 51), "one line, left")
    check(starts(single(.right, .natural, width: 200, []), near: 231), "one line, right")
    check(starts(single(.center, .natural, width: 200, []), near: 141), "one line, centered")
    check(starts(single(.right, .natural, width: 0, []), near: 51), "one line, right, no width")
    check(starts(single(.natural, .rightToLeft, width: 200, []), near: 51), "one line, natural, no option")
    check(starts(single(.natural, .rightToLeft, width: 200, resolving), near: 231), "one line, natural, resolved")
    check(starts(single(.justified, .rightToLeft, width: 200, resolving), near: 231), "one line, justified, resolved")
    check(starts(single(.natural, .rightToLeft, width: 0, resolving), near: 51), "one line, resolved, no width")
    check(starts(inkColumns { ("abc" as NSString).draw(at: CGPoint(x: 50, y: 5), withAttributes: attributes(.right)) }, near: 51), "draw(at:) aligns nothing")

    // A rectangle of ten million points or more no longer resolves the alignment; a right alignment
    // still goes to its right edge.
    func wide(_ alignment: NSTextAlignment, _ direction: NSWritingDirection = .rightToLeft, width: CGFloat, shifted: Bool,
              _ options: NSStringDrawingOptions) -> ClosedRange<Int>? {
        inkColumns(shift: shifted ? width - 300 : 0) {
            ("abc" as NSString).draw(with: CGRect(x: 0, y: 5, width: width, height: 50), options: options, attributes: attributes(alignment, direction), context: nil)
        }
    }
    for options in [both, resolving] {
        check(starts(wide(.natural, width: 9_999_999, shifted: true, options), near: 281), "just under ten million points: at the right")
        check(wide(.natural, width: 9_999_999, shifted: false, options) == nil, "just under ten million points: not at the left")
        check(starts(wide(.natural, width: 10_000_000, shifted: false, options), near: 1), "ten million points: at the left")
        check(wide(.natural, width: 10_000_000, shifted: true, options) == nil, "ten million points: not at the right")
    }
    check(starts(wide(.right, .natural, width: 10_000_000, shifted: true, lineFragments), near: 281), "a right alignment in ten million points")

    // Measuring does not move with the alignment.
    for text in ["abc", hebrew] {
        let size = CGSize(width: 200, height: 50)
        let context = NSStringDrawingContext()
        let plain = (text as NSString).boundingRect(with: size, options: lineFragments, attributes: attributes(), context: nil)
        let resolved = (text as NSString).boundingRect(with: size, options: both, attributes: attributes(), context: context)
        check(plain == resolved && resolved.origin == .zero && resolved.width < 30, "measured the same with the option: \(plain) \(resolved)")
        check(context.totalBounds == resolved, "the context's bounds: \(context.totalBounds)")
        let attributed = NSAttributedString(string: text, attributes: attributes(.natural, .rightToLeft))
        check(attributed.boundingRect(with: size, options: both, context: nil) == attributed.boundingRect(with: size, options: lineFragments, context: nil)
            && attributed.boundingRect(with: size, options: resolving, context: nil) == attributed.boundingRect(with: size, options: [], context: nil),
              "an attributed string measures the same with the option")
    }
}
