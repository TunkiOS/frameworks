// The Appearance Manager's measurements as 64-bit HIToolbox answers them:
// theme metrics, menu spacing, the theme's identifier, the text color that
// goes with a background brush, and the Core Text font for a theme font.
//
// Every table here was recorded by calling the system's HIToolbox through
// its public functions on macOS 27.0.1 (arm64), and is pinned by
// ThemeMetricsTests and the ThemeMetricsABI fixture.

/// Status codes the theme calls answer, with the SDK's values.
public enum ThemeStatus: Int32, Sendable {
    case noError = 0
    case parameter = -50
    /// themeNoAppropriateBrushErr: no text color goes with the brush.
    case noAppropriateBrush = -30568
}

public enum ThemeMetrics {

    /// CopyThemeIdentifier: the one appearance there is.
    public static let identifier = "com.apple.theme.appearance.aqua.blue"

    /// GetThemeMetric: the size a kThemeMetric constant names, or nil for a
    /// number past the last one.
    public static func metric(_ metric: Int) -> Int32? {
        values.indices.contains(metric) ? values[metric] : nil
    }

    /// kThemeMetricScrollBarWidth (0) to kThemeMetricSegmentedControlSeparatorWidth (141).
    private static let values: [Int32] = [
        15, 11, 18, 18, 2, 1, 1, 4, 3, 0, 23, 12, 3, -1, 1, 19, 10, 20, 20, 20,
        17, 16, 21, 18, 19, 13, 13, 21, 13, 9, 20, 17, 16, 20, 17, 17, 15, 10, 15, 11,
        25, 22, 5, 15, 4, 22, 5, 15, 4, 13, 18, 14, 18, 14, 13, 14, 6, 6, 12, 4,
        2, 1, 1, 18, 9, 3, 0, 22, 12, 6, 2, 2, 1, 2, 17, 14, 13, 13, 2, 3,
        17, 0, 15, 0, 15, 11, 18, 12, 11, 10, 15, 19, 12, 11, 4, 5, 15, 15, 16, 11,
        10, 8, 2, 15, 0, 11, 5, 4, 12, 25, 23, 10, 2, 11, 11, 3, 21, 16, 14, 2,
        12, 12, 3, 24, 20, 2, 0, 7, 9, 9, 19, 20, 26, 26, 20, 20, 18, 17, 1, 21,
        18, 25,
    ]

    // MARK: Menus

    /// GetThemeMenuSeparatorHeight.
    public static let menuSeparatorHeight: Int16 = 11

    /// GetThemeMenuTitleExtra: what a menu title adds to its text's width.
    public static func menuTitleExtra(isSquished: Bool) -> Int16 { isSquished ? 15 : 20 }

    /// GetThemeMenuItemExtra: what an item adds to its text's height and
    /// width, or nil for a kind of item there isn't.
    public static func menuItemExtra(_ type: UInt16) -> (height: Int16, width: Int16)? {
        // QUIRK: only the low four bits choose the kind (plain 0, submenu 1,
        // the scroll arrows 2 and 3, and 4, which measures as a submenu); 5
        // to 15 fail. A submenu's width shrinks from 28 to 24 when bit 4, 6
        // or 7 is also set, and the flags above them change nothing. Observed
        // for all 65536 values with GetThemeMenuItemExtra on macOS 27.0.1,
        // pinned by menuItemExtraFollowsTheLowBits.
        switch type & 0xF {
        case 0: return (6, 10)
        case 1, 4: return (6, type & 0xD0 == 0 ? 28 : 24)
        case 2, 3: return (2, 10)
        default: return nil
        }
    }

    // MARK: Text colors

    /// HIThemeGetTextColorForThemeBrush: the ThemeTextColor for text on a
    /// dialog's, an alert's or a modeless dialog's background (brushes 1 to
    /// 6) or a notification window's (48). `stored` is what the call writes
    /// even when it fails, or nil when it writes nothing.
    public static func textColor(forBrush brush: Int16, isActive: Bool) -> (stored: Int16?, status: ThemeStatus) {
        switch brush {
        case 1 ... 6:
            // Each background comes as an active and an inactive brush; the
            // text colors come in the same pairs.
            let active = (brush - 1) / 2 * 2 + 1
            return (isActive ? active : active + 1, .noError)
        case 48: return (47, .noError)
        // QUIRK: a real brush with no text color of its own stores 0 as the
        // call fails; one there isn't stores nothing. Observed with
        // HIThemeGetTextColorForThemeBrush for brushes -12 to 65 on macOS
        // 27.0.1, pinned by textColorForBrushStoresZeroForRealBrushes.
        case -5 ... -1, 7 ... 59: return (0, .noAppropriateBrush)
        default: return (nil, .noAppropriateBrush)
        }
    }

    // MARK: Fonts

    /// HIThemeGetUIFontType: the CTFontUIFontType for a ThemeFontID, or -1
    /// (kCTFontUIFontNone) for one with none.
    public static func uiFontType(_ font: UInt16) -> Int32 {
        switch font {
        case 0: return 2      // system
        case 1: return 4      // small system
        case 2: return 5      // small emphasized system
        case 3: return 8      // views
        case 4: return 3      // emphasized system
        case 5: return 9      // application
        case 6: return 10     // label
        case 7: return 19     // system detail
        case 8: return 20     // emphasized system detail
        case 100 ... 107: return Int32(font) - 89   // menu title to alert header
        case 108: return 21   // toolbar
        case 109: return 6    // mini system
        // QUIRK: five numbers past the documented IDs come back as they
        // are, and 1004 as the menu item font. Observed for all 65536 IDs
        // with HIThemeGetUIFontType on macOS 27.0.1, pinned by
        // uiFontTypeCoversEveryThemeFont.
        case 1000, 1001, 1002, 1005, 1006: return Int32(font)
        case 1004: return 12
        default: return -1
        }
    }
}
