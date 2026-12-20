#if os(macOS)
import Foundation

/// The values of a paragraph style.
struct ParagraphValues: Hashable {
    var lineSpacing: CGFloat = 0
    var paragraphSpacing: CGFloat = 0
    var paragraphSpacingBefore: CGFloat = 0
    var alignment = NSTextAlignment.natural
    var firstLineHeadIndent: CGFloat = 0
    var headIndent: CGFloat = 0
    var tailIndent: CGFloat = 0
    var lineBreakMode = NSLineBreakMode.byWordWrapping
    var minimumLineHeight: CGFloat = 0
    var maximumLineHeight: CGFloat = 0
    var lineHeightMultiple: CGFloat = 0
}

@objc @implementation
extension NSParagraphStyle {
    @nonobjc var values = ParagraphValues()

    /// A style with the default values.
    @objc override init() { super.init() }

    /// The writing direction of a language, as Foundation has it.
    @objc(defaultWritingDirectionForLanguage:) class func defaultWritingDirection(forLanguage languageName: String?) -> NSWritingDirection {
        let language = languageName ?? Locale.preferredLanguages.first ?? "en"
        return Locale.Language(identifier: language).characterDirection == .rightToLeft ? .rightToLeft : .leftToRight
    }

    /// The shared default style.
    @objc(defaultParagraphStyle) class var `default`: NSParagraphStyle { DefaultStyle.shared }

    /// Extra distance between lines.
    @objc var lineSpacing: CGFloat { values.lineSpacing }
    /// Extra distance after a paragraph.
    @objc var paragraphSpacing: CGFloat { values.paragraphSpacing }
    /// Extra distance before a paragraph.
    @objc var paragraphSpacingBefore: CGFloat { values.paragraphSpacingBefore }
    /// The alignment.
    @objc var alignment: NSTextAlignment { values.alignment }
    /// The first line's indent.
    @objc var firstLineHeadIndent: CGFloat { values.firstLineHeadIndent }
    /// The other lines' indent.
    @objc var headIndent: CGFloat { values.headIndent }
    /// The trailing margin.
    @objc var tailIndent: CGFloat { values.tailIndent }
    /// What happens to a long line.
    @objc var lineBreakMode: NSLineBreakMode { values.lineBreakMode }
    /// The least line height.
    @objc var minimumLineHeight: CGFloat { values.minimumLineHeight }
    /// The greatest line height.
    @objc var maximumLineHeight: CGFloat { values.maximumLineHeight }
    /// The line height multiplier.
    @objc var lineHeightMultiple: CGFloat { values.lineHeightMultiple }

    /// A style that does not change is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        if !(self is NSMutableParagraphStyle) { return self }
        let copy = NSParagraphStyle()
        copy.values = values
        return copy
    }

    /// A copy whose values can be set.
    @objc(mutableCopyWithZone:) func mutableCopy(with zone: NSZone?) -> Any {
        let copy = NSMutableParagraphStyle()
        copy.values = values
        return copy
    }

    /// Equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSParagraphStyle else { return false }
        return values == other.values
    }

    /// A hash equal for equal styles.
    @objc public override var hash: Int { values.hashValue }
}

private enum DefaultStyle {
    static let shared = NSParagraphStyle()
}

@objc @implementation
extension NSMutableParagraphStyle {
    /// Extra distance between lines.
    @objc public override var lineSpacing: CGFloat {
        get { values.lineSpacing }
        set { values.lineSpacing = newValue }
    }
    /// Extra distance after a paragraph.
    @objc public override var paragraphSpacing: CGFloat {
        get { values.paragraphSpacing }
        set { values.paragraphSpacing = newValue }
    }
    /// Extra distance before a paragraph.
    @objc public override var paragraphSpacingBefore: CGFloat {
        get { values.paragraphSpacingBefore }
        set { values.paragraphSpacingBefore = newValue }
    }
    /// The alignment.
    @objc public override var alignment: NSTextAlignment {
        get { values.alignment }
        set { values.alignment = newValue }
    }
    /// The first line's indent.
    @objc public override var firstLineHeadIndent: CGFloat {
        get { values.firstLineHeadIndent }
        set { values.firstLineHeadIndent = newValue }
    }
    /// The other lines' indent.
    @objc public override var headIndent: CGFloat {
        get { values.headIndent }
        set { values.headIndent = newValue }
    }
    /// The trailing margin.
    @objc public override var tailIndent: CGFloat {
        get { values.tailIndent }
        set { values.tailIndent = newValue }
    }
    /// What happens to a long line.
    @objc public override var lineBreakMode: NSLineBreakMode {
        get { values.lineBreakMode }
        set { values.lineBreakMode = newValue }
    }
    /// The least line height.
    @objc public override var minimumLineHeight: CGFloat {
        get { values.minimumLineHeight }
        set { values.minimumLineHeight = newValue }
    }
    /// The greatest line height.
    @objc public override var maximumLineHeight: CGFloat {
        get { values.maximumLineHeight }
        set { values.maximumLineHeight = newValue }
    }
    /// The line height multiplier.
    @objc public override var lineHeightMultiple: CGFloat {
        get { values.lineHeightMultiple }
        set { values.lineHeightMultiple = newValue }
    }
}
#endif
