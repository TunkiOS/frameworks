import Foundation
import UIKit

// Where text fields and text views put their parts, and what text without characters measures. The numbers were
// observed on Mac Catalyst 27.0, whose screen has two pixels to a point; the tests pass on Apple's UIKit too.
//
// Widths of text in the system font are measured with `size()` where they are needed, and not written down.

@MainActor func runTextLayoutMetricsTests() {
    runScaledStyleTests()
    runExtraLargeTitleTests()
    runEmptyStringTests()
    runLineEndTests()
    runBoundedHeightTests()
    runTwoCharacterBreakTests()
    runVerticalTabTests()
    runStyleLineTests()
    runLeadingTests()
    guard UITextField().traitCollection.displayScale == 2 else {
        print("not run: the rectangles and sizes of text fields and text views, since the screen has not two pixels to a point")
        return
    }
    runFieldRectangleTests()
    runLineDrawingTests()
    runLabelLineTests()
    runParagraphCutTests()
    runLabelHeightTests()
    runFieldSizeTests()
    runFieldInvalidationTests()
    runMixedFontFieldTests()
    runShrunkFieldSizeTests()
    runFieldCaretTests()
    runEmptyViewSizeTests()
    runViewCaretTests()
}

private func isNear(_ a: CGFloat, _ b: CGFloat, _ tolerance: CGFloat = 0.0001) -> Bool { abs(a - b) < tolerance }
private func up(_ value: CGFloat, _ steps: CGFloat = 2) -> CGFloat { (value * steps).rounded(.up) / steps }
private func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect { CGRect(x: x, y: y, width: width, height: height) }

// QUIRK: a font that UIFontMetrics scales is still the font of its text style, whatever style the metrics follow.
@MainActor private func runScaledStyleTests() {
    let body = UIFont.preferredFont(forTextStyle: .body)
    let styleAttribute = UIFontDescriptor.AttributeName(rawValue: "NSCTFontUIUsageAttribute")
    for style in [UIFont.TextStyle.body, .largeTitle, .caption2] {
        let metrics = UIFontMetrics(forTextStyle: style)
        for (what, font) in [("scaled", metrics.scaledFont(for: body)), ("held to 10 points", metrics.scaledFont(for: body, maximumPointSize: 10))] {
            let same = body.withSize(font.pointSize)
            check(font.fontDescriptor.object(forKey: styleAttribute) as? String == UIFont.TextStyle.body.rawValue, "the body's font \(what) by \(style.rawValue) is the body's: \(font.fontDescriptor)")
            check(isNear(font.lineHeight, same.lineHeight) && isNear(font.leading, same.leading) && isNear(font.leading, 1.9785156 * font.pointSize / 17),
                  "with the body's leading: \(font.leading) at \(font.pointSize)")
        }
    }
}

// QUIRK: the extra large titles are bold system fonts of 36 and 28 points, 42 and 34 points from line to line, whose
// bold fonts are black.
@MainActor private func runExtraLargeTitleTests() {
    for (style, size, lineHeight, leading, small) in [(UIFont.TextStyle.extraLargeTitle, 36, 42.3984375, -0.3984375, -0.110677083),
                                                      (.extraLargeTitle2, 28, 32.9765625, 1.0234375, 0.365513393)] as [(UIFont.TextStyle, CGFloat, CGFloat, CGFloat, CGFloat)] {
        let font = UIFont.preferredFont(forTextStyle: style)
        check(font.pointSize == size, "\(style.rawValue) has \(size) points: \(font.pointSize)")
        check(isNear(font.lineHeight, lineHeight) && isNear(font.leading, leading), "its line is \(lineHeight) and \(leading) high: \(font.lineHeight), \(font.leading)")
        check(isNear(font.withSize(10).leading, small), "at 10 points its leading is \(small): \(font.withSize(10).leading)")
        check(isNear(NSAttributedString(string: "Hx", attributes: [.font: font]).size().height, lineHeight), "drawn text has that line")
        check(font.fontDescriptor.symbolicTraits.contains(.traitBold), "it is bold")
        check(font.fontName == UIFont.systemFont(ofSize: size, weight: .bold).fontName, "the bold system font: \(font.fontName)")
        check(isNear(UIFontMetrics(forTextStyle: style).scaledValue(for: 10), 10, 0.5), "and its metrics scale")
    }
    let weights: [(UIFont.TextStyle, UIFont.Weight)] = [
        (.largeTitle, .bold), (.title1, .bold), (.title2, .bold), (.title3, .semibold), (.headline, .semibold), (.subheadline, .semibold), (.body, .semibold),
        (.callout, .semibold), (.footnote, .semibold), (.caption1, .semibold), (.caption2, .semibold), (.extraLargeTitle, .black), (.extraLargeTitle2, .black),
    ]
    for (style, weight) in weights {
        guard let descriptor = UIFontDescriptor.preferredFontDescriptor(withTextStyle: style).withSymbolicTraits(.traitBold) else {
            check(false, "\(style.rawValue) has a bold font")
            continue
        }
        let font = UIFont(descriptor: descriptor, size: 0)
        let expected = UIFont.systemFont(ofSize: font.pointSize, weight: weight)
        check(font.fontName == expected.fontName, "the bold font of \(style.rawValue) is \(expected.fontName): \(font.fontName)")
    }
}

// QUIRK: an attributed string without characters is as high as a line of Helvetica at 12 points, a plain one as a line
// of the font it is measured with.
@MainActor private func runEmptyStringTests() {
    let empty = NSAttributedString()
    let room = CGSize(width: 100, height: 100)
    check(empty.size() == CGSize(width: 0, height: 14), "an attributed string without characters is 14 high: \(empty.size())")
    check(NSAttributedString(string: "", attributes: [.font: UIFont.systemFont(ofSize: 40)]).size().height == 14, "whatever attributes it was made with")
    for (options, expected) in [(NSStringDrawingOptions(), rect(0, -3, 0, 14)), (.usesLineFragmentOrigin, rect(0, 0, 0, 14)), (.usesFontLeading, rect(0, -3, 0, 14)),
                                (.usesDeviceMetrics, .zero)] as [(NSStringDrawingOptions, CGRect)] {
        let context = NSStringDrawingContext()
        let bounds = empty.boundingRect(with: room, options: options, context: context)
        check(bounds == expected, "with options \(options.rawValue) its bounds are \(expected): \(bounds)")
        check(context.totalBounds == expected && context.actualScaleFactor == 1, "and the context's: \(context.totalBounds)")
    }
    let times = UIFont(name: "TimesNewRomanPSMT", size: 28)
    let system = [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 40)]
    check(("" as NSString).size(withAttributes: system) == CGSize(width: 0, height: 47), "a string without characters in the 40-point system font is 47 high: \(("" as NSString).size(withAttributes: system))")
    check(("" as NSString).boundingRect(with: room, options: [], attributes: system, context: nil) == rect(0, -8, 0, 47), "its bounds too, from -8")
    check(("" as NSString).boundingRect(with: room, options: .usesLineFragmentOrigin, attributes: system, context: nil) == rect(0, 0, 0, 47), "or from 0")
    if hasFont("TimesNewRomanPSMT", times), let times {
        let leading = ("" as NSString).boundingRect(with: room, options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: times], context: nil)
        check(leading.minY == 0 && isNear(leading.height, 32.1894531), "with its leading an empty line of Times New Roman at 28 points is 32.19 high: \(leading)")
    }
    // A label without text still has no size, and a button whose title has no characters has that of one without a title.
    let button = UIButton(type: .system)
    let untitled = button.intrinsicContentSize
    button.setAttributedTitle(empty, for: .normal)
    check(button.intrinsicContentSize == untitled, "a button with that title is as large as without: \(button.intrinsicContentSize), \(untitled)")
    let label = UILabel()
    label.attributedText = empty
    check(label.intrinsicContentSize == .zero && label.sizeThatFits(room) == .zero, "a label with that text has no size: \(label.intrinsicContentSize)")
}

