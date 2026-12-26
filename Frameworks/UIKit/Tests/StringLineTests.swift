import CoreGraphics
import Foundation
import UIKit

// The lines of string drawing and labels: paragraphs whose line break mode keeps them whole, white space
// that stays on the line before it, labels of one line, and text that runs right to left because its style
// or the user's language says so. What is expected is in `recorded`, written down from the system's UIKit
// on Mac Catalyst 27.0 by the same functions; this file passes against it as well as ours.

private let font = UIFont(name: "Menlo-Regular", size: 10) ?? UIFont.systemFont(ofSize: 10)
private let hebrew = "\u{5D0}\u{5D1}\u{5D2}"
/// The argument that has the test program run only the tests of text that is turned right to left.
let turnedDirectionArgument = "--turned-writing-direction"

private func attributes(_ change: (NSMutableParagraphStyle) -> Void = { _ in }) -> [NSAttributedString.Key: Any] {
    let style = NSMutableParagraphStyle()
    change(style)
    return [.font: font, .paragraphStyle: style]
}

/// The bands of rows with ink and the first and last columns with ink in each, in half points.
private func ink(_ draw: () -> Void) -> String {
    let width = 480, height = 200
    var pixels = [UInt8](repeating: 255, count: width * height)
    pixels.withUnsafeMutableBytes { buffer in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 2, y: -2)
        UIGraphicsPushContext(context)
        draw()
        UIGraphicsPopContext()
    }
    var made: [String] = [], first = width, last = -1
    for y in 0...height {
        let columns = y < height ? (0..<width).filter { pixels[y * width + $0] < 150 } : []
        if let left = columns.first, let right = columns.last {
            (first, last) = (min(first, left), max(last, right + 1))
        } else if last >= 0 {
            made.append("\(Double(first) / 2) to \(Double(last) / 2)")
            (first, last) = (width, -1)
        }
    }
    return made.joined(separator: " | ")
}

private func measured(_ text: String, _ attributes: [NSAttributedString.Key: Any], width: CGFloat) -> String {
    let size = (text as NSString).boundingRect(with: CGSize(width: width, height: 1000), options: .usesLineFragmentOrigin, attributes: attributes, context: nil).size
    return "\((size.width * 100).rounded() / 100) by \((size.height * 100).rounded() / 100)"
}

private func drawn(_ text: String, _ attributes: [NSAttributedString.Key: Any], width: CGFloat) -> String {
    ink { (text as NSString).draw(with: CGRect(x: 10, y: 0, width: width, height: 100), options: .usesLineFragmentOrigin, attributes: attributes, context: nil) }
}

private func compare(_ name: String, _ got: String, _ recorded: [String: String]) {
    guard let expected = recorded[name] else { return check(false, "nothing is recorded for \(name)") }
    let (one, other) = (got.split(whereSeparator: \.isWhitespace), expected.split(whereSeparator: \.isWhitespace))
    let near = one.count == other.count && zip(one, other).allSatisfy { pair in
        if let left = Double(pair.0), let right = Double(pair.1) { return abs(left - right) <= 0.5 }
        return pair.0 == pair.1
    }
    check(near, "\(name) is\n\(expected)\nand not\n\(got)")
}

private let alignments: [(String, NSTextAlignment)] = [("left", .left), ("center", .center), ("right", .right), ("natural", .natural)]

