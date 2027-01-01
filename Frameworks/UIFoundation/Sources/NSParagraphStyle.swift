import Foundation
import CoreGraphics

// Paragraph styles and their tab stops. A style is a value: the immutable
// class is its own copy, and two styles with the same values are equal.
//
// The defaults and the archives were read from the system's styles on macOS
// 27.0 and Mac Catalyst 27.0, which agree but for the tightening factor (see
// `keptFactor`). An archive leaves out every number that is 0, which is how
// a reader takes a missing one.

/// The tab stops of a style that sets none.
/// QUIRK: twelve left stops, 28 points apart (28 to 336); observed through `NSParagraphStyle.default` on macOS
/// 27.0 and Mac Catalyst 27.0, pinned by ParagraphStyleTests.
private let defaultTabStops: [NSTextTab] = (1...12).map { NSTextTab(textAlignment: TextAlignmentNumber.left, location: CGFloat($0 * 28), options: [:]) }

/// The key of a tab stop's option that names the characters ending its column.
private let columnTerminatorsKey = "NSTabColumnTerminatorsAttributeName"

/// The values of a paragraph style.
struct ParagraphValues {
    var lineSpacing: CGFloat = 0
    var paragraphSpacing: CGFloat = 0
    var paragraphSpacingBefore: CGFloat = 0
    var alignment = TextAlignmentNumber.natural
    var firstLineHeadIndent: CGFloat = 0
    var headIndent: CGFloat = 0
    var tailIndent: CGFloat = 0
    var lineBreakMode: UInt = 0
    var minimumLineHeight: CGFloat = 0
    var maximumLineHeight: CGFloat = 0
    var lineHeightMultiple: CGFloat = 0
    /// Natural is -1, left to right 0 and right to left 1.
    var baseWritingDirection = -1
    var hyphenationFactor: Float = 0
    var usesDefaultHyphenation = false
    var tabStops: [NSTextTab] = defaultTabStops
    var defaultTabInterval: CGFloat = 0
    /// The lists and blocks, in the arrays they were given in; nil when none was given.
    /// QUIRK: an array that was given is archived even when it is empty, a style that was given blocks, even
    /// none, is not equal to one that was given no array, and lists that were given as none change no
    /// equality; observed on macOS 27.0 and Mac Catalyst 27.0, pinned by ParagraphStyleTests.
    var textLists: NSArray?
    var textBlocks: NSArray?
    /// QUIRK: true in a new style, and false in one read from an archive that does not say; observed on macOS
    /// 27.0 and Mac Catalyst 27.0, pinned by ParagraphStyleTests.
    var allowsDefaultTighteningForTruncation = true
    var lineBreakStrategy: UInt = 0
    var headerLevel = 0
    /// Whether the style has had one of the values `keepExtras` is called for.
    var hasExtras = false
    /// The tightening factor the style keeps for itself; nil when it follows the process's default.
    /// QUIRK: a factor that was set is archived and counts in equality, even when it is the default one, so a
    /// style whose factor was set to 0.05 in a UIKit process is not equal to a new one; in an AppKit process,
    /// where the default is 0, a factor of 0 is not told from none. Observed on Mac Catalyst 27.0 and macOS
    /// 27.0, pinned by ParagraphStyleTests.
    var keptFactor: Float?

    var tighteningFactor: Float { keptFactor ?? ParagraphValues.defaultTighteningFactor }

    /// A factor as a style keeps it.
    static func kept(_ factor: Float) -> Float? { Kit.isUIKit || factor != 0 ? factor : nil }

    /// Called when the style is given a paragraph spacing before, a hyphenation factor, default hyphenation, a
    /// line break strategy, a heading level, lists or blocks.
    /// QUIRK: the first of these that is not 0 makes a style that had none keep the default tightening factor
    /// as its own, so that it is archived from then on; a style read from an archive that held one of them and
    /// no factor keeps none. Observed on Mac Catalyst 27.0, pinned by ParagraphStyleTests.
    mutating func keepExtras() {
        guard !hasExtras else { return }
        hasExtras = true
        keptFactor = ParagraphValues.kept(ParagraphValues.defaultTighteningFactor)
    }