/// What Core Graphics draws of a text in a picture 60 points wide and as high as asked: the first and last columns and
/// rows of pixels, two to a point.
private func ink(height: CGFloat = 80, _ draw: () -> Void) -> [Int] {
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 60, height: height), false, 2)
    defer { UIGraphicsEndImageContext() }
    draw()
    guard let image = UIGraphicsGetImageFromCurrentImageContext()?.cgImage else { return [] }
    let (width, height) = (image.width, image.height)
    var pixels = [UInt8](repeating: 0, count: width * height * 4)
    guard let copy = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                               bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return [] }
    copy.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    var (left, right, top, bottom) = (width, -1, height, -1)
    for y in 0..<height { for x in 0..<width where pixels[(y * width + x) * 4 + 3] > 60 { (left, right, top, bottom) = (min(left, x), max(right, x), min(top, y), max(bottom, y)) } }
    return right < 0 ? [] : [left, right, top, bottom]
}

// QUIRK: white space at the end of a line counts in its width up to the room there is, and a line break at the end of
// the text adds a line; without the option for lines, the first line is all that counts.
@MainActor private func runLineEndTests() {
    guard hasFont("Menlo-Regular", UIFont(name: "Menlo-Regular", size: 9)), let menlo = UIFont(name: "Menlo-Regular", size: 9), let large = UIFont(name: "Menlo-Regular", size: 24) else { return }
    let letter: CGFloat = 5.41845703
    func bounds(_ text: String, width: CGFloat = 1000, _ options: NSStringDrawingOptions = .usesLineFragmentOrigin, _ mode: NSLineBreakMode = .byWordWrapping) -> CGRect {
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = mode
        return (text as NSString).boundingRect(with: CGSize(width: width, height: 1000), options: options, attributes: [.font: menlo, .paragraphStyle: style], context: nil)
    }
    // Text, then its width in letters, its lines, and the width in letters without the option for lines.
    for (text, letters, lines, first) in [("ab ", 3, 1, 3), ("ab  ", 4, 1, 4), (" ", 1, 1, 1), ("a\n", 1, 2, 1), ("a \n", 2, 2, 2), ("a\n\n", 1, 3, 1), ("a\nb\n", 1, 3, 1), ("a\nbcd", 3, 2, 1), ("\n", 0, 2, 0),
                                          ("a\r", 1, 2, 1), ("a\r\n", 1, 2, 1), ("a\u{2028}", 1, 2, 1), ("a\u{2029}", 1, 2, 1), ("a\u{85}", 1, 2, 1), ("a\u{c}", 1, 2, 1), ("a\u{b}", 1, 1, 1), ("x\nab  ", 2, 2, 1),
                                          ("aaaa  \nb", 6, 2, 6)] as [(String, CGFloat, CGFloat, CGFloat)] {
        let size = NSAttributedString(string: text, attributes: [.font: menlo]).size()
        check(isNear(size.width, letters * letter, 0.001) && size.height == lines * 10, "\(text.debugDescription) is \(letters) letters wide and \(lines) lines high: \(size)")
        check((text as NSString).size(withAttributes: [.font: menlo]) == size, "a plain string too: \((text as NSString).size(withAttributes: [.font: menlo]))")
        let line = bounds(text, [])
        check(isNear(line.width, first * letter, 0.001) && line.height == (first > 0 ? 10 : 0) && line.minY == (first > 0 ? -2 : 0), "its first line on a baseline is \(first) wide: \(line)")
    }
    for (text, width, letters, lines) in [("ab ", 12, 12 / letter, 1), ("aaaa bbbb   ", 30, 5, 2), ("aaaa bbbb   \nc", 30, 30 / letter, 3), ("aaaa   bbbb", 30, 30 / letter, 2), ("aaaa bb   \n", 30, 5, 3)] as [(String, CGFloat, CGFloat, CGFloat)] {
        let rect = bounds(text, width: width)
        check(isNear(rect.width, letters * letter, 0.001) && rect.height == lines * 10, "\(text.debugDescription) in \(width) points is \(letters * letter) wide and \(lines) lines high: \(rect)")
    }
    // Broken at characters, the space after a paragraph of one line starts no other line.
    for (text, letters, lines) in [("aaaaaa  ", 33 / letter, 1), ("aaaaaa  \nb", 33 / letter, 2), ("aaaaaa bb", 6, 2), ("aaaa bbbb cc   ", 6, 3), ("ab\n   ", 2, 2)] as [(String, CGFloat, CGFloat)] {
        let rect = bounds(text, width: 33, .usesLineFragmentOrigin, .byCharWrapping)
        check(isNear(rect.width, letters * letter, 0.001) && rect.height == lines * 10, "\(text.debugDescription) broken at characters in 33 points is \(letters * letter) wide and \(lines) lines high: \(rect)")
    }
    // The font of a line break counts on the empty line after it, and on its own line when nothing else stands there.
    for (parts, height) in [([("a\n", menlo), ("b", large)], 38), ([("a", menlo), ("\n", large)], 38), ([("a", menlo), ("\n", large), ("b", menlo)], 20), ([("a\n", menlo), ("\n", large)], 66)] as [([(String, UIFont)], CGFloat)] {
        let text = NSMutableAttributedString()
        for (string, font) in parts { text.append(NSAttributedString(string: string, attributes: [.font: font])) }
        check(text.size().height == height, "\(parts.map(\.0)) at \(parts.map(\.1.pointSize)) points is \(height) high: \(text.size())")
    }
    // Labels: any number of lines, one, and one that is cut, which counts no space.
    for (text, any, one) in [("ab ", CGSize(width: 16.5, height: 10), CGSize(width: 16.5, height: 10)), ("a\n", CGSize(width: 5.5, height: 20), CGSize(width: 5.5, height: 10)),
                             ("a \n", CGSize(width: 11, height: 20), CGSize(width: 5.5, height: 10))] {
        let label = UILabel()
        label.font = menlo
        label.text = text
        check(label.intrinsicContentSize == one || label.traitCollection.displayScale != 2, "a label of one line with \(text.debugDescription) is \(one): \(label.intrinsicContentSize)")
        label.numberOfLines = 0
        check(label.intrinsicContentSize == any || label.traitCollection.displayScale != 2, "of any number \(any): \(label.intrinsicContentSize)")
    }
}

