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
    var baseWritingDirection = NSWritingDirection.natural
    var hyphenationFactor: Float = 0
    var usesDefaultHyphenation = false
    var tabStops: [NSTextTab] = defaultTabStops
    var defaultTabInterval: CGFloat = 0
    var textLists: [NSTextList] = []
    var textBlocks: [NSTextBlock] = []
    var allowsDefaultTighteningForTruncation = true
    var lineBreakStrategy = NSParagraphStyle.LineBreakStrategy(rawValue: 0)
    var tighteningFactorForTruncation: Float = 0
    var headerLevel = 0

    static func == (a: ParagraphValues, b: ParagraphValues) -> Bool {
        a.lineSpacing == b.lineSpacing && a.paragraphSpacing == b.paragraphSpacing && a.paragraphSpacingBefore == b.paragraphSpacingBefore
            && a.alignment == b.alignment && a.firstLineHeadIndent == b.firstLineHeadIndent && a.headIndent == b.headIndent
            && a.tailIndent == b.tailIndent && a.lineBreakMode == b.lineBreakMode && a.minimumLineHeight == b.minimumLineHeight
            && a.maximumLineHeight == b.maximumLineHeight && a.lineHeightMultiple == b.lineHeightMultiple
            && a.baseWritingDirection == b.baseWritingDirection && a.hyphenationFactor == b.hyphenationFactor
            && a.usesDefaultHyphenation == b.usesDefaultHyphenation && a.tabStops == b.tabStops && a.defaultTabInterval == b.defaultTabInterval
            && a.textLists == b.textLists && a.textBlocks == b.textBlocks
            && a.allowsDefaultTighteningForTruncation == b.allowsDefaultTighteningForTruncation
            && a.lineBreakStrategy == b.lineBreakStrategy && a.tighteningFactorForTruncation == b.tighteningFactorForTruncation
            && a.headerLevel == b.headerLevel
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(lineSpacing)
        hasher.combine(alignment)
        hasher.combine(headIndent)
        hasher.combine(tabStops.count)
    }
}

/// The tab stops of a style that sets none: twelve left stops, 28 points apart.
/// QUIRK: twelve left tab stops at 28, 56 ... 336 points; observed on macOS 27.0.1 through NSParagraphStyle.default, pinned by TextBlockTests.
private let defaultTabStops: [NSTextTab] = (1...12).map { NSTextTab(textAlignment: .left, location: CGFloat($0 * 28), options: [:]) }

@objc @implementation
extension NSTextTab {
    private var tabAlignment = NSTextAlignment.left
    private var tabLocation: CGFloat = 0
    private var tabOptions: [NSTextTab.OptionKey: Any] = [:]

    /// The decimal separator of the locale, or of the current locale.
    @objc(columnTerminatorsForLocale:) class func columnTerminators(for aLocale: Locale?) -> CharacterSet {
        CharacterSet(charactersIn: (aLocale ?? Locale.current).decimalSeparator ?? ".")
    }

    /// A stop at the location with the alignment and options.
    @objc(initWithTextAlignment:location:options:) init(textAlignment alignment: NSTextAlignment, location loc: CGFloat, options: [NSTextTab.OptionKey: Any]) {
        tabAlignment = alignment
        tabLocation = loc
        tabOptions = options
        super.init()
    }

    /// A stop of a type: a decimal stop has the natural alignment and ends its column at the current locale's decimal separator.
    /// QUIRK: right stops align right, center stops center, and decimal stops have the natural alignment, with the column terminators as their option; observed on macOS 27.0.1, pinned by TextBlockTests.
    @objc(initWithType:location:) convenience init(type: NSParagraphStyle.TextTabType, location loc: CGFloat) {
        switch type {
        case .rightTabStopType: self.init(textAlignment: .right, location: loc, options: [:])
        case .centerTabStopType: self.init(textAlignment: .center, location: loc, options: [:])
        case .decimalTabStopType:
            self.init(textAlignment: .natural, location: loc, options: [NSTextTab.OptionKey(rawValue: "NSTabColumnTerminatorsAttributeName"): NSTextTab.columnTerminators(for: nil)])
            tabDecimal = true
        default: self.init(textAlignment: .left, location: loc, options: [:])
        }
    }

    private var tabDecimal = false