    /// QUIRK: 0.05 in a UIKit process and 0 in an AppKit one, in a new style and in one whose archive does not
    /// say; observed on Mac Catalyst 27.0 and macOS 27.0, pinned by ParagraphStyleTests.
    static var defaultTighteningFactor: Float { Kit.isUIKit ? 0.05 : 0 }

    /// Whether two styles' values are the same; stops, lists and blocks are compared as objects.
    func same(as other: ParagraphValues) -> Bool {
        alignment == other.alignment && lineBreakMode == other.lineBreakMode && lineSpacing == other.lineSpacing
            && paragraphSpacing == other.paragraphSpacing && paragraphSpacingBefore == other.paragraphSpacingBefore
            && firstLineHeadIndent == other.firstLineHeadIndent && headIndent == other.headIndent && tailIndent == other.tailIndent
            && lineHeightMultiple == other.lineHeightMultiple && minimumLineHeight == other.minimumLineHeight
            && maximumLineHeight == other.maximumLineHeight && baseWritingDirection == other.baseWritingDirection
            && hyphenationFactor == other.hyphenationFactor && usesDefaultHyphenation == other.usesDefaultHyphenation
            && tabStops == other.tabStops && defaultTabInterval == other.defaultTabInterval
            && (textLists ?? NSArray()).isEqual(other.textLists ?? NSArray())
            && (textBlocks == nil) == (other.textBlocks == nil) && (textBlocks ?? NSArray()).isEqual(other.textBlocks ?? NSArray())
            && allowsDefaultTighteningForTruncation == other.allowsDefaultTighteningForTruncation
            && lineBreakStrategy == other.lineBreakStrategy && keptFactor == other.keptFactor
            && headerLevel == other.headerLevel
    }

    init() {}

    /// The values as a style's description gives them.
    var text: String {
        func number(_ value: CGFloat) -> String { String(format: "%g", Double(value)) }
        let modes = ["WordWrapping", "CharWrapping", "Clipping", "TruncatingHead", "TruncatingTail", "TruncatingMiddle"]
        let directions = [-1: "Natural", 0: "LeftToRight", 1: "RightToLeft"]
        return "Alignment \(TextAlignmentNumber.name(alignment) ?? "\(alignment)"), LineSpacing \(number(lineSpacing)), "
            + "ParagraphSpacing \(number(paragraphSpacing)), ParagraphSpacingBefore \(number(paragraphSpacingBefore)), HeadIndent \(number(headIndent)), "
            + "TailIndent \(number(tailIndent)), FirstLineHeadIndent \(number(firstLineHeadIndent)), "
            + "LineHeight \(number(minimumLineHeight))/\(number(maximumLineHeight)), LineHeightMultiple \(number(lineHeightMultiple)) "
            + "LineBreakMode \(lineBreakMode < 6 ? modes[Int(lineBreakMode)] : "\(lineBreakMode)"), Tabs \((tabStops as NSArray).description), "
            + "DefaultTabInterval \(number(defaultTabInterval)), Blocks \((textBlocks ?? NSArray()).description), Lists \((textLists ?? NSArray()).description), "
            + "BaseWritingDirection \(directions[baseWritingDirection] ?? "\(baseWritingDirection)"), HyphenationFactor \(number(CGFloat(hyphenationFactor))), "
            + "TighteningForTruncation \(allowsDefaultTighteningForTruncation ? "YES" : "NO"), HeaderLevel \(headerLevel) LineBreakStrategy \(lineBreakStrategy)"
            + "\(usesDefaultHyphenation ? ", UsesDefaultHyphenation YES" : "") PresentationIntents \(NSArray().description) "
            + "ListIntentOrdinal 0 CodeBlockIntentLanguageHint ''"
    }