// QUIRK: the height asked for leaves out the lines that do not fit it, but for the first, with and without the option that
// puts an ellipsis on the last; an empty line after a last line break is one of them. No height stands for any.
@MainActor private func runBoundedHeightTests() {
    guard hasFont("Helvetica", UIFont(name: "Helvetica", size: 14)), let font = UIFont(name: "Helvetica", size: 14) else { return }
    let pair: CGFloat = 34.2480469, letter: CGFloat = 7.78613281
    // A text, a width and a height, the space between lines, then the size of what fits.
    for (text, width, height, spacing, across, down) in [
        ("a\n", 500, 25, 0, letter, 17), ("a\n", 500, 34, 0, letter, 34), ("a\n", 500, 0, 0, letter, 34), ("\n", 200, 20, 0, 0, 17), ("\n\n", 200, 38, 0, 0, 34), ("a\nb\n", 200, 38, 0, letter, 34), ("a\nb\n", 200, 60, 0, letter, 51),
        ("a\r\nb\r\n", 200, 38, 0, letter, 34), ("ab cd ef gh ij kl", 40, 20, 0, pair, 17), ("ab cd ef gh ij kl", 40, 5, 0, pair, 17), ("ab cd ef gh ij kl", 40, 34, 0, 38.1376953, 34),
        ("ab cd ef gh ij kl", 40, 60, 0, 38.1376953, 51), ("a\nb", 200, 38, 5, letter, 17), ("a\nb", 200, 39, 5, letter, 39),
    ] as [(String, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] {
        let style = NSMutableParagraphStyle()
        style.lineSpacing = spacing
        let got = (text as NSString).boundingRect(with: CGSize(width: width, height: height), options: .usesLineFragmentOrigin, attributes: [.font: font, .paragraphStyle: style], context: nil)
        check(isNear(got.width, across, 0.001) && got.height == down, "\(text.debugDescription) in \(width) by \(height) is \(across) by \(down): \(got)")
        let whole = NSAttributedString(string: text, attributes: [.font: font, .paragraphStyle: style]).boundingRect(with: CGSize(width: width, height: height), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
        check(whole.height == down, "and as high with an ellipsis: \(whole)")
    }
    let body = UIFont.preferredFont(forTextStyle: .body)
    for (height, expected) in [(25, 20.0214844), (43, 42.0214844), (1000, 64.0214844)] as [(CGFloat, CGFloat)] {
        let got = ("a\nb\n" as NSString).boundingRect(with: CGSize(width: 200, height: height), options: .usesLineFragmentOrigin, attributes: [.font: body], context: nil)
        check(isNear(got.height, expected), "lines of the body style in a height of \(height) are \(expected) high: \(got)")
    }
}

// A carriage return and a line feed are one line break, however the text is wrapped.
@MainActor private func runTwoCharacterBreakTests() {
    guard hasFont("Helvetica", UIFont(name: "Helvetica", size: 14)), let font = UIFont(name: "Helvetica", size: 14) else { return }
    for mode in [NSLineBreakMode.byCharWrapping, .byWordWrapping] {
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = mode
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .paragraphStyle: style]
        for (text, width, lines) in [("ab\r\ncd", 200, 2), ("ab\r\n", 200, 2), ("\r\n\r\nx", 200, 3), ("ab  \r\nc", 16, 2), ("ab\n\rcd", 200, 3)] as [(String, CGFloat, CGFloat)] {
            let got = (text as NSString).boundingRect(with: CGSize(width: width, height: 1000), options: .usesLineFragmentOrigin, attributes: attributes, context: nil)
            check(got.height == lines * 17, "\(text.debugDescription) in mode \(mode.rawValue) has \(lines) lines: \(got)")
        }
        let both = ink { ("ab\r\ncd" as NSString).draw(with: CGRect(x: 0, y: 0, width: 60, height: 45), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], attributes: attributes, context: nil) }
        check(both.count == 4 && both[3] > 60, "both lines are drawn in a height of 45 in mode \(mode.rawValue): \(both)")
    }
}

// QUIRK: a vertical tab has no width and breaks no line that has room for the rest of the paragraph; a paragraph of more
// lines is broken after it.
@MainActor private func runVerticalTabTests() {
    guard hasFont("Helvetica", UIFont(name: "Helvetica", size: 14)), let font = UIFont(name: "Helvetica", size: 14) else { return }
    let whole = ("abcd" as NSString).size(withAttributes: [.font: font])
    let text = "ab\u{b}cd" as NSString
    check(text.size(withAttributes: [.font: font]) == whole, "`ab`, a vertical tab and `cd` measure as `abcd`, \(whole): \(text.size(withAttributes: [.font: font]))")
    for mode in [NSLineBreakMode.byWordWrapping, .byCharWrapping] {
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = mode
        for (height, options) in [(20, [.usesLineFragmentOrigin, .truncatesLastVisibleLine]), (1000, .usesLineFragmentOrigin)] as [(CGFloat, NSStringDrawingOptions)] {
            let got = text.boundingRect(with: CGSize(width: 200, height: height), options: options, attributes: [.font: font, .paragraphStyle: style], context: nil)
            check(got.size == whole, "also in a height of \(height) in mode \(mode.rawValue): \(got)")
        }
    }
    let cut = ("ab\u{b}cd\nx" as NSString).boundingRect(with: CGSize(width: 200, height: 20), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], attributes: [.font: font], context: nil)
    let marked = ("abcd\u{2026}" as NSString).size(withAttributes: [.font: font])
    check(cut.width > marked.width - 0.001 && cut.height == 17, "cut off by its height it keeps the letters after the tab, at least \(marked): \(cut)")
    // A text, its lines in 40 points, and the width of the widest.
    for (text, lines, width) in [("ab cd ef gh\u{b}ij kl", 3, 38.1376953), ("ab\u{b}cd ef gh", 3, 34.2412109), ("ab\u{b}cd ef gh ij kl", 3, 39.6826172), ("ab cd ef\u{b}gh", 3, 38.1376953), ("abcdefgh\u{b}ij", 3, 38.1445312)] as [(String, CGFloat, CGFloat)] {
        let narrow = (text as NSString).boundingRect(with: CGSize(width: 40, height: 1000), options: .usesLineFragmentOrigin, attributes: [.font: font], context: nil)
        check(narrow.height == lines * 17 && isNear(narrow.width, width, 0.001), "\(text.debugDescription) has \(lines) lines in 40 points, \(width) wide: \(narrow)")
    }
    let label = UILabel(frame: CGRect(x: 0, y: 0, width: 60, height: 20))
    label.font = font
    label.text = text as String
    let tabbed = ink { label.drawText(in: label.bounds) }
    label.text = "abcd"
    let plain = ink { label.drawText(in: label.bounds) }
    check(tabbed == plain && !plain.isEmpty, "a label of one line shows the letters on both sides of it: \(tabbed), \(plain)")
}

// QUIRK: in a text style's font a line with another below it is as high as the style's distance between baselines, and
// the last as high as one alone.
@MainActor private func runStyleLineTests() {
    // The heights of one line, two, two with 7 points between them, three with 1 point, one and two with the leading,
    // and of a first line on a baseline with its leading.
    let expected: [(UIFont.TextStyle, [CGFloat])] = [
        (.largeTitle, [40.0429688, 81.0429688, 87.0859375, 122.128906, 41, 82]), (.title3, [23.5546875, 48.5546875, 54.109375, 73.5546875, 25, 50]),
        (.body, [20.0214844, 42.0214844, 47.0429688, 64.0214844, 22, 44]), (.callout, [18.84375, 39.84375, 44.6875, 60.84375, 21, 42]),
        (.footnote, [16, 34, 38.3105469, 52, 18, 36]), (.caption2, [14, 27, 33.9550781, 41.9101562, 13, 26]), (.extraLargeTitle, [42.3984375, 84.3984375, 91.3984375, 128.398438, 42.3984375, 84.3984375]),
    ]
    for (name, heights) in expected {
        let font = UIFont.preferredFont(forTextStyle: name)
        func height(_ text: String, _ options: NSStringDrawingOptions = .usesLineFragmentOrigin, spacing: CGFloat = 0) -> CGFloat {
            let style = NSMutableParagraphStyle()
            style.lineSpacing = spacing
            return (text as NSString).boundingRect(with: CGSize(width: 1000, height: 1000), options: options, attributes: [.font: font, .paragraphStyle: style], context: nil).height
        }
        let leading: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        let got = [height("H"), height("H\nH"), height("H\nH", spacing: 7), height("H\nH\nH", spacing: 1), height("H", leading), height("H\nH", leading)]
        check(zip(got, heights).allSatisfy { isNear($0, $1) }, "lines of \(name.rawValue) are \(heights) high: \(got)")
        check(isNear(height("H\nH", []), heights[0]) && isNear(height("H\nH", .usesFontLeading), heights[4]), "a first line on a baseline is as high as one alone: \(height("H\nH", [])), \(height("H\nH", .usesFontLeading))")
        check(isNear(height("H\n"), heights[1]), "and an empty line counts as one with text: \(height("H\n"))")
    }
    // Beside another font the style's distance is the least the line has.
    guard let menlo = UIFont(name: "Menlo-Regular", size: 9), let monaco = UIFont(name: "Monaco", size: 28) else { _ = hasFont("Menlo-Regular", UIFont(name: "Menlo-Regular", size: 9)) && hasFont("Monaco", nil); return }
    let body = UIFont.preferredFont(forTextStyle: .body)
    for (parts, height) in [([("H\n", body), ("H", menlo)], 32), ([("H\n", menlo), ("H", body)], 30.0214844), ([("H", body), ("H\n", monaco), ("H", menlo)], 45), ([("H", menlo), ("\n", body), ("H", menlo)], 20)] as [([(String, UIFont)], CGFloat)] {
        let text = NSMutableAttributedString()
        for (string, font) in parts { text.append(NSAttributedString(string: string, attributes: [.font: font])) }
        check(isNear(text.size().height, height), "lines of \(parts.map(\.1.fontName)) are \(height) high: \(text.size())")
    }
}

