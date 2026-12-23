/// What the visual effects know about their styles: the names their
/// descriptions use, and the plain overlay a blur style lays over what is
/// behind it.
public enum VisualEffectStyles {
    /// The name of a blur style as descriptions print it, for the styles a
    /// description gives by name; nil for the materials.
    public static func blurStyleName(_ style: Int) -> String? {
        switch style {
        case 0: return "UIBlurEffectStyleExtraLight"
        case 1: return "UIBlurEffectStyleLight"
        case 2: return "UIBlurEffectStyleDark"
        case 3: return "UIBlurEffectStyleExtraDark"
        case 4: return "UIBlurEffectStyleRegular"
        case 5: return "UIBlurEffectStyleProminent"
        case 6: return "UIBlurEffectStyleSystemUltraThinMaterial"
        case 7: return "UIBlurEffectStyleSystemThinMaterial"
        case 8: return "UIBlurEffectStyleSystemMaterial"
        case 9: return "UIBlurEffectStyleSystemThickMaterial"
        case 10: return "UIBlurEffectStyleSystemChromeMaterial"
        case 11: return "UIBlurEffectStyleSystemUltraThinMaterialLight"
        case 12: return "UIBlurEffectStyleSystemThinMaterialLight"
        case 13: return "UIBlurEffectStyleSystemMaterialLight"
        case 14: return "UIBlurEffectStyleSystemThickMaterialLight"
        case 15: return "UIBlurEffectStyleSystemChromeMaterialLight"
        case 16: return "UIBlurEffectStyleSystemUltraThinMaterialDark"
        case 17: return "UIBlurEffectStyleSystemThinMaterialDark"
        case 18: return "UIBlurEffectStyleSystemMaterialDark"
        case 19: return "UIBlurEffectStyleSystemThickMaterialDark"
        case 20: return "UIBlurEffectStyleSystemChromeMaterialDark"
        default: return nil
        }
    }

    /// Whether a blur style is one of the materials of iOS 13 and later.
    public static func isMaterial(_ style: Int) -> Bool { (6...20).contains(style) }

    /// The material number a material style's description gives: the five
    /// thicknesses, from ultra thin to chrome, whatever the appearance.
    public static func materialNumber(_ style: Int) -> Int? {
        guard isMaterial(style) else { return nil }
        return [26, 20, 6, 5, 3][(style - 6) % 5]
    }

    /// A blur effect's description after the object's address.
    /// QUIRK: the traditional styles print their name, the materials a
    /// material number with blending mode 1; observed with `description` on
    /// Mac Catalyst 27.0, pinned by runVisualEffectTests.
    public static func blurDescription(_ style: Int) -> String {
        if let number = materialNumber(style) {
            return "material=\(number), blendingMode=1, emphasized=NO"
        }
        return "style=\(blurStyleName(style) ?? "UIBlurEffectStyle\(style)")"
    }

    /// The name of a vibrancy style as descriptions print it.
    public static func vibrancyStyleName(_ style: Int) -> String {
        let names = ["Label", "SecondaryLabel", "TertiaryLabel", "QuaternaryLabel",
                     "Fill", "SecondaryFill", "TertiaryFill", "Separator"]
        return "UIVibrancyEffectStyle" + (names.indices.contains(style) ? names[style] : "\(style)")
    }

    /// A vibrancy effect's description after the object's address.
    /// QUIRK: over a traditional blur style the vibrancy style is left out;
    /// observed with `description` on Mac Catalyst 27.0, pinned by
    /// runVisualEffectTests.
    public static func vibrancyDescription(blurStyle: Int, vibrancyStyle: Int) -> String {
        let blur = "style=\(blurStyleName(blurStyle) ?? "UIBlurEffectStyle\(blurStyle)")"
        guard isMaterial(blurStyle) else { return blur }
        return blur + " vibrancyStyle=" + vibrancyStyleName(vibrancyStyle)
    }

    /// The gray level and opacity of the flat layer a traditional blur style
    /// lays over the blurred backdrop; nil for the materials, which have none.
    /// QUIRK: the levels are those of the effect view's tint subview, the
    /// same in light and dark; observed on Mac Catalyst 27.0, pinned by
    /// runVisualEffectTests.
    public static func overlay(_ style: Int) -> (white: Double, alpha: Double)? {
        switch style {
        case 0, 5: return (0.97, 0.8)
        case 1, 4: return (1, 0.3)
        case 2, 3: return (0.11, 0.73)
        default: return nil
        }
    }
}
