import CoreGraphics
import Foundation
import UIKit

// Text fields with line breaks they keep in their text, which stand on several lines; the font and the color a field
// with attributed text gives; and the discs of secure text in the system font. What is expected is in `recorded`,
// written down from the system's UIKit on Mac Catalyst 27.0 by the same functions; this file passes against it as well
// as ours.

private let menlo = UIFont(name: "Menlo-Regular", size: 14) ?? UIFont.systemFont(ofSize: 14)

/// A view that draws its top.
private final class TopMark: UIView {
    override func draw(_ rect: CGRect) {
        UIColor.black.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 4, height: 2))
    }
}

/// The runs of rows or columns that hold ink in a field drawn at a scale, in points.
@MainActor private func ink(_ field: UITextField, scale: CGFloat = 2) -> (rows: [(Double, Double)], columns: [(Double, Double)]) {
    let width = Int(field.bounds.width * scale), height = Int(field.bounds.height * scale)
    var pixels = [UInt8](repeating: 255, count: width * height * 4)
    guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return ([], []) }
    context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: scale, y: -scale)
    // Loaded from the build directory, this UIKit's views draw into such a bitmap the other way up.
    let probe = TopMark(frame: CGRect(x: 0, y: 0, width: 4, height: 8))
    var mark = [UInt8](repeating: 0, count: 4 * 8 * 4)
    if let small = CGContext(data: &mark, width: 4, height: 8, bitsPerComponent: 8, bytesPerRow: 16, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) {
        small.translateBy(x: 0, y: 8)
        small.scaleBy(x: 1, y: -1)
        probe.layer.render(in: small)
    }
    if mark[3] == 0 {
        context.translateBy(x: 0, y: field.bounds.height)
        context.scaleBy(x: 1, y: -1)
    }
    UIGraphicsPushContext(context)
    field.layer.render(in: context)
    UIGraphicsPopContext()
    func runs(_ marks: [Bool]) -> [(Double, Double)] {
        marks.indices.reduce(into: []) { made, at in
            guard marks[at] else { return }
            if at > 0, marks[at - 1] { made[made.count - 1].1 = Double(at + 1) / Double(scale) } else { made.append((Double(at) / Double(scale), Double(at + 1) / Double(scale))) }
        }
    }
    return (runs((0..<height).map { row in (0..<width).contains { pixels[(row * width + $0) * 4] < 128 } }),
            runs((0..<width).map { column in (0..<height).contains { pixels[($0 * width + column) * 4] < 128 } }))
}

@MainActor private func field(_ text: String, _ font: UIFont, width: CGFloat = 80, _ change: (UITextField) -> Void = { _ in }) -> UITextField {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: width, height: 60))
    field.font = font
    field.text = text
    change(field)
    field.layoutIfNeeded()
    return field
}

private func compare(_ name: String, _ got: String) {
    // What is drawn may begin or end half a point apart.
    let words = [recorded[name] ?? "", got].map { $0.split { " -".contains($0) } }
    let isNear = words[0].count == words[1].count && zip(words[0], words[1]).allSatisfy { one, other in
        if let one = Double(one), let other = Double(other) { return abs(one - other) <= 0.5 }
        return one == other
    }
    check(isNear, "\(name) is\n\(recorded[name] ?? "not recorded")\nand not\n\(got)")
}

