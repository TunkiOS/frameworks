/// A color as red, green, blue and opacity, each from 0 to 1.
public struct ColorValue: Equatable, Sendable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }
}

/// The appearance a dynamic color is resolved for.
public struct ColorAppearance: Equatable, Sendable {
    public var dark: Bool
    public var highContrast: Bool

    public init(dark: Bool = false, highContrast: Bool = false) {
        self.dark = dark
        self.highContrast = highContrast
    }

    /// The appearance of a trait collection's values: dark for the dark
    /// style (2), high contrast for high contrast (1). Unspecified values are
    /// the light, normal-contrast appearance.
    public init(userInterfaceStyle: Int, accessibilityContrast: Int) {
        self.init(dark: userInterfaceStyle == 2, highContrast: accessibilityContrast == 1)
    }
}

/// The system's semantic and accent colors, by the name of their class
/// property without the `Color` suffix.
///
/// QUIRK: these are the values the system resolves each color to in the
/// light and dark styles, at normal and high contrast; the elevated level
/// changes none of them. Observed with `resolvedColorWithTraitCollection:` on
/// Mac Catalyst 27.0, pinned by `systemPaletteValues`.
public enum SystemColorPalette {
    private static func by255(_ value: Double) -> Double { value / 255 }
    private static func rgba(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double) -> ColorValue {
        ColorValue(red: red / 255, green: green / 255, blue: blue / 255, alpha: alpha)
    }