@MainActor func runStringLineTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: lines of drawn strings, without Menlo") }
    let long = "aaaa bbbb cccc dddd\nbb"
    for (name, mode) in [("clipped", NSLineBreakMode.byClipping), ("cut at the end", .byTruncatingTail), ("cut at the start", .byTruncatingHead)] {
        for (side, alignment) in alignments.dropLast() {
            let given = attributes { ($0.lineBreakMode, $0.alignment, $0.allowsDefaultTighteningForTruncation) = (mode, alignment, false) }
            compare("\(name), \(side), drawn", drawn(long, given, width: 70), recorded)
            if alignment == .left { compare("\(name), measured", measured(long, given, width: 70), recorded) }
        }
    }
    for (side, alignment) in alignments.dropLast() {
        compare("one line clipped, \(side), drawn", drawn("..aaaa cccc bbbb...", attributes { ($0.lineBreakMode, $0.alignment) = (.byClipping, alignment) }, width: 70), recorded)
    }
    compare("one line clipped, indented, drawn", drawn("aaaaaaaaaaaaaaa", attributes { ($0.lineBreakMode, $0.firstLineHeadIndent, $0.tailIndent) = (.byClipping, 20, -10) }, width: 70), recorded)
    compare("one line clipped, right to left, drawn", drawn("aaaaaaaaaaaaaaa...", attributes { ($0.lineBreakMode, $0.baseWritingDirection) = (.byClipping, .rightToLeft) }, width: 70), recorded)
    for text in ["aaaa bbbb \u{200B}cccc", "aaaa bbbb \u{200B}", "aaaa bbbb \u{200B}  cccc", "aaaa bbbb\u{200B}cccc", "aaaa\u{B}   bbbb bbbb", "aaaa bb \u{B} cccc"] {
        let name = text.unicodeScalars.map { $0.escaped(asASCII: true) }.joined()
        compare("wrapped \(name), measured", measured(text, attributes(), width: 60), recorded)
        compare("wrapped \(name), drawn", drawn(text, attributes(), width: 60), recorded)
    }
    let label = UILabel(frame: CGRect(x: 0, y: 0, width: 70, height: 20))
    label.font = font
    for (name, mode) in [("words", NSLineBreakMode.byWordWrapping), ("characters", .byCharWrapping), ("clipped", .byClipping)] {
        for (side, alignment) in alignments.dropLast() {
            (label.lineBreakMode, label.textAlignment, label.text) = (mode, alignment, "aaaa bbbb cccc dddd")
            compare("label by \(name), \(side)", ink { label.drawText(in: label.bounds) }, recorded)
        }
        (label.textAlignment, label.text) = (.left, long)
        compare("label by \(name) with a line break", ink { label.drawText(in: label.bounds) }, recorded)
    }
}

/// The places of text that runs either way, as this process has the user's direction.
@MainActor private func compareDirections(_ process: String) {
    for (name, direction) in [("natural", NSWritingDirection.natural), ("left to right", .leftToRight), ("right to left", .rightToLeft)] {
        for (side, alignment) in alignments {
            let given = attributes { ($0.baseWritingDirection, $0.alignment) = (direction, alignment) }
            compare("\(process), \(name), \(side): letters", drawn("aaa.\nbb", given, width: 100), recorded)
            compare("\(process), \(name), \(side): Hebrew", drawn("\(hebrew) aaa.", given, width: 100), recorded)
        }
    }
    let label = UILabel(frame: CGRect(x: 0, y: 0, width: 70, height: 20))
    label.font = font
    label.text = "aaa."
    compare("\(process), label", ink { label.drawText(in: label.bounds) }, recorded)
    label.semanticContentAttribute = .forceRightToLeft
    compare("\(process), label forced right to left", ink { label.drawText(in: label.bounds) }, recorded)
    label.textAlignment = .justified
    compare("\(process), justified label forced right to left", ink { label.drawText(in: label.bounds) }, recorded)
    for (layout, attribute) in [("", UISemanticContentAttribute.unspecified), (" forced right to left", .forceRightToLeft)] {
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: 70, height: 40))
        (label.semanticContentAttribute, label.numberOfLines) = (attribute, 0)
        label.attributedText = NSAttributedString(string: "aaa.", attributes: [.font: font])
        compare("\(process), label\(layout), text without a style", ink { label.drawText(in: label.bounds) }, recorded)
        for (name, direction) in [("natural", NSWritingDirection.natural), ("left to right", .leftToRight), ("right to left", .rightToLeft)] {
            for text in ["aaa.", "\(hebrew) a.", "aaa.\nbb"] {
                label.attributedText = NSAttributedString(string: text, attributes: attributes { $0.baseWritingDirection = direction })
                compare("\(process), label\(layout), \(name): \(text == "aaa." ? "letters" : text.hasPrefix("a") ? "lines" : "Hebrew")", ink { label.drawText(in: label.bounds) }, recorded)
            }
        }
        let mixed = NSMutableAttributedString(string: "aaa.\nbb", attributes: [.font: font])
        mixed.addAttribute(.paragraphStyle, value: NSParagraphStyle.default, range: NSRange(location: 5, length: 2))
        label.attributedText = mixed
        compare("\(process), label\(layout), one line with a style", ink { label.drawText(in: label.bounds) }, recorded)
        let striped = NSMutableAttributedString(string: "aaa.", attributes: attributes { $0.baseWritingDirection = .leftToRight })
        striped.addAttribute(.foregroundColor, value: UIColor.black, range: NSRange(location: 1, length: 1))
        label.attributedText = striped
        compare("\(process), label\(layout), left to right in two colors", ink { label.drawText(in: label.bounds) }, recorded)
    }
    compare("\(process), default direction", "\(NSParagraphStyle.defaultWritingDirection(forLanguage: nil).rawValue)", recorded)
}

