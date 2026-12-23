/// The keys under which bar items, item groups, badges, navigation items and
/// bar appearances are archived, and which values are written at all.
///
/// QUIRK: a key is written only for a value that differs from the default,
/// except `UIEnabled` on every bar item and `UILargeTitleDisplayMode` on every
/// navigation item; a background style chosen by a `configureWith…` method
/// is written as `Background.Style` (1 default, 2 opaque, 3 transparent),
/// and a navigation bar's default background as 3. Images, selection,
/// possible titles, primary actions and badges of bar button items are not
/// written. Observed by archiving on Mac Catalyst 27.0, pinned by
/// `barItemArchiveKeys`.
public enum BarItemArchive {
    // Every bar item.
    public static let enabled = "UIEnabled"
    public static let title = "UITitle"
    public static let tag = "UITag"
    public static let imageInsets = "UIImageInsets"
    public static let landscapeImagePhoneInsets = "UILandscapeImagePhoneInsets"
    // Bar button items.
    public static let style = "UIStyle"
    public static let width = "UIWidth"
    public static let action = "UIAction"
    public static let tintColor = "UITintColor"
    public static let customView = "UICustomView"
    public static let menu = "UIBarButtonMenu"
    public static let hidden = "UIItemHidden"
    public static let selectionAsPrimary = "UIBarButtonSelectionAsPrimary"
    public static let hidesSharedBackground = "UIHidesSharedBG"
    public static let sharesBackground = "UISharesBG"
    public static let identifier = "UIIdentifier"
    public static let isSystemItem = "UIIsSystemItem"
    public static let systemItem = "UISystemItem"
    // Tab bar items.
    public static let badgeValue = "UIBadgeValue"
    public static let titlePositionAdjustment = "UITitlePositionAdjustment"
    // Groups.
    public static let groupItems = "UIBarButtonItems"
    public static let groupHidden = "UIGroupHidden"
    public static let representativeItem = "UIRepresentativeItem"
    public static let customizationIdentifier = "UICustomizationIdentifier"
    public static let customizationDisposition = "UICustomizationDisposition"
    // Badges: a count, a text, or neither for a dot.
    public static let badgeCount = "integer"
    public static let badgeString = "string"
    public static let badgeFont = "font"
    public static let badgeForegroundColor = "foregroundColor"
    public static let badgeBackgroundColor = "backgroundColor"
    // Navigation items.
    public static let prompt = "UIPrompt"
    public static let backButtonTitle = "UIBackButtonTitle"
    public static let backBarButtonItem = "UIBackBarButtonItem"
    public static let leftBarButtonItem = "UILeftBarButtonItem"
    public static let leftBarButtonItems = "UILeftBarButtonItems"
    public static let rightBarButtonItem = "UIRightBarButtonItem"
    public static let rightBarButtonItems = "UIRightBarButtonItems"
    public static let leftItemsSupplementBackButton = "UILeftItemsSupplementBackButton"
    public static let backButtonDisplayMode = "UIBackButtonDisplayMode"
    public static let largeTitleDisplayMode = "UILargeTitleDisplayMode"
    public static let navigationStyle = "UIStyle"
    public static let titleView = "UITitleView"
    // Tab bar controllers.
    public static let viewControllers = "UIViewControllers"
    public static let customizableViewControllers = "UICustomizableViewControllers"
    // Bar appearances.
    public static let idiom = "Idiom"
    public static let overrideStyle = "OverrideUIStyle"
    public static let backgroundStyle = "Background.Style"
    public static let backgroundColor = "Background.Color"
    public static let backgroundEffect = "Background.Effect"
    public static let backgroundContentMode = "Background.ImageContentMode"
    public static let shadowColor = "Background.ShadowColor"
    public static let plainButtons = "PlainButtons"
    public static let doneButtons = "DoneButtons"
    public static let backButtons = "BackButtons"
    public static let inlineTitle = "Title.InlineAttributes"
    public static let largeTitle = "Title.LargeAttributes"
    public static let inlineSubtitle = "Title.InlineSubtitleAttrs"
    public static let largeSubtitle = "Title.LargeSubtitleAttributes"
    public static let titleOffset = "Title.InlineOffset"
    public static let stacked = "Stacked"
    public static let inline = "Inline"
    public static let compactInline = "CompactInline"
    public static let positioning = "Layout.Positioning"
    public static let itemSpacing = "Layout.Spacing"
    public static let itemWidth = "Layout.Width"
    public static let selectionTint = "Layout.SelectionIndicatorTintColor"

    /// The background style written for a background chosen by a
    /// `configureWith…` method (0 default, 1 opaque, 2 transparent).
    public static func backgroundStyleValue(_ background: Int, navigationBar: Bool) -> Int {
        switch background {
        case 1: return 2
        case 2: return 3
        default: return navigationBar ? 3 : 1
        }
    }

    /// The background a written style stands for (0 default, 1 opaque, 2
    /// transparent); a navigation bar's 3 is read as its default.
    public static func background(fromStyle style: Int, navigationBar: Bool) -> Int {
        switch style {
        case 2: return 1
        case 3: return navigationBar ? 0 : 2
        default: return 0
        }
    }
}
