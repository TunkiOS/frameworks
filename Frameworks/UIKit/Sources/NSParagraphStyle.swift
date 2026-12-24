import Foundation
import UIKitPrivate
import CoreGraphics

// Paragraph styles and their tab stops. A style is a value: the immutable
// class is its own copy, and two styles with the same values are equal.
// The defaults were read from the system's styles on Mac Catalyst 27.0 and
// are pinned by TextTests.

/// The values of a paragraph style.
struct ParagraphValues {
    var alignment = NSTextAlignment.natural
    var lineBreakMode = NSLineBreakMode.byWordWrapping
    var lineSpacing: CGFloat = 0
    var paragraphSpacing: CGFloat = 0
    var paragraphSpacingBefore: CGFloat = 0
    var firstLineHeadIndent: CGFloat = 0
    var headIndent: CGFloat = 0
    var tailIndent: CGFloat = 0
    var lineHeightMultiple: CGFloat = 0
    var minimumLineHeight: CGFloat = 0
    var maximumLineHeight: CGFloat = 0
    var baseWritingDirection = NSWritingDirection.natural
    var hyphenationFactor: Float = 0
    var usesDefaultHyphenation = false
    var tabStops: [NSTextTab] = defaultTabStops
    var defaultTabInterval: CGFloat = 0
    var textLists: [NSTextList] = []
    var textBlocks: [NSTextBlock] = []
    var allowsDefaultTighteningForTruncation = true
    var lineBreakStrategy = NSParagraphStyle.LineBreakStrategy(rawValue: 0)

    /// Whether two styles' values are the same; lists and blocks are compared as objects.
    func same(as other: ParagraphValues) -> Bool {
        alignment == other.alignment && lineBreakMode == other.lineBreakMode && lineSpacing == other.lineSpacing
            && paragraphSpacing == other.paragraphSpacing && paragraphSpacingBefore == other.paragraphSpacingBefore
            && firstLineHeadIndent == other.firstLineHeadIndent && headIndent == other.headIndent && tailIndent == other.tailIndent
            && lineHeightMultiple == other.lineHeightMultiple && minimumLineHeight == other.minimumLineHeight
            && maximumLineHeight == other.maximumLineHeight && baseWritingDirection == other.baseWritingDirection
            && hyphenationFactor == other.hyphenationFactor && usesDefaultHyphenation == other.usesDefaultHyphenation
            && tabStops == other.tabStops && defaultTabInterval == other.defaultTabInterval
            && (textLists as NSArray).isEqual(to: other.textLists) && (textBlocks as NSArray).isEqual(to: other.textBlocks)
            && allowsDefaultTighteningForTruncation == other.allowsDefaultTighteningForTruncation
            && lineBreakStrategy == other.lineBreakStrategy
    }
}

/// QUIRK: a style that sets no stops has twelve left stops, 28 points apart (28 to 336); observed through
/// `NSParagraphStyle.defaultParagraphStyle` on Mac Catalyst 27.0, pinned by TextTests.
private let defaultTabStops: [NSTextTab] = (1...12).map { NSTextTab(textAlignment: .left, location: CGFloat($0 * 28), options: [:]) }

/// The tab stop's values, in an object of their own.
final class TabValues {
    var alignment = NSTextAlignment.left
    var location: CGFloat = 0
    var options: [NSTextTab.OptionKey: Any] = [:]
}

@objc @implementation
extension NSTextTab {
    @nonobjc private let tab = TabValues()

    /// The decimal separator of the locale, or of the current locale.
    @objc(columnTerminatorsForLocale:) class func columnTerminators(for aLocale: Locale?) -> CharacterSet {
        CharacterSet(charactersIn: (aLocale ?? Locale.current).decimalSeparator ?? ".")
    }

    /// A stop at the location with the alignment and options.
    @objc(initWithTextAlignment:location:options:)
    init(textAlignment alignment: NSTextAlignment, location loc: CGFloat, options: [NSTextTab.OptionKey: Any]) {
        super.init()
        tab.alignment = alignment
        tab.location = loc
        tab.options = options
    }