@MainActor func runWritingDirectionTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return }
    compareDirections("as it is")
    for (side, alignment) in alignments.dropLast() {
        let given = attributes { ($0.baseWritingDirection, $0.alignment, $0.firstLineHeadIndent, $0.headIndent, $0.tailIndent, $0.lineBreakMode) = (.rightToLeft, alignment, 20, 5, -40, .byCharWrapping) }
        compare("indents from the right, \(side)", drawn("aaaaaaaabbbb", given, width: 100), recorded)
    }
    // The insertion point goes to the side the text is entered from.
    for (name, text, direction) in [("Hebrew", "\(hebrew)\(hebrew)", NSWritingDirection.natural), ("letters turned right to left", "aa.", .rightToLeft)] {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        _ = view.layoutManager
        view.attributedText = NSAttributedString(string: text, attributes: attributes { $0.baseWritingDirection = direction })
        view.layoutIfNeeded()
        let places = (0...text.utf16.count).map { offset in view.position(from: view.beginningOfDocument, offset: offset).map { view.caretRect(for: $0).minX.description } ?? "none" }
        compare("insertion points in \(name)", places.joined(separator: " "), recorded)
    }
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    _ = view.layoutManager
    view.attributedText = NSAttributedString(string: "aa\nbb\ncc", attributes: attributes { ($0.paragraphSpacing, $0.paragraphSpacingBefore, $0.lineSpacing) = (10, 20, 4) })
    view.layoutIfNeeded()
    let heights = [0, 3, 6].map { offset in view.position(from: view.beginningOfDocument, offset: offset).map { view.caretRect(for: $0) }.map { "\($0.minY) \($0.height)" } ?? "none" }
    compare("insertion points in spaced lines", heights.joined(separator: " "), recorded)
    #if targetEnvironment(macCatalyst)
    guard let program = Bundle.main.executablePath else { return check(false, "the program has a path") }
    var argv = [program, turnedDirectionArgument, "-AppleTextDirection", "YES", "-NSForceRightToLeftWritingDirection", "YES"].map { strdup($0) } + [nil]
    defer { argv.forEach { free($0) } }
    var child: pid_t = 0, status: Int32 = -1
    guard posix_spawn(&child, program, nil, nil, &argv, environ) == 0 else { return check(false, "the program runs itself again") }
    waitpid(child, &status, 0)
    check(status == 0, "text is turned right to left with the user's settings: \(status)")
    #endif
}

/// What the program does when it is run with the user's direction turned.
@MainActor func runTurnedWritingDirectionTests() { compareDirections("turned") }

