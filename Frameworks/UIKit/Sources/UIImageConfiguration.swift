import Foundation
import CoreText
import UIKitPrivate

// Image configurations: the traits and locale an image is for, and for
// symbols the size, weight, scale and coloring, over UIKitPrivate's values.

/// A configuration's values, in an object of their own.
final class ImageConfigurationRecord {
    var traits: UITraitCollection?
    var locale: Locale?
    var symbol = SymbolConfigurationValues()

    func take(from other: ImageConfigurationRecord) {
        traits = other.traits
        locale = other.locale
        symbol = other.symbol
    }
}

@objc @implementation
extension UIImage.Configuration {
    @nonobjc final let record = ImageConfigurationRecord()

    @objc override init() { super.init() }

    /// A configuration of this one's class with these values.
    @nonobjc final func making(_ change: (ImageConfigurationRecord) -> Void) -> Self {
        let made = (type(of: self) as NSObject.Type).init() as! Self
        made.record.take(from: record)
        change(made.record)
        return made
    }

    @objc var traitCollection: UITraitCollection? { record.traits }

    @objc(configurationWithTraitCollection:) func withTraitCollection(_ traitCollection: UITraitCollection?) -> Self {
        making { $0.traits = traitCollection }
    }

    @objc(configurationWithTraitCollection:) class func configuration(traitCollection: UITraitCollection?) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.take(from: UIImage.Configuration(traitCollection: traitCollection).record)
        return made
    }

    @objc var locale: Locale? { record.locale }

    @objc(configurationWithLocale:) func withLocale(_ locale: Locale?) -> Self {
        making { $0.locale = locale }
    }

    @objc(configurationWithLocale:) class func configuration(locale: Locale?) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.take(from: UIImage.Configuration(locale: locale).record)
        return made
    }

    /// The other's traits laid over these, its locale if it has one, and its
    /// symbol values over these.
    @objc(configurationByApplyingConfiguration:) func applying(_ otherConfiguration: UIImage.Configuration?) -> Self {
        making { made in
            guard let other = otherConfiguration?.record else { return }
            if let traits = other.traits {
                made.traits = made.traits.map { UITraitCollection(traitsFrom: [$0, traits]) } ?? traits
            }
            if let locale = other.locale { made.locale = locale }
            made.symbol = made.symbol.applying(other.symbol)
        }
    }

    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the traits, the locale and the symbol values under the keys the
    /// system uses; values left unspecified are not written. The keys were
    /// recorded by archiving configurations on Mac Catalyst 27.0, pinned by
    /// runContainerArchivingTests.
    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        if let traits = record.traits { coder.encode(traits, forKey: "UITraitCollection") }
        if let locale = record.locale { coder.encode(locale as NSLocale, forKey: "NSLocale") }
        let symbol = record.symbol
        if symbol.pointSize != 0 { coder.encode(symbol.pointSize, forKey: "UIPointSize") }
        if symbol.scale != 0 { coder.encode(symbol.scale, forKey: "UISymbolScale") }
        if symbol.weight != 0 { coder.encode(symbol.weight, forKey: "UISymbolWeight") }
        if let style = symbol.textStyle { coder.encode(style as NSString, forKey: "UITextStyle") }
        if symbol.variableValueMode != 0 { coder.encode(symbol.variableValueMode, forKey: "UIVariableValueMode") }
        if symbol.colorRenderingMode != 0 { coder.encode(symbol.colorRenderingMode, forKey: "UIColorRenderingMode") }
    }

    /// Reads what `encodeWithCoder:` writes; a missing value stays unspecified.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        record.traits = coder.decodeObject(of: UITraitCollection.self, forKey: "UITraitCollection")
        record.locale = coder.decodeObject(of: NSLocale.self, forKey: "NSLocale") as Locale?
        record.symbol.pointSize = coder.decodeDouble(forKey: "UIPointSize")
        record.symbol.scale = coder.decodeInteger(forKey: "UISymbolScale")
        record.symbol.weight = coder.decodeInteger(forKey: "UISymbolWeight")
        record.symbol.textStyle = coder.decodeObject(of: NSString.self, forKey: "UITextStyle") as String?
        record.symbol.variableValueMode = coder.decodeInteger(forKey: "UIVariableValueMode")
        record.symbol.colorRenderingMode = coder.decodeInteger(forKey: "UIColorRenderingMode")
    }

    /// Configurations are immutable: a copy is the configuration itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIImage.Configuration, type(of: other) == type(of: self) else { return false }
        return other.record.traits == record.traits && other.record.locale == record.locale && other.record.symbol == record.symbol
    }

    @objc public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(record.traits)
        hasher.combine(record.locale)
        hasher.combine(record.symbol)
        return hasher.finalize()
    }

    @objc public override var description: String {
        var parts: [String] = []
        if let traits = record.traits {
            parts.append("traits=(\(TraitDescription.describe(traits.values)))")
        }
        if let locale = record.locale { parts.append("locale=\(locale.identifier)") }
        let address = String(format: "%p", unsafeBitCast(self, to: Int.self))
        return "<\(NSStringFromClass(type(of: self))):\(address)> \(parts.joined(separator: " "))"
    }
}