    /// Reads a style's values; what the archive leaves out is 0, or the value named here.
    init(archive coder: NSCoder) {
        alignment = TextAlignmentNumber.read(coder.decodeInteger(forKey: "NSAlignment"))
        lineSpacing = coder.decodeDouble(forKey: "NSLineSpacing")
        paragraphSpacing = coder.decodeDouble(forKey: "NSParagraphSpacing")
        paragraphSpacingBefore = coder.decodeDouble(forKey: "NSParagraphSpacingBefore")
        firstLineHeadIndent = coder.decodeDouble(forKey: "NSFirstLineHeadIndent")
        headIndent = coder.decodeDouble(forKey: "NSHeadIndent")
        tailIndent = coder.decodeDouble(forKey: "NSTailIndent")
        lineBreakMode = UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSLineBreakMode"))
        minimumLineHeight = coder.decodeDouble(forKey: "NSMinLineHeight")
        maximumLineHeight = coder.decodeDouble(forKey: "NSMaxLineHeight")
        lineHeightMultiple = coder.decodeDouble(forKey: "NSLineHeightMultiple")
        // QUIRK: the direction is archived as one more than its number, so that natural is the missing value,
        // and a number that names none reads as left to right (5 does); observed on macOS 27.0 and Mac
        // Catalyst 27.0, pinned by ParagraphStyleTests.
        let direction = coder.decodeInteger(forKey: "NSWritingDirection") - 1
        baseWritingDirection = (-1...1).contains(direction) ? direction : 0
        hyphenationFactor = coder.decodeFloat(forKey: "NSHyphenationFactor")
        usesDefaultHyphenation = coder.decodeBool(forKey: "NSUsesDefaultHyphenation")
        if let stops = coder.decodeObject(of: [NSArray.self, NSTextTab.self], forKey: "NSTabStops") as? NSArray {
            tabStops = stops.compactMap { $0 as? NSTextTab }
        }
        defaultTabInterval = coder.decodeDouble(forKey: "NSDefaultTabInterval")
        let lists: [AnyClass] = [NSArray.self] + Kit.classes(named: ["NSTextList"])
        if coder.containsValue(forKey: "NSTextLists") { textLists = coder.decodeObject(of: lists, forKey: "NSTextLists") as? NSArray ?? NSArray() }
        let blocks: [AnyClass] = [NSArray.self] + Kit.classes(named: ["NSTextBlock", "NSTextTableBlock", "NSTextTable"])
        if coder.containsValue(forKey: "NSTextBlocks") { textBlocks = coder.decodeObject(of: blocks, forKey: "NSTextBlocks") as? NSArray ?? NSArray() }
        allowsDefaultTighteningForTruncation = coder.decodeInteger(forKey: "NSAllowsTighteningForTruncation") != 0
        if coder.containsValue(forKey: "NSTighteningFactorForTruncation") {
            keptFactor = ParagraphValues.kept(coder.decodeFloat(forKey: "NSTighteningFactorForTruncation"))
        }
        lineBreakStrategy = UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSLineBreakStrategy"))
        headerLevel = coder.decodeInteger(forKey: "NSHeaderLevel")
        hasExtras = keptFactor != nil || paragraphSpacingBefore != 0 || hyphenationFactor != 0 || usesDefaultHyphenation
            || lineBreakStrategy != 0 || headerLevel != 0 || textLists != nil || textBlocks != nil
    }