    /// Light, dark, light at high contrast, dark at high contrast.
    static let table: [String: [ColorValue]] = [
        "systemRed": [rgba(255, 56, 60, 1), rgba(255, 66, 69, 1), rgba(233, 21, 45, 1), rgba(255, 97, 101, 1)],
        "systemGreen": [rgba(52, 199, 89, 1), rgba(48, 209, 88, 1), rgba(0, 137, 50, 1), rgba(74, 217, 104, 1)],
        "systemBlue": [rgba(0, 136, 255, 1), rgba(0, 145, 255, 1), rgba(30, 110, 244, 1), rgba(92, 184, 255, 1)],
        "systemOrange": [rgba(255, 141, 40, 1), rgba(255, 146, 48, 1), rgba(197, 83, 0, 1), rgba(255, 160, 86, 1)],
        "systemYellow": [rgba(255, 204, 0, 1), rgba(255, 214, 0, 1), rgba(161, 106, 0, 1), rgba(254, 223, 67, 1)],
        "systemPink": [rgba(255, 45, 85, 1), rgba(255, 55, 95, 1), rgba(231, 18, 77, 1), rgba(255, 138, 196, 1)],
        "systemPurple": [rgba(203, 48, 224, 1), rgba(219, 52, 242, 1), rgba(176, 47, 194, 1), rgba(234, 141, 255, 1)],
        "systemTeal": [rgba(0, 195, 208, 1), rgba(0, 210, 224, 1), rgba(0, 129, 152, 1), rgba(59, 221, 236, 1)],
        "systemIndigo": [rgba(97, 85, 245, 1), rgba(109, 124, 255, 1), rgba(86, 74, 222, 1), rgba(167, 170, 255, 1)],
        "systemBrown": [rgba(172, 127, 94, 1), rgba(183, 138, 102, 1), rgba(149, 109, 81, 1), rgba(219, 166, 121, 1)],
        "systemMint": [rgba(0, 200, 179, 1), rgba(0, 218, 195, 1), rgba(0, 133, 117, 1), rgba(84, 223, 203, 1)],
        "systemCyan": [rgba(0, 192, 232, 1), rgba(60, 211, 254, 1), rgba(0, 126, 174, 1), rgba(109, 217, 255, 1)],
        "systemGray": [rgba(142, 142, 147, 1), rgba(152, 152, 157, 1), rgba(105, 105, 110, 1), rgba(152, 152, 157, 1)],
        "systemGray2": [rgba(174, 174, 178, 1), rgba(99, 99, 102, 1), rgba(142, 142, 147, 1), rgba(124, 124, 128, 1)],
        "systemGray3": [rgba(199, 199, 204, 1), rgba(72, 72, 74, 1), rgba(174, 174, 178, 1), rgba(84, 84, 86, 1)],
        "systemGray4": [rgba(209, 209, 214, 1), rgba(58, 58, 60, 1), rgba(188, 188, 192, 1), rgba(68, 68, 70, 1)],
        "systemGray5": [rgba(229, 229, 234, 1), rgba(44, 44, 46, 1), rgba(216, 216, 220, 1), rgba(54, 54, 56, 1)],
        "systemGray6": [rgba(242, 242, 247, 1), rgba(28, 28, 30, 1), rgba(235, 235, 240, 1), rgba(36, 36, 38, 1)],
        "tintColor": [rgba(0, 136, 255, 1), rgba(0, 145, 255, 1), rgba(30, 110, 244, 1), rgba(92, 184, 255, 1)],
        "label": [rgba(0, 0, 0, by255(216)), rgba(255, 255, 255, by255(216)), rgba(0, 0, 0, 1), rgba(255, 255, 255, 1)],
        "secondaryLabel": [rgba(0, 0, 0, by255(127)), rgba(255, 255, 255, by255(140)), rgba(0, 0, 0, by255(193)), rgba(255, 255, 255, by255(178))],
        "tertiaryLabel": [rgba(0, 0, 0, by255(66)), rgba(255, 255, 255, by255(63)), rgba(0, 0, 0, by255(142)), rgba(255, 255, 255, by255(127))],
        "quaternaryLabel": [rgba(0, 0, 0, by255(25)), rgba(255, 255, 255, by255(25)), rgba(0, 0, 0, by255(89)), rgba(255, 255, 255, by255(76))],
        "link": [rgba(0, 122, 255, 1), rgba(9, 132, 255, 1), rgba(0, 122, 255, 1), rgba(9, 132, 255, 1)],
        "placeholderText": [rgba(0, 0, 0, by255(66)), rgba(255, 255, 255, by255(63)), rgba(0, 0, 0, by255(142)), rgba(255, 255, 255, by255(127))],
        "separator": [rgba(0, 0, 0, by255(25)), rgba(255, 255, 255, by255(25)), rgba(0, 0, 0, by255(25)), rgba(255, 255, 255, by255(25))],
        "opaqueSeparator": [rgba(231, 231, 232, 1), rgba(42, 42, 44, 1), rgba(231, 231, 232, 1), rgba(42, 42, 44, 1)],
        "systemBackground": [rgba(255, 255, 255, 1), rgba(30, 30, 30, 1), rgba(255, 255, 255, 1), rgba(30, 30, 30, 1)],
        "secondarySystemBackground": [rgba(236, 236, 236, 1), rgba(50, 50, 50, 1), rgba(246, 246, 246, 1), rgba(50, 50, 50, 1)],
        "tertiarySystemBackground": [rgba(213, 213, 213, 1), rgba(70, 70, 70, 1), rgba(160, 160, 160, 1), rgba(111, 111, 111, 1)],
        "systemGroupedBackground": [rgba(236, 236, 236, 1), rgba(30, 30, 30, 1), rgba(246, 246, 246, 1), rgba(32, 32, 32, 1)],
        "secondarySystemGroupedBackground": [rgba(255, 255, 255, 1), rgba(50, 50, 50, 1), rgba(255, 255, 255, 1), rgba(50, 50, 50, 1)],
        "tertiarySystemGroupedBackground": [rgba(213, 213, 213, 1), rgba(70, 70, 70, 1), rgba(160, 160, 160, 1), rgba(111, 111, 111, 1)],
        "systemFill": [rgba(120, 120, 128, by255(51)), rgba(120, 120, 128, 0.36), rgba(120, 120, 128, 0.28), rgba(120, 120, 128, 0.44)],
        "secondarySystemFill": [rgba(120, 120, 128, 0.16), rgba(120, 120, 128, 0.32), rgba(120, 120, 128, 0.24), rgba(120, 120, 128, by255(102))],
        "tertiarySystemFill": [rgba(118, 118, 128, 0.12), rgba(118, 118, 128, 0.24), rgba(118, 118, 128, by255(51)), rgba(118, 118, 128, 0.32)],
        "quaternarySystemFill": [rgba(116, 116, 128, 0.08), rgba(118, 118, 128, 0.18), rgba(116, 116, 128, 0.16), rgba(118, 118, 128, 0.26)],
        "lightText": [rgba(255, 255, 255, by255(153)), rgba(255, 255, 255, by255(153)), rgba(255, 255, 255, by255(153)), rgba(255, 255, 255, by255(153))],
        "darkText": [rgba(0, 0, 0, 1), rgba(0, 0, 0, 1), rgba(0, 0, 0, 1), rgba(0, 0, 0, 1)],
    ]

    /// Every name the palette has.
    public static var names: [String] { table.keys.sorted() }

    /// The value of a named color in an appearance; nil for a name the
    /// palette does not have.
    public static func value(_ name: String, in appearance: ColorAppearance) -> ColorValue? {
        guard let variants = table[name] else { return nil }
        return variants[(appearance.dark ? 1 : 0) + (appearance.highContrast ? 2 : 0)]
    }
}