    /// Reads the alignment, location and options.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        // QUIRK: a tab stop's alignment is under NSTextAlignment, in Core Text order, with the old tab type
        // NSType beside it, and the key NSAlignment is not read; observed by archiving and unarchiving tab
        // stops on Mac Catalyst 27.0 (arm64 and x86_64), pinned by runAlignmentNumberingTests.
        let alignment = coder.containsValue(forKey: "NSTextAlignment") ? coder.decodeInteger(forKey: "NSTextAlignment") : nil
        tab.alignment = NSTextAlignment(archived: AlignmentArchive.tabAlignment(alignment: alignment, type: coder.decodeInteger(forKey: "NSType")))
        tab.location = CGFloat(coder.decodeDouble(forKey: "NSLocation"))
        if let options = coder.decodeObject(of: [NSDictionary.self, NSString.self, NSCharacterSet.self, NSNumber.self], forKey: "NSOptions") as? [String: Any] {
            tab.options = Dictionary(uniqueKeysWithValues: options.map { (NSTextTab.OptionKey(rawValue: $0.key), $0.value) })
        }
    }

    /// Tab stops archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the alignment, location and options.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if tab.alignment != .left { coder.encode(tab.alignment.coreTextArchiveNumber, forKey: "NSTextAlignment") }
        if let type = tab.alignment.archiveName.flatMap(AlignmentArchive.tabType) { coder.encode(type, forKey: "NSType") }
        coder.encode(Double(tab.location), forKey: "NSLocation")
        if !tab.options.isEmpty {
            coder.encode(Dictionary(uniqueKeysWithValues: tab.options.map { ($0.key.rawValue, $0.value) }) as NSDictionary, forKey: "NSOptions")
        }
    }

    @objc var alignment: NSTextAlignment { tab.alignment }
    @objc var location: CGFloat { tab.location }
    @objc var options: [NSTextTab.OptionKey: Any] { tab.options }

    /// Equal when the alignment, the location and the number of options are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSTextTab else { return false }
        return other.tab.alignment == tab.alignment && other.tab.location == tab.location && other.tab.options.count == tab.options.count
    }

    /// A hash of the location.
    @objc public override var hash: Int { tab.location.hashValue }

    /// A tab stop does not change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

@objc @implementation
extension NSParagraphStyle {
    @nonobjc final var values = ParagraphValues()

    /// A style with the default values.
    @objc override init() { super.init() }

