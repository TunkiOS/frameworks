#if os(macOS)
import AppKitPrivate
import CoreGraphics
import CoreText
import Foundation

// A CTFont is an NSFont, and the other way round. This repository's Core Text finds FontBridge at run time,
// makes the objects it hands out with it, and gets its own back from those it is given. Over the system's Core Text
// nothing calls it, and its fonts are used beside this framework's.

/// Finding the Core Text object behind one of this framework's.
enum CoreTextBridge {
    /// Guards what a font finds out late, as any thread may draw.
    static let lock = NSLock()

    /// What a Core Text object that may be one of ours holds; the object itself if it isn't.
    static func held(_ object: AnyObject, by selector: String) -> AnyObject {
        let selector = Selector(selector)
        return object.responds(to: selector) ? object.perform(selector)?.takeUnretainedValue() ?? object : object
    }

    static func font(_ object: AnyObject) -> CTFont { unsafeBitCast(object, to: CTFont.self) }
    static func descriptor(_ object: AnyObject) -> CTFontDescriptor { unsafeBitCast(object, to: CTFontDescriptor.self) }

    /// The widest advance a font's header tells of, in points before the font's matrix.
    static func widestAdvance(_ font: CTFont) -> CGFloat {
        let header = CTFontTableTag(0x68686561)
        guard let table = CTFontCopyTable(font, header, []) as Data?, table.count >= 12 else { return 0 }
        let units = table.withUnsafeBytes { UInt16(bigEndian: $0.loadUnaligned(fromByteOffset: 10, as: UInt16.self)) }
        return CGFloat(units) * CTFontGetSize(font) / CGFloat(max(CTFontGetUnitsPerEm(font), 1))
    }

    /// The font that is installed under a name: its own, its family's or its full name.
    /// QUIRK: letters may be large or small in a family's and a full name (`arial bold`), and not in a font's own
    /// (`HELVETICA-BOLD`); a name that begins with a dot has no font, the files of the system font included, but for its
    /// faces (`.AppleSystemUIFontSerif`). Observed with 57 names on macOS 27.0.1, pinned by runNamedFontTests.
    static func installed(_ name: String, size: CGFloat) -> CTFont? {
        guard !name.isEmpty, !name.hasPrefix(".") || name.hasPrefix(".AppleSystemUIFont") else { return nil }
        let wanted = CTFontDescriptorCreateWithNameAndSize(name as CFString, size)
        // Core Text makes a font for any name; only a match that has to have the name tells whether there is one.
        guard CTFontDescriptorCreateMatchingFontDescriptor(wanted, [kCTFontNameAttribute] as NSSet) != nil else { return nil }
        let font = CTFontCreateWithName(name as CFString, size, nil), found = CTFontCopyPostScriptName(font) as String
        func says(_ other: String) -> Bool { other.caseInsensitiveCompare(name) == .orderedSame }
        return found != name && says(found) && !says(CTFontCopyFamilyName(font) as String) ? nil : font
    }

    // MARK: What the font manager says of an installed font

    /// The trait bits, which the font manager and Core Text number alike: italic, bold, expanded, condensed and fixed pitch.
    static func traits(of font: NSFont) -> UInt {
        UInt(CTFontGetSymbolicTraits(self.font(font._coreTextFont)).rawValue) & 0x467
    }

    /// The font manager's weights, and the greatest of Core Text's weights that each stands for.
    /// QUIRK: the numbers are what NSFontManager.weight(of:) gives for the installed fonts of macOS 27.0.1, all but a few of which follow them; pinned by FontManagerTests.
    private static let weights: [(CGFloat, Int)] = [(-0.7, 2), (-0.3, 3), (0.1, 5), (0.265, 6), (0.35, 8), (0.48, 9), (0.59, 10), (0.67, 11), (0.76, 12)]

    /// The weight on the font manager's scale.
    static func weight(of font: NSFont) -> Int {
        let traits = CTFontCopyTraits(self.font(font._coreTextFont)) as? [String: Any]
        let weight = traits?[kCTFontWeightTrait as String] as? CGFloat ?? 0
        return weights.first { weight <= $0.0 }?.1 ?? 14
    }

    /// The font of the same family with bold and italic, those of them that are named, on or off; the font itself if the family has none.
    static func font(_ font: NSFont, setting traits: UInt, to isOn: Bool) -> NSFont {
        let named = traits & (FontFamilies.bold | FontFamilies.italic)
        let wanted = isOn ? named : 0
        var mask = named
        // QUIRK: these two bits ask for bold and italic to be taken off, but a trait asked for as well is put on; observed on macOS 27.0.1 with Times, pinned by FontManagerTests.
        for (bit, off) in [(FontFamilies.unbold, FontFamilies.bold), (FontFamilies.unitalic, FontFamilies.italic)] where isOn && traits & bit != 0 { mask |= off }
        guard mask != 0, let made = CTFontCreateCopyWithSymbolicTraits(self.font(font._coreTextFont), 0, nil, CTFontSymbolicTraits(rawValue: UInt32(wanted)),
                                                                       CTFontSymbolicTraits(rawValue: UInt32(mask))) else { return font }
        return NSFont.bridged(made)
    }
}

/// Makes this framework's objects for Core Text, which finds the class by its name.
@objc(AppKitFontBridge) final class FontBridge: NSObject {
    /// A font that is one of Core Text's.
    @objc(fontWithCoreTextFont:) static func font(coreText object: AnyObject) -> NSFont { ._font(coreText: object) }
    /// A descriptor that is one of Core Text's.
    @objc(fontDescriptorWithCoreTextFontDescriptor:) static func fontDescriptor(coreText object: AnyObject) -> NSFontDescriptor { ._fontDescriptor(coreText: object) }
    /// A collection that says what one of Core Text's does.
    @objc(fontCollectionWithCoreTextState:) static func fontCollection(coreTextState state: NSDictionary) -> NSMutableFontCollection { NSFontCollection._fontCollection(coreTextState: state) }
}
#endif
