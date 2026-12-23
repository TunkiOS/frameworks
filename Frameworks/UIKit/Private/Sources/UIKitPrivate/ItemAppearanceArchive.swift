/// The keys under which bar button item and tab bar item appearances are archived.
///
/// QUIRK: the style goes under `DefaultStyle` while no state was changed and
/// under `CustomizedStyle` once one was; each changed value goes under
/// `<State>.<Field>` (`Normal.TitlePosition`), text attributes as an
/// attributed string of one space and offsets as strings. Observed by
/// archiving appearances on Mac Catalyst 27.0, pinned by `itemAppearanceKeys`.
public enum ItemAppearanceArchive {
    /// The key of the style.
    public static func styleKey(customized: Bool) -> String { customized ? "CustomizedStyle" : "DefaultStyle" }

    /// Both style keys, the customized one first.
    public static let styleKeys = ["CustomizedStyle", "DefaultStyle"]

    /// The key of one state's value.
    public static func key(state: State, field: Field) -> String { state.rawValue + "." + field.rawValue }

    /// The text carrying archived text attributes.
    public static let attributeCarrier = " "

    /// An appearance's states.
    public enum State: String, CaseIterable, Sendable {
        case normal = "Normal", highlighted = "Highlighted", selected = "Selected", disabled = "Disabled", focused = "Focused"
    }

    /// The values a state keeps.
    public enum Field: String, CaseIterable, Sendable {
        case titleTextAttributes = "TitleTextAttributes"
        case titlePosition = "TitlePosition"
        case backgroundImage = "BackgroundImage"
        case backgroundImagePosition = "BackgroundImagePosition"
        case iconColor = "IconColor"
        case badgePosition = "BadgePosition"
        case badgeBackgroundColor = "BadgeBackgroundColor"
        case badgeTextAttributes = "BadgeTextAttributes"
        case badgeTitlePosition = "BadgeTitlePosition"
    }
}