// QUIRK: with the option for the font's leading every line of drawn text has it below, the last too.
@MainActor private func runLeadingTests() {
    for (name, size, one, two, baseline) in [("TimesNewRomanPSMT", 9, 10.3823242, 20.7646484, -2.38232422), ("Monaco", 28, 37.3378906, 74.6757812, -9.33789062), ("Georgia", 14, 16, 32, -3)] as [(String, CGFloat, CGFloat, CGFloat, CGFloat)] {
        let font = UIFont(name: name, size: size)
        guard hasFont(name, font), let font else { continue }
        func rect(_ text: String, _ options: NSStringDrawingOptions) -> CGRect { (text as NSString).boundingRect(with: CGSize(width: 1000, height: 1000), options: options, attributes: [.font: font], context: nil) }
        let got = [rect("H", [.usesLineFragmentOrigin, .usesFontLeading]).height, rect("H\nH", [.usesLineFragmentOrigin, .usesFontLeading]).height, rect("H\nH", .usesFontLeading).height]
        check(isNear(got[0], one) && isNear(got[1], two) && isNear(got[2], one), "lines of \(name) at \(size) points with their leading are \(one) and \(two) high: \(got)")
        check(isNear(rect("H", .usesFontLeading).minY, baseline), "and start \(baseline) from the baseline: \(rect("H", .usesFontLeading).minY)")
    }
}

// Where text is drawn. Without the option for lines the rectangle's origin is on the baseline of the first line, which
// is the only one drawn, as Apple's documentation of `NSStringDrawingOptions.usesLineFragmentOrigin` has it.
@MainActor private func runLineDrawingTests() {
    guard hasFont("Menlo-Regular", UIFont(name: "Menlo-Regular", size: 12)), let menlo = UIFont(name: "Menlo-Regular", size: 12) else { return }
    func text(_ string: String, _ alignment: NSTextAlignment) -> NSAttributedString {
        let style = NSMutableParagraphStyle()
        style.alignment = alignment
        return NSAttributedString(string: string, attributes: [.font: menlo, .paragraphStyle: style])
    }
    for (alignment, left, right) in [(.left, 1, 26), (.center, 47, 72), (.right, 92, 118), (.justified, 1, 26)] as [(NSTextAlignment, Int, Int)] {
        let what = "text aligned \(alignment.rawValue)"
        var got = ink { text("ab  \nab", alignment).draw(with: CGRect(x: 0, y: 40, width: 60, height: 40), options: [], context: nil) }
        check(got == [left, right, 61, 80], "\(what) stands on the baseline at 40, one line of it: \(got)")
        got = ink { ("ab  \nab" as NSString).draw(with: CGRect(x: 0, y: 40, width: 60, height: 40), options: [], attributes: [.font: menlo, .paragraphStyle: text("a", alignment).attribute(.paragraphStyle, at: 0, effectiveRange: nil)!], context: nil) }
        check(got == [left, right, 61, 80], "a plain string's too: \(got)")
        // White space at the end does not move the letters, and the last line of a paragraph is not spread.
        got = ink { text("ab  \nab", alignment).draw(in: CGRect(x: 0, y: 0, width: 60, height: 80)) }
        check(got == [left, right, 3, 50], "\(what) in a rectangle has two lines between \(left) and \(right): \(got)")
        got = ink { text("ab   ", alignment).draw(at: CGPoint(x: 10, y: 10)) }
        check(got == [21, 46, 23, 42], "\(what) drawn at a point starts there: \(got)")
    }
    let context = NSStringDrawingContext()
    _ = ink { text("H\nH", .left).draw(with: CGRect(x: 0, y: 40, width: 60, height: 40), options: [], context: context) }
    check(context.totalBounds.minY == -3 && context.totalBounds.height == 14, "the context hears of one line around the baseline: \(context.totalBounds)")
    if let monaco = UIFont(name: "Monaco", size: 28) {
        for (options, expected) in [(.usesLineFragmentOrigin, [3, 30, 93, 205]), ([.usesLineFragmentOrigin, .usesFontLeading], [3, 30, 93, 210])] as [(NSStringDrawingOptions, [Int])] {
            let got = ink(height: 160) { ("H\nH" as NSString).draw(with: CGRect(x: 0, y: 40, width: 60, height: 100), options: options, attributes: [.font: monaco], context: nil) }
            check(got == expected, "two lines of Monaco with options \(options.rawValue) are drawn in \(expected): \(got)")
        }
    }
}

// QUIRK: a text cut off after a paragraph shows an ellipsis there when its height cuts it, and nothing in a label of one
// line; what follows the paragraph is never on its line.
@MainActor private func runParagraphCutTests() {
    guard hasFont("Helvetica", UIFont(name: "Helvetica", size: 14)), let font = UIFont(name: "Helvetica", size: 14) else { return }
    let one = ("a\u{2026}" as NSString).size(withAttributes: [.font: font])
    for text in ["a\nb", "a\n\n", "a\u{2028}b", "a\nbbbbb\nc"] {
        let cut = (text as NSString).boundingRect(with: CGSize(width: 1000, height: 5), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], attributes: [.font: font], context: nil)
        check(isNear(cut.width, one.width) && cut.height == one.height, "\(text.debugDescription) cut to one line has `a` and an ellipsis, \(one): \(cut)")
    }
    let empty = ("\n\n" as NSString).boundingRect(with: CGSize(width: 1000, height: 5), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], attributes: [.font: font], context: nil)
    check(empty.width == 0 && empty.height == one.height, "a paragraph without text has no ellipsis: \(empty)")
    let label = UILabel(frame: CGRect(x: 0, y: 0, width: 60, height: 40))
    label.font = font
    for mode in [NSLineBreakMode.byTruncatingTail, .byTruncatingMiddle, .byWordWrapping] {
        label.lineBreakMode = mode
        label.text = "ab"
        let alone = ink { label.drawText(in: label.bounds) }
        label.text = "ab\ncd"
        let cut = ink { label.drawText(in: label.bounds) }
        check(cut == alone && !cut.isEmpty, "a label of one line shows the first paragraph alone in mode \(mode.rawValue): \(cut), \(alone)")
    }
}

