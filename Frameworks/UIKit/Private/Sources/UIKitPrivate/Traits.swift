/// The value of one trait: a number, a whole number, or an object.
public enum TraitValue: Hashable {
    case float(Double)
    case integer(Int)
    case object(AnyHashable?)
}

/// What is known about a trait: how it is named, its value while unset, and
/// whether it changes how colors look.
public struct TraitDefinition: Hashable {
    public var identifier: String
    public var name: String
    public var defaultValue: TraitValue
    public var affectsColorAppearance: Bool

    public init(identifier: String, name: String, defaultValue: TraitValue, affectsColorAppearance: Bool) {
        self.identifier = identifier
        self.name = name
        self.defaultValue = defaultValue
        self.affectsColorAppearance = affectsColorAppearance
    }
}

/// The traits UIKit defines, keyed by the names of their classes.
///
/// QUIRK: identifiers are the class names and names drop the `UITrait`
/// prefix; the defaults are -1 (unspecified) for most enumerations, 0 for the
/// style, the size classes, the force touch capability and the scale.
/// Observed by asking each trait class on Mac Catalyst 27.0, pinned by
/// `builtInTraitDefaults`.
public enum BuiltInTraits {
    public static let all: [TraitDefinition] = [
        make("UserInterfaceIdiom", .integer(-1), color: true),
        make("UserInterfaceStyle", .integer(0), color: true),
        make("LayoutDirection", .integer(-1)),
        make("DisplayScale", .float(0)),
        make("HorizontalSizeClass", .integer(0)),
        make("VerticalSizeClass", .integer(0)),
        make("ForceTouchCapability", .integer(0)),
        make("PreferredContentSizeCategory", .object(ContentSizeCategories.unspecified)),
        make("DisplayGamut", .integer(-1), color: true),
        make("AccessibilityContrast", .integer(-1), color: true),
        make("UserInterfaceLevel", .integer(-1), color: true),
        make("LegibilityWeight", .integer(-1)),
        make("ActiveAppearance", .integer(-1), color: true),
        make("ToolbarItemPresentationSize", .integer(-1)),
        make("ImageDynamicRange", .integer(-1)),
        make("TypesettingLanguage", .object(nil)),
        make("SceneCaptureState", .integer(-1)),
        make("HDRHeadroomUsageLimit", .integer(-1)),
        make("ResolvesNaturalAlignmentWithBaseWritingDirection", .object(nil)),
        make("SystemPrefersReducedResourceUsage", .integer(0)),
    ]

    private static func make(_ name: String, _ value: TraitValue, color: Bool = false) -> TraitDefinition {
        TraitDefinition(identifier: "UITrait" + name, name: name, defaultValue: value, affectsColorAppearance: color)
    }

    /// A built-in trait by its identifier.
    public static func definition(_ identifier: String) -> TraitDefinition? {
        all.first { $0.identifier == identifier }
    }

    /// The built-in traits that can change which image an asset gives, by
    /// identifier.
    public static let affectingImageLookup = ["UserInterfaceIdiom", "UserInterfaceStyle", "LayoutDirection", "DisplayScale",
                                               "HorizontalSizeClass", "VerticalSizeClass", "PreferredContentSizeCategory",
                                               "DisplayGamut", "AccessibilityContrast", "LegibilityWeight"].map { "UITrait" + $0 }
}

/// The values of `UIContentSizeCategory`.
public enum ContentSizeCategories {
    public static let unspecified = "_UICTContentSizeCategoryUnspecified"
    /// The size the user has picked when nothing else says: large.
    public static let large = "UICTContentSizeCategoryL"
    /// The sizes in order, smallest first.
    public static let ordered = ["UICTContentSizeCategoryXS", "UICTContentSizeCategoryS", "UICTContentSizeCategoryM",
                                 "UICTContentSizeCategoryL", "UICTContentSizeCategoryXL", "UICTContentSizeCategoryXXL",
                                 "UICTContentSizeCategoryXXXL", "UICTContentSizeCategoryAccessibilityM",
                                 "UICTContentSizeCategoryAccessibilityL", "UICTContentSizeCategoryAccessibilityXL",
                                 "UICTContentSizeCategoryAccessibilityXXL", "UICTContentSizeCategoryAccessibilityXXXL"]

    /// Whether a category is one of the accessibility sizes.
    public static func isAccessibility(_ category: String) -> Bool { category.hasPrefix("UICTContentSizeCategoryAccessibility") }

    /// Orders two categories: negative if the first is smaller, zero if equal
    /// or either is not a size, positive if larger.
    public static func compare(_ first: String, _ second: String) -> Int {
        guard let a = ordered.firstIndex(of: first), let b = ordered.firstIndex(of: second) else { return 0 }
        return a < b ? -1 : (a == b ? 0 : 1)
    }
}

/// A set of trait values. Only traits that were given a value are held; any
/// other reads as its default.
public struct TraitValues: Hashable {
    public private(set) var values: [String: TraitValue] = [:]

