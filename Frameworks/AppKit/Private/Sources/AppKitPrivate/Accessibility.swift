import Foundation

/// Where accessibility notifications go: the platform's assistive
/// technology, when one is listening. AppKit keeps every element's
/// accessibility state itself and only tells the sink what changed.
public protocol AccessibilitySink: AnyObject {
    /// Tells listeners that something happened to an element.
    func post(_ notification: String, for element: AnyObject, userInfo: [String: Any]?)
    /// Asks that the windows of this process be kept out of screen captures
    /// made for assistive technology, or no longer be; answers whether the
    /// request was taken.
    func setMayContainProtectedContent(_ flag: Bool) -> Bool
}

/// The sink used when the platform has installed none: nothing listens, so
/// notifications go nowhere and every request is taken.
public final class SilentAccessibilitySink: AccessibilitySink {
    /// Makes the sink.
    public init() {}
    /// Drops the notification.
    public func post(_ notification: String, for element: AnyObject, userInfo: [String: Any]?) {}
    /// Takes the request.
    public func setMayContainProtectedContent(_ flag: Bool) -> Bool { true }
}

/// The installed sink.
public enum AccessibilitySinks {
    nonisolated(unsafe) private static var installed: AccessibilitySink = SilentAccessibilitySink()

    /// The sink AppKit tells; a silent one until the platform installs its own.
    public static var current: AccessibilitySink {
        get { installed }
        set { installed = newValue }
    }
}

/// The words a user is shown for accessibility roles, subroles and actions.
public enum AccessibilityDescriptions {
    /// The roles and subroles AppKit names, without the "AX" prefix.
    private static let known: Set<String> = [
        "Unknown", "Button", "RadioButton", "CheckBox", "Slider", "TabGroup", "TextField", "StaticText",
        "TextArea", "ScrollArea", "PopUpButton", "MenuButton", "Table", "Application", "Group", "RadioGroup",
        "List", "ScrollBar", "ValueIndicator", "Image", "MenuBar", "MenuBarItem", "Menu", "MenuItem", "Column",
        "Row", "Toolbar", "BusyIndicator", "ProgressIndicator", "Window", "Drawer", "SystemWide", "Outline",
        "Incrementor", "Browser", "ComboBox", "SplitGroup", "Splitter", "ColorWell", "GrowArea", "Sheet",
        "HelpTag", "Matte", "Ruler", "RulerMarker", "Link", "DisclosureTriangle", "Grid", "RelevanceIndicator",
        "DateTimeArea", "LevelIndicator", "Cell", "Popover", "Page", "Heading", "ListMarker", "WebArea",
        "LayoutArea", "LayoutItem", "Handle", "CloseButton", "ZoomButton", "MinimizeButton", "ToolbarButton",
        "TableRow", "OutlineRow", "SecureTextField", "StandardWindow", "Dialog", "SystemDialog",
        "FloatingWindow", "SystemFloatingWindow", "IncrementArrow", "DecrementArrow", "IncrementPage",
        "DecrementPage", "SearchField", "TextAttachment", "TextLink", "Timeline", "SortButton",
        "RatingIndicator", "ContentList", "DefinitionList", "FullScreenButton", "Toggle", "Switch",
        "DescriptionList", "TabButton", "CollectionList", "SectionList", "Suggestion",
    ]

    /// Names that are not the words of the role run together.
    /// QUIRK: the system's NSAccessibilityRoleDescription gave these words
    /// for these roles on macOS 27.0.1; pinned by AccessibilityTests and
    /// AccessibilityDescriptionTests.
    private static let renamed: [String: String] = [
        "StaticText": "text",
        "TextArea": "text entry area",
        "Incrementor": "stepper",
        "CheckBox": "checkbox",
        "Toggle": "toggle button",
    ]

    /// The actions AppKit names, without the "AX" prefix.
    private static let actions: Set<String> = [
        "Press", "Increment", "Decrement", "Confirm", "Pick", "Cancel", "Raise", "ShowMenu", "Delete",
        "ScrollToVisible", "ShowAlternateUI", "ShowDefaultUI",
    ]

    /// The description of a role, or of its subrole when the subrole is one
    /// AppKit names. A role AppKit does not name is described by itself.
    public static func role(_ role: String, subrole: String?) -> String {
        if let subrole, let words = describe(subrole) { return words }
        return describe(role) ?? role
    }

    /// The description of an action; an action AppKit does not name is
    /// described by itself.
    public static func action(_ action: String) -> String {
        guard let name = bare(action), actions.contains(name) else { return action }
        return words(name)
    }

    /// The words for a role or subrole AppKit names; nil for any other.
    private static func describe(_ name: String) -> String? {
        guard let name = bare(name), known.contains(name) else { return nil }
        return renamed[name] ?? words(name)
    }

    /// The name without its "AX" prefix; nil when it has none.
    private static func bare(_ name: String) -> String? {
        name.hasPrefix("AX") ? String(name.dropFirst(2)) : nil
    }

    /// The words of a run-together name, lower-cased: "PopUpButton" is
    /// "pop up button". A run of capitals stays one word.
    static func words(_ name: String) -> String {
        var result = ""
        let letters = Array(name)
        for (index, letter) in letters.enumerated() {
            if letter.isUppercase, index > 0 {
                let previousUpper = letters[index - 1].isUppercase
                let nextLower = index + 1 < letters.count && letters[index + 1].isLowercase
                if !previousUpper || nextLower { result.append(" ") }
            }
            result.append(letter)
        }
        return result.lowercased()
    }
}
