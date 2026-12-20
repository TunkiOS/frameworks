/// The identity and matching rules of an AppKit appearance.
public struct AppearanceDescriptor: Equatable, Hashable, Sendable {
    /// The Aqua appearance.
    public static let aqua = "NSAppearanceNameAqua"
    /// The Dark Aqua appearance.
    public static let darkAqua = "NSAppearanceNameDarkAqua"
    /// The light vibrant appearance.
    public static let vibrantLight = "NSAppearanceNameVibrantLight"
    /// The dark vibrant appearance.
    public static let vibrantDark = "NSAppearanceNameVibrantDark"

    /// The actual name of the appearance.
    public let name: String

    /// Creates an explicit appearance identity.
    public init(name: String) {
        self.name = name
    }

    /// Resolves an appearance requested through the standard appearance factory.
    public init(requestedName: String) {
        // QUIRK: standard factory requests for high-contrast appearances
        // resolve to their base variants with accessibility contrast disabled,
        // and the legacy light-content name resolves to Aqua. Observed through
        // appearanceNamed: on macOS 27.0.1; checked by AppearanceABI.
        switch requestedName {
        case "NSAppearanceNameLightContent", "NSAppearanceNameAccessibilityAqua": name = Self.aqua
        case "NSAppearanceNameAccessibilityDarkAqua": name = Self.darkAqua
        case "NSAppearanceNameAccessibilityVibrantLight": name = Self.vibrantLight
        case "NSAppearanceNameAccessibilityVibrantDark": name = Self.vibrantDark
        default: name = requestedName
        }
    }

    /// Identifies the public built-in appearance names.
    public var isStandard: Bool {
        [Self.aqua, Self.darkAqua, Self.vibrantLight, Self.vibrantDark,
         "NSAppearanceNameLightContent", "NSAppearanceNameAccessibilityAqua",
         "NSAppearanceNameAccessibilityDarkAqua", "NSAppearanceNameAccessibilityVibrantLight",
         "NSAppearanceNameAccessibilityVibrantDark"].contains(name)
    }

    /// Indicates whether the built-in appearance supports vibrant colors.
    public var allowsVibrancy: Bool { name == Self.vibrantLight || name == Self.vibrantDark }

    /// Returns the candidate corresponding most closely to this appearance.
    public func bestMatch(in candidates: [String]) -> String? {
        if candidates.contains(name) { return name }
        switch name {
        case Self.vibrantLight: return candidates.contains(Self.aqua) ? Self.aqua : nil
        case Self.vibrantDark: return candidates.contains(Self.darkAqua) ? Self.darkAqua : nil
        default: return nil
        }
    }
}
