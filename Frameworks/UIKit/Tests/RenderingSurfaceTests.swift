import UIKit

// How far a TextKit 2 fragment says that its drawing reaches, and the empty line after a text that ends in a break.
// Every value was read on Mac Catalyst 27.0.
@MainActor func runRenderingSurfaceTests() {
    func number(_ value: CGFloat) -> String {
        let rounded = (value * 100).rounded() / 100
        return rounded == rounded.rounded() ? "\(Int(rounded))" : "\(rounded)"
    }
    func box(_ rect: CGRect) -> String { "\(number(rect.minX)) \(number(rect.minY)) \(number(rect.width)) \(number(rect.height))" }
    func font(_ size: CGFloat, _ name: String = "Menlo-Regular") -> UIFont { UIFont(name: name, size: size)! }
    /// Of the last fragment: its surface, and the empty line with its baseline.
    func laid(_ text: NSAttributedString, width: CGFloat = 200) -> String {
        let content = NSTextContentStorage(), manager = NSTextLayoutManager()
        content.addTextLayoutManager(manager)
        manager.textContainer = NSTextContainer(size: CGSize(width: width, height: 0))
        content.attributedString = text
        manager.ensureLayout(for: manager.documentRange)
        var found = ""
        manager.enumerateTextLayoutFragments(from: manager.documentRange.location, options: [.ensuresLayout, .ensuresExtraLineFragment]) { fragment in
            found = box(fragment.renderingSurfaceBounds)
            if let line = fragment.textLineFragments.last, line.characterRange.length == 0 {
                found += " / " + box(line.typographicBounds) + " at " + number(line.glyphOrigin.y) + " of \(number(fragment.layoutFragmentFrame.height))"
            }
            return true
        }
        return found
    }
    func text(_ string: String, _ font: UIFont, _ more: [NSAttributedString.Key: Any] = [:], _ style: ((NSMutableParagraphStyle) -> Void)? = nil) -> NSAttributedString {
        var attributes = more
        attributes[.font] = font
        if let style {
            let made = NSMutableParagraphStyle()
            style(made)
            attributes[.paragraphStyle] = made
        }
        return NSAttributedString(string: string, attributes: attributes)
    }
    func expect(_ name: String, _ got: String, _ expected: String) {
        check(got == expected, "QUIRK: \(name) is\n\(got)\nand not\n\(expected)")
    }
    let menlo = font(14), times = font(40, "TimesNewRomanPSMT")

    expect("the surface of a letter", laid(text("a", menlo)), "-8 -2 19 21")
    expect("of a word", laid(text("abcdefgh", menlo)), "-8 -2 78 21")
    expect("of a word and a blank", laid(text("abc ", menlo)), "-8 -2 41.71 21")
    expect("of blanks first", laid(text("  ab", menlo)), "-8 -2 44 21")
    expect("of blanks", laid(text("   ", menlo)), "0 0 25.29 16")
    expect("of a large word", laid(text("abc", times)), "-23 -5 141 54")
    expect("of a colored word", laid(text("abc", menlo, [.foregroundColor: UIColor.red, NSAttributedString.Key("NSBackgroundColor"): UIColor.blue])), "-8 -2 35 21")
    expect("of an underlined one", laid(text("abc", menlo, [NSAttributedString.Key("NSUnderline"): 1])), "-8 -2 44 21")
    expect("of spread letters", laid(text("abc", menlo, [.kern: 2])), "-8 -2 50 21")
    expect("of a raised word", laid(text("abc", menlo, [NSAttributedString.Key("NSBaselineOffset"): 3])), "-8 0 44 22")
    expect("of lines", laid(text("abc def ghi jkl", menlo), width: 60), "-8 -2 52 69")
    expect("of a centered word", laid(text("abc", menlo) { $0.alignment = .center }), "-8 -2 35 21")
    expect("of a low line", laid(text("abc", times) { $0.maximumLineHeight = 30 }), "-23 -20 159 54")
    expect("of Hebrew", laid(text("\u{5D0}\u{5D1}\u{5D2}", font(20, "ArialMT"))), "-14 -3 85 28")
    let two = NSMutableAttributedString(attributedString: text("abc ", menlo))
    two.append(text("def", times))
    expect("of two fonts", laid(two), "-23 -5 188 54")
    let picture = NSTextAttachment()
    picture.image = UIGraphicsImageRenderer(size: CGSize(width: 20, height: 30)).image { _ in }
    expect("of an attachment", laid(NSAttributedString(attachment: picture)), "-12 0 50 36")

    func broken(_ string: String = "abc", width: CGFloat = 200, _ more: [NSAttributedString.Key: Any] = [:], _ style: ((NSMutableParagraphStyle) -> Void)? = nil) -> String {
        let whole = NSMutableAttributedString(attributedString: text(string, menlo, more, style))
        whole.append(text("\n", times, [:], style))
        return laid(whole, width: width)
    }
    expect("the empty line after a plain word", broken(), "-8 -2 35 34 / 0 16 0 16 at 13 of 32")
    expect("after a centered one", broken { $0.alignment = .center }, "-8 -2 35 34 / 12.64 16 0 16 at 13 of 32")
    expect("after one with spacing", broken { $0.lineSpacing = 10 }, "-8 -2 35 44 / 0 26 0 16 at 13 of 42")
    expect("after one with an indent", broken { $0.headIndent = 12 }, "-8 -2 44 64.7 / 0 16 0 46.7 at 36 of 62.7")
    expect("after one with a height", broken { $0.maximumLineHeight = 30 }, "-8 -2 44 49.7 / 0 16 0 31.7 at 21 of 47.7")
    expect("after an underlined one", broken("abc", [NSAttributedString.Key("NSUnderline"): 1]), "-8 -2 44 64.7 / 0 16 0 46.7 at 36 of 62.7")
    expect("after lines", broken("abc def ghi", width: 60), "-8 -2 52 96.7 / 0 48 0 46.7 at 36 of 94.7")
    expect("after Cyrillic", broken("\u{434}\u{434}"), "-8 -2 27 34 / 0 16 0 16 at 13 of 32")
    expect("after letters of another font", broken("\u{4E2D}\u{4E2D}"), "-1 -2 44 64.7 / 0 16 0 46.7 at 36 of 62.7")
    expect("after an accent of its own", broken("a\u{301}b"), "-8 -2 35 64.7 / 0 16 0 46.7 at 36 of 62.7")
    expect("after a break alone", laid(text("\n", times)), "0 0 0 46.7 / 0 14 0 14 at 11 of 46.7")
    expect("after a low break", laid(text("\n", times) { $0.maximumLineHeight = 30 }), "0 0 0 31.7 / 0 14 0 14 at 11 of 31.7")
    expect("after two breaks", laid(text("abc\n\n", menlo) { $0.lineSpacing = 10; $0.firstLineHeadIndent = 12 }), "0 0 12 28 / 0 14 0 14 at 11 of 28")
}