@objc @implementation
extension UIImage.SymbolConfiguration {
    /// Secure coding is restated, as the class reads itself from an archive.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc(unspecifiedConfiguration) class var unspecified: UIImage.SymbolConfiguration { UIImage.SymbolConfiguration() }

    @objc(configurationWithScale:) class func configuration(scale: UIImage.SymbolScale) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.take(from: UIImage.SymbolConfiguration(scale: scale).record)
        return made
    }

    @objc(configurationWithPointSize:) class func configuration(pointSize: CGFloat) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.take(from: UIImage.SymbolConfiguration(pointSize: pointSize).record)
        return made
    }

    @objc(configurationWithWeight:) class func configuration(weight: UIImage.SymbolWeight) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.take(from: UIImage.SymbolConfiguration(weight: weight).record)
        return made
    }

    @objc(configurationWithPointSize:weight:) class func configuration(pointSize: CGFloat, weight: UIImage.SymbolWeight) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.take(from: UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight).record)
        return made
    }

    @objc(configurationWithPointSize:weight:scale:) class func configuration(pointSize: CGFloat, weight: UIImage.SymbolWeight, scale: UIImage.SymbolScale) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.take(from: UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight, scale: scale).record)
        return made
    }

    @objc(configurationWithHierarchicalColor:) class func configuration(hierarchicalColor: UIColor) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.take(from: UIImage.SymbolConfiguration(hierarchicalColor: hierarchicalColor).record)
        return made
    }

    @objc(configurationWithPaletteColors:) class func configuration(paletteColors: [UIColor]) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.take(from: UIImage.SymbolConfiguration(paletteColors: paletteColors).record)
        return made
    }

    @objc(configurationWithTextStyle:) class func configuration(textStyle: UIFont.TextStyle) -> Self {
        ((self as NSObject.Type).init() as! Self).making { $0.symbol.textStyle = textStyle.rawValue }
    }

    @objc(configurationWithTextStyle:scale:) class func configuration(textStyle: UIFont.TextStyle, scale: UIImage.SymbolScale) -> Self {
        ((self as NSObject.Type).init() as! Self).making { $0.symbol.textStyle = textStyle.rawValue; $0.symbol.scale = scale.rawValue }
    }

    /// QUIRK: a font gives its point size and the symbol weight of its
    /// weight, the same as asking for them; observed on Mac Catalyst 27.0,
    /// pinned by runImageExtrasTests.
    @objc(configurationWithFont:) class func configuration(font: UIFont) -> Self {
        ((self as NSObject.Type).init() as! Self).making { $0.symbol.take(font: font) }
    }

    @objc(configurationWithFont:scale:) class func configuration(font: UIFont, scale: UIImage.SymbolScale) -> Self {
        ((self as NSObject.Type).init() as! Self).making { $0.symbol.take(font: font); $0.symbol.scale = scale.rawValue }
    }

    @objc(_compatSetVariableValueMode:) func _compatSetVariableValueMode(_ mode: Int) { record.symbol.variableValueMode = mode }

    @objc(_compatSetColorRenderingMode:) func _compatSetColorRenderingMode(_ mode: Int) { record.symbol.colorRenderingMode = mode }

    @objc class func configurationPreferringMulticolor() -> Self { ((self as NSObject.Type).init() as! Self).making { $0.symbol.coloring = .multicolor } }

    @objc class func configurationPreferringMonochrome() -> Self { ((self as NSObject.Type).init() as! Self).making { $0.symbol.coloring = .monochrome } }

    @objc func configurationWithoutTextStyle() -> Self { making { $0.symbol.textStyle = nil } }

    @objc func configurationWithoutScale() -> Self { making { $0.symbol.scale = 0 } }

    @objc func configurationWithoutWeight() -> Self { making { $0.symbol.weight = 0 } }

    @objc func configurationWithoutPointSizeAndWeight() -> Self { making { $0.symbol.pointSize = 0; $0.symbol.weight = 0 } }

    @objc(isEqualToConfiguration:) func isEqual(to otherConfiguration: UIImage.SymbolConfiguration?) -> Bool {
        isEqual(otherConfiguration)
    }
}

