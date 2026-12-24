import Foundation
import SwiftTextFont

/// What reads a font's file, by the names the framework has for it.
public typealias FontFile = SwiftTextFont.FontFile
public typealias FontTables = SwiftTextFont.FontTables
public typealias TableBytes = SwiftTextFont.TableBytes
public typealias GlyphBounds = SwiftTextFont.GlyphBounds
public typealias FontMatrix = SwiftTextFont.FontMatrix
public typealias GlyphPicture = SwiftTextFont.GlyphPicture
public typealias GlyphLayer = SwiftTextFont.GlyphLayer

/// Data that stays where it is for as long as this lives.
private final class KeptData: @unchecked Sendable {
    private let data: NSData

    init(_ data: NSData) { self.data = data }

    var bytes: UnsafeRawBufferPointer { UnsafeRawBufferPointer(start: data.bytes, count: data.length) }
}

extension FontFile {
    private init?(_ data: NSData) {
        let kept = KeptData(data)
        self.init(FontData(unsafeMemory: kept.bytes, owner: kept))
    }

    /// Reads a font file or collection; nil for bytes that are neither.
    public init?(bytes: Data) { self.init(bytes as NSData) }

    /// Reads a font file, mapped from disk where it can be; nil if it can't be read or isn't a font.
    public init?(path: String) {
        guard let data = try? NSData(contentsOfFile: path, options: .mappedIfSafe) else { return nil }
        self.init(data)
    }

    /// A font file of some tables; nil if there are none.
    public static func data(_ tables: [(tag: UInt32, bytes: Data)]) -> Data? {
        bytes(of: tables.map { ($0.tag, TableBytes([UInt8]($0.bytes))) }).map { Data($0) }
    }
}

extension TableBytes {
    /// The bytes, copied.
    public var bytes: Data { withUnsafeBytes { Data($0) } }
}

extension GlyphPicture {
    /// The picture's file.
    public var data: Data { bytes.bytes }
}

extension FontTables {
    /// The number Core Text has for the character collection its glyphs are numbered by; nil for a font that has none of those.
    var collection: UInt16? { characterCollection.flatMap(FontTables.number(ofCollection:)) }

    /// The number of a collection, by its ordering.
    static func number(ofCollection ordering: String) -> UInt16? { ["CNS1", "GB1", "Japan1", "Japan2", "Korea1"].firstIndex(of: ordering).map { UInt16($0 + 1) } }

    /// The feature types of an AAT font, from its feat table.
    var featureTypes: [FontFeatures.FeatureType] {
        typedFeatures.map { type in
            // Which of the features that may be on together are, without a choice, no font says.
            let usual = [1: 2, 11: 0, 14: 8, 128: 0][type.identifier]
            let selectors = type.settings.enumerated().map { place, setting in
                FontFeatures.Selector(identifier: setting.identifier, name: setting.name, isDefault: type.isExclusive ? place == type.defaultSetting : setting.identifier == usual)
            }.sorted { ($0.identifier ?? 0) < ($1.identifier ?? 0) }
            return .init(identifier: type.identifier, name: type.name, isExclusive: type.isExclusive, selectors: selectors)
        }
    }

    // MARK: Traits

    /// The face's weight, width and slant, from OS/2, head and post, or its place on the axes.
    public var traits: FontTraits { traits(ofSystemFont: false) }

    func traits(ofSystemFont isOfSystem: Bool) -> FontTraits {
        let os2 = table("OS/2"), widthClass = Double(os2?.u16(6) ?? 5)
        let width = FontTraits.width(class: position("wdth").map { FontTraits.widthClass(percent: $0 < 10 ? $0 * 100 : $0) } ?? (widthClass == 0 ? 5 : widthClass))
        // Old variable fonts have 1 for regular weight, and not 400.
        let heaviness = axes.first { $0.tag == FontFile.tag("wght") && $0.maximum < 10 && $0.maximum > 1 }.flatMap { axis in
            position("wght").map { ($0 - 1) / (axis.maximum - 1) * 0.8 }
        }
        let weight = heaviness ?? FontTraits.weight(class: position("wght") ?? Double(os2?.u16(4) ?? 400), ofSystemFont: isOfSystem), angle = italicAngle
        var traits = FontTraits(weight: weight, width: width, slant: angle == 0 ? 0 : -angle / 180)
        if angle != 0 || (position("ital") ?? 0) != 0 { traits.symbolic |= FontTraits.italic }
        if weight >= FontTraits.boldWeight { traits.symbolic |= FontTraits.bold }
        if width >= FontTraits.expandedWidth { traits.symbolic |= FontTraits.expanded }
        if width <= -FontTraits.expandedWidth { traits.symbolic |= FontTraits.condensed }
        if (table("post")?.u32(12) ?? 0) != 0 { traits.symbolic |= FontTraits.monoSpace }
        if ["sbix", "COLR"].contains(where: { table($0) != nil }) { traits.symbolic |= FontTraits.colorGlyphs }
        // QUIRK: emoji are of the class of symbols, though their font doesn't say so. Observed on macOS 27.0.1; checkEmoji pins it.
        let isEmoji = [Typeface.emojiName, Typeface.interfaceEmojiName].contains(postScriptName)
        traits.symbolic |= UInt32(isEmoji ? 12 : (os2?.u16(30) ?? 0) >> 8 & 0xF) << 28
        return isOfSystem ? KnownFonts.traits(traits, ofFont: variedPostScriptName ?? "", family: family ?? "") : traits
    }
}