    /// Writes the values that are not what a reader takes a missing one for. The default tab stops are written as none.
    func write(_ coder: NSCoder) {
        for (value, key) in [(TextAlignmentNumber.written(alignment), "NSAlignment"), (Int(bitPattern: lineBreakMode), "NSLineBreakMode"),
                             (baseWritingDirection + 1, "NSWritingDirection"), (Int(bitPattern: lineBreakStrategy), "NSLineBreakStrategy"),
                             (headerLevel, "NSHeaderLevel"), (allowsDefaultTighteningForTruncation ? 1 : 0, "NSAllowsTighteningForTruncation")]
        where value != 0 { coder.encode(value, forKey: key) }
        for (value, key) in [(lineSpacing, "NSLineSpacing"), (paragraphSpacing, "NSParagraphSpacing"), (paragraphSpacingBefore, "NSParagraphSpacingBefore"),
                             (firstLineHeadIndent, "NSFirstLineHeadIndent"), (headIndent, "NSHeadIndent"), (tailIndent, "NSTailIndent"),
                             (minimumLineHeight, "NSMinLineHeight"), (maximumLineHeight, "NSMaxLineHeight"), (lineHeightMultiple, "NSLineHeightMultiple"),
                             (defaultTabInterval, "NSDefaultTabInterval")] where value != 0 { coder.encode(Double(value), forKey: key) }
        if hyphenationFactor != 0 { coder.encode(hyphenationFactor, forKey: "NSHyphenationFactor") }
        if let keptFactor { coder.encode(keptFactor, forKey: "NSTighteningFactorForTruncation") }
        if usesDefaultHyphenation { coder.encode(true, forKey: "NSUsesDefaultHyphenation") }
        coder.encode(tabStops == defaultTabStops ? nil : tabStops as NSArray, forKey: "NSTabStops")
        if let textLists { coder.encode(textLists, forKey: "NSTextLists") }
        if let textBlocks { coder.encode(textBlocks, forKey: "NSTextBlocks") }
    }
}

@objc @implementation
extension NSTextTab {
    @nonobjc private var tabAlignment = TextAlignmentNumber.left
    @nonobjc private var tabLocation: CGFloat = 0
    @nonobjc private var tabOptions: [String: Any] = [:]
    /// Whether the stop was made, or archived, as a decimal stop.
    @nonobjc private var tabDecimal = false

    /// The decimal separator of the locale, or of the current locale.
    @objc(columnTerminatorsForLocale:) class func columnTerminators(for aLocale: Locale?) -> CharacterSet {
        CharacterSet(charactersIn: (aLocale ?? Locale.current).decimalSeparator ?? ".")
    }

    @objc(initWithTextAlignment:location:options:) init(textAlignment alignment: Int, location loc: CGFloat, options: [String: Any]) {
        tabAlignment = alignment
        tabLocation = loc
        tabOptions = options
        super.init()
    }

    /// QUIRK: a right stop aligns right and a center stop centers; a decimal stop has the natural alignment and
    /// the current locale's column terminators as its option; observed on macOS 27.0 and Mac Catalyst 27.0,
    /// pinned by ParagraphStyleTests.
    @objc(initWithType:location:) convenience init(type: UInt, location loc: CGFloat) {
        switch type {
        case 1: self.init(textAlignment: TextAlignmentNumber.right, location: loc, options: [:])
        case 2: self.init(textAlignment: TextAlignmentNumber.center, location: loc, options: [:])
        case 3:
            self.init(textAlignment: TextAlignmentNumber.natural, location: loc, options: [columnTerminatorsKey: NSTextTab.columnTerminators(for: nil)])
            tabDecimal = true
        default: self.init(textAlignment: TextAlignmentNumber.left, location: loc, options: [:])
        }
    }