extension UIImage.Configuration {
    /// The Swift initializer for the class method `+configurationWithTraitCollection`.
    public convenience init(traitCollection: UITraitCollection?) {
        self.init()
        record.traits = traitCollection
    }

    /// The Swift initializer for the class method `+configurationWithLocale`.
    public convenience init(locale: Locale?) {
        self.init()
        record.locale = locale
    }
}

extension UIImage.SymbolConfiguration {
    /// The Swift initializer for the class method `+configurationWithScale`.
    public convenience init(scale: UIImage.SymbolScale) {
        self.init()
        record.symbol.scale = scale.rawValue
    }

    /// The Swift initializer for the class method `+configurationWithPointSize`.
    public convenience init(pointSize: CGFloat) {
        self.init()
        record.symbol.pointSize = Double(pointSize)
    }

    /// The Swift initializer for the class method `+configurationWithWeight`.
    public convenience init(weight: UIImage.SymbolWeight) {
        self.init()
        record.symbol.weight = weight.rawValue
    }

    /// The Swift initializer for the class method `+configurationWithPointSize`.
    public convenience init(pointSize: CGFloat, weight: UIImage.SymbolWeight) {
        self.init(pointSize: pointSize)
        record.symbol.weight = weight.rawValue
    }

    /// The Swift initializer for the class method `+configurationWithPointSize`.
    public convenience init(pointSize: CGFloat, weight: UIImage.SymbolWeight, scale: UIImage.SymbolScale) {
        self.init(pointSize: pointSize, weight: weight)
        record.symbol.scale = scale.rawValue
    }

    /// The Swift initializer for the class method `+configurationWithTextStyle`.
    public convenience init(textStyle: UIFont.TextStyle) {
        self.init()
        record.symbol.textStyle = textStyle.rawValue
    }

    /// The Swift initializer for the class method `+configurationWithTextStyle:scale:`.
    public convenience init(textStyle: UIFont.TextStyle, scale: UIImage.SymbolScale) {
        self.init(textStyle: textStyle)
        record.symbol.scale = scale.rawValue
    }

    /// The Swift initializer for the class method `+configurationWithFont`.
    public convenience init(font: UIFont) {
        self.init()
        record.symbol.take(font: font)
    }

    /// The Swift initializer for the class method `+configurationWithFont:scale:`.
    public convenience init(font: UIFont, scale: UIImage.SymbolScale) {
        self.init(font: font)
        record.symbol.scale = scale.rawValue
    }

    /// The Swift initializer for the class method `+configurationWithHierarchicalColor`.
    public convenience init(hierarchicalColor: UIColor) {
        self.init()
        record.symbol.coloring = .hierarchical(hierarchicalColor)
    }

    /// The Swift initializer for the class method `+configurationWithPaletteColors`.
    public convenience init(paletteColors: [UIColor]) {
        self.init()
        record.symbol.coloring = .palette(paletteColors)
    }
}

extension SymbolConfigurationValues {
    /// The point size of a font and the symbol weight nearest its weight.
    mutating func take(font: UIFont) {
        textStyle = nil
        pointSize = Double(font.pointSize)
        let fontWeight: CGFloat
        if let dash = font.fontName.lastIndex(of: "-"), font.fontName.hasPrefix(".SF") {
            // The system's fonts carry their weight in their names here.
            var word = String(font.fontName[font.fontName.index(after: dash)...])
            if word.hasSuffix("Italic") { word.removeLast(6) }
            fontWeight = FontTable.weight(of: word.isEmpty ? "Regular" : word)
        } else {
            let traits = CTFontCopyTraits(CTFontCreateWithName(font.fontName as CFString, font.pointSize, nil)) as NSDictionary
            fontWeight = (traits[kCTFontWeightTrait as String] as? NSNumber).map { CGFloat($0.doubleValue) } ?? 0
        }
        weight = UIFont.Weight(fontWeight).symbolWeight().rawValue
    }
}