// QUIRK: a label sets the lines that fit its height, the first at least, and centers those, on the nearest pixel and from
// halfway the farther one; an empty line after a last line break takes no room where it does not fit. The last line
// kept has an ellipsis at the end of its paragraph, unless it is the empty line that the height leaves out.
@MainActor private func runLabelHeightTests() {
    guard hasFont("Helvetica", UIFont(name: "Helvetica", size: 14)), let font = UIFont(name: "Helvetica", size: 14) else { return }
    // A text, the number of lines and the height, then the last column and the first and last rows with ink.
    for (text, lines, height, right, top, bottom) in [
        ("a\n", 0, 20, 14, 15, 31), ("a\n", 2, 20, 14, 15, 31), ("a\n", 3, 20, 14, 15, 31), ("a\n", 0, 5, 14, 0, 16), ("a\n", 0, 15, 14, 10, 26), ("a\n", 0, 34, 14, 12, 28), ("a\n", 0, 42.5, 14, 21, 37),
        ("a\nb\n", 0, 40, 14, 18, 68), ("a\nb\n", 0, 34, 14, 12, 62), ("a\nb\n", 3, 40, 14, 18, 68), ("a\nb\n", 0, 60, 14, 21, 71), ("a\nb\n", 0, 20, 40, 15, 31), ("a\nb\n", 2, 40, 40, 18, 68),
        ("a\nb", 0, 20, 40, 15, 31), ("a\nb", 0, 40, 14, 18, 68), ("a\nb", 1, 42.5, 14, 38, 54), ("a\nb", 1, 15, 14, 10, 26),
    ] as [(String, Int, CGFloat, Int, Int, Int)] {
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: 40, height: height))
        label.font = font
        label.numberOfLines = lines
        label.text = text
        let got = ink { label.drawText(in: label.bounds) }
        check(got.count == 4 && Array(got.dropFirst()) == [right, top, bottom], "\(text.debugDescription) in a label of \(lines) lines, \(height) high, is drawn to column \(right) in rows \(top) to \(bottom): \(got)")
        label.lineBreakMode = .byWordWrapping
        let plain = ink { label.drawText(in: label.bounds) }
        check(plain.count == 4 && Array(plain.dropFirst()) == [14, top, bottom], "and without an ellipsis where the mode wraps words: \(plain)")
    }
    // In a text style's font the first line stands lower with another below it, and the last is lower than one that is cut:
    // the first row with ink of two lines, and of a first paragraph in a label of one line, whose line is a whole one.
    for (style, lines, height, below) in [(.subheadline, 0, 38, 20), (.subheadline, 0, 37, 19), (.subheadline, 0, 39, 0), (.footnote, 0, 33.5, 18), (.footnote, 0, 34, 0), (.footnote, 1, 34, 18), (.footnote, 1, 100, 84)] as [(UIFont.TextStyle, Int, CGFloat, Int)] {
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: 60, height: height))
        label.font = .preferredFont(forTextStyle: style)
        label.numberOfLines = lines
        label.lineBreakMode = .byWordWrapping
        label.text = "H\nH"
        let shown = ink(height: 120) { label.drawText(in: label.bounds) }, plain = ink(height: 120) { ("H" as NSString).draw(at: .zero, withAttributes: [.font: label.font!]) }
        guard shown.count == 4, plain.count == 4 else { check(false, "a label draws its text"); continue }
        check(shown[2] - plain[2] == below, "two lines of \(style.rawValue) in a label of \(lines) lines, \(height) high, start \(below) pixels down: \(shown[2] - plain[2])")
    }
    let two = UILabel()
    two.font = font
    two.numberOfLines = 2
    two.text = "a\nb\n"
    check(two.intrinsicContentSize == CGSize(width: 22, height: 34), "a label of two lines asks for room for the ellipsis: \(two.intrinsicContentSize)")
}

// Labels of text styles: heights of one line, of one cut from two paragraphs, of two, and of two cut from three.
@MainActor private func runLabelLineTests() {
    for (name, heights) in [(.largeTitle, [40.5, 40.5, 81.5, 81.5]), (.body, [20.5, 20.5, 42.5, 42.5]), (.subheadline, [19, 18, 39, 38]), (.footnote, [16, 15.5, 34, 33.5]),
                            (.caption1, [15, 14.5, 31, 30.5]), (.caption2, [14, 13, 27, 26])] as [(UIFont.TextStyle, [CGFloat])] {
        func height(_ text: String, _ lines: Int, _ width: CGFloat = 1000) -> CGFloat {
            let label = UILabel()
            label.font = .preferredFont(forTextStyle: name)
            label.numberOfLines = lines
            label.text = text
            return label.sizeThatFits(CGSize(width: width, height: 1000)).height
        }
        let got = [height("H", 1), height("H\nH", 1), height("H\nH", 0), height("H\nH\nH", 2)]
        check(got == heights, "labels of \(name.rawValue) are \(heights) high: \(got)")
        check(height("Hello there you", 1, 60) == heights[0], "one line cut across is as high as a whole one: \(height("Hello there you", 1, 60))")
    }
    // The text is centered on the nearest pixel.
    for (font, height, lines, offset) in [(UIFont.preferredFont(forTextStyle: .body), 190, 1, 170), (.preferredFont(forTextStyle: .body), 190.5, 2, 148), (.preferredFont(forTextStyle: .callout), 190.5, 1, 172),
                                          (.preferredFont(forTextStyle: .extraLargeTitle), 190, 2, 106), (.systemFont(ofSize: 17), 190.5, 1, 171), (.systemFont(ofSize: 17), 190.5, 2, 151)] as [(UIFont, CGFloat, Int, Int)] {
        let text = Array(repeating: "H", count: lines).joined(separator: "\n")
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: 60, height: height))
        label.font = font
        label.numberOfLines = 0
        label.text = text
        let shown = ink(height: 200) { label.drawText(in: label.bounds) }, plain = ink(height: 200) { (text as NSString).draw(at: .zero, withAttributes: [.font: font]) }
        guard shown.count == 4, plain.count == 4 else { check(false, "a label draws its text"); continue }
        check(shown[2] - plain[2] == offset, "\(lines) lines of \(font.pointSize) points start \(offset) pixels down in a label \(height) high: \(shown[2] - plain[2])")
    }
}

@MainActor private func field(_ style: UITextField.BorderStyle = .none, left: CGSize? = nil, right: CGSize? = nil, clear: Bool = false) -> UITextField {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 40))
    field.borderStyle = style
    if let left {
        field.leftView = UIView(frame: CGRect(origin: .zero, size: left))
        field.leftViewMode = .always
    }
    if let right {
        field.rightView = UIView(frame: CGRect(origin: .zero, size: right))
        field.rightViewMode = .always
    }
    if clear {
        field.clearButtonMode = .always
        field.text = "x"
    }
    return field
}

@MainActor private func runFieldRectangleTests() {
    // QUIRK: insets that do not fit meet in the middle; bounds without an extent keep none.
    let bezel = field(.bezel)
    for (bounds, expected) in [(rect(0, 0, 9, 6), rect(4.5, 4, 0, 1)), (rect(0, 0, 100, 2), rect(7, 2.5, 86, 0)), (rect(0, 0, 100, 4), rect(7, 3.5, 86, 0)),
                               (rect(0, 0, 0.75, 6), rect(0, 4, 0.5, 1)), (rect(10.3, 10.3, 14.25, 2), rect(17, 12.5, 1, 0.5)), (.zero, .zero)] {
        check(bezel.textRect(forBounds: bounds) == expected, "a bezeled field's text rectangle in \(bounds) is \(expected): \(bezel.textRect(forBounds: bounds))")
        check(bezel.editingRect(forBounds: bounds) == expected, "and its editing rectangle")
    }
    check(field(.bezel, left: CGSize(width: 10, height: 10)).textRect(forBounds: rect(0, 0, 20, 20)) == rect(13, 4, 0, 15), "a leading view pushes the text no further than the trailing inset")
    let both = field(.bezel, left: CGSize(width: 20, height: 10), right: CGSize(width: 20, height: 10))
    check(both.textRect(forBounds: rect(0, 0, 30, 20)) == rect(23, 4, 0, 15), "two views that overlap leave the text no width: \(both.textRect(forBounds: rect(0, 0, 30, 20)))")

    // QUIRK: a clear button ends the text 27 points before the border's inset.
    for (style, expected) in [(.none, rect(0, 0, 173, 40)), (.line, rect(2, 2, 169, 36)), (.bezel, rect(7, 4, 159, 35)), (.roundedRect, rect(7, 2, 159, 36))] as [(UITextField.BorderStyle, CGRect)] {
        let got = field(style, clear: true).textRect(forBounds: rect(0, 0, 200, 40))
        check(got == expected, "beside a clear button in border style \(style.rawValue) the text has \(expected): \(got)")
    }
    let moved = field(.bezel, left: CGSize(width: 20, height: 10), clear: true).textRect(forBounds: rect(12, 5, 100, 40))
    check(moved == rect(39, 9, 39, 35), "and in bounds that start at 12 and 5: \(moved)")

    // QUIRK: the clear button lies on whole points, the views at the sides on whole pixels.
    for (bounds, expected) in [(rect(0, 0, 100.25, 30), rect(76, 6, 19, 19)), (rect(0, 0, 100.5, 30), rect(77, 6, 19, 19)), (rect(0, 0, 200, 40), rect(176, 11, 19, 19))] {
        check(bezel.clearButtonRect(forBounds: bounds) == expected, "the clear button in \(bounds) has \(expected): \(bezel.clearButtonRect(forBounds: bounds))")
    }
    let sides = field(left: CGSize(width: 20.3, height: 11.3), right: CGSize(width: 17.2, height: 12.7))
    let left = sides.leftViewRect(forBounds: rect(0, 0, 100, 30)), right = sides.rightViewRect(forBounds: rect(0, 0, 100, 30))
    check(isNear(left.minX, 0) && isNear(left.minY, 9.5) && isNear(left.width, 20.3) && isNear(left.height, 11.3), "a leading view 20.3 by 11.3 is at 0, 9.5: \(left)")
    check(isNear(right.minX, 83) && isNear(right.minY, 8.5) && isNear(right.width, 17.2) && isNear(right.height, 12.7), "a trailing view 17.2 by 12.7 is at 83, 8.5: \(right)")
    check(field().rightViewRect(forBounds: rect(0, 0, 100.25, 30.2)) == rect(100.5, 15, 0, 0), "and without a view the place is at 100.5, 15: \(field().rightViewRect(forBounds: rect(0, 0, 100.25, 30.2)))")
}

