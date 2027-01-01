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
    /// A default value as the table keeps it. Trait values can hold any
    /// object, so they are not `Sendable`; the defaults are only numbers,
    /// strings and nil, kept here in a form that is.
    private enum Default: Sendable {
        case integer(Int)
        case float(Double)
        case string(String?)

        var value: TraitValue {
            switch self {
            case .integer(let number): .integer(number)
            case .float(let number): .float(number)
            case .string(let string): .object(string.map(AnyHashable.init))
            }
        }
    }

    private static let table: [(name: String, value: Default, color: Bool)] = [
        ("UserInterfaceIdiom", .integer(-1), true),
        ("UserInterfaceStyle", .integer(0), true),
        ("LayoutDirection", .integer(-1), false),
        ("DisplayScale", .float(0), false),
        ("HorizontalSizeClass", .integer(0), false),
        ("VerticalSizeClass", .integer(0), false),
        ("ForceTouchCapability", .integer(0), false),
        ("PreferredContentSizeCategory", .string(ContentSizeCategories.unspecified), false),
        ("DisplayGamut", .integer(-1), true),
        ("AccessibilityContrast", .integer(-1), true),
        ("UserInterfaceLevel", .integer(-1), true),
        ("LegibilityWeight", .integer(-1), false),
        ("ActiveAppearance", .integer(-1), true),
        ("ToolbarItemPresentationSize", .integer(-1), false),
        ("ImageDynamicRange", .integer(-1), false),
        ("TypesettingLanguage", .string(nil), false),
        ("SceneCaptureState", .integer(-1), false),
        ("HDRHeadroomUsageLimit", .integer(-1), false),
        ("ResolvesNaturalAlignmentWithBaseWritingDirection", .string(nil), false),
        ("SystemPrefersReducedResourceUsage", .integer(0), false),
    ]

    /// Traits the system defines like a program's own: they have classes,
    /// names and defaults, but are not among `all`, so they are not listed
    /// as affecting colors or written as built-in traits.
    ///
    /// QUIRK: each defaults to 0; only the list environment says it affects
    /// colors, though the system does not list it among the traits that do.
    /// Observed by asking each trait class on Mac Catalyst 27.0 (the title
    /// alignment trait arrives in 27.2 and follows the others), pinned by
    /// `laterTraitDefaults`.
    private static let later: [(name: String, value: Default, color: Bool)] = [
        ("ListEnvironment", .integer(0), true),
        ("SplitViewControllerLayoutEnvironment", .integer(0), false),
        ("TabAccessoryEnvironment", .integer(0), false),
        ("NavigationTitleAlignment", .integer(0), false),
    ]

    private static let prefix = "UITrait"

    private static func make(_ entry: (name: String, value: Default, color: Bool)) -> TraitDefinition {
        TraitDefinition(identifier: prefix + entry.name, name: entry.name, defaultValue: entry.value.value,
                        affectsColorAppearance: entry.color)
    }

    /// Every built-in trait, in a fixed order.
    public static var all: [TraitDefinition] { table.map(make) }

    /// A built-in trait by its identifier.
    public static func definition(_ identifier: String) -> TraitDefinition? {
        guard identifier.hasPrefix(prefix) else { return nil }
        let name = identifier.dropFirst(prefix.count)
        return (table.first { $0.name == name } ?? later.first { $0.name == name }).map(make)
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

    /// The place of a category in the order of sizes, nil for what is none.
    /// QUIRK: the category that says no size comes before every other. Observed with `UIContentSizeCategory`'s `<` on Mac
    /// Catalyst 27.0, pinned by runMenuWordingTests.
    public static func place(_ category: String) -> Int? { category == unspecified ? -1 : ordered.firstIndex(of: category) }

    /// Orders two categories: negative if the first is smaller, zero if equal
    /// or either is not a category, positive if larger.
    public static func compare(_ first: String, _ second: String) -> Int {
        guard let a = place(first), let b = place(second) else { return 0 }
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

    /// The values of the traits named, and no others.
    public func only(_ identifiers: [String]) -> TraitValues {
        TraitValues(values.filter { identifiers.contains($0.key) })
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