    /// QUIRK: the alignment is under `NSTextAlignment`, in the archive's numbering; without it the old type
    /// `NSType` gives it: right for 1, center for 2 and natural for 3, a decimal stop. The options are under
    /// `NSTabOptions`. Observed by unarchiving tab stops on macOS 27.0 and Mac Catalyst 27.0, pinned by
    /// ParagraphStyleTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        tabLocation = CGFloat(coder.decodeDouble(forKey: "NSLocation"))
        let type = coder.decodeInteger(forKey: "NSType")
        if coder.containsValue(forKey: "NSTextAlignment") {
            tabAlignment = TextAlignmentNumber.read(coder.decodeInteger(forKey: "NSTextAlignment"))
        } else {
            tabAlignment = [1: TextAlignmentNumber.right, 2: TextAlignmentNumber.center, 3: TextAlignmentNumber.natural][type] ?? TextAlignmentNumber.left
        }
        tabDecimal = type == 3
        if let options = coder.decodeObject(of: [NSDictionary.self, NSString.self, NSCharacterSet.self, NSNumber.self], forKey: "NSTabOptions") as? [String: Any] {
            tabOptions = options
        }
    }

    @objc class var supportsSecureCoding: Bool { true }

    /// QUIRK: the options are written even when there are none, the alignment only when it is not left, and
    /// the old type for a right, a center and a decimal stop; observed on macOS 27.0 and Mac Catalyst 27.0,
    /// pinned by ParagraphStyleTests.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(tabLocation), forKey: "NSLocation")
        let alignment = TextAlignmentNumber.written(tabAlignment)
        if alignment != 0 { coder.encode(alignment, forKey: "NSTextAlignment") }
        coder.encode(tabOptions as NSDictionary, forKey: "NSTabOptions")
        if tabStopType != 0 { coder.encode(Int(tabStopType), forKey: "NSType") }
    }

    @objc var alignment: Int { tabAlignment }
    @objc var location: CGFloat { tabLocation }
    @objc var options: [String: Any] { tabOptions }

    /// Left 0, right 1, center 2 and decimal 3; decimal only for a stop made or archived as one.
    @objc var tabStopType: UInt {
        if tabDecimal { return 3 }
        switch tabAlignment {
        case TextAlignmentNumber.right: return 1
        case TextAlignmentNumber.center: return 2
        default: return 0
        }
    }

    /// Equal when the alignment, the location and the options are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSTextTab else { return false }
        return other.tabAlignment == tabAlignment && other.tabLocation == tabLocation && (tabOptions as NSDictionary).isEqual(to: other.tabOptions)
    }

    @objc public override var hash: Int { tabLocation.hashValue }

    /// A tab stop does not change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// The location, the first letter of the alignment (or D for a decimal stop), and the options if there are any.
    /// Observed on macOS 27.0 and Mac Catalyst 27.0, pinned by ParagraphStyleTests.
    @objc public override var description: String {
        let letter = tabDecimal ? "D" : TextAlignmentNumber.name(tabAlignment).map { String($0.prefix(1)) } ?? "\(tabAlignment)"
        return String(format: "%g", Double(tabLocation)) + letter + (tabOptions.isEmpty ? "" : (tabOptions as NSDictionary).description)
    }
}

@objc @implementation
extension NSParagraphStyle {
    @nonobjc fileprivate final var values = ParagraphValues()

    @objc override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        values = ParagraphValues(archive: coder)
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { values.write(coder) }

    @objc(defaultParagraphStyle) class var `default`: NSParagraphStyle { sharedDefaultStyle }

    @nonobjc private static func isRightToLeft(_ language: String) -> Bool { Locale.Language(identifier: language).characterDirection == .rightToLeft }

    /// The direction of the user's own text, read once.
    /// QUIRK: it is right to left when the user's settings turn text that way (`AppleTextDirection`, which the system sets for a
    /// language written so) and the program is shown in such a language, or in any with `NSForceRightToLeftWritingDirection`; a
    /// preferred language alone does not decide. What was read first stays for the life of the process. Observed by running a
    /// program with these settings and languages as arguments on Mac Catalyst 27.0, pinned by runWritingDirectionTests of
    /// UIKit's tests.
    @nonobjc private static let userDirection: Int = {
        let settings = UserDefaults.standard
        guard settings.bool(forKey: "AppleTextDirection") else { return 0 }
        return settings.bool(forKey: "NSForceRightToLeftWritingDirection") || isRightToLeft(Bundle.main.preferredLocalizations.first ?? "en") ? 1 : 0
    }()