@MainActor func runTextFieldLineTests() {
    guard UIFont(name: "Menlo-Regular", size: 14) != nil else { return print("not run: lines of text fields, without Menlo") }
    let wide = "HHHHHHHHHHHHHHH"
    let texts: [(String, String, (UITextField) -> Void)] = [
        ("one", "HH", { _ in }), ("two", "HH\u{2028}HH", { _ in }), ("two paragraphs", "HH\u{2029}HH", { _ in }), ("an empty one", "HH\u{2028}", { _ in }), ("three", "H\u{2028}H\u{2028}H", { _ in }),
        ("next line", "HH\u{85}HH", { _ in }), ("form feed", "HH\u{0C}HH", { _ in }), ("line feed", "HH\nHH", { _ in }), ("centered", "HH\u{2028}HHHH", { $0.textAlignment = .center }),
        ("at the right", "HHHH\u{2028}HH", { $0.textAlignment = .right }), ("cut", "HH\u{2028}" + wide, { _ in }), ("both cut", wide + "\u{2028}" + wide, { _ in }),
        ("shrunk", wide + "\u{2028}HH", { ($0.adjustsFontSizeToFitWidth, $0.minimumFontSize) = (true, 6) }),
    ]
    for (name, text, change) in texts {
        let made = field(text, menlo, change), size = made.intrinsicContentSize
        let rows = ink(made).rows.map { "\($0.0)-\($0.1)" }.joined(separator: " ")
        compare(name, "\(size.width) \(size.height) font \(made.font?.pointSize ?? 0) ink \(rows)")
    }
    for (name, font) in [("Menlo 10", UIFont(name: "Menlo-Regular", size: 10)), ("Menlo 28", UIFont(name: "Menlo-Regular", size: 28)), ("system 17", .systemFont(ofSize: 17))] {
        guard let font else { continue }
        let made = field("HH\u{2028}HH", font), size = made.intrinsicContentSize
        compare("two in \(name)", "\(size.height) ink \(ink(made).rows.map { "\($0.0)-\($0.1)" }.joined(separator: " "))")
    }
    // Secure text asks for the height of all its lines, and its discs stand on one.
    for (name, text) in [("one line", "HHHH"), ("two lines", "HH\u{2028}HH")] {
        let made = field(text, menlo) { $0.isSecureTextEntry = true }, size = made.intrinsicContentSize, discs = ink(made)
        compare("secure, \(name)", "\(size.width) \(size.height) discs \(discs.columns.count) ink \(discs.rows.map { "\($0.0)-\($0.1)" }.joined(separator: " "))")
    }
    let two = field("HH\u{2028}HHH", menlo)
    // How much lower the next line is; the system has all of them lower in the field than it draws the text, by an amount of the font's.
    let carets = (0...6).compactMap { two.position(from: two.beginningOfDocument, offset: $0) }.map { two.caretRect(for: $0) }
    compare("insertion points", carets.map { "\($0.minX) \($0.minY - (carets.first?.minY ?? 0)) \($0.height)" }.joined(separator: " | "))
    func rects(_ field: UITextField, _ from: Int, _ to: Int) -> String {
        guard let start = field.position(from: field.beginningOfDocument, offset: from), let end = field.position(from: field.beginningOfDocument, offset: to), let range = field.textRange(from: start, to: end) else { return "none" }
        let made = field.selectionRects(for: range), first = field.firstRect(for: range)
        check(made.first?.rect == first, "the first rectangle of a range is that of its selection: \(first)")
        return made.map { "\($0.rect.minX) \($0.rect.minY - first.minY) \($0.rect.width) \($0.rect.height)" + ($0.containsStart ? " start" : "") + ($0.containsEnd ? " end" : "") }.joined(separator: " | ")
    }
    for (from, to) in [(0, 0), (0, 1), (0, 6), (1, 4), (3, 5)] { compare("two lines selected \(from)-\(to)", rects(two, from, to)) }
    let hebrew = field("ab \u{5D0}\u{5D1}\u{5D2}", menlo), one = field("HHH", menlo) { $0.textAlignment = .center }
    for (from, to) in [(0, 6), (1, 4), (3, 5)] { compare("Hebrew selected \(from)-\(to)", rects(hebrew, from, to)) }
    compare("one line selected", rects(one, 0, 3) + " at \(one.firstRect(for: one.textRange(from: one.beginningOfDocument, to: one.endOfDocument) ?? UITextRange()).minY)")
    check(two.closestPosition(to: CGPoint(x: 70, y: 32)).map { two.offset(from: two.beginningOfDocument, to: $0) } == 2, "a point beside the first line is at its end")
    check(two.closestPosition(to: CGPoint(x: 10, y: 50)).map { two.offset(from: two.beginningOfDocument, to: $0) } == 1, "one on the second line is taken for one on the first")

    fonts()
    // The discs for text in the system font are its own, larger than those for text in another font.
    for (name, font) in [("regular", UIFont.systemFont(ofSize: 17)), ("regular 28", .systemFont(ofSize: 28)), ("bold", .boldSystemFont(ofSize: 17)), ("Menlo", menlo.withSize(17))] {
        let made = field("abc", font, width: 120) { $0.isSecureTextEntry = true }, discs = ink(made, scale: 8)
        let expected = secure[name] ?? (0, 0, 0)
        let (width, bottom, step) = (discs.columns.first.map { $0.1 - $0.0 } ?? 0, discs.rows.last?.1 ?? 0, discs.columns.count == 3 ? (discs.columns[2].0 - discs.columns[0].0) / 2 : 0)
        check(discs.columns.count == 3 && abs(width - expected.0) <= 0.5 && abs(bottom - expected.1) < 0.6 && abs(step - expected.2) < 0.4, "\(name) discs: \(width) wide, down to \(bottom), \(step) apart")
    }
}

