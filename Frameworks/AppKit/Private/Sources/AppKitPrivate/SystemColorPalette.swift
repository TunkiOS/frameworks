/// Standard system colors resolved for an AppKit drawing appearance.
public enum SystemColorPalette {
    /// Color components in sRGB.
    public struct RGBA: Equatable, Sendable {
        public let red: Double
        public let green: Double
        public let blue: Double
        public let alpha: Double

        fileprivate init(_ bytes: UInt32) {
            red = Double((bytes >> 24) & 255) / 255
            green = Double((bytes >> 16) & 255) / 255
            blue = Double((bytes >> 8) & 255) / 255
            alpha = Double(bytes & 255) / 255
        }
    }

    private struct AppearanceColors: Sendable {
        let aqua: UInt32
        let darkAqua: UInt32
        let vibrantLight: UInt32
        let vibrantDark: UInt32
    }

    // QUIRK: the standard System catalog resolves to different sRGB
    // components under Aqua, Dark Aqua and the two vibrant appearances.
    // These RGBA bytes were measured using NSColor.colorUsingType: under
    // NSAppearance.performAsCurrentDrawingAppearance: on macOS 27.0.1 with
    // the default blue accent. ColorPaletteABI.m checks these observations.
    private static let colors: [String: AppearanceColors] = [
        "blueControlTintColor": .init(aqua: 0x9BC1E8FF, darkAqua: 0x9BC1E8FF, vibrantLight: 0x9BC1E8FF, vibrantDark: 0x9BC1E8FF),
        "graphiteControlTintColor": .init(aqua: 0xBAC1CCFF, darkAqua: 0xBAC1CCFF, vibrantLight: 0xBAC1CCFF, vibrantDark: 0xBAC1CCFF),
        "clearControlTintColor": .init(aqua: 0xD1D1D1FF, darkAqua: 0xD1D1D1FF, vibrantLight: 0xD1D1D1FF, vibrantDark: 0xD1D1D1FF),
        "windowBackgroundColor": .init(aqua: 0xFFFFFFFF, darkAqua: 0x1E1E1EFF, vibrantLight: 0xFFFFFFFF, vibrantDark: 0x1E1E1EFF),
        "underPageBackgroundColor": .init(aqua: 0xF6F6F6FF, darkAqua: 0x282828FF, vibrantLight: 0xF6F6F6FF, vibrantDark: 0x282828FF),
        "controlBackgroundColor": .init(aqua: 0xFFFFFFFF, darkAqua: 0x1E1E1EFF, vibrantLight: 0xFFFFFFFF, vibrantDark: 0x1E1E1EFF),
        "contentBackgroundColor": .init(aqua: 0xFFFFFFFF, darkAqua: 0x1E1E1EFF, vibrantLight: 0xFFFFFFFF, vibrantDark: 0x1E1E1EFF),
        "controlColor": .init(aqua: 0xFFFFFFFF, darkAqua: 0xFFFFFF3F, vibrantLight: 0xFFFFFFFF, vibrantDark: 0x3C3C3CFF),
        "controlTextColor": .init(aqua: 0x000000D8, darkAqua: 0xFFFFFFD8, vibrantLight: 0x4C4C4CFF, vibrantDark: 0xE5E5E5FF),
        "disabledControlTextColor": .init(aqua: 0x0000003F, darkAqua: 0xFFFFFF3F, vibrantLight: 0xC6C6C6FF, vibrantDark: 0x414141FF),
        "labelColor": .init(aqua: 0x000000D8, darkAqua: 0xFFFFFFD8, vibrantLight: 0x000000B2, vibrantDark: 0xFFFFFFE5),
        "secondaryLabelColor": .init(aqua: 0x0000007F, darkAqua: 0xFFFFFF8C, vibrantLight: 0x808080FF, vibrantDark: 0x7C7C7CFF),
        "tertiaryLabelColor": .init(aqua: 0x00000042, darkAqua: 0xFFFFFF3F, vibrantLight: 0xBFBFBFFF, vibrantDark: 0x414141FF),
        "quaternaryLabelColor": .init(aqua: 0x00000019, darkAqua: 0xFFFFFF19, vibrantLight: 0xE6E6E6FF, vibrantDark: 0x232323FF),
        "quinaryLabelColor": .init(aqua: 0x0000000C, darkAqua: 0xFFFFFF0C, vibrantLight: 0xF2F2F2FF, vibrantDark: 0x141414FF),
        "textColor": .init(aqua: 0x000000FF, darkAqua: 0xFFFFFFFF, vibrantLight: 0x000000FF, vibrantDark: 0xFFFFFFFF),
        "textBackgroundColor": .init(aqua: 0xFFFFFFFF, darkAqua: 0x1E1E1EFF, vibrantLight: 0xFFFFFFFF, vibrantDark: 0x1E1E1EFF),
        "textInsertionPointColor": .init(aqua: 0x007AFFFF, darkAqua: 0x007AFFFF, vibrantLight: 0x0070F5FF, vibrantDark: 0x007AFFFF),
        "placeholderTextColor": .init(aqua: 0x0000007F, darkAqua: 0xFFFFFF8C, vibrantLight: 0x808080FF, vibrantDark: 0x7C7C7CFF),
        "selectedTextColor": .init(aqua: 0x000000FF, darkAqua: 0xFFFFFFFF, vibrantLight: 0x000000FF, vibrantDark: 0xFFFFFFFF),
        "selectedTextBackgroundColor": .init(aqua: 0xB3D7FFFF, darkAqua: 0x3F638BFF, vibrantLight: 0xBFDBFCFF, vibrantDark: 0x3F638BFF),
        "selectedControlColor": .init(aqua: 0xB3D7FFFF, darkAqua: 0x3F638BFF, vibrantLight: 0xBFDBFCFF, vibrantDark: 0x3F638BFF),
        "selectedControlTextColor": .init(aqua: 0x000000D8, darkAqua: 0xFFFFFFD8, vibrantLight: 0x4C4C4CFF, vibrantDark: 0xE5E5E5FF),
        "selectedContentBackgroundColor": .init(aqua: 0x0064E1FF, darkAqua: 0x0059D1FF, vibrantLight: 0x005AD8FF, vibrantDark: 0x0059D1FF),
        "unemphasizedSelectedContentBackgroundColor": .init(aqua: 0xDCDCDCFF, darkAqua: 0x464646FF, vibrantLight: 0xDCDCDCFF, vibrantDark: 0x464646FF),
        "unemphasizedSelectedTextColor": .init(aqua: 0x000000FF, darkAqua: 0xFFFFFFFF, vibrantLight: 0x000000FF, vibrantDark: 0xFFFFFFFF),
        "unemphasizedSelectedTextBackgroundColor": .init(aqua: 0xDCDCDCFF, darkAqua: 0x464646FF, vibrantLight: 0xDCDCDCFF, vibrantDark: 0x464646FF),
        "alternateSelectedControlTextColor": .init(aqua: 0xFFFFFFFF, darkAqua: 0xFFFFFFFF, vibrantLight: 0xFFFFFFFF, vibrantDark: 0xFFFFFFFF),
        "selectedMenuItemTextColor": .init(aqua: 0xFFFFFFFF, darkAqua: 0xFFFFFFFF, vibrantLight: 0xFFFFFFFF, vibrantDark: 0xFFFFFFFF),
        "headerColor": .init(aqua: 0xAAAAAAFF, darkAqua: 0xFFFFFFFF, vibrantLight: 0xAAAAAAFF, vibrantDark: 0xFFFFFFFF),
        "headerTextColor": .init(aqua: 0x000000D8, darkAqua: 0xFFFFFFFF, vibrantLight: 0x000000D8, vibrantDark: 0xFFFFFFFF),
        "gridColor": .init(aqua: 0xE6E6E6FF, darkAqua: 0x1A1A1AFF, vibrantLight: 0xE6E6E6FF, vibrantDark: 0x232323FF),
        "separatorColor": .init(aqua: 0x00000019, darkAqua: 0xFFFFFF19, vibrantLight: 0xE6E6E6FF, vibrantDark: 0x232323FF),
        "linkColor": .init(aqua: 0x0068DAFF, darkAqua: 0x419CFFFF, vibrantLight: 0x005ED0FF, vibrantDark: 0x419CFFFF),
        "shadowColor": .init(aqua: 0x000000FF, darkAqua: 0x000000FF, vibrantLight: 0x000000FF, vibrantDark: 0x000000FF),
        "highlightColor": .init(aqua: 0xFFFFFFFF, darkAqua: 0xB4B4B4FF, vibrantLight: 0xFFFFFFFF, vibrantDark: 0xB4B4B4FF),
        "keyboardFocusIndicatorColor": .init(aqua: 0x0067F47F, darkAqua: 0x1AA9FF7F, vibrantLight: 0x0032D97F, vibrantDark: 0x1AA9FF7F),
        "windowFrameColor": .init(aqua: 0xAAAAAAFF, darkAqua: 0xAAAAAAFF, vibrantLight: 0xAAAAAAFF, vibrantDark: 0xAAAAAAFF),
        "windowFrameTextColor": .init(aqua: 0x000000D8, darkAqua: 0xFFFFFFD8, vibrantLight: 0x4C4C4CFF, vibrantDark: 0xE5E5E5FF),
        "scrollBarColor": .init(aqua: 0xAAAAAAFF, darkAqua: 0xAAAAAAFF, vibrantLight: 0xAAAAAAFF, vibrantDark: 0xAAAAAAFF),
        "knobColor": .init(aqua: 0x9999BBFF, darkAqua: 0x9999BBFF, vibrantLight: 0x9999BBFF, vibrantDark: 0x9999BBFF),
        "selectedKnobColor": .init(aqua: 0x666699FF, darkAqua: 0x666699FF, vibrantLight: 0x666699FF, vibrantDark: 0x666699FF),
        "controlShadowColor": .init(aqua: 0x00000044, darkAqua: 0x00000044, vibrantLight: 0x00000044, vibrantDark: 0x00000044),
        "controlDarkShadowColor": .init(aqua: 0x000000FF, darkAqua: 0x000000FF, vibrantLight: 0x000000FF, vibrantDark: 0x000000FF),
        "controlHighlightColor": .init(aqua: 0xFFFFFFFF, darkAqua: 0xFFFFFF19, vibrantLight: 0xFFFFFFFF, vibrantDark: 0x464646FF),
        "controlLightHighlightColor": .init(aqua: 0xFFFFFFFF, darkAqua: 0xFFFFFF19, vibrantLight: 0xFFFFFFFF, vibrantDark: 0x464646FF),
        "findHighlightColor": .init(aqua: 0xFFFF00FF, darkAqua: 0xFFFF00FF, vibrantLight: 0xFFFF00FF, vibrantDark: 0xFFFF00FF),
        "controlAccentColor": .init(aqua: 0x007AFFFF, darkAqua: 0x007AFFFF, vibrantLight: 0x0070F5FF, vibrantDark: 0x007AFFFF),
        "systemBlueColor": .init(aqua: 0x0088FFFF, darkAqua: 0x0091FFFF, vibrantLight: 0x0070F5FF, vibrantDark: 0x148EFFFF),
        "systemBrownColor": .init(aqua: 0xAC7F5EFF, darkAqua: 0xB78A66FF, vibrantLight: 0x987A54FF, vibrantDark: 0xB69872FF),
        "systemGrayColor": .init(aqua: 0x8E8E93FF, darkAqua: 0x98989DFF, vibrantLight: 0x848489FF, vibrantDark: 0xA2A2A7FF),
        "systemGreenColor": .init(aqua: 0x34C759FF, darkAqua: 0x30D158FF, vibrantLight: 0x1EC337FF, vibrantDark: 0x3CE155FF),
        "systemIndigoColor": .init(aqua: 0x6155F5FF, darkAqua: 0x6D7CFFFF, vibrantLight: 0x5452CCFF, vibrantDark: 0x6361F2FF),
        "systemOrangeColor": .init(aqua: 0xFF8D28FF, darkAqua: 0xFF9230FF, vibrantLight: 0xF58B00FF, vibrantDark: 0xFFA914FF),
        "systemPinkColor": .init(aqua: 0xFF2D55FF, darkAqua: 0xFF375FFF, vibrantLight: 0xF5234BFF, vibrantDark: 0xFF4169FF),
        "systemPurpleColor": .init(aqua: 0xCB30E0FF, darkAqua: 0xDB34F2FF, vibrantLight: 0x9F4BC9FF, vibrantDark: 0xCC65FFFF),
        "systemRedColor": .init(aqua: 0xFF383CFF, darkAqua: 0xFF4245FF, vibrantLight: 0xF53126FF, vibrantDark: 0xFF4F44FF),
        "systemTealColor": .init(aqua: 0x00C3D0FF, darkAqua: 0x00D2E0FF, vibrantLight: 0x2EA7BDFF, vibrantDark: 0x44D4EDFF),
        "systemYellowColor": .init(aqua: 0xFFCC00FF, darkAqua: 0xFFD600FF, vibrantLight: 0xF5C200FF, vibrantDark: 0xFFE014FF),
        "systemMintColor": .init(aqua: 0x00C8B3FF, darkAqua: 0x00DAC3FF, vibrantLight: 0x00BDB4FF, vibrantDark: 0x6CE0DBFF),
        "systemCyanColor": .init(aqua: 0x00C0E8FF, darkAqua: 0x3CD3FEFF, vibrantLight: 0x41AFDCFF, vibrantDark: 0x5ACDFAFF),
        "systemFillColor": .init(aqua: 0x00000019, darkAqua: 0xFFFFFF19, vibrantLight: 0xD9D9D9FF, vibrantDark: 0x242424FF),
        "secondarySystemFillColor": .init(aqua: 0x00000014, darkAqua: 0xFFFFFF14, vibrantLight: 0xE6E6E6FF, vibrantDark: 0x141414FF),
        "tertiarySystemFillColor": .init(aqua: 0x0000000C, darkAqua: 0xFFFFFF0C, vibrantLight: 0xF2F2F2FF, vibrantDark: 0x0D0D0DFF),
        "quaternarySystemFillColor": .init(aqua: 0x00000007, darkAqua: 0xFFFFFF07, vibrantLight: 0xF7F7F7FF, vibrantDark: 0x090909FF),
        "quinarySystemFillColor": .init(aqua: 0x00000002, darkAqua: 0xFFFFFF02, vibrantLight: 0xFBFBFBFF, vibrantDark: 0x070707FF),
        "secondarySelectedControlColor": .init(aqua: 0xDCDCDCFF, darkAqua: 0x464646FF, vibrantLight: 0xDCDCDCFF, vibrantDark: 0x464646FF),
        "alternateSelectedControlColor": .init(aqua: 0x0064E1FF, darkAqua: 0x0059D1FF, vibrantLight: 0x005AD8FF, vibrantDark: 0x0059D1FF),
        "selectedMenuItemColor": .init(aqua: 0x4277F4FF, darkAqua: 0x4277F4FF, vibrantLight: 0x4277F4FF, vibrantDark: 0x4277F4FF),
        "alternatingContentBackgroundColor": .init(aqua: 0xF4F5F5FF, darkAqua: 0xFFFFFF0C, vibrantLight: 0xF4F5F5FF, vibrantDark: 0x121212FF),
        "controlAlternatingRowColor": .init(aqua: 0xF4F5F5FF, darkAqua: 0xFFFFFF0C, vibrantLight: 0xF4F5F5FF, vibrantDark: 0x121212FF),
    ]

    /// Whether a name belongs to the standard System color catalog.
    public static func contains(_ name: String) -> Bool { colors[name] != nil }

    /// Resolves a catalog color for the supplied drawing appearance.
    public static func color(named name: String, appearanceName: String) -> RGBA? {
        guard let color = colors[name] else { return nil }
        let appearance = AppearanceDescriptor(requestedName: appearanceName)
        switch appearance.name {
        case AppearanceDescriptor.darkAqua: return RGBA(color.darkAqua)
        case AppearanceDescriptor.vibrantLight: return RGBA(color.vibrantLight)
        case AppearanceDescriptor.vibrantDark: return RGBA(color.vibrantDark)
        default: return RGBA(color.aqua)
        }
    }
}
