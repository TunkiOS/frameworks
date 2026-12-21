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
    /// The roles AppKit describes, without the "AX" prefix, and the words for
    /// each where they are not simply the name's own words.
    /// QUIRK: the system's NSAccessibilityRoleDescription gave these words for
    /// these roles on macOS 27.0.1, and left "AXListMarker", "AXWebArea" and
    /// the subroles other than those below as they are; pinned by
    /// AccessibilityDescriptionTests.
    private static let roles: [String: String?] = [
        "Unknown": nil, "Button": nil, "RadioButton": nil, "CheckBox": "checkbox", "Slider": nil,
        "TabGroup": nil, "TextField": nil, "StaticText": "text", "TextArea": "text entry area", "ScrollArea": nil,
        "PopUpButton": nil, "MenuButton": nil, "Table": nil, "Application": nil, "Group": nil, "RadioGroup": nil,
        "List": nil, "ScrollBar": nil, "ValueIndicator": nil, "Image": nil, "MenuBar": nil, "MenuBarItem": nil,
        "Menu": nil, "MenuItem": nil, "Column": nil, "Row": nil, "Toolbar": nil, "BusyIndicator": nil,
        "ProgressIndicator": nil, "Window": nil, "Drawer": nil, "SystemWide": "system wide element", "Outline": nil,
        "Incrementor": "stepper", "Browser": nil, "ComboBox": nil, "SplitGroup": nil, "Splitter": nil,
        "ColorWell": nil, "GrowArea": nil, "Sheet": nil, "HelpTag": nil, "Matte": nil, "Ruler": nil,
        "RulerMarker": nil, "Link": nil, "DisclosureTriangle": nil, "Grid": nil, "RelevanceIndicator": nil,
        "DateTimeArea": nil, "LevelIndicator": nil, "Cell": nil, "Popover": nil, "Page": nil, "Heading": nil,
        "LayoutArea": nil, "LayoutItem": nil, "Handle": nil, "Scrubber": nil, "OutlineRow": nil,
        "SecureTextField": nil, "SortButton": nil,
    ]

    /// The subroles that change a role's words, by role, without prefixes.
    private static let subroles: [String: [String: String]] = [
        "Button": [
            "CloseButton": "close button", "ZoomButton": "zoom button", "MinimizeButton": "minimize button",
            "ToolbarButton": "toolbar button", "IncrementArrow": "increment arrow button",
            "DecrementArrow": "decrement arrow button", "IncrementPage": "increment page button",
            "DecrementPage": "decrement page button", "SortButton": "sort button",
            "FullScreenButton": "full screen button", "Toggle": "toggle button", "Switch": "switch",
        ],
        "RadioButton": ["TabButton": "tab"],
        "CheckBox": ["Toggle": "toggle button", "Switch": "switch"],
        "Slider": ["Timeline": "time line", "RatingIndicator": "rating indicator"],
        "TextField": ["SecureTextField": "secure text field", "SearchField": "search text field",
                      "TextAttachment": "attached text"],
        "StaticText": ["TextAttachment": "attached text"],
        "List": ["ContentList": "content list", "DefinitionList": "definition list",
                 "DescriptionList": "description list", "CollectionList": "collection", "SectionList": "section"],
        "Image": ["TextAttachment": "attached image"],
        "Row": ["TableRow": "table row", "OutlineRow": "outline row"],
        "Window": ["StandardWindow": "standard window", "Dialog": "dialog", "SystemDialog": "system dialog",
                   "FloatingWindow": "floating window", "SystemFloatingWindow": "system floating window"],
        "Link": ["TextLink": "hyperlink"],
    ]

    /// The actions AppKit names, without the "AX" prefix.
    private static let actions: Set<String> = [
        "Press", "Increment", "Decrement", "Confirm", "Pick", "Cancel", "Raise", "ShowMenu", "Delete",
        "ScrollToVisible", "ShowAlternateUI", "ShowDefaultUI",
    ]

    /// The description of a role, or of the role with its subrole when the
    /// pair has words of its own. A role AppKit does not name is described
    /// by itself.
    public static func role(_ role: String, subrole: String?) -> String {
        guard let name = bare(role), let entry = roles[name] else { return role }
        if let subrole, let sub = bare(subrole), let words = subroles[name]?[sub] { return words }
        return entry ?? words(name)
    }

    /// The description of an action; an action AppKit does not name is
    /// described by itself.
    public static func action(_ action: String) -> String {
        guard let name = bare(action), actions.contains(name) else { return action }
        return words(name)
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

/// What an object of a class is to assistive technology before it is told
/// otherwise.
public struct AccessibilityDefaults: Equatable {
    /// The role, or nil for none.
    public var role: String?
    /// The subrole, or nil for none.
    public var subrole: String?
    /// Whether the object is an element of its own.
    public var isElement: Bool
    /// Whether the object reads as usable.
    public var isEnabled: Bool

    /// Defaults with the values given.
    public init(role: String?, subrole: String? = nil, isElement: Bool, isEnabled: Bool) {
        self.role = role
        self.subrole = subrole
        self.isElement = isElement
        self.isEnabled = isEnabled
    }
}

/// The roles AppKit's own classes report, and the actions that go with
/// roles.
public enum AccessibilityRoles {
    /// The defaults of each class that has its own, by class name.
    /// QUIRK: read back from new instances of these classes with the
    /// system's AppKit on macOS 27.0.1 (role, subrole, isAccessibilityElement
    /// and isAccessibilityEnabled); controls report no role of their own and
    /// leave it to their cells. Pinned by AccessibilityRoleTests and
    /// AccessibilityTests.
    private static let table: [String: AccessibilityDefaults] = [
        "NSResponder": .init(role: nil, isElement: false, isEnabled: false),
        "NSView": .init(role: "AXUnknown", isElement: false, isEnabled: false),
        "NSControl": .init(role: "AXUnknown", isElement: false, isEnabled: true),
        "NSText": .init(role: "AXTextArea", isElement: true, isEnabled: false),
        "NSScrollView": .init(role: "AXScrollArea", isElement: true, isEnabled: false),
        "NSScroller": .init(role: "AXScrollBar", isElement: true, isEnabled: false),
        "NSSplitView": .init(role: "AXSplitGroup", isElement: true, isEnabled: false),
        "NSTabView": .init(role: "AXTabGroup", isElement: true, isEnabled: false),
        "NSBox": .init(role: "AXGroup", isElement: true, isEnabled: false),
        "NSProgressIndicator": .init(role: "AXBusyIndicator", isElement: true, isEnabled: false),
        "NSColorWell": .init(role: "AXColorWell", isElement: true, isEnabled: true),
        "NSSwitch": .init(role: "AXButton", subrole: "AXSwitch", isElement: true, isEnabled: true),
        "NSBrowser": .init(role: "AXBrowser", isElement: true, isEnabled: true),
        "NSMatrix": .init(role: "AXList", isElement: true, isEnabled: true),
        "NSForm": .init(role: "AXGroup", isElement: true, isEnabled: true),
        "NSCollectionView": .init(role: "AXGrid", isElement: true, isEnabled: false),
        "NSRulerView": .init(role: "AXRuler", isElement: true, isEnabled: false),
        "NSTableView": .init(role: "AXTable", isElement: true, isEnabled: true),
        "NSOutlineView": .init(role: "AXOutline", isElement: true, isEnabled: true),
        "NSTableHeaderView": .init(role: "AXGroup", isElement: true, isEnabled: false),
        "NSRuleEditor": .init(role: "AXGroup", isElement: true, isEnabled: true),
        "NSScrubber": .init(role: "AXScrubber", isElement: true, isEnabled: false),
        "NSWindow": .init(role: "AXWindow", isElement: true, isEnabled: false),
        "NSApplication": .init(role: "AXApplication", isElement: true, isEnabled: false),
        "NSCell": .init(role: "AXUnknown", isElement: true, isEnabled: true),
        "NSButtonCell": .init(role: "AXButton", isElement: true, isEnabled: true),
        "NSTextFieldCell": .init(role: "AXStaticText", isElement: true, isEnabled: true),
        "NSSecureTextFieldCell": .init(role: "AXStaticText", subrole: "AXSecureTextField", isElement: true, isEnabled: true),
        "NSSearchFieldCell": .init(role: "AXStaticText", subrole: "AXSearchField", isElement: true, isEnabled: true),
        "NSComboBoxCell": .init(role: "AXComboBox", isElement: true, isEnabled: true),
        "NSImageCell": .init(role: "AXImage", isElement: true, isEnabled: true),
        "NSSliderCell": .init(role: "AXSlider", isElement: true, isEnabled: true),
        "NSStepperCell": .init(role: "AXIncrementor", isElement: true, isEnabled: true),
        "NSPopUpButtonCell": .init(role: "AXPopUpButton", isElement: true, isEnabled: true),
        "NSMenuItemCell": .init(role: "AXButton", isElement: true, isEnabled: true),
        "NSSegmentedCell": .init(role: "AXRadioGroup", isElement: true, isEnabled: true),
        "NSLevelIndicatorCell": .init(role: "AXLevelIndicator", isElement: true, isEnabled: true),
        "NSDatePickerCell": .init(role: "AXDateTimeArea", isElement: true, isEnabled: true),
        "NSPathCell": .init(role: "AXList", isElement: true, isEnabled: true),
        "NSPathComponentCell": .init(role: "AXStaticText", isElement: true, isEnabled: true),
        "NSBrowserCell": .init(role: "AXStaticText", isElement: true, isEnabled: true),
        "NSFormCell": .init(role: "AXTextField", isElement: true, isEnabled: true),
        "NSTableHeaderCell": .init(role: "AXButton", subrole: "AXSortButton", isElement: true, isEnabled: true),
        "NSTextAttachmentCell": .init(role: "AXUnknown", subrole: "AXTextAttachment", isElement: true, isEnabled: true),
        "NSTokenFieldCell": .init(role: "AXStaticText", isElement: true, isEnabled: true),
        "NSMenu": .init(role: "AXMenu", isElement: true, isEnabled: true),
        "NSMenuItem": .init(role: "AXMenuItem", isElement: true, isEnabled: true),
        "NSAccessibilityElement": .init(role: nil, isElement: true, isEnabled: false),
    ]

    /// The defaults of the nearest class in the chain, most derived first,
    /// that has its own; none of them makes an object with no role that is
    /// not an element.
    public static func defaults(forClassChain chain: [String]) -> AccessibilityDefaults {
        for name in chain {
            if let entry = table[name] { return entry }
        }
        return AccessibilityDefaults(role: nil, isElement: false, isEnabled: false)
    }

    /// The subrole of a window: none for one without a title bar, a floating
    /// window for a utility panel, and otherwise a dialog.
    /// QUIRK: on macOS 27.0.1 the system reported every titled window that
    /// was not on screen as a dialog, whatever its buttons; pinned by
    /// AccessibilityRoleTests.
    public static func windowSubrole(titled: Bool, utility: Bool) -> String {
        if !titled { return "AXUnknown" }
        return utility ? "AXFloatingWindow" : "AXDialog"
    }

    /// The kinds of button, as `NSButton.ButtonType` numbers them.
    public enum ButtonKind: Int {
        /// Pushed and let go.
        case momentaryLight = 0
        /// Pushed in and out.
        case pushOnPushOff = 1
        /// Toggles.
        case toggle = 2
        /// A check box.
        case `switch` = 3
        /// A radio button.
        case radio = 4
        /// Shows changes on push.
        case momentaryChange = 5
        /// Pushed on and off.
        case onOff = 6
        /// Pushed in.
        case momentaryPushIn = 7
        /// Accelerated by pressure.
        case accelerator = 8
        /// Steps with pressure.
        case multiLevelAccelerator = 9
    }

    /// The role and subrole of a button cell of a kind.
    /// QUIRK: the system reported a toggle as a check box with the toggle
    /// subrole on macOS 27.0.1; pinned by AccessibilityRoleTests.
    public static func button(_ kind: ButtonKind) -> (role: String, subrole: String?) {
        switch kind {
        case .switch: return ("AXCheckBox", nil)
        case .radio: return ("AXRadioButton", nil)
        case .toggle, .pushOnPushOff, .onOff: return ("AXCheckBox", "AXToggle")
        default: return ("AXButton", nil)
        }
    }

    /// Whether a button of this kind keeps a state that is its value.
    public static func hasState(_ kind: ButtonKind) -> Bool {
        button(kind).role != "AXButton"
    }

    /// The actions an element of a role offers.
    /// QUIRK: these are the action names the system's elements of these
    /// roles listed on macOS 27.0.1, in this order; pinned by
    /// AccessibilityRoleTests.
    public static func actions(forRole role: String?) -> [String] {
        switch role {
        case "AXButton", "AXCheckBox", "AXRadioButton", "AXMenuButton", "AXColorWell":
            return ["AXPress"]
        case "AXPopUpButton":
            return ["AXShowMenu", "AXPress"]
        case "AXSlider", "AXIncrementor", "AXDateTimeArea":
            return ["AXIncrement", "AXDecrement"]
        case "AXTextField":
            return ["AXShowMenu", "AXConfirm"]
        case "AXTextArea":
            return ["AXShowMenu"]
        case "AXScrollArea":
            return ["AXScrollLeftByPage", "AXScrollRightByPage", "AXScrollUpByPage", "AXScrollDownByPage"]
        case "AXScrubber":
            return ["AXScrollLeftByPage", "AXScrollRightByPage"]
        case "AXMenu":
            return ["AXCancel"]
        case "AXMenuItem":
            return ["AXCancel", "AXPress", "AXPick"]
        case "AXWindow":
            return ["AXRaise"]
        default:
            return []
        }
    }

    /// Whether an element of a role takes a new value from assistive
    /// technology.
    public static func valueIsSettable(forRole role: String?) -> Bool {
        switch role {
        case "AXTextField", "AXTextArea", "AXComboBox", "AXSlider", "AXIncrementor", "AXColorWell",
             "AXDateTimeArea", "AXScrollBar", "AXLevelIndicator":
            return true
        default:
            return false
        }
    }

    /// Whether an element of a role can be given the keyboard focus by
    /// assistive technology.
    public static func focusIsSettable(forRole role: String?) -> Bool {
        switch role {
        case nil, "AXUnknown", "AXGroup", "AXWindow", "AXApplication", "AXMenu", "AXMenuItem", "AXImage",
             "AXStaticText", "AXBusyIndicator", "AXProgressIndicator", "AXSplitGroup", "AXScrollArea":
            return false
        default:
            return true
        }
    }

    /// The step a slider moves by when assistive technology increments or
    /// decrements it: a twentieth of its range.
    public static func sliderStep(minimum: Double, maximum: Double) -> Double {
        (maximum - minimum) / 20
    }

    /// A progress value as a fraction of its range, as assistive technology
    /// reads it.
    /// QUIRK: the system's determinate progress indicator reported its
    /// value between 0 and 1 (40 of 0 to 100 as 0.4) on macOS 27.0.1; pinned
    /// by AccessibilityRoleTests.
    public static func progressFraction(value: Double, minimum: Double, maximum: Double) -> Double {
        maximum > minimum ? (value - minimum) / (maximum - minimum) : 0
    }

    /// The reason given with the exception raised for a bad attribute value.
    public static func badArgumentReason(attribute: String, valueClass: String, value: String, element: String) -> String {
        "\"\(attribute)\" attribute used with bad argument (\(valueClass):\(value)) for element \(element)"
    }

    /// The error code the bad-argument exception carries.
    public static let badArgumentErrorCode = "-25201"
}

/// Lines, characters and ranges of an element's text, as assistive
/// technology asks for them.
/// QUIRK: the system's text field cells on macOS 27.0.1, in a field wide
/// enough that no line wrapped, counted a line with its line break, made no
/// empty line after a final break, and answered an empty range at 0 (and
/// line 0) for a line or index outside the text; pinned by
/// AccessibilityTextTests. Lines here are never wrapped.
public enum AccessibilityText {
    /// The UTF-16 ranges of the text's lines, each with its line break.
    public static func lineRanges(of text: String) -> [NSRange] {
        let string = text as NSString
        var ranges: [NSRange] = []
        var start = 0
        while start < string.length {
            let range = string.lineRange(for: NSRange(location: start, length: 0))
            ranges.append(range)
            start = NSMaxRange(range)
        }
        return ranges
    }

    /// The line a UTF-16 index is on; 0 for an index outside the text.
    public static func line(forIndex index: Int, in text: String) -> Int {
        for (line, range) in lineRanges(of: text).enumerated() where index >= range.location && index < NSMaxRange(range) {
            return line
        }
        return 0
    }

    /// The characters of a line with its line break; an empty range at 0
    /// for a line that is not there.
    public static func range(forLine line: Int, in text: String) -> NSRange {
        let ranges = lineRanges(of: text)
        guard line >= 0, line < ranges.count else { return NSRange(location: 0, length: 0) }
        return ranges[line]
    }

    /// The whole composed character at a UTF-16 index; an empty range at 0
    /// for an index outside the text.
    public static func composedRange(at index: Int, in text: String) -> NSRange {
        let string = text as NSString
        guard index >= 0, index < string.length else { return NSRange(location: 0, length: 0) }
        return string.rangeOfComposedCharacterSequence(at: index)
    }

    /// The part of the text a range covers, or nil when it runs past the
    /// end.
    public static func substring(_ text: String, range: NSRange) -> String? {
        let string = text as NSString
        guard range.location != NSNotFound, range.location >= 0, range.length >= 0,
              NSMaxRange(range) <= string.length else { return nil }
        return string.substring(with: range)
    }
}

/// The words assistive technology reads for a colour.
/// QUIRK: on macOS 27.0.1 the system named colours by hue, in steps of 15
/// degrees, with words for how light they look; greys by how light they
/// look; and a colour that cannot be seen "transparent". The words here
/// follow the hue names it used, and give the same answers for black,
/// white, a mid grey, full red ("dark red"), full blue ("very dark blue")
/// and a clear colour; colours in between may be named a little
/// differently. Pinned by AccessibilityColorNameTests.
public enum AccessibilityColorNames {
    /// The hue names, one for each 15 degrees from red.
    private static let hues = [
        "red", "vermilion", "orange", "amber", "yellow", "yellow green", "green", "green", "green", "green",
        "spring green", "blue green", "cyan", "teal", "azure", "blue", "blue", "indigo", "purple", "purple",
        "magenta", "pink magenta", "magenta pink", "red",
    ]

    /// The CIE lightness (0 to 100) of a colour given in sRGB components.
    public static func lightness(red: Double, green: Double, blue: Double) -> Double {
        func linear(_ value: Double) -> Double {
            value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        let luminance = 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
        return luminance > 216.0 / 24389.0 ? 116 * cbrt(luminance) - 16 : luminance * 24389.0 / 27.0
    }

    /// The words for a colour given in sRGB components.
    public static func name(red: Double, green: Double, blue: Double, alpha: Double) -> String {
        if alpha <= 0 { return "transparent" }
        let clamped = [red, green, blue].map { min(max($0, 0), 1) }
        let (r, g, b) = (clamped[0], clamped[1], clamped[2])
        let light = lightness(red: r, green: g, blue: b)
        let highest = max(r, g, b), lowest = min(r, g, b)
        let saturation = highest > 0 ? (highest - lowest) / highest : 0
        if saturation < 0.1 {
            switch light {
            case ..<1: return "black"
            case ..<38: return "dark gray"
            case ..<88: return "gray"
            case ..<99.5: return "very light gray"
            default: return "white"
            }
        }
        var hue: Double
        let spread = highest - lowest
        if highest == r { hue = 60 * ((g - b) / spread) } else if highest == g { hue = 60 * ((b - r) / spread + 2) } else { hue = 60 * ((r - g) / spread + 4) }
        if hue < 0 { hue += 360 }
        var word = hues[Int((hue + 7.5) / 15) % hues.count]
        if word == "orange" && light < 60 { word = "brown" }
        let shade: String
        switch light {
        case ..<35: shade = "very dark "
        case ..<60: shade = "dark "
        case ..<89: shade = ""
        case ..<95: shade = "light "
        default: shade = "very light "
        }
        let vibrant = saturation >= 0.99 && highest >= 0.99 && light >= 60 ? "vibrant " : ""
        return shade + vibrant + word
    }
}

/// The names of the standard kinds of accessibility rotor.
public enum AccessibilityRotorNames {
    /// QUIRK: these are the labels the system gave rotors made with
    /// initWithRotorType: on macOS 27.0.1, by the kind's number; the "any"
    /// kind (1) had none. Pinned by AccessibilityRotorTests.
    private static let names: [Int: String] = [
        0: "Custom", 2: "Annotation", 3: "Bold Text", 4: "Heading", 5: "Heading 1", 6: "Heading 2",
        7: "Heading 3", 8: "Heading 4", 9: "Heading 5", 10: "Heading 6", 11: "Image", 12: "Italic Text",
        13: "Landmark", 14: "Link", 15: "List", 16: "Misspelled", 17: "Table", 18: "Text Field",
        19: "Underline Text", 20: "Visited Link", 21: "Audiograph",
    ]

    /// The label of a rotor of a kind; nil for a kind with none.
    public static func label(forType type: Int) -> String? { names[type] }
}