    public init() {}

    public init(_ values: [String: TraitValue]) { self.values = values }

    /// The value of a trait, if it was given one.
    public subscript(identifier: String) -> TraitValue? {
        get { values[identifier] }
        set { values[identifier] = newValue }
    }

    /// The value of a trait, or its default.
    public func value(_ identifier: String, default fallback: TraitValue) -> TraitValue {
        values[identifier] ?? fallback
    }

    /// Whether the trait was given a value.
    public func contains(_ identifier: String) -> Bool { values[identifier] != nil }

    /// These values with those of `other` laid over them: where both give a
    /// trait a value, `other`'s wins.
    public func overlaid(with other: TraitValues) -> TraitValues {
        TraitValues(values.merging(other.values) { _, new in new })
    }

    /// Lays a list of collections over each other, later ones winning.
    public static func merged(_ list: [TraitValues]) -> TraitValues {
        list.reduce(TraitValues()) { $0.overlaid(with: $1) }
    }

    /// The traits whose values differ between the two, a missing value
    /// counting as different from any value that is given.
    public func changed(from other: TraitValues) -> Set<String> {
        Set(values.keys).union(other.values.keys).filter { values[$0] != other.values[$0] }
    }

    /// Whether every trait `other` gives a value is given the same value here.
    public func contains(_ other: TraitValues) -> Bool {
        other.values.allSatisfy { values[$0.key] == $0.value }
    }
}

/// How a trait collection describes itself: each built-in trait given a
/// value, in a fixed order, with its value spelled out.
///
/// QUIRK: the order and the spellings follow what the system's description
/// shows (`DisplayScale = 2, HorizontalSizeClass = Compact, UserInterfaceStyle
/// = Dark`); a trait set to its unspecified value is left out, and the
/// legibility weight and active appearance never appear. Observed by
/// printing collections of each value on Mac Catalyst 27.0, pinned by
/// `traitDescriptionOrder` and `traitDescriptionSpellings`.
public enum TraitDescription {
    static let order: [(identifier: String, label: String)] = [
        ("UserInterfaceIdiom", "UserInterfaceIdiom"), ("DisplayScale", "DisplayScale"), ("DisplayGamut", "DisplayGamut"),
        ("HorizontalSizeClass", "HorizontalSizeClass"), ("VerticalSizeClass", "VerticalSizeClass"),
        ("UserInterfaceStyle", "UserInterfaceStyle"), ("LayoutDirection", "UserInterfaceLayoutDirection"),
        ("ForceTouchCapability", "ForceTouchCapability"), ("PreferredContentSizeCategory", "PreferredContentSizeCategory"),
        ("AccessibilityContrast", "AccessibilityContrast"), ("UserInterfaceLevel", "UserInterfaceLevel"),
        ("ToolbarItemPresentationSize", "ToolbarItemPresentationSize"), ("ImageDynamicRange", "ImageDynamicRange"),
        ("TypesettingLanguage", "TypesettingLanguage"), ("SceneCaptureState", "SceneCaptureState"),
    ].map { ("UITrait" + $0.0, $0.1) }

    static let spellings: [String: [Int: String]] = [
        "UITraitUserInterfaceIdiom": [0: "Phone", 1: "Pad", 2: "TV", 3: "CarPlay", 4: "Watch", 5: "Mac", 6: "Vision"],
        "UITraitDisplayGamut": [0: "sRGB", 1: "P3"],
        "UITraitHorizontalSizeClass": [1: "Compact", 2: "Regular"],
        "UITraitVerticalSizeClass": [1: "Compact", 2: "Regular"],
        "UITraitUserInterfaceStyle": [1: "Light", 2: "Dark"],
        "UITraitLayoutDirection": [0: "LTR", 1: "RTL"],
        "UITraitForceTouchCapability": [1: "Unavailable", 2: "Available"],
        "UITraitAccessibilityContrast": [0: "Normal", 1: "High"],
        "UITraitUserInterfaceLevel": [0: "Base", 1: "Elevated"],
    ]

    /// The text after the object's address: `Name = value` pairs joined by
    /// commas.
    public static func describe(_ traits: TraitValues) -> String {
        var parts: [String] = []
        for (identifier, label) in order {
            guard let value = traits[identifier], value != BuiltInTraits.definition(identifier)?.defaultValue else { continue }
            parts.append("\(label) = \(spell(identifier, value))")
        }
        return parts.joined(separator: ", ")
    }

    static func spell(_ identifier: String, _ value: TraitValue) -> String {
        switch value {
        case .integer(let number): return spellings[identifier]?[number] ?? String(number)
        case .float(let number):
            return number == number.rounded() && abs(number) < 1e15 ? String(Int(number)) : String(number)
        case .object(let object):
            guard let object else { return "(null)" }
            if let category = object as? String, category.hasPrefix("UICTContentSizeCategory") {
                return String(category.dropFirst("UICTContentSizeCategory".count))
            }
            return String(describing: object)
        }
    }
}