@MainActor private func runFieldSizeTests() {
    // Without text: the line of the field's font, no less than 21.5, and a space across.
    for (name, size, width, height) in [("Helvetica", 9, 3, 21.5), ("Menlo-Regular", 9, 6, 21.5), ("Zapfino", 8, 4, 27), ("Zapfino", 9, 5, 31), ("TimesNewRomanPSMT", 8, 2, 21.5)] as [(String, CGFloat, CGFloat, CGFloat)] {
        let font = UIFont(name: name, size: size)
        guard hasFont(name, font) else { continue }
        let empty = field()
        empty.font = font
        check(empty.intrinsicContentSize == CGSize(width: width, height: height), "a field without text in \(name) at \(size) points is \(width) by \(height): \(empty.intrinsicContentSize)")
        empty.text = "x"
        empty.text = ""
        check(empty.intrinsicContentSize == CGSize(width: width, height: height), "and once its text is taken away: \(empty.intrinsicContentSize)")
        empty.borderStyle = .bezel
        check(empty.intrinsicContentSize == CGSize(width: width + 28, height: height + 10), "a bezel adds 28 and 10: \(empty.intrinsicContentSize)")
    }
    // With text the line and a point and a half, however low; plain text to a whole point across, attributed to a pixel.
    for size in [9, 17, 40] as [CGFloat] {
        let font = UIFont.systemFont(ofSize: size)
        let line = NSAttributedString(string: "H", attributes: [.font: font]).size().height
        for text in ["H", "ab", "Hello there you"] {
            let attributed = NSAttributedString(string: text, attributes: [.font: font])
            let width = attributed.size().width
            let sized = field()
            sized.font = font
            sized.text = text
            check(sized.intrinsicContentSize == CGSize(width: up(width, 1), height: up(line) + 1.5), "`\(text)` at \(size) points, \(width) wide, is \(up(width, 1)) by \(up(line) + 1.5): \(sized.intrinsicContentSize)")
            check(sized.sizeThatFits(.zero) == sized.intrinsicContentSize, "whatever size is offered")
            sized.isSecureTextEntry = true
            check(sized.intrinsicContentSize.height == up(line), "a secure field has the line alone: \(sized.intrinsicContentSize)")
            sized.isSecureTextEntry = false
            sized.attributedText = attributed
            check(sized.intrinsicContentSize == CGSize(width: up(width), height: up(line) + 1.5), "attributed it is \(up(width)) wide: \(sized.intrinsicContentSize)")
            let placeholder = field()
            placeholder.font = font
            placeholder.placeholder = text
            check(placeholder.intrinsicContentSize == CGSize(width: up(width), height: max(up(line), 21.5)), "and as a placeholder \(up(width)) by \(max(up(line), 21.5)): \(placeholder.intrinsicContentSize)")
        }
    }
    // Space at the end counts: three letters of Menlo at 9 points are 16.26 points wide.
    let menlo = UIFont(name: "Menlo-Regular", size: 9)
    if hasFont("Menlo-Regular", menlo), let menlo {
        let spaced = field()
        spaced.font = menlo
        spaced.text = "ab "
        check(spaced.intrinsicContentSize == CGSize(width: 17, height: 11.5), "`ab ` in Menlo at 9 points is 17 by 11.5: \(spaced.intrinsicContentSize)")
        spaced.attributedText = NSAttributedString(string: "ab ", attributes: [.font: menlo])
        check(spaced.intrinsicContentSize == CGSize(width: 16.5, height: 11.5), "and attributed 16.5: \(spaced.intrinsicContentSize)")
    }
    // A line that ends between points shows how it is rounded: the large title's is 40.04 high.
    let title = UIFont.preferredFont(forTextStyle: .largeTitle)
    let tall = field()
    tall.font = title
    check(tall.intrinsicContentSize.height == 41, "without text a field in the large title's font is 41 high: \(tall.intrinsicContentSize)")
    tall.text = "H"
    check(tall.intrinsicContentSize.height == 42, "with text 42: \(tall.intrinsicContentSize)")
    tall.isSecureTextEntry = true
    check(tall.intrinsicContentSize.height == 41, "secure 41: \(tall.intrinsicContentSize)")
    // The views that show add to the width.
    let plain = field(.bezel).intrinsicContentSize, small = CGSize(width: 10.3, height: 60)
    check(field(.bezel, left: small).intrinsicContentSize == CGSize(width: plain.width + 10, height: plain.height), "a leading view 10.3 wide adds 10: \(field(.bezel, left: small).intrinsicContentSize)")
    check(field(right: small).intrinsicContentSize.width == field().intrinsicContentSize.width + 10.5, "a trailing one 10.5: \(field(right: small).intrinsicContentSize)")
    for (style, added) in [(.none, 50), (.line, 48), (.bezel, 43), (.roundedRect, 43)] as [(UITextField.BorderStyle, CGFloat)] {
        let got = field(style, right: CGSize(width: 50, height: 10)).intrinsicContentSize.width - field(style).intrinsicContentSize.width
        check(got == added, "a trailing view 50 wide adds \(added) in border style \(style.rawValue): \(got)")
        let clear = field(style, clear: true), without = field(style)
        without.text = "x"
        check(clear.intrinsicContentSize.width - without.intrinsicContentSize.width == 27, "a clear button adds 27: \(clear.intrinsicContentSize)")
    }
    let hidden = field(left: small)
    hidden.leftViewMode = .never
    check(hidden.intrinsicContentSize == field().intrinsicContentSize, "a view that does not show adds nothing")
}

/// A field that counts how often its intrinsic size is invalidated.
private final class CountingField: UITextField {
    var count = 0
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { nil }
    override func invalidateIntrinsicContentSize() {
        count += 1
        super.invalidateIntrinsicContentSize()
    }
}