    /// Right to left for the languages written that way, left to right otherwise; for no language, the user's own direction.
    @objc(defaultWritingDirectionForLanguage:) class func defaultWritingDirection(forLanguage languageName: String?) -> Int {
        guard let languageName else { return userDirection }
        return isRightToLeft(languageName) ? 1 : 0
    }

    @objc var lineSpacing: CGFloat { values.lineSpacing }
    @objc var paragraphSpacing: CGFloat { values.paragraphSpacing }
    @objc var alignment: Int { values.alignment }
    @objc var headIndent: CGFloat { values.headIndent }
    @objc var tailIndent: CGFloat { values.tailIndent }
    @objc var firstLineHeadIndent: CGFloat { values.firstLineHeadIndent }
    @objc var minimumLineHeight: CGFloat { values.minimumLineHeight }
    @objc var maximumLineHeight: CGFloat { values.maximumLineHeight }
    @objc var lineBreakMode: UInt { values.lineBreakMode }
    @objc var baseWritingDirection: Int { values.baseWritingDirection }
    @objc var lineHeightMultiple: CGFloat { values.lineHeightMultiple }
    @objc var paragraphSpacingBefore: CGFloat { values.paragraphSpacingBefore }
    @objc var hyphenationFactor: Float { values.hyphenationFactor }
    @objc var usesDefaultHyphenation: Bool { values.usesDefaultHyphenation }
    @objc var tabStops: [NSTextTab]! { values.tabStops }
    @objc var defaultTabInterval: CGFloat { values.defaultTabInterval }
    @objc var allowsDefaultTighteningForTruncation: Bool { values.allowsDefaultTighteningForTruncation }
    @objc var tighteningFactorForTruncation: Float { values.tighteningFactor }
    @objc var headerLevel: Int { values.headerLevel }
    @objc var lineBreakStrategy: UInt { values.lineBreakStrategy }

