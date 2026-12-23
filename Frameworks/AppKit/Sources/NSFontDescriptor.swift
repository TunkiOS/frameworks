#if os(macOS)
import Foundation
import CoreText
import AppKitPrivate

// Font descriptors are attribute dictionaries. The names of the attributes
// are the ones the SDK's header gives its constants; the styles a face name
// implies come from AppKitPrivate. Matching asks CoreText's font catalog,
// with the attributes translated to CoreText's keys.

private let nameKey = NSFontDescriptor.AttributeName(rawValue: "NSFontNameAttribute")
private let familyKey = NSFontDescriptor.AttributeName(rawValue: "NSFontFamilyAttribute")
private let faceKey = NSFontDescriptor.AttributeName(rawValue: "NSFontFaceAttribute")
private let sizeKey = NSFontDescriptor.AttributeName(rawValue: "NSFontSizeAttribute")
private let matrixKey = NSFontDescriptor.AttributeName(rawValue: "NSFontMatrixAttribute")
private let traitsKey = NSFontDescriptor.AttributeName(rawValue: "NSCTFontTraitsAttribute")
private let symbolicKey = NSFontDescriptor.TraitKey(rawValue: "NSCTFontSymbolicTrait")

/// CoreText's key for an attribute, where it has one.
private func coreTextKey(_ key: NSFontDescriptor.AttributeName) -> String? {
    switch key {
    case nameKey: return kCTFontNameAttribute as String
    case familyKey: return kCTFontFamilyNameAttribute as String
    case faceKey: return kCTFontStyleNameAttribute as String
    case sizeKey: return kCTFontSizeAttribute as String
    case traitsKey: return kCTFontTraitsAttribute as String
    default: return nil
    }
}

@objc @implementation
extension NSFontDescriptor {
    @nonobjc private var stored: [NSFontDescriptor.AttributeName: Any] = [:]
    /// The Core Text descriptor it was made of, if it was.
    private var coreTextValue: AnyObject?

    /// A descriptor with no attributes.
    @objc override convenience init() { self.init(fontAttributes: nil) }

    /// A descriptor with a copy of the attributes.
    @objc(initWithFontAttributes:) init(fontAttributes attributes: [NSFontDescriptor.AttributeName: Any]?) {
        super.init()
        stored = attributes ?? [:]
    }