/// The width of a disc, where it ends below and how far it is from the next, at 8 pixels to a point.
private let secure = ["regular": (7.0, 33.5, 10.5), "regular 28": (11.125, 36.375, 17.06), "bold": (8.25, 33.875, 11.19), "Menlo": (4.75, 33.125, 10.5)]

@MainActor private func fonts() {
    let system = UIFont.systemFont(ofSize: 17), courier = UIFont(name: "Courier", size: 22) ?? menlo
    let mixed = NSMutableAttributedString(string: "ab", attributes: [.font: menlo, .foregroundColor: UIColor.red])
    mixed.append(NSAttributedString(string: "cd", attributes: [.font: courier]))
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 160, height: 40))
    field.font = system
    field.attributedText = mixed
    check(field.font == menlo && field.textColor == .red, "a field with attributed text gives the first character's font and color: \(String(describing: field.font))")
    check(field.defaultTextAttributes[.font] as? UIFont == system, "its default attributes keep the field's own font")
    field.placeholder = "later"
    check(field.attributedPlaceholder?.attribute(.font, at: 0, effectiveRange: nil) as? UIFont == menlo, "a placeholder given then is in that font")
    field.text = "x"
    check(field.font == system && field.textColor != .red, "plain text brings the field's own back")
    field.text = nil
    let other = UITextField(frame: field.frame)
    other.placeholder = "earlier"
    other.attributedText = mixed
    check(other.attributedPlaceholder?.attribute(.font, at: 0, effectiveRange: nil) as? UIFont == system, "one given before keeps the field's own")
    field.attributedText = nil
    check(field.font == system, "and so does no text")
    field.attributedText = mixed
    field.font = courier
    check(field.font == courier && field.attributedText?.attribute(.font, at: 0, effectiveRange: nil) as? UIFont == courier, "a font given to the field goes to all of its text")
}

private let recorded = [
    "one": "17.0 17.5 font 14.0 ink 25.0-35.0",
    "two": "17.0 32.0 font 14.0 ink 25.0-35.0 41.0-51.0",
    "two paragraphs": "17.0 32.0 font 14.0 ink 25.0-35.0 41.0-51.0",
    "an empty one": "17.0 32.0 font 14.0 ink 25.0-35.0",
    "three": "9.0 48.0 font 14.0 ink 25.0-35.0 41.0-51.0 57.0-60.0",
    "next line": "17.0 32.0 font 14.0 ink 25.0-35.0 41.0-51.0",
    "form feed": "17.0 32.0 font 14.0 ink 25.0-35.0 41.0-51.0",
    "line feed": "43.0 17.5 font 14.0 ink 25.0-35.0",
    "centered": "34.0 32.0 font 14.0 ink 25.0-35.0 41.0-51.0",
    "at the right": "34.0 32.0 font 14.0 ink 25.0-35.0 41.0-51.0",
    "cut": "127.0 32.0 font 14.0 ink 25.0-35.0 41.0-51.0",
    "both cut": "127.0 32.0 font 14.0 ink 25.0-35.0 41.0-51.0",
    "shrunk": "127.0 32.0 font 7.0 ink 27.0-32.0 35.0-40.0",
    "secure, one line": "34.0 16.0 discs 4 ink 30.0-34.0",
    "secure, two lines": "17.0 32.0 discs 5 ink 30.0-34.0",
    "two in Menlo 10": "22.0 ink 25.5-33.5 36.5-44.5",
    "two in Menlo 28": "66.0 ink 18.5-39.5 51.5-60.0",
    "two in system 17": "40.0 ink 24.0-36.0 44.0-56.0",
    "insertion points": "0.0 0.0 17.5 | 8.5 0.0 17.5 | 17.0 0.0 17.5 | 0.0 16.0 17.5 | 8.5 16.0 17.5 | 17.0 16.0 17.5 | 25.5 16.0 17.5",
    "two lines selected 0-0": "0.0 0.0 0.0 16.0 start end",
    "two lines selected 0-1": "0.0 0.0 8.5 17.5 start end",
    "two lines selected 0-6": "0.0 0.0 80.0 17.0 start | 0.0 17.0 25.5 16.5 end",
    "two lines selected 1-4": "8.5 0.0 71.5 17.0 start | 0.0 17.0 8.5 16.5 end",
    "two lines selected 3-5": "0.0 0.0 17.0 17.5 start end",
    "Hebrew selected 0-6": "0.0 0.0 50.5 17.5 start end",
    "Hebrew selected 1-4": "8.5 0.0 17.0 17.5 start | 42.0 0.0 8.5 17.5 end",
    "Hebrew selected 3-5": "33.5 0.0 17.0 17.5 start end",
    "one line selected": "27.5 0.0 25.0 17.5 start end at 21.0",
]