private let recorded = [
    #"turned, natural, left: letters"#: "10.5 to 31.5 | 11.0 to 21.5",
    #"turned, natural, left: Hebrew"#: "12.0 to 57.0",
    #"turned, natural, center: letters"#: "48.5 to 69.5 | 54.5 to 65.5",
    #"turned, natural, center: Hebrew"#: "37.5 to 83.0",
    #"turned, natural, right: letters"#: "86.5 to 107.5 | 98.5 to 109.5",
    #"turned, natural, right: Hebrew"#: "63.5 to 109.0",
    #"turned, natural, natural: letters"#: "86.5 to 107.5 | 98.5 to 109.5",
    #"turned, natural, natural: Hebrew"#: "63.5 to 109.0",
    #"turned, left to right, left: letters"#: "10.5 to 31.5 | 11.0 to 21.5",
    #"turned, left to right, left: Hebrew"#: "11.5 to 55.5",
    #"turned, left to right, center: letters"#: "48.5 to 69.5 | 54.5 to 65.5",
    #"turned, left to right, center: Hebrew"#: "37.0 to 81.5",
    #"turned, left to right, right: letters"#: "86.5 to 107.5 | 98.5 to 109.5",
    #"turned, left to right, right: Hebrew"#: "63.0 to 107.5",
    #"turned, left to right, natural: letters"#: "86.5 to 107.5 | 98.5 to 109.5",
    #"turned, left to right, natural: Hebrew"#: "63.0 to 107.5",
    #"turned, right to left, left: letters"#: "12.0 to 33.5 | 11.0 to 21.5",
    #"turned, right to left, left: Hebrew"#: "12.0 to 57.0",
    #"turned, right to left, center: letters"#: "49.5 to 71.5 | 54.5 to 65.5",
    #"turned, right to left, center: Hebrew"#: "37.5 to 83.0",
    #"turned, right to left, right: letters"#: "87.5 to 109.0 | 98.5 to 109.5",
    #"turned, right to left, right: Hebrew"#: "63.5 to 109.0",
    #"turned, right to left, natural: letters"#: "87.5 to 109.0 | 98.5 to 109.5",
    #"turned, right to left, natural: Hebrew"#: "63.5 to 109.0",
    #"turned, label"#: "46.5 to 67.5",
    #"turned, label forced right to left"#: "46.5 to 67.5",
    #"turned, default direction"#: "1",
    #"clipped, left, drawn"#: "10.5 to 80.0 | 11.0 to 21.5",
    #"clipped, measured"#: "70.0 by 22.0",
    #"clipped, center, drawn"#: "10.0 to 80.0 | 39.5 to 50.5",
    #"clipped, right, drawn"#: "10.0 to 79.0 | 68.5 to 79.5",
    #"cut at the end, left, drawn"#: "10.5 to 69.5 | 11.0 to 21.5",
    #"cut at the end, measured"#: "60.21 by 22.0",
    #"cut at the end, center, drawn"#: "15.5 to 74.5 | 39.5 to 50.5",
    #"cut at the end, right, drawn"#: "20.5 to 79.5 | 68.5 to 79.5",
    #"cut at the start, left, drawn"#: "10.5 to 69.0 | 11.0 to 21.5",
    #"cut at the start, measured"#: "60.21 by 22.0",
    #"cut at the start, center, drawn"#: "15.0 to 74.0 | 39.5 to 50.5",
    #"cut at the start, right, drawn"#: "20.0 to 79.0 | 68.5 to 79.5",
    #"one line clipped, left, drawn"#: "12.0 to 75.5",
    #"one line clipped, center, drawn"#: "12.0 to 75.5",
    #"one line clipped, right, drawn"#: "12.0 to 75.5",
    #"one line clipped, indented, drawn"#: "30.5 to 80.0",
    #"one line clipped, right to left, drawn"#: "12.0 to 80.0",
    #"wrapped aaaa bbbb \u{200B}cccc, measured"#: "60.0 by 22.0",
    #"wrapped aaaa bbbb \u{200B}cccc, drawn"#: "10.5 to 63.5 | 11.0 to 33.5",
    #"wrapped aaaa bbbb \u{200B}, measured"#: "60.0 by 11.0",
    #"wrapped aaaa bbbb \u{200B}, drawn"#: "10.5 to 63.5",
    #"wrapped aaaa bbbb \u{200B}  cccc, measured"#: "60.0 by 22.0",
    #"wrapped aaaa bbbb \u{200B}  cccc, drawn"#: "10.5 to 63.5 | 11.0 to 33.5",
    #"wrapped aaaa bbbb\u{200B}cccc, measured"#: "54.18 by 22.0",
    #"wrapped aaaa bbbb\u{200B}cccc, drawn"#: "10.5 to 63.5 | 11.0 to 33.5",
    #"wrapped aaaa\u{0B}   bbbb bbbb, measured"#: "54.18 by 22.0",
    #"wrapped aaaa\u{0B}   bbbb bbbb, drawn"#: "10.5 to 33.5 | 11.0 to 63.5",
    #"wrapped aaaa bb \u{0B} cccc, measured"#: "54.18 by 22.0",
    #"wrapped aaaa bb \u{0B} cccc, drawn"#: "10.5 to 51.5 | 11.0 to 33.5",
    #"label by words, left"#: "0.5 to 70.0",
    #"label by words, center"#: "0.5 to 70.0",
    #"label by words, right"#: "0.5 to 70.0",
    #"label by words with a line break"#: "0.5 to 53.5",
    #"label by characters, left"#: "0.5 to 65.0",
    #"label by characters, center"#: "2.5 to 67.0",
    #"label by characters, right"#: "4.5 to 69.0",
    #"label by characters with a line break"#: "0.5 to 65.0",
    #"label by clipped, left"#: "0.5 to 70.0",
    #"label by clipped, center"#: "0.5 to 70.0",
    #"label by clipped, right"#: "0.5 to 70.0",
    #"label by clipped with a line break"#: "0.5 to 70.0",
    #"as it is, natural, left: letters"#: "10.5 to 31.5 | 11.0 to 21.5",
    #"as it is, natural, left: Hebrew"#: "12.0 to 57.0",
    #"as it is, natural, center: letters"#: "48.5 to 69.5 | 54.5 to 65.5",
    #"as it is, natural, center: Hebrew"#: "37.5 to 83.0",
    #"as it is, natural, right: letters"#: "86.5 to 107.5 | 98.5 to 109.5",
    #"as it is, natural, right: Hebrew"#: "63.5 to 109.0",
    #"as it is, natural, natural: letters"#: "10.5 to 31.5 | 11.0 to 21.5",
    #"as it is, natural, natural: Hebrew"#: "12.0 to 57.0",
    #"as it is, left to right, left: letters"#: "10.5 to 31.5 | 11.0 to 21.5",
    #"as it is, left to right, left: Hebrew"#: "11.5 to 55.5",
    #"as it is, left to right, center: letters"#: "48.5 to 69.5 | 54.5 to 65.5",
    #"as it is, left to right, center: Hebrew"#: "37.0 to 81.5",
    #"as it is, left to right, right: letters"#: "86.5 to 107.5 | 98.5 to 109.5",
    #"as it is, left to right, right: Hebrew"#: "63.0 to 107.5",
    #"as it is, left to right, natural: letters"#: "10.5 to 31.5 | 11.0 to 21.5",
    #"as it is, left to right, natural: Hebrew"#: "11.5 to 55.5",
    #"as it is, right to left, left: letters"#: "12.0 to 33.5 | 11.0 to 21.5",
    #"as it is, right to left, left: Hebrew"#: "12.0 to 57.0",
    #"as it is, right to left, center: letters"#: "49.5 to 71.5 | 54.5 to 65.5",
    #"as it is, right to left, center: Hebrew"#: "37.5 to 83.0",
    #"as it is, right to left, right: letters"#: "87.5 to 109.0 | 98.5 to 109.5",
    #"as it is, right to left, right: Hebrew"#: "63.5 to 109.0",
    #"as it is, right to left, natural: letters"#: "12.0 to 33.5 | 11.0 to 21.5",
    #"as it is, right to left, natural: Hebrew"#: "12.0 to 57.0",
    #"as it is, label"#: "0.5 to 21.5",
    #"as it is, label forced right to left"#: "46.5 to 67.5",
    #"as it is, default direction"#: "0",
    #"indents from the right, left"#: "50.5 to 85.5 | 50.5 to 85.5",
    #"indents from the right, center"#: "52.5 to 87.5 | 60.0 to 95.0",
    #"indents from the right, right"#: "54.5 to 89.0 | 69.5 to 104.5",
    #"insertion points in Hebrew"#: "41.0 35.0 29.0 23.0 17.0 11.0 5.0",
    #"insertion points in letters turned right to left"#: "195.0 189.0 183.0 177.0",
    #"insertion points in spaced lines"#: "7.0 26.5 32.0 46.5 77.0 32.5",
    #"as it is, justified label forced right to left"#: "0.5 to 21.5",
    #"as it is, label, text without a style"#: "0.5 to 21.5",
    #"as it is, label, natural: letters"#: "0.5 to 21.5",
    #"as it is, label, natural: Hebrew"#: "2.0 to 35.0",
    #"as it is, label, natural: lines"#: "0.5 to 21.5 | 1.0 to 11.5",
    #"as it is, label, left to right: letters"#: "0.5 to 21.5",
    #"as it is, label, left to right: Hebrew"#: "1.5 to 33.5",
    #"as it is, label, left to right: lines"#: "0.5 to 21.5 | 1.0 to 11.5",
    #"as it is, label, right to left: letters"#: "2.0 to 23.0",
    #"as it is, label, right to left: Hebrew"#: "2.0 to 35.0",
    #"as it is, label, right to left: lines"#: "2.0 to 23.0 | 1.0 to 11.5",
    #"as it is, label, one line with a style"#: "0.5 to 21.5 | 1.0 to 11.5",
    #"as it is, label, left to right in two colors"#: "0.5 to 21.5",
    #"as it is, label forced right to left, text without a style"#: "46.5 to 67.5",
    #"as it is, label forced right to left, natural: letters"#: "0.5 to 21.5",
    #"as it is, label forced right to left, natural: Hebrew"#: "2.0 to 35.0",
    #"as it is, label forced right to left, natural: lines"#: "0.5 to 21.5 | 1.0 to 11.5",
    #"as it is, label forced right to left, left to right: letters"#: "0.5 to 21.5",
    #"as it is, label forced right to left, left to right: Hebrew"#: "1.5 to 33.5",
    #"as it is, label forced right to left, left to right: lines"#: "0.5 to 21.5 | 1.0 to 11.5",
    #"as it is, label forced right to left, right to left: letters"#: "2.0 to 23.0",
    #"as it is, label forced right to left, right to left: Hebrew"#: "2.0 to 35.0",
    #"as it is, label forced right to left, right to left: lines"#: "2.0 to 23.0 | 1.0 to 11.5",
    #"as it is, label forced right to left, one line with a style"#: "46.5 to 67.5 | 1.0 to 11.5",
    #"as it is, label forced right to left, left to right in two colors"#: "0.5 to 21.5",
    #"turned, justified label forced right to left"#: "46.5 to 67.5",
    #"turned, label, text without a style"#: "46.5 to 67.5",
    #"turned, label, natural: letters"#: "46.5 to 67.5",
    #"turned, label, natural: Hebrew"#: "35.5 to 69.0",
    #"turned, label, natural: lines"#: "46.5 to 67.5 | 58.5 to 69.0",
    #"turned, label, left to right: letters"#: "0.5 to 21.5",
    #"turned, label, left to right: Hebrew"#: "35.0 to 67.5",
    #"turned, label, left to right: lines"#: "46.5 to 67.5 | 58.5 to 69.0",
    #"turned, label, right to left: letters"#: "47.5 to 69.0",
    #"turned, label, right to left: Hebrew"#: "35.5 to 69.0",
    #"turned, label, right to left: lines"#: "47.5 to 69.0 | 58.5 to 69.0",
    #"turned, label, one line with a style"#: "46.5 to 67.5 | 58.5 to 69.0",
    #"turned, label, left to right in two colors"#: "46.5 to 67.5",
    #"turned, label forced right to left, text without a style"#: "46.5 to 67.5",
    #"turned, label forced right to left, natural: letters"#: "46.5 to 67.5",
    #"turned, label forced right to left, natural: Hebrew"#: "35.5 to 69.0",
    #"turned, label forced right to left, natural: lines"#: "46.5 to 67.5 | 58.5 to 69.0",
    #"turned, label forced right to left, left to right: letters"#: "0.5 to 21.5",
    #"turned, label forced right to left, left to right: Hebrew"#: "35.0 to 67.5",
    #"turned, label forced right to left, left to right: lines"#: "46.5 to 67.5 | 58.5 to 69.0",
    #"turned, label forced right to left, right to left: letters"#: "47.5 to 69.0",
    #"turned, label forced right to left, right to left: Hebrew"#: "35.5 to 69.0",
    #"turned, label forced right to left, right to left: lines"#: "47.5 to 69.0 | 58.5 to 69.0",
    #"turned, label forced right to left, one line with a style"#: "46.5 to 67.5 | 58.5 to 69.0",
    #"turned, label forced right to left, left to right in two colors"#: "46.5 to 67.5",
]