    /// Reads the attributes an archive holds under "NSAttributes".
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        let classes: [AnyClass] = [NSDictionary.self, NSString.self, NSNumber.self, NSArray.self, NSData.self, NSValue.self,
                                   NSAffineTransform.self, NSCharacterSet.self, NSSet.self]
        guard let decoded = coder.decodeObject(of: classes, forKey: "NSAttributes") as? [String: Any] else { return }
        stored = Dictionary(uniqueKeysWithValues: decoded.map { (NSFontDescriptor.AttributeName(rawValue: $0.key), $0.value) })
    }

    /// Descriptors archive securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }

    /// Writes the attributes under "NSAttributes".
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Dictionary(uniqueKeysWithValues: stored.map { ($0.key.rawValue, $0.value) }) as NSDictionary, forKey: "NSAttributes")
    }

    /// A descriptor never changes, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// A descriptor with the attributes.
    @objc(fontDescriptorWithFontAttributes:) class func fontDescriptor(withFontAttributes attributes: [NSFontDescriptor.AttributeName: Any]?) -> NSFontDescriptor {
        NSFontDescriptor(fontAttributes: attributes)
    }

    @objc(preferredFontDescriptorForTextStyle:options:) class func preferredFontDescriptor(forTextStyle style: NSFont.TextStyle, options: [NSFont.TextStyleOptionKey: Any] = [:]) -> NSFontDescriptor {
        NSFont.preferredFont(forTextStyle: style, options: options).fontDescriptor
    }

    /// A descriptor for the named font at the size.
    @objc(fontDescriptorWithName:size:) class func fontDescriptor(withName fontName: String, size: CGFloat) -> NSFontDescriptor {
        NSFontDescriptor(fontAttributes: [nameKey: fontName, sizeKey: NSNumber(value: Double(size))])
    }

    /// A descriptor for the named font with the matrix.
    @objc(fontDescriptorWithName:matrix:) class func fontDescriptor(withName fontName: String, matrix: AffineTransform) -> NSFontDescriptor {
        NSFontDescriptor(fontAttributes: [nameKey: fontName, matrixKey: matrix])
    }

    /// The descriptor as CoreText reads it.
    private var coreText: CTFontDescriptor { ownCoreTextDescriptor ?? CTFontDescriptorCreateWithAttributes(coreTextAttributes(mandatory: nil) as CFDictionary) }

    /// The installed font these attributes pick out, as CoreText sees it; with no attributes, the default font.
    private var resolved: CTFontDescriptor? { CTFontDescriptorCreateMatchingFontDescriptor(coreText, nil) }

    /// The PostScript name: the attribute, or the name of the font the attributes pick out.
    /// QUIRK: a descriptor with no attributes names Helvetica, the default font, and asks for no font asset; observed on macOS 27.0.1 through NSFontDescriptor, pinned by FontDescriptorTests.
    @objc var postscriptName: String? {
        if let name = stored[nameKey] as? String { return name }
        return resolved.flatMap { CTFontDescriptorCopyAttribute($0, kCTFontNameAttribute) as? String }
    }

    /// The size, zero when there is none.
    @objc var pointSize: CGFloat { CGFloat((stored[sizeKey] as? NSNumber)?.doubleValue ?? 0) }

    /// The matrix, if there is one.
    @objc var matrix: AffineTransform? { stored[matrixKey] as? AffineTransform }

    /// The style bits of the font the attributes pick out, with the family class in the top four bits; the bits the traits attribute holds when no font fits, and the ones a name implies when it has none.
    @objc var symbolicTraits: NSFontDescriptor.SymbolicTraits {
        if let font = resolved, let traits = CTFontDescriptorCopyAttribute(font, kCTFontTraitsAttribute) as? [String: Any],
           let bits = traits[kCTFontSymbolicTrait as String] as? NSNumber {
            // The bold system font is found by its use, which the match does not know as bold.
            let bold = stored[NSFontDescriptor.AttributeName(rawValue: "NSCTFontUIUsageAttribute")] as? String == "CTFontBoldUsage" ? FontTraits.bold : 0
            return NSFontDescriptor.SymbolicTraits(rawValue: bits.uint32Value | bold)
        }
        if let traits = stored[traitsKey] as? [String: Any], let bits = traits[symbolicKey.rawValue] as? NSNumber {
            return NSFontDescriptor.SymbolicTraits(rawValue: bits.uint32Value)
        }
        return NSFontDescriptor.SymbolicTraits(rawValue: 0)
    }

    /// No font here needs downloading, except the default font asked for by an empty descriptor.
    @objc var requiresFontAssetRequest: Bool { stored.isEmpty }

    /// The value of one attribute; the name, family, face and visible name come from the font the attributes pick out when they are not set.
    @objc(objectForKey:) func object(forKey attribute: NSFontDescriptor.AttributeName) -> Any? {
        if let value = stored[attribute] { return value }
        let keys: [NSFontDescriptor.AttributeName: CFString] = [
            nameKey: kCTFontNameAttribute, familyKey: kCTFontFamilyNameAttribute, faceKey: kCTFontStyleNameAttribute,
            NSFontDescriptor.AttributeName(rawValue: "NSFontVisibleNameAttribute"): kCTFontDisplayNameAttribute,
        ]
        guard let key = keys[attribute], let font = resolved else { return nil }
        return CTFontDescriptorCopyAttribute(font, key)
    }

    /// A copy of the attributes.
    @objc var fontAttributes: [NSFontDescriptor.AttributeName: Any] { stored }

    /// Two descriptors are equal when their attributes are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSFontDescriptor else { return false }
        return other === self || (stored as NSDictionary).isEqual(other.fontAttributes as NSDictionary)
    }

    /// A hash of the attributes.
    @objc public override var hash: Int { (stored as NSDictionary).hash }

    /// The attributes with these laid over them.
    private func adding(_ more: [NSFontDescriptor.AttributeName: Any]) -> NSFontDescriptor {
        // Core Text's descriptor knows where its font is, which a copy keeps while it names the same font.
        if let own = ownCoreTextDescriptor {
            let attributes = CTFontDescriptorCopyAttributes(CoreTextBridge.descriptor(NSFontDescriptor(fontAttributes: more)._coreTextFontDescriptor))
            return NSFontDescriptor.bridged(CTFontDescriptorCreateCopyWithAttributes(own, attributes))
        }
        return NSFontDescriptor(fontAttributes: stored.merging(more) { _, new in new })
    }

    /// A descriptor with these attributes added; the new values win.
    @objc(fontDescriptorByAddingAttributes:) func addingAttributes(_ attributes: [NSFontDescriptor.AttributeName: Any]) -> NSFontDescriptor { adding(attributes) }

    /// A descriptor of another size.
    @objc(fontDescriptorWithSize:) func withSize(_ newPointSize: CGFloat) -> NSFontDescriptor {
        adding([sizeKey: NSNumber(value: Double(newPointSize))])
    }

    /// A descriptor with another matrix.
    @objc(fontDescriptorWithMatrix:) func withMatrix(_ matrix: AffineTransform) -> NSFontDescriptor { adding([matrixKey: matrix]) }

    /// A descriptor of another face.
    @objc(fontDescriptorWithFace:) func withFace(_ newFace: String) -> NSFontDescriptor { adding([faceKey: newFace]) }

    /// A descriptor of another family.
    @objc(fontDescriptorWithFamily:) func withFamily(_ newFamily: String) -> NSFontDescriptor { adding([familyKey: newFamily]) }

    /// The system font in a design. Only a descriptor of the system font (or of none) has one; its name goes and the traits attribute carries the design.
    /// QUIRK: the traits attribute then holds the symbolic bit 1 << 14 and zero weight, width and slant; observed on macOS 27.0.1 through NSFontDescriptor, pinned by FontDescriptorTests.
    @objc(fontDescriptorWithDesign:) func withDesign(_ design: NSFontDescriptor.SystemDesign) -> NSFontDescriptor? {
        if let name = stored[nameKey] as? String, !name.hasPrefix(".") { return nil }
        var attributes = stored
        attributes[nameKey] = nil
        attributes[traitsKey] = [
            "NSCTFontSymbolicTrait": NSNumber(value: 1 << 14), "NSCTFontWeightTrait": NSNumber(value: 0),
            "NSCTFontProportionTrait": NSNumber(value: 0), "NSCTFontSlantTrait": NSNumber(value: 0),
            "NSCTFontUIFontDesignTrait": design.rawValue,
        ]
        return NSFontDescriptor(fontAttributes: attributes)
    }

    /// The attributes as CoreText reads them, only the mandatory keys when there are some.
    private func coreTextAttributes(mandatory keys: Set<NSFontDescriptor.AttributeName>?) -> [String: Any] {
        var result: [String: Any] = [:]
        for (key, value) in stored where keys == nil || keys!.contains(key) {
            if let translated = coreTextKey(key) { result[translated] = value }
        }
        return result
    }

    /// The installed fonts that fit the attributes named in the mandatory keys (all of them when there are no keys); each descriptor holds a name alone.
    @objc(matchingFontDescriptorsWithMandatoryKeys:) func matchingFontDescriptors(withMandatoryKeys mandatoryKeys: Set<NSFontDescriptor.AttributeName>?) -> [NSFontDescriptor] {
        let wanted = coreTextAttributes(mandatory: mandatoryKeys)
        let probe = CTFontDescriptorCreateWithAttributes(wanted as CFDictionary)
        let keys = Set(wanted.keys.map { $0 as CFString })
        guard let found = CTFontDescriptorCreateMatchingFontDescriptors(probe, keys as CFSet) as? [CTFontDescriptor] else { return [] }
        return found.map { match in
            var attributes: [NSFontDescriptor.AttributeName: Any] = [:]
            if let name = CTFontDescriptorCopyAttribute(match, kCTFontNameAttribute) { attributes[nameKey] = name }
            return NSFontDescriptor(fontAttributes: attributes)
        }
    }

    /// The first of the matching fonts.
    @objc(matchingFontDescriptorWithMandatoryKeys:) func matchingFontDescriptor(withMandatoryKeys mandatoryKeys: Set<NSFontDescriptor.AttributeName>?) -> NSFontDescriptor? {
        matchingFontDescriptors(withMandatoryKeys: mandatoryKeys).first
    }
}