    /// Reads a stop from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        tabLocation = CGFloat(coder.decodeDouble(forKey: "NSLocation"))
        switch coder.decodeInteger(forKey: "NSTextAlignment") {
        case 1: tabAlignment = .right
        case 2: tabAlignment = .center
        case 3: tabAlignment = .justified
        case 4: tabAlignment = .natural
        default: tabAlignment = .left
        }
        if let options = coder.decodeObject(of: [NSDictionary.self, NSString.self, NSCharacterSet.self], forKey: "NSTabOptions") as? [NSTextTab.OptionKey: Any] {
            tabOptions = options
        }
        tabDecimal = coder.decodeInteger(forKey: "NSType") == 3
    }

    /// Writes the stop to an archive.
    /// QUIRK: the options are written even when there are none; observed on macOS 27.0.1, pinned by PrivateClassTests.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(tabLocation), forKey: "NSLocation")
        let alignment = [NSTextAlignment.left, .right, .center, .justified, .natural].firstIndex(of: tabAlignment) ?? 0
        if alignment != 0 { coder.encode(alignment, forKey: "NSTextAlignment") }
        coder.encode(tabOptions, forKey: "NSTabOptions")
        if tabStopType != .leftTabStopType { coder.encode(Int(tabStopType.rawValue), forKey: "NSType") }
    }

    /// Stops archive securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }

    @objc var alignment: NSTextAlignment { tabAlignment }
    @objc var location: CGFloat { tabLocation }
    @objc var options: [NSTextTab.OptionKey: Any] { tabOptions }

    /// The type the alignment stands for; decimal only for a stop made as one.
    /// QUIRK: a right stop made with column terminators as its option is still a right stop; observed on macOS 27.0.1, pinned by TextBlockTests.
    @objc var tabStopType: NSParagraphStyle.TextTabType {
        if tabDecimal { return .decimalTabStopType }
        switch tabAlignment {
        case .right: return .rightTabStopType
        case .center: return .centerTabStopType
        default: return .leftTabStopType
        }
    }

    /// Equal when alignment, location and the number of options are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSTextTab else { return false }
        return other.tabAlignment == tabAlignment && other.tabLocation == tabLocation && other.tabOptions.count == tabOptions.count
    }

    /// A hash of the location.
    @objc public override var hash: Int { tabLocation.hashValue }

    /// A tab stop does not change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

@objc @implementation
extension NSParagraphStyle {
    @nonobjc var values = ParagraphValues()

    /// A style with the default values.
    @objc override init() { super.init() }

    /// Reads a style from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        values = ParagraphValues(archive: coder)
    }

    /// Writes the style to an archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { values.write(coder, defaultTabStops: values.tabStops == defaultTabStops) }

    /// Styles archive securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }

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
    /// The writing direction.
    @objc var baseWritingDirection: NSWritingDirection { values.baseWritingDirection }
    /// The hyphenation factor.
    @objc var hyphenationFactor: Float { values.hyphenationFactor }
    /// Whether the system's hyphenation applies.
    @objc var usesDefaultHyphenation: Bool { values.usesDefaultHyphenation }
    /// The tab stops.
    @objc var tabStops: [NSTextTab] { values.tabStops }
    /// The interval of tabs after the last stop.
    @objc var defaultTabInterval: CGFloat { values.defaultTabInterval }
    /// The lists.
    @objc var textLists: [NSTextList] { values.textLists }
    /// The blocks.
    @objc var textBlocks: [NSTextBlock] { values.textBlocks }
    /// Whether tightening before truncation is allowed.
    /// QUIRK: true by default; observed on macOS 27.0.1, pinned by TextBlockTests.
    @objc var allowsDefaultTighteningForTruncation: Bool { values.allowsDefaultTighteningForTruncation }
    /// The line break strategy.
    @objc var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy { values.lineBreakStrategy }
    /// The tightening factor.
    @objc var tighteningFactorForTruncation: Float { values.tighteningFactorForTruncation }
    /// The heading level.
    @objc var headerLevel: Int { values.headerLevel }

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
    /// The tab stops as given, in their order.
    /// QUIRK: stops set together keep their order, not sorted by location; observed on macOS 27.0.1, pinned by TextBlockTests.
    @objc public override var tabStops: [NSTextTab] {
        get { values.tabStops }
        set { values.tabStops = newValue }
    }
    @objc public override var defaultTabInterval: CGFloat {
        get { values.defaultTabInterval }
        set { values.defaultTabInterval = newValue }
    }
    @objc public override var allowsDefaultTighteningForTruncation: Bool {
        get { values.allowsDefaultTighteningForTruncation }
        set { values.allowsDefaultTighteningForTruncation = newValue }
    }
    @objc public override var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy {
        get { values.lineBreakStrategy }
        set { values.lineBreakStrategy = newValue }
    }
    @objc public override var textLists: [NSTextList] {
        get { values.textLists }
        set { values.textLists = newValue }
    }
    @objc public override var textBlocks: [NSTextBlock] {
        get { values.textBlocks }
        set { values.textBlocks = newValue }
    }
    @objc public override var tighteningFactorForTruncation: Float {
        get { values.tighteningFactorForTruncation }
        set { values.tighteningFactorForTruncation = newValue }
    }
    @objc public override var headerLevel: Int {
        get { values.headerLevel }
        set { values.headerLevel = newValue }
    }

    /// Puts the stop after those at or before its location.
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
#endif