    /// Reads the values an archive holds; missing ones keep their defaults.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        var v = ParagraphValues()
        // QUIRK: the alignment is in Core Text order on every ABI, and a style without one is left aligned,
        // as a left-aligned style writes none; observed by archiving and unarchiving paragraph styles on Mac
        // Catalyst 27.0 (arm64 and x86_64), pinned by runAlignmentNumberingTests.
        v.alignment = NSTextAlignment(archived: AlignmentArchive.paragraphAlignment(coder.decodeInteger(forKey: "NSAlignment")))
        if coder.containsValue(forKey: "NSLineBreakMode") { v.lineBreakMode = NSLineBreakMode(rawValue: coder.decodeInteger(forKey: "NSLineBreakMode")) ?? .byWordWrapping }
        if coder.containsValue(forKey: "NSWritingDirection") { v.baseWritingDirection = NSWritingDirection(rawValue: coder.decodeInteger(forKey: "NSWritingDirection")) ?? .natural }
        func number(_ key: String) -> CGFloat { CGFloat(coder.decodeDouble(forKey: key)) }
        v.lineSpacing = number("NSLineSpacing")
        v.paragraphSpacing = number("NSParagraphSpacing")
        v.paragraphSpacingBefore = number("NSParagraphSpacingBefore")
        v.firstLineHeadIndent = number("NSFirstLineHeadIndent")
        v.headIndent = number("NSHeadIndent")
        v.tailIndent = number("NSTailIndent")
        v.lineHeightMultiple = number("NSLineHeightMultiple")
        v.minimumLineHeight = number("NSMinLineHeight")
        v.maximumLineHeight = number("NSMaxLineHeight")
        v.defaultTabInterval = number("NSDefaultTabInterval")
        v.hyphenationFactor = coder.decodeFloat(forKey: "NSHyphenationFactor")
        v.usesDefaultHyphenation = coder.decodeBool(forKey: "NSUsesDefaultHyphenation")
        if coder.containsValue(forKey: "NSAllowsTighteningForTruncation") { v.allowsDefaultTighteningForTruncation = coder.decodeBool(forKey: "NSAllowsTighteningForTruncation") }
        v.lineBreakStrategy = NSParagraphStyle.LineBreakStrategy(rawValue: UInt(max(coder.decodeInteger(forKey: "NSParagraphStyle.LineBreakStrategy"), 0)))
        if let tabs = coder.decodeObject(of: [NSArray.self, NSTextTab.self], forKey: "NSTabStops") as? [NSTextTab] { v.tabStops = tabs }
        values = v
    }

    /// Paragraph styles archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the values.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let v = values
        if v.alignment != .left { coder.encode(v.alignment.coreTextArchiveNumber, forKey: "NSAlignment") }
        coder.encode(v.lineBreakMode.rawValue, forKey: "NSLineBreakMode")
        coder.encode(v.baseWritingDirection.rawValue, forKey: "NSWritingDirection")
        for (key, value) in [("NSLineSpacing", v.lineSpacing), ("NSParagraphSpacing", v.paragraphSpacing), ("NSParagraphSpacingBefore", v.paragraphSpacingBefore),
                             ("NSFirstLineHeadIndent", v.firstLineHeadIndent), ("NSHeadIndent", v.headIndent), ("NSTailIndent", v.tailIndent),
                             ("NSLineHeightMultiple", v.lineHeightMultiple), ("NSMinLineHeight", v.minimumLineHeight), ("NSMaxLineHeight", v.maximumLineHeight),
                             ("NSDefaultTabInterval", v.defaultTabInterval)] {
            coder.encode(Double(value), forKey: key)
        }
        coder.encode(v.hyphenationFactor, forKey: "NSHyphenationFactor")
        coder.encode(v.usesDefaultHyphenation, forKey: "NSUsesDefaultHyphenation")
        coder.encode(v.allowsDefaultTighteningForTruncation, forKey: "NSAllowsTighteningForTruncation")
        coder.encode(Int(v.lineBreakStrategy.rawValue), forKey: "NSParagraphStyle.LineBreakStrategy")
        coder.encode(v.tabStops as NSArray, forKey: "NSTabStops")
    }

    /// The shared default style.
    @objc(defaultParagraphStyle) class var `default`: NSParagraphStyle { sharedDefaultStyle }

    /// Right to left for the languages written that way, left to right otherwise.
    @objc(defaultWritingDirectionForLanguage:) class func defaultWritingDirection(forLanguage languageName: String?) -> NSWritingDirection {
        let language = languageName ?? Locale.preferredLanguages.first ?? "en"
        return Locale.Language(identifier: language).characterDirection == .rightToLeft ? .rightToLeft : .leftToRight
    }

    @objc var alignment: NSTextAlignment { values.alignment }
    @objc var lineBreakMode: NSLineBreakMode { values.lineBreakMode }
    @objc var lineSpacing: CGFloat { values.lineSpacing }
    @objc var paragraphSpacing: CGFloat { values.paragraphSpacing }
    @objc var paragraphSpacingBefore: CGFloat { values.paragraphSpacingBefore }
    @objc var firstLineHeadIndent: CGFloat { values.firstLineHeadIndent }
    @objc var headIndent: CGFloat { values.headIndent }
    @objc var tailIndent: CGFloat { values.tailIndent }
    @objc var lineHeightMultiple: CGFloat { values.lineHeightMultiple }
    @objc var minimumLineHeight: CGFloat { values.minimumLineHeight }
    @objc var maximumLineHeight: CGFloat { values.maximumLineHeight }
    @objc var baseWritingDirection: NSWritingDirection { values.baseWritingDirection }
    @objc var hyphenationFactor: Float { values.hyphenationFactor }
    @objc var usesDefaultHyphenation: Bool { values.usesDefaultHyphenation }
    @objc var tabStops: [NSTextTab] { values.tabStops }
    @objc var defaultTabInterval: CGFloat { values.defaultTabInterval }
    @objc var textLists: [NSTextList] { values.textLists }
    @objc var textBlocks: [NSTextBlock] { values.textBlocks }
    /// QUIRK: true by default; observed on Mac Catalyst 27.0, pinned by TextTests.
    @objc var allowsDefaultTighteningForTruncation: Bool { values.allowsDefaultTighteningForTruncation }
    @objc var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy { values.lineBreakStrategy }

    /// An immutable style is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        if !(self is NSMutableParagraphStyle) { return self }
        let copy = NSParagraphStyle()
        copy.values = values
        return copy
    }

    /// A style that can be changed, with the same values.
    @objc(mutableCopyWithZone:) func mutableCopy(with zone: NSZone?) -> Any {
        let copy = NSMutableParagraphStyle()
        copy.values = values
        return copy
    }

    /// Equal when every value is, whether mutable or not.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSParagraphStyle else { return false }
        return other === self || values.same(as: other.values)
    }

    /// Equal styles hash alike.
    @objc public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(values.alignment)
        hasher.combine(values.lineSpacing)
        hasher.combine(values.headIndent)
        hasher.combine(values.tabStops.count)
        return hasher.finalize()
    }
}