/// The look-up behind -fontDescriptorWithSymbolicTraits:, which NSFontDescriptorTraits.m calls.
extension NSFontDescriptor {
    /// A descriptor of the font that has the style bits, found among the faces of the font the attributes pick out: its name replaces the name and the traits attribute goes. Nil when there is no such face.
    /// QUIRK: the system gives nil, where its header promises a descriptor, when the font has no face with the traits (bold Zapfino, condensed Helvetica); observed on macOS 27.0.1 through NSFontDescriptor, pinned by FontDescriptorTests. The
    /// nonnull method of the header answers this from NSFontDescriptorTraits.m, as Swift cannot return nil there.
    @objc(_appKitFontDescriptorWithSymbolicTraits:)
    func _appKitFontDescriptor(withSymbolicTraits symbolicTraits: NSFontDescriptor.SymbolicTraits) -> NSFontDescriptor? {
        let size = pointSize > 0 ? pointSize : 12
        guard let match = resolved else { return nil }
        let font = CTFontCreateWithFontDescriptor(match, size, nil)
        let style = FontTraits.bold | FontTraits.italic | FontTraits.condensed | FontTraits.expanded
        let wanted = symbolicTraits.rawValue
        guard let changed = CTFontCreateCopyWithSymbolicTraits(font, size, nil, CTFontSymbolicTraits(rawValue: wanted & style),
                                                              CTFontSymbolicTraits(rawValue: style)),
              let name = CTFontCopyPostScriptName(changed) as String? else { return nil }
        var attributes = stored
        attributes[traitsKey] = nil
        attributes[nameKey] = name
        return NSFontDescriptor(fontAttributes: attributes)
    }
}