// QUIRK: a clear button, a view at a side and secure entry change a field's intrinsic size and do not invalidate it, so
// that a field placed by constraints keeps its size through later layouts, until something else invalidates it.
@MainActor private func runFieldInvalidationTests() {
    guard hasFont("Helvetica", UIFont(name: "Helvetica", size: 14)), let font = UIFont(name: "Helvetica", size: 14) else { return }
    let side = { UIView(frame: CGRect(x: 0, y: 0, width: 30, height: 10)) }
    func size(_ width: CGFloat, _ height: CGFloat) -> CGSize { CGSize(width: width, height: height) }
    // What is set before the first layout and after it, whether that invalidates, the intrinsic size it leaves and the
    // sizes laid out before and after.
    let steps: [(String, (CountingField) -> Void, (CountingField) -> Void, Bool, CGSize, CGSize, CGSize)] = [
        ("nothing", { _ in }, { _ in }, false, size(18, 18.5), size(18, 18.5), size(18, 18.5)),
        ("text", { _ in }, { $0.text = "Hxabc" }, true, size(40, 18.5), size(18, 18.5), size(40, 18.5)),
        ("the same text", { _ in }, { $0.text = "Hx" }, true, size(18, 18.5), size(18, 18.5), size(18, 18.5)),
        ("no text", { _ in }, { $0.text = nil }, true, size(4, 21.5), size(18, 18.5), size(4, 21.5)),
        ("a font", { _ in }, { $0.font = font.withSize(20) }, true, size(25, 25.5), size(18, 18.5), size(25, 25.5)),
        ("the same font", { _ in }, { $0.font = font }, false, size(18, 18.5), size(18, 18.5), size(18, 18.5)),
        ("a border", { _ in }, { $0.borderStyle = .bezel }, true, size(46, 28.5), size(18, 18.5), size(46, 28.5)),
        ("the same border", { _ in }, { $0.borderStyle = .none }, false, size(18, 18.5), size(18, 18.5), size(18, 18.5)),
        ("a placeholder", { $0.text = "" }, { $0.placeholder = "a long placeholder" }, true, size(114.5, 21.5), size(4, 21.5), size(114.5, 21.5)),
        ("a background", { _ in }, { $0.background = UIImage() }, true, size(18, 18.5), size(18, 18.5), size(18, 18.5)),
        ("a color", { _ in }, { $0.textColor = .red }, false, size(18, 18.5), size(18, 18.5), size(18, 18.5)),
        ("an alignment", { _ in }, { $0.textAlignment = .right }, false, size(18, 18.5), size(18, 18.5), size(18, 18.5)),
        ("a clear button", { _ in }, { $0.clearButtonMode = .always }, false, size(45, 18.5), size(18, 18.5), size(18, 18.5)),
        ("no clear button", { $0.clearButtonMode = .always }, { $0.clearButtonMode = .never }, false, size(18, 18.5), size(45, 18.5), size(45, 18.5)),
        ("a leading view", { $0.leftViewMode = .always }, { $0.leftView = side() }, false, size(48, 18.5), size(18, 18.5), size(18, 18.5)),
        ("a leading view's mode", { $0.leftView = side() }, { $0.leftViewMode = .always }, false, size(48, 18.5), size(18, 18.5), size(18, 18.5)),
        ("no leading view", { $0.leftViewMode = .always; $0.leftView = side() }, { $0.leftView = nil }, false, size(18, 18.5), size(48, 18.5), size(48, 18.5)),
        ("a trailing view", { $0.rightViewMode = .always }, { $0.rightView = side() }, false, size(48, 18.5), size(18, 18.5), size(18, 18.5)),
        ("a trailing view's mode", { $0.rightView = side() }, { $0.rightViewMode = .always }, false, size(48, 18.5), size(18, 18.5), size(18, 18.5)),
        ("secure entry", { _ in }, { $0.isSecureTextEntry = true }, false, size(18, 17), size(18, 18.5), size(18, 18.5)),
        ("no secure entry", { $0.isSecureTextEntry = true }, { $0.isSecureTextEntry = false }, false, size(18, 18.5), size(18, 17), size(18, 17)),
        ("a clear button, then text", { _ in }, { $0.clearButtonMode = .always; $0.text = "Hxy" }, true, size(52, 18.5), size(18, 18.5), size(52, 18.5)),
        ("a clear button, then an invalidation", { _ in }, { $0.clearButtonMode = .always; $0.invalidateIntrinsicContentSize() }, true, size(45, 18.5), size(18, 18.5), size(45, 18.5)),
    ]
    for (what, before, change, invalidates, intrinsic, first, second) in steps {
        let host = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300)), field = CountingField(frame: .zero)
        field.font = font
        field.text = "Hx"
        host.addSubview(field)
        field.translatesAutoresizingMaskIntoConstraints = false
        before(field)
        NSLayoutConstraint.activate([field.topAnchor.constraint(equalTo: host.topAnchor), field.leadingAnchor.constraint(equalTo: host.leadingAnchor)])
        host.setNeedsLayout()
        host.layoutIfNeeded()
        check(field.frame.size == first, "before setting \(what) the field is laid out \(first): \(field.frame.size)")
        field.count = 0
        change(field)
        check((field.count > 0) == invalidates, "setting \(what) \(invalidates ? "invalidates" : "does not invalidate") the intrinsic size: \(field.count)")
        check(field.intrinsicContentSize == intrinsic, "which is then \(intrinsic): \(field.intrinsicContentSize)")
        for _ in 0..<2 {
            field.setNeedsLayout()
            host.setNeedsLayout()
            host.layoutIfNeeded()
        }
        check(field.frame.size == second, "after setting \(what) the field is laid out \(second): \(field.frame.size)")
        check(field.systemLayoutSizeFitting(.zero) == second, "and its fitting size is that: \(field.systemLayoutSizeFitting(.zero))")
    }
    // A font that shrinks to fit, or grows again, invalidates the size.
    let shrinking = CountingField(frame: CGRect(x: 0, y: 0, width: 60, height: 40))
    shrinking.font = font
    shrinking.text = "Hello there you and me"
    shrinking.adjustsFontSizeToFitWidth = true
    shrinking.minimumFontSize = 5
    for (width, size) in [(60, 5), (300, 14)] as [(CGFloat, CGFloat)] {
        shrinking.frame.size.width = width
        shrinking.count = 0
        shrinking.setNeedsLayout()
        shrinking.layoutIfNeeded()
        check(shrinking.count == 1 && shrinking.font?.pointSize == size, "a field \(width) wide goes to \(size) points and invalidates its size once: \(shrinking.count), \(String(describing: shrinking.font?.pointSize))")
    }
}

// QUIRK: a field whose text names several fonts asks for the width of that text in the first of them, at the field's own
// size, or, where the field's font was not set, at the mean of the characters' sizes.
@MainActor private func runMixedFontFieldTests() {
    guard let helvetica = UIFont(name: "Helvetica", size: 10), let menlo = UIFont(name: "Menlo-Regular", size: 10), let times = UIFont(name: "TimesNewRomanPSMT", size: 30) else {
        for name in ["Helvetica", "Menlo-Regular", "TimesNewRomanPSMT"] { _ = hasFont(name, UIFont(name: name, size: 10)) }
        return
    }
    func text(_ parts: [(String, UIFont)]) -> NSAttributedString {
        let made = NSMutableAttributedString()
        for (string, font) in parts { made.append(NSAttributedString(string: string, attributes: [.font: font])) }
        return made
    }
    // Text, then the size asked for with no font set, with Menlo at 9 points and with Helvetica at 40.
    for (parts, unset, small, large) in [
        ([("H", helvetica), ("H", helvetica.withSize(30))], CGSize(width: 29, height: 37.5), CGSize(width: 13, height: 37.5), CGSize(width: 58, height: 48)),
        ([("HHH", helvetica), ("H", helvetica.withSize(30))], CGSize(width: 44, height: 37.5), CGSize(width: 26, height: 37.5), CGSize(width: 116, height: 48)),
        ([("H", helvetica), ("HHH", helvetica.withSize(30))], CGSize(width: 73, height: 37.5), CGSize(width: 26, height: 37.5), CGSize(width: 116, height: 48)),
        ([("ab", menlo), ("cdef", times)], CGSize(width: 85, height: 34.5), CGSize(width: 33, height: 34.5), CGSize(width: 145, height: 46)),
        ([("ab", menlo.withSize(20)), ("cdef", times.withSize(20))], CGSize(width: 73, height: 25.5), CGSize(width: 33, height: 25.5), CGSize(width: 145, height: 46)),
        ([("abc", helvetica.withSize(23))], CGSize(width: 37.5, height: 29.5), CGSize(width: 37.5, height: 29.5), CGSize(width: 37.5, height: 29.5)),
    ] {
        for (font, expected) in [(nil, unset), (menlo.withSize(9), small), (helvetica.withSize(40), large)] as [(UIFont?, CGSize)] {
            let sized = UITextField()
            if let font { sized.font = font }
            sized.attributedText = text(parts)
            check(sized.intrinsicContentSize == expected, "\(parts.map { "\($0.0) \($0.1.fontName) \($0.1.pointSize)" }) in a field of \(font?.fontName ?? "no") font asks for \(expected): \(sized.intrinsicContentSize)")
        }
    }
    let secure = UITextField()
    secure.isSecureTextEntry = true
    secure.font = menlo.withSize(9)
    secure.attributedText = text([("H", helvetica.withSize(20)), ("H", menlo)])
    check(secure.intrinsicContentSize == CGSize(width: 13, height: 20), "a secure field asks for the first font's line height: \(secure.intrinsicContentSize)")
}