private let sharedDefaultStyle = NSParagraphStyle()

@objc @implementation
extension NSMutableParagraphStyle {
    @objc public override var alignment: NSTextAlignment {
        get { values.alignment }
        set { values.alignment = newValue }
    }
    @objc public override var lineBreakMode: NSLineBreakMode {
        get { values.lineBreakMode }
        set { values.lineBreakMode = newValue }
    }
    @objc public override var lineSpacing: CGFloat {
        get { values.lineSpacing }
        set { values.lineSpacing = newValue }
    }
    @objc public override var paragraphSpacing: CGFloat {
        get { values.paragraphSpacing }
        set { values.paragraphSpacing = newValue }
    }
    @objc public override var paragraphSpacingBefore: CGFloat {
        get { values.paragraphSpacingBefore }
        set { values.paragraphSpacingBefore = newValue }
    }
    @objc public override var firstLineHeadIndent: CGFloat {
        get { values.firstLineHeadIndent }
        set { values.firstLineHeadIndent = newValue }
    }
    @objc public override var headIndent: CGFloat {
        get { values.headIndent }
        set { values.headIndent = newValue }
    }
    @objc public override var tailIndent: CGFloat {
        get { values.tailIndent }
        set { values.tailIndent = newValue }
    }
    @objc public override var lineHeightMultiple: CGFloat {
        get { values.lineHeightMultiple }
        set { values.lineHeightMultiple = newValue }
    }
    @objc public override var minimumLineHeight: CGFloat {
        get { values.minimumLineHeight }
        set { values.minimumLineHeight = newValue }
    }
    @objc public override var maximumLineHeight: CGFloat {
        get { values.maximumLineHeight }
        set { values.maximumLineHeight = newValue }
    }
    @objc public override var baseWritingDirection: NSWritingDirection {
        get { values.baseWritingDirection }
        set { values.baseWritingDirection = newValue }
    }
    @objc public override var hyphenationFactor: Float {
        get { values.hyphenationFactor }
        set { values.hyphenationFactor = newValue }
    }
    @objc public override var usesDefaultHyphenation: Bool {
        get { values.usesDefaultHyphenation }
        set { values.usesDefaultHyphenation = newValue }
    }
    /// The stops as given, in their order.
    /// Setting nil, which the system takes to mean the default stops, arrives here as an empty list and clears them.
    @objc public override var tabStops: [NSTextTab] {
        get { values.tabStops }
        set { values.tabStops = newValue }
    }
    @objc public override var defaultTabInterval: CGFloat {
        get { values.defaultTabInterval }
        set { values.defaultTabInterval = newValue }
    }
    @objc public override var textLists: [NSTextList] {
        get { values.textLists }
        set { values.textLists = newValue }
    }
    @objc public override var textBlocks: [NSTextBlock] {
        get { values.textBlocks }
        set { values.textBlocks = newValue }
    }
    @objc public override var allowsDefaultTighteningForTruncation: Bool {
        get { values.allowsDefaultTighteningForTruncation }
        set { values.allowsDefaultTighteningForTruncation = newValue }
    }
    @objc public override var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy {
        get { values.lineBreakStrategy }
        set { values.lineBreakStrategy = newValue }
    }

    /// Puts the stop after those at or before its location.
    /// QUIRK: a right stop at 50 added to the default stops lands between 28 and 56; observed on Mac Catalyst 27.0,
    /// pinned by TextTests.
    @objc(addTabStop:) func addTabStop(_ anObject: NSTextTab) {
        let index = values.tabStops.firstIndex { $0.location > anObject.location } ?? values.tabStops.count
        values.tabStops.insert(anObject, at: index)
    }

    /// Removes every stop equal to this one.
    @objc(removeTabStop:) func removeTabStop(_ anObject: NSTextTab) {
        values.tabStops.removeAll { $0.isEqual(anObject) }
    }

    /// Takes all the values of the style.
    @objc(setParagraphStyle:) func setParagraphStyle(_ obj: NSParagraphStyle) { values = obj.values }
}
