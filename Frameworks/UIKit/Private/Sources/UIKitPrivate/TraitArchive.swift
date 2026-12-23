/// How a trait collection is written to a keyed archive and read back.
///
/// QUIRK: the traits UIKit has had since before custom traits are written
/// as numbers under `UITraitCollectionBuiltinTrait-_UITraitName<name>`
/// (the layout direction as `UserInterfaceLayoutDirection`, the content size
/// category as its place among the sizes: 1 to 7, then 65536 on for the
/// accessibility sizes); every other trait under `UITrait-<identifier>`,
/// with those keys listed under `UITraitEncodedKeys`. Observed by archiving
/// collections on Mac Catalyst 27.0, pinned by `traitArchiveKeys`.
public enum TraitArchive {
    /// A value as an archive holds it.
    public enum Value: Equatable, Sendable {
        case integer(Int)
        case real(Double)
        case string(String)
    }

    /// The key listing the keys of the traits that are not built in.
    public static let encodedKeysKey = "UITraitEncodedKeys"

    static let builtInPrefix = "UITraitCollectionBuiltinTrait-_UITraitName"
    static let customPrefix = "UITrait-"

    /// The traits written under their own key, by name, and the name their key uses.
    static let classic: [(name: String, key: String)] = [
        ("UserInterfaceIdiom", "UserInterfaceIdiom"), ("UserInterfaceStyle", "UserInterfaceStyle"),
        ("LayoutDirection", "UserInterfaceLayoutDirection"), ("DisplayScale", "DisplayScale"),
        ("HorizontalSizeClass", "HorizontalSizeClass"), ("VerticalSizeClass", "VerticalSizeClass"),
        ("ForceTouchCapability", "ForceTouchCapability"), ("PreferredContentSizeCategory", "PreferredContentSizeCategory"),
        ("DisplayGamut", "DisplayGamut"), ("AccessibilityContrast", "AccessibilityContrast"),
        ("UserInterfaceLevel", "UserInterfaceLevel"), ("LegibilityWeight", "LegibilityWeight"),
        ("ActiveAppearance", "ActiveAppearance"), ("ToolbarItemPresentationSize", "ToolbarItemPresentationSize"),
    ]

    static let accessibilityBase = 65536
    static let contentSizeIdentifier = "UITraitPreferredContentSizeCategory"

    /// The entries to write for a set of trait values: key and value. A
    /// value that is nil, or a content size category that is not a size,
    /// is left out.
    public static func entries(of traits: TraitValues) -> [(key: String, value: Value)] {
        var result: [(key: String, value: Value)] = []
        for (identifier, value) in traits.values.sorted(by: { $0.key < $1.key }) {
            let name = identifier.hasPrefix("UITrait") ? String(identifier.dropFirst("UITrait".count)) : identifier
            if let entry = classic.first(where: { $0.name == name }), identifier.hasPrefix("UITrait") {
                if identifier == contentSizeIdentifier {
                    guard case .object(let object) = value, let category = object?.base as? String,
                          let code = contentSizeCode(category) else { continue }
                    result.append((builtInPrefix + entry.key, .integer(code)))
                } else if let archived = archived(value) {
                    result.append((builtInPrefix + entry.key, archived))
                }
            } else if let archived = archived(value) {
                result.append((customPrefix + identifier, archived))
            }
        }
        return result
    }

    /// The keys of the traits that are not built in, as written under `UITraitEncodedKeys`.
    public static func encodedKeys(of entries: [(key: String, value: Value)]) -> [String] {
        entries.map(\.key).filter { $0.hasPrefix(customPrefix) }
    }

    /// The trait values an archive's entries give back. `keys` are the
    /// built-in keys found and the listed keys, with their values.
    public static func traits(from entries: [String: Value]) -> TraitValues {
        var traits = TraitValues()
        for (key, value) in entries {
            if key.hasPrefix(builtInPrefix) {
                let stored = String(key.dropFirst(builtInPrefix.count))
                guard let entry = classic.first(where: { $0.key == stored }) else { continue }
                let identifier = "UITrait" + entry.name
                if identifier == contentSizeIdentifier {
                    guard case .integer(let code) = value, let category = contentSizeCategory(code) else { continue }
                    traits[identifier] = .object(category)
                } else {
                    traits[identifier] = traitValue(value, defaultOf: identifier)
                }
            } else if key.hasPrefix(customPrefix) {
                let identifier = String(key.dropFirst(customPrefix.count))
                traits[identifier] = traitValue(value, defaultOf: identifier)
            }
        }
        return traits
    }

    /// The keys a reader looks for: every built-in key.
    public static var builtInKeys: [String] { classic.map { builtInPrefix + $0.key } }

    /// A content size category's number in an archive.
    public static func contentSizeCode(_ category: String) -> Int? {
        if let index = ContentSizeCategories.ordered.firstIndex(of: category) {
            let standard = ContentSizeCategories.ordered.firstIndex { ContentSizeCategories.isAccessibility($0) } ?? ContentSizeCategories.ordered.count
            return index < standard ? index + 1 : accessibilityBase + index - standard
        }
        return nil
    }

    /// The content size category of a number in an archive.
    public static func contentSizeCategory(_ code: Int) -> String? {
        let ordered = ContentSizeCategories.ordered
        let standard = ordered.firstIndex { ContentSizeCategories.isAccessibility($0) } ?? ordered.count
        if code >= accessibilityBase {
            let index = standard + code - accessibilityBase
            return index < ordered.count ? ordered[index] : nil
        }
        return code >= 1 && code <= standard ? ordered[code - 1] : nil
    }

    static func archived(_ value: TraitValue) -> Value? {
        switch value {
        case .integer(let number): return .integer(number)
        case .float(let number): return .real(number)
        case .object(let object):
            guard let base = object?.base else { return nil }
            if let string = base as? String { return .string(string) }
            if let number = base as? Int { return .integer(number) }
            if let number = base as? Double { return .real(number) }
            if let flag = base as? Bool { return .integer(flag ? 1 : 0) }
            return nil
        }
    }

    /// A read value in the form the trait's default takes; a trait that is not
    /// built in keeps the form it was written in.
    static func traitValue(_ value: Value, defaultOf identifier: String) -> TraitValue {
        let kind = BuiltInTraits.definition(identifier)?.defaultValue
        switch (value, kind) {
        case (.integer(let number), .some(.float)): return .float(Double(number))
        case (.real(let number), .some(.integer)): return .integer(Int(number))
        case (.integer(let number), .some(.object)): return .object(number != 0)
        case (.integer(let number), _): return .integer(number)
        case (.real(let number), _): return .float(number)
        case (.string(let string), _): return .object(string)
        }
    }
}
