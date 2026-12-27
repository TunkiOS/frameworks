// What an accessible object's role and actions are called for the user, in
// English. The names were read from HICopyAccessibilityRoleDescription and
// HICopyAccessibilityActionDescription, public functions, on macOS 27.0.1;
// only roles and actions the 10.5 library had are here.

public enum AccessibilityDescriptions {
    private static let roles: [String: String] = [
        "AXApplication": "application", "AXBrowser": "browser", "AXBusyIndicator": "busy indicator", "AXButton": "button",
        "AXCheckBox": "checkbox", "AXColorWell": "color well", "AXColumn": "column", "AXComboBox": "combo box", "AXDateField": "date field",
        "AXDisclosureTriangle": "disclosure triangle", "AXDrawer": "drawer", "AXGroup": "group", "AXGrowArea": "grow area",
        "AXHelpTag": "help tag", "AXImage": "image", "AXIncrementor": "stepper", "AXList": "list", "AXMatte": "matte", "AXMenu": "menu",
        "AXMenuBar": "menu bar", "AXMenuBarItem": "menu bar item", "AXMenuButton": "menu button", "AXMenuItem": "menu item",
        "AXOutline": "outline", "AXPopUpButton": "pop up button", "AXProgressIndicator": "progress indicator",
        "AXRadioButton": "radio button", "AXRadioGroup": "radio group", "AXRelevanceIndicator": "relevance indicator", "AXRow": "row",
        "AXRuler": "ruler", "AXRulerMarker": "ruler marker", "AXScrollArea": "scroll area", "AXScrollBar": "scroll bar",
        "AXSheet": "sheet", "AXSlider": "slider", "AXSplitGroup": "split group", "AXSplitter": "splitter", "AXStaticText": "text",
        "AXSystemWide": "system wide element", "AXTabGroup": "tab group", "AXTable": "table", "AXTextArea": "text entry area",
        "AXTextField": "text field", "AXTimeField": "time field", "AXToolbar": "toolbar", "AXUnknown": "unknown",
        "AXValueIndicator": "value indicator", "AXWindow": "window",
    ]

    private static let subroles: [String: [String: String]] = [
        "AXButton": [
            "AXCloseButton": "close button", "AXDecrementArrow": "decrement arrow button", "AXDecrementPage": "decrement page button",
            "AXIncrementArrow": "increment arrow button", "AXIncrementPage": "increment page button",
            "AXMinimizeButton": "minimize button", "AXSortButton": "sort button", "AXToolbarButton": "toolbar button",
            "AXZoomButton": "zoom button",
        ],
        "AXRow": ["AXOutlineRow": "outline row", "AXTableRow": "table row"],
        "AXTextField": ["AXSearchField": "search text field", "AXSecureTextField": "secure text field"],
        "AXWindow": [
            "AXDialog": "dialog", "AXFloatingWindow": "floating window", "AXStandardWindow": "standard window",
            "AXSystemDialog": "system dialog", "AXSystemFloatingWindow": "system floating window",
        ],
    ]

    private static let actions: [String: String] = [
        "AXCancel": "cancel", "AXConfirm": "confirm", "AXDecrement": "decrement", "AXIncrement": "increment", "AXPick": "pick",
        "AXPress": "press", "AXRaise": "raise", "AXShowMenu": "show menu",
    ]

    /// The name of a role, or of a role with a subrole; nil for one that
    /// isn't known.
    public static func role(_ role: String, subrole: String? = nil) -> String? {
        subrole.map { subroles[role]?[$0] } ?? roles[role]
    }

    /// The name of an action; nil for one that isn't known.
    public static func action(_ action: String) -> String? { actions[action] }
}
