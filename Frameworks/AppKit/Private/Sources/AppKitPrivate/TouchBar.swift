import Foundation

/// Where touch bars go: the platform's Touch Bar, when the machine has one.
/// AppKit keeps every bar and item as the program builds it and asks the
/// sink only what it cannot know itself.
public protocol TouchBarSink: AnyObject {
    /// Whether a bar or an item is on the Touch Bar now.
    func isShowing(_ object: AnyObject) -> Bool
    /// Puts a popover item's bar over the Touch Bar, with a button that
    /// closes it when asked for.
    func present(_ bar: AnyObject, for item: AnyObject, showsCloseButton: Bool)
    /// Takes a popover item's bar away again.
    func dismiss(_ bar: AnyObject, for item: AnyObject)
}

extension TouchBarSink {
    /// Shows nothing: there is no Touch Bar to show the bar on.
    public func present(_ bar: AnyObject, for item: AnyObject, showsCloseButton: Bool) {}
    /// Nothing is shown, so nothing is taken away.
    public func dismiss(_ bar: AnyObject, for item: AnyObject) {}
}

/// The sink used when the platform has installed none: there is no Touch
/// Bar, so nothing shows.
public final class SilentTouchBarSink: TouchBarSink {
    /// Makes the sink.
    public init() {}
    /// Nothing is showing.
    public func isShowing(_ object: AnyObject) -> Bool { false }
}

/// The installed sink.
public enum TouchBarSinks {
    nonisolated(unsafe) private static var installed: TouchBarSink = SilentTouchBarSink()

    /// The sink AppKit asks; a silent one until the platform installs its own.
    public static var current: TouchBarSink {
        get { installed }
        set { installed = newValue }
    }
}

/// The identifiers every bar understands without a delegate: the spaces and
/// the place where the bars of the responders below go.
public enum TouchBarStandardIdentifier {
    /// A small fixed gap.
    public static let fixedSpaceSmall = "NSTouchBarItemIdentifierFixedSpaceSmall"
    /// A large fixed gap.
    public static let fixedSpaceLarge = "NSTouchBarItemIdentifierFixedSpaceLarge"
    /// A gap that takes the room left over.
    public static let flexibleSpace = "NSTouchBarItemIdentifierFlexibleSpace"
    /// Where the items of other bars go.
    public static let otherItemsProxy = "NSTouchBarItemIdentifierOtherItemsProxy"

    /// Whether the bar makes the item for this identifier itself.
    public static func isStandard(_ identifier: String) -> Bool {
        identifier == fixedSpaceSmall || identifier == fixedSpaceLarge
            || identifier == flexibleSpace || identifier == otherItemsProxy
    }
}

/// Where a bar finds the item for an identifier, in order of preference.
public enum TouchBarItemSource: Equatable {
    /// An item of the bar's template items.
    case template
    /// An item the bar made before.
    case made
    /// A space or proxy the bar makes itself.
    case standard
    /// The delegate is asked.
    case delegate
}

/// Decides where the item for an identifier comes from: the template items
/// first, then an item made before, then the standard ones, and only then
/// the delegate.
public func touchBarItemSource(for identifier: String, inTemplates: Bool, alreadyMade: Bool) -> TouchBarItemSource {
    if inTemplates { return .template }
    if alreadyMade { return .made }
    if TouchBarStandardIdentifier.isStandard(identifier) { return .standard }
    return .delegate
}

/// The keys a touch bar and its items are archived under.
public enum TouchBarArchiveKey {
    /// The customization identifier.
    public static let customization = "NSTouchBarCustomizationIdentifier"
    /// The identifiers the user may add.
    public static let allowed = "NSTouchBarAllowedIdentifiers"
    /// The identifiers the user may not remove.
    public static let required = "NSTouchBarRequiredIdentifiers"
    /// The identifiers shown before the user customizes.
    public static let defaults = "NSTouchBarDefaultIdentifiers"
    /// The item kept in the middle.
    public static let principal = "NSTouchBarPrincipalIdentifier"
    /// The item shown in place of the escape key.
    public static let escape = "NSTouchBarEscapeIdentifier"
    /// The template items.
    public static let templates = "NSTouchBarTemplateItems"
    /// An item's identifier.
    public static let itemIdentifier = "NSTouchBarItemIdentifier"
    /// An item's visibility priority.
    public static let itemPriority = "NSTouchBarItemPriority"
}