extension NSFontDescriptor.SymbolicTraits {
    /// Slanted letters.
    public static var italic: NSFontDescriptor.SymbolicTraits { NSFontDescriptor.SymbolicTraits(rawValue: FontTraits.italic) }
    /// Heavy strokes.
    public static var bold: NSFontDescriptor.SymbolicTraits { NSFontDescriptor.SymbolicTraits(rawValue: FontTraits.bold) }
    /// Wider than normal letters.
    public static var expanded: NSFontDescriptor.SymbolicTraits { NSFontDescriptor.SymbolicTraits(rawValue: FontTraits.expanded) }
    /// Narrower than normal letters.
    public static var condensed: NSFontDescriptor.SymbolicTraits { NSFontDescriptor.SymbolicTraits(rawValue: FontTraits.condensed) }
    /// Every glyph has the same advance.
    public static var monoSpace: NSFontDescriptor.SymbolicTraits { NSFontDescriptor.SymbolicTraits(rawValue: FontTraits.monoSpace) }
    /// Vertical glyph forms.
    public static var vertical: NSFontDescriptor.SymbolicTraits { NSFontDescriptor.SymbolicTraits(rawValue: FontTraits.vertical) }
    /// Drawn for small sizes on screen.
    public static var uiOptimized: NSFontDescriptor.SymbolicTraits { NSFontDescriptor.SymbolicTraits(rawValue: FontTraits.uiOptimized) }
    /// Close line spacing.
    public static var tightLeading: NSFontDescriptor.SymbolicTraits { NSFontDescriptor.SymbolicTraits(rawValue: FontTraits.tightLeading) }
    /// Open line spacing.
    public static var looseLeading: NSFontDescriptor.SymbolicTraits { NSFontDescriptor.SymbolicTraits(rawValue: FontTraits.looseLeading) }
}

extension NSFontDescriptor {
    // MARK: Bridging with Core Text

    /// A descriptor that is one of Core Text's.
    @nonobjc class func _fontDescriptor(coreText object: AnyObject) -> NSFontDescriptor {
        let held = CoreTextBridge.held(object, by: "_coreTextFontDescriptor")
        let attributes = CTFontDescriptorCopyAttributes(CoreTextBridge.descriptor(held)) as? [String: Any] ?? [:]
        let descriptor = NSFontDescriptor(fontAttributes: Dictionary(uniqueKeysWithValues: attributes.map { (NSFontDescriptor.AttributeName(rawValue: $0.key), $0.value) }))
        descriptor.coreTextValue = held
        return descriptor
    }

    /// The descriptor as an object of Core Text's: the one it was made of, or one of its attributes.
    @objc(_coreTextFontDescriptor) var _coreTextFontDescriptor: AnyObject {
        if let coreTextValue { return coreTextValue }
        var attributes: [String: Any] = [:]
        for (key, value) in stored {
            // Core Text has a matrix under another name, as its numbers.
            if key == matrixKey, let matrix = value as? AffineTransform {
                let numbers = CGAffineTransform(a: matrix.m11, b: matrix.m12, c: matrix.m21, d: matrix.m22, tx: matrix.tX, ty: matrix.tY)
                attributes[kCTFontMatrixAttribute as String] = withUnsafeBytes(of: numbers) { Data($0) }
            } else if key.rawValue == "NSCTFontDesignLanguagesAttribute", let language = value as? String {
                attributes[key.rawValue] = [language]
            } else {
                attributes[key.rawValue] = value
            }
        }
        return CoreTextBridge.held(CTFontDescriptorCreateWithAttributes(attributes as CFDictionary), by: "_coreTextFontDescriptor")
    }

    /// The Core Text descriptor this one was made of, if it was.
    @nonobjc var ownCoreTextDescriptor: CTFontDescriptor? { coreTextValue.map(CoreTextBridge.descriptor) }

    /// The descriptor of a Core Text descriptor, which is one already where the two are bridged.
    @nonobjc class func bridged(_ descriptor: CTFontDescriptor) -> NSFontDescriptor {
        (descriptor as AnyObject) as? NSFontDescriptor ?? _fontDescriptor(coreText: descriptor)
    }
}
#endif
