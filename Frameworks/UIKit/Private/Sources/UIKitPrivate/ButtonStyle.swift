/// The looks a button configuration starts from, and the colors each one
/// gives the button's parts in each state.
public enum ButtonStyle: Int, CaseIterable {
    case plain, tinted, gray, filled, borderless, bordered, borderedTinted, borderedProminent
    case glass, prominentGlass, clearGlass, prominentClearGlass

    /// A color a style asks for, before the button's tint is known.
    public enum ColorRole: Equatable {
        /// No color.
        case clear
        /// The button's tint color at an opacity.
        case tint(Double)
        /// The neutral fill gray at an opacity.
        case gray(Double)
        /// White.
        case white
        /// The gray of disabled text.
        case disabledText
    }

    /// The corner style a configuration of this style starts with: dynamic (0) or, for glass, capsule (4).
    /// QUIRK: every style but the glass ones starts with the dynamic corner style and a background corner radius of 17; the glass ones with capsule and 5.95; observed on Mac Catalyst 27.0 through UIButtonConfiguration, pinned by runButtonTests.
    public var cornerStyle: Int { isGlass ? 4 : 0 }

    /// The corner radius the style's background starts with.
    public var backgroundCornerRadius: Double { isGlass ? 5.95 : 17 }

    /// The content insets of a button size: medium 7 and 12, large 15 and 20, small and mini 5 and 10 (top and bottom, then the sides).
    /// QUIRK: setting the size resets the content insets to these; observed on Mac Catalyst 27.0, pinned by runButtonTests.
    public static func contentInsets(size: Int) -> (vertical: Double, horizontal: Double) {
        switch size {
        case 3: return (15, 20)
        case 1, 2: return (5, 10)
        default: return (7, 12)
        }
    }

    /// Whether a selected button of this style draws as selected without help.
    /// QUIRK: filled, bordered prominent and the glass styles start with automaticallyUpdateForSelection off, the others on; observed on Mac Catalyst 27.0, pinned by runButtonTests.
    public var updatesForSelection: Bool {
        switch self {
        case .filled, .borderedProminent, .glass, .prominentGlass, .clearGlass, .prominentClearGlass: return false
        default: return true
        }
    }

    /// Whether this is one of the glass styles.
    public var isGlass: Bool { rawValue >= ButtonStyle.glass.rawValue }

    /// Whether the style fills its background with the tint.
    public var isProminent: Bool {
        self == .filled || self == .borderedProminent || self == .prominentGlass || self == .prominentClearGlass
    }

    /// The background's color in a state.
    /// QUIRK: the backgrounds an updated configuration gets are the tint at 0.18 (tinted; 0.117 highlighted) or 1 (filled; 0.75 highlighted), the fill gray at 0.16 (gray; 0.12 highlighted), clear for plain and borderless, and the fill gray at 0.12 when disabled; observed through updatedConfigurationForButton: on Mac Catalyst 27.0, pinned by runButtonTests.
    public func backgroundRole(enabled: Bool, highlighted: Bool) -> ColorRole {
        switch self {
        case .plain, .borderless, .clearGlass:
            return .clear
        case .tinted, .borderedTinted:
            return enabled ? .tint(highlighted ? 0.117 : 0.18) : .gray(0.12)
        case .gray, .bordered, .glass:
            return .gray(enabled && !highlighted ? 0.16 : 0.12)
        case .filled, .borderedProminent, .prominentGlass, .prominentClearGlass:
            return enabled ? .tint(highlighted ? 0.75 : 1) : .gray(0.12)
        }
    }

    /// The title's and image's color in a state.
    public func foregroundRole(enabled: Bool, highlighted: Bool) -> ColorRole {
        guard enabled else { return .disabledText }
        if isProminent { return .white }
        return .tint(highlighted && (self == .plain || self == .borderless) ? 0.5 : 1)
    }
}