// QUIRK: a field whose plain text is shrunk to fit asks for the size of its own font, less the point and a half; one
// with attributed text for that of the shrunk letters.
@MainActor private func runShrunkFieldSizeTests() {
    let font = UIFont.systemFont(ofSize: 17)
    let text = "Hello there you"
    let whole = NSAttributedString(string: text, attributes: [.font: font]).size()
    for attributed in [false, true] {
        let sized = field()
        sized.font = font
        sized.adjustsFontSizeToFitWidth = true
        sized.minimumFontSize = 8
        if attributed { sized.attributedText = NSAttributedString(string: text, attributes: [.font: font]) } else { sized.text = text }
        sized.frame = CGRect(x: 0, y: 0, width: 60, height: 40)
        sized.layoutIfNeeded()
        let shown = NSAttributedString(string: text, attributes: [.font: font.withSize(8)]).size()
        let expected = attributed ? CGSize(width: up(shown.width), height: up(shown.height) + 1.5) : CGSize(width: up(whole.width, 1), height: up(whole.height))
        check(sized.font?.pointSize == 8, "the font shrinks to 8 points: \(String(describing: sized.font?.pointSize))")
        check(sized.intrinsicContentSize == expected, "shrunk \(attributed ? "attributed" : "plain") text asks for \(expected): \(sized.intrinsicContentSize)")
        sized.frame = CGRect(x: 0, y: 0, width: 300, height: 40)
        sized.layoutIfNeeded()
        check(sized.intrinsicContentSize.height == up(whole.height) + 1.5, "and has its height again with room: \(sized.intrinsicContentSize)")
    }
}

@MainActor private func runFieldCaretTests() {
    // Font and size, then the caret's top and height beside a letter in a field 60 high.
    for (name, size, top, height) in [("Helvetica", 12, 23, 15.5), ("Menlo-Regular", 9, 24, 11.5), ("TimesNewRomanPSMT", 9, 24, 11.5), ("Zapfino", 9, 13.5, 32.5), ("Didot", 9, 23.5, 14.5)] as [(String, CGFloat, CGFloat, CGFloat)] {
        let font = UIFont(name: name, size: size)
        guard hasFont(name, font) else { continue }
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 60))
        field.font = font
        var caret = field.caretRect(for: field.beginningOfDocument)
        check(caret == rect(0, top, 1, 21.5), "the caret of an empty field in \(name) at \(size) points is 21.5 high from \(top): \(caret)")
        field.text = "Hx"
        caret = field.caretRect(for: field.beginningOfDocument)
        check(caret == rect(0, top, 1, height), "and before text \(height): \(caret)")
    }
}

// QUIRK: an empty text view counts its insets across, and with its TextKit 1 layout manager the padding too.
@MainActor private func runEmptyViewSizeTests() {
    for (left, right, padding, before, after) in [(0, 0, 5, 0, 10), (4.2, 9, 5, 13.5, 23.5), (0, 0, 12.3, 0, 25), (0, 0, 0, 0, 0)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        view.font = .systemFont(ofSize: 17)
        view.textContainerInset = UIEdgeInsets(top: 8, left: left, bottom: 8, right: right)
        view.textContainer.lineFragmentPadding = padding
        var got = view.sizeThatFits(CGSize(width: 200, height: 1000))
        check(got == CGSize(width: before, height: 36), "an empty text view with insets \(left) and \(right) fits \(before) across: \(got)")
        _ = view.layoutManager
        got = view.sizeThatFits(CGSize(width: 200, height: 1000))
        view.layoutIfNeeded()
        check(view.contentSize == CGSize(width: 200, height: 36), "its content is as high: \(view.contentSize)")
        check(got == CGSize(width: after, height: 36), "and with its layout manager and a padding of \(padding), \(after): \(got)")
    }
}

@MainActor private func runViewCaretTests() {
    // Font and size, then the caret's height in an empty text view before and after its layout manager was asked for,
    // and beside text before.
    for (name, size, before, after, text) in [("system", 17, 21.5, 21.5, 21.5), ("Helvetica", 14, 18.5, 18.5, 18.5), ("TimesNewRomanPSMT", 9, 12, 11.5, 12), ("Monaco", 9, 13.5, 13.5, 13.5),
                                              ("Didot", 9, 15, 14.5, 15), ("Zapfino", 9, 32.5, 32.5, 32.5)] as [(String, CGFloat, CGFloat, CGFloat, CGFloat)] {
        let font = name == "system" ? UIFont.systemFont(ofSize: size) : UIFont(name: name, size: size)
        guard hasFont(name, font) else { continue }
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        view.font = font
        var caret = view.caretRect(for: view.beginningOfDocument)
        check(caret == rect(5, 7, 1, before), "the caret of an empty text view in \(name) at \(size) points is \(before) high from 7: \(caret)")
        view.text = "Hx"
        caret = view.caretRect(for: view.beginningOfDocument)
        check(caret == rect(5, 7, 1, text), "and before text \(text): \(caret)")
        view.text = ""
        _ = view.layoutManager
        caret = view.caretRect(for: view.beginningOfDocument)
        check(caret == rect(5, 7, 1, after), "with its layout manager \(after): \(caret)")
    }
    for (alignment, x) in [(.left, 5), (.center, 100), (.right, 195)] as [(NSTextAlignment, CGFloat)] {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        view.font = .systemFont(ofSize: 17)
        view.textAlignment = alignment
        let caret = view.caretRect(for: view.beginningOfDocument)
        check(caret == rect(x, 7, 1, 21.5), "an empty text aligned \(alignment.rawValue) has its caret at \(x): \(caret)")
    }
    // In a view 20 points wide with insets that leave 6.8, the padding is kept at the end, or at the start.
    for (alignment, x) in [(.left, 6), (.center, 7.5), (.right, 9)] as [(NSTextAlignment, CGFloat)] {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 20, height: 100))
        view.font = .systemFont(ofSize: 17)
        view.textContainerInset = UIEdgeInsets(top: 8, left: 4.2, bottom: 8, right: 9)
        view.textAlignment = alignment
        let caret = view.caretRect(for: view.beginningOfDocument)
        check(caret == rect(x, 7, 1, 21.5), "in a narrow view an empty text aligned \(alignment.rawValue) has its caret at \(x): \(caret)")
    }
    let inset = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    inset.font = .systemFont(ofSize: 17)
    inset.textContainerInset = UIEdgeInsets(top: 3.3, left: 4.2, bottom: 8, right: 9)
    check(inset.caretRect(for: inset.beginningOfDocument) == rect(9, 2.5, 1, 21.5), "with insets of 3.3 and 4.2 it is at 9, 2.5: \(inset.caretRect(for: inset.beginningOfDocument))")
    // Moving by lines still goes from line to line, and an empty range has the line's height.
    inset.text = "ab\ncd\nef"
    let down = inset.position(from: inset.beginningOfDocument, in: .down, offset: 1).map { inset.offset(from: inset.beginningOfDocument, to: $0) }
    check(down == 3, "a line down from the start is the third offset: \(String(describing: down))")
}