    /// An immutable style is its own copy; a mutable one's copy is immutable.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        if !(self is NSMutableParagraphStyle) { return self }
        let copy = NSParagraphStyle()
        copy.values = values
        return copy
    }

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

    /// Every value, by name.
    ///
    /// QUIRK: the commas are not everywhere, and it ends in values no property has (presentation intents, a list's ordinal and a
    /// code block's language), which are empty here; observed on macOS 27.0 and Mac Catalyst 27.0, pinned by ParagraphStyleTests.
    @objc public override var description: String { values.text }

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
    /// Said again for the subclass, which an archiver asks by itself.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc public override var lineSpacing: CGFloat {
        get { values.lineSpacing }
        set { values.lineSpacing = newValue }
    }
    @objc public override var paragraphSpacing: CGFloat {
        get { values.paragraphSpacing }
        set { values.paragraphSpacing = newValue }
    }
    @objc public override var alignment: Int {
        get { values.alignment }
        set { values.alignment = newValue }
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
    @objc public override var lineBreakMode: UInt {
        get { values.lineBreakMode }
        set { values.lineBreakMode = newValue }
    }
    @objc public override var minimumLineHeight: CGFloat {
        get { values.minimumLineHeight }
        set { values.minimumLineHeight = newValue }
    }
    @objc public override var maximumLineHeight: CGFloat {
        get { values.maximumLineHeight }
        set { values.maximumLineHeight = newValue }
    }
    @objc public override var baseWritingDirection: Int {
        get { values.baseWritingDirection }
        set { values.baseWritingDirection = newValue }
    }
    @objc public override var lineHeightMultiple: CGFloat {
        get { values.lineHeightMultiple }
        set { values.lineHeightMultiple = newValue }
    }
    @objc public override var paragraphSpacingBefore: CGFloat {
        get { values.paragraphSpacingBefore }
        set {
            if newValue != 0 { values.keepExtras() }
            values.paragraphSpacingBefore = newValue
        }
    }
    @objc public override var hyphenationFactor: Float {
        get { values.hyphenationFactor }
        set {
            if newValue != 0 { values.keepExtras() }
            values.hyphenationFactor = newValue
        }
    }
    @objc public override var usesDefaultHyphenation: Bool {
        get { values.usesDefaultHyphenation }
        set {
            if newValue { values.keepExtras() }
            values.usesDefaultHyphenation = newValue
        }
    }
    /// The stops as given, in their order.
    /// QUIRK: stops set together keep their order, and nil brings the default stops back; observed on macOS
    /// 27.0 and Mac Catalyst 27.0, pinned by ParagraphStyleTests.
    @objc public override var tabStops: [NSTextTab]! {
        get { values.tabStops }
        set { values.tabStops = newValue ?? defaultTabStops }
    }
    @objc public override var defaultTabInterval: CGFloat {
        get { values.defaultTabInterval }
        set { values.defaultTabInterval = newValue }
    }
    @objc public override var allowsDefaultTighteningForTruncation: Bool {
        get { values.allowsDefaultTighteningForTruncation }
        set { values.allowsDefaultTighteningForTruncation = newValue }
    }
    /// QUIRK: a factor of 0 also stops the default tightening, and no other factor brings it back; observed
    /// on macOS 27.0 and Mac Catalyst 27.0, pinned by ParagraphStyleTests.
    @objc public override var tighteningFactorForTruncation: Float {
        get { values.tighteningFactor }
        set {
            values.hasExtras = true
            values.keptFactor = ParagraphValues.kept(newValue)
            if newValue == 0 { values.allowsDefaultTighteningForTruncation = false }
        }
    }
    @objc public override var headerLevel: Int {
        get { values.headerLevel }
        set {
            if newValue != 0 { values.keepExtras() }
            values.headerLevel = newValue
        }
    }
    @objc public override var lineBreakStrategy: UInt {
        get { values.lineBreakStrategy }
        set {
            if newValue != 0 { values.keepExtras() }
            values.lineBreakStrategy = newValue
        }
    }

    /// Puts the stop after those at or before its location.
    /// QUIRK: a right stop at 50 added to the default stops lands between 28 and 56; observed on Mac Catalyst
    /// 27.0, pinned by ParagraphStyleTests.
    @objc(addTabStop:) func addTabStop(_ anObject: NSTextTab) {
        let index = values.tabStops.firstIndex { $0.location > anObject.location } ?? values.tabStops.count
        values.tabStops.insert(anObject, at: index)
    }

    /// Removes every stop equal to this one.
    @objc(removeTabStop:) func removeTabStop(_ anObject: NSTextTab) {
        values.tabStops.removeAll { $0.isEqual(anObject) }
    }

    /// QUIRK: the style then has arrays of lists and blocks, empty when the other had none, so it is not equal
    /// to a style that was given no blocks, the other included; observed on macOS 27.0 and Mac Catalyst 27.0,
    /// pinned by ParagraphStyleTests.
    @objc(setParagraphStyle:) func setParagraphStyle(_ obj: NSParagraphStyle) {
        values = obj.values
        values.keepExtras()
        values.textLists = values.textLists ?? NSArray()
        values.textBlocks = values.textBlocks ?? NSArray()
    }
}

@objc(UIFoundationKeptArrays) @implementation
extension NSParagraphStyle {
    @objc(_compatTextLists) func _compatTextLists() -> Any { values.textLists ?? NSArray() }
    @objc(_compatTextBlocks) func _compatTextBlocks() -> Any { values.textBlocks ?? NSArray() }
}

@objc(UIFoundationKeptArrays) @implementation
extension NSMutableParagraphStyle {
    @objc(_compatSetTextLists:) func _compatSetTextLists(_ lists: Any?) {
        if lists is NSArray { values.keepExtras() }
        values.textLists = lists as? NSArray
    }
    @objc(_compatSetTextBlocks:) func _compatSetTextBlocks(_ blocks: Any?) {
        if blocks is NSArray { values.keepExtras() }
        values.textBlocks = blocks as? NSArray
    }
}
