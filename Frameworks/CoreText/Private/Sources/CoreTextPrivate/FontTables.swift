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

extension FontFile {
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
}
