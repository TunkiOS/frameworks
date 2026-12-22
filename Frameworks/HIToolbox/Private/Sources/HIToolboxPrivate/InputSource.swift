import GraphiteEvents

/// The broad family an input source belongs to. Exactly one keyboard source
/// is selected at a time; any number of palettes and at most one ink source
/// may be selected alongside it.
public enum InputSourceCategory: String, Sendable, CaseIterable {
    /// Keyboard layouts, keyboard input methods and their input modes.
    case keyboard = "TISCategoryKeyboardInputSource"
    /// Character palettes and keyboard viewers.
    case palette = "TISCategoryPaletteInputSource"
    /// Handwriting recognition.
    case ink = "TISCategoryInkInputSource"
}

/// The specific kind of an input source, each inside one category.
public enum InputSourceKind: String, Sendable, CaseIterable {
    /// A keyboard layout that maps key codes to characters.
    case keyboardLayout = "TISTypeKeyboardLayout"
    /// A keyboard input method with no modes, selected directly.
    case inputMethodWithoutModes = "TISTypeKeyboardInputMethodWithoutModes"
    /// A keyboard input method whose modes are selected instead of itself.
    case inputMethodWithModes = "TISTypeKeyboardInputMethodModeEnabled"
    /// One mode of a keyboard input method.
    case inputMode = "TISTypeKeyboardInputMode"
    /// A character palette.
    case characterPalette = "TISTypeCharacterPalette"
    /// An on-screen keyboard viewer.
    case keyboardViewer = "TISTypeKeyboardViewer"
    /// A handwriting source.
    case ink = "TISTypeInk"

    /// The category the kind belongs to.
    public var category: InputSourceCategory {
        switch self {
        case .keyboardLayout, .inputMethodWithoutModes, .inputMethodWithModes, .inputMode: .keyboard
        case .characterPalette, .keyboardViewer: .palette
        case .ink: .ink
        }
    }

    /// Whether the kind is an input method or one of its modes, which can
    /// carry a keyboard layout override.
    public var isInputMethod: Bool {
        self == .inputMethodWithoutModes || self == .inputMethodWithModes || self == .inputMode
    }
}

/// The fixed description of an installed input source: what it is and what
/// it can do. Whether it is enabled or selected is kept by the registry.
public struct InputSourceDescriptor: Sendable, Hashable {
    /// The unique reverse-DNS identifier.
    public var identifier: String
    /// The specific kind.
    public var kind: InputSourceKind
    /// The name shown to the user.
    public var localizedName: String
    /// BCP 47 language tags the source can type, the intended one first.
    public var languages: [String]
    /// The bundle the source comes from, if it has one.
    public var bundleIdentifier: String?
    /// The usage class shared by equivalent modes of different input methods.
    public var inputModeIdentifier: String?
    /// For an input mode, the identifier of its input method.
    public var parentIdentifier: String?
    /// Whether the source types ASCII.
    public var isASCIICapable: Bool
    /// Whether the source can ever be enabled by a program.
    public var isEnableCapable: Bool
    /// Whether the source can ever be selected by a program.
    public var isSelectCapable: Bool
    /// A native-endian Unicode keyboard layout resource, for keyboard layouts.
    public var unicodeLayout: [UInt8]?

    /// Describes a source; the capabilities default to those of an ordinary
    /// selectable source.
    public init(identifier: String, kind: InputSourceKind, localizedName: String, languages: [String] = [],
                bundleIdentifier: String? = nil, inputModeIdentifier: String? = nil, parentIdentifier: String? = nil,
                isASCIICapable: Bool = false, isEnableCapable: Bool = true, isSelectCapable: Bool = true,
                unicodeLayout: [UInt8]? = nil) {
        self.identifier = identifier
        self.kind = kind
        self.localizedName = localizedName
        self.languages = languages
        self.bundleIdentifier = bundleIdentifier
        self.inputModeIdentifier = inputModeIdentifier
        self.parentIdentifier = parentIdentifier
        self.isASCIICapable = isASCIICapable
        self.isEnableCapable = isEnableCapable
        self.isSelectCapable = isSelectCapable
        self.unicodeLayout = unicodeLayout
    }

    /// The category of its kind.
    public var category: InputSourceCategory { kind.category }

    /// The U.S. keyboard layout, with Graphite's key mapping.
    public static let usKeyboardLayout = InputSourceDescriptor(
        identifier: "com.apple.keylayout.US",
        kind: .keyboardLayout,
        localizedName: KeyboardLayout.us.name,
        languages: ["en"],
        bundleIdentifier: "com.apple.keyboardlayout.all",
        isASCIICapable: true,
        unicodeLayout: KeyboardLayout.us.unicodeLayoutBytes
    )
}

/// The property keys of an input source, with the string values the system's
/// key constants hold.
public enum InputSourceProperty: String, Sendable, CaseIterable {
    /// The category (a string).
    case category = "TISPropertyInputSourceCategory"
    /// The kind (a string).
    case kind = "TISPropertyInputSourceType"
    /// Whether it types ASCII (a Boolean).
    case isASCIICapable = "TISPropertyInputSourceIsASCIICapable"
    /// Whether a program can ever enable it (a Boolean).
    case isEnableCapable = "TISPropertyInputSourceIsEnableCapable"
    /// Whether a program can ever select it (a Boolean).
    case isSelectCapable = "TISPropertyInputSourceIsSelectCapable"
    /// Whether it is enabled now (a Boolean).
    case isEnabled = "TSMInputSourcePropertyIsEnabled"
    /// Whether it is selected now (a Boolean).
    case isSelected = "TSMInputSourcePropertyIsSelected"
    /// The unique identifier (a string).
    case identifier = "TISPropertyInputSourceID"
    /// The bundle identifier (a string).
    case bundleIdentifier = "TSMInputSourcePropertyBundleID"
    /// The input mode usage class (a string).
    case inputModeIdentifier = "TSMInputSourcePropertyInputMode"
    /// The name shown to the user (a string).
    case localizedName = "TSMInputSourcePropertyLocalizedName"
    /// The languages (an array of strings).
    case languages = "TISPropertyInputSourceLanguages"
    /// The Unicode keyboard layout resource (data).
    case unicodeKeyLayoutData = "TISPropertyUnicodeKeyLayoutData"
    /// The icon (an icon reference).
    case icon = "TISPropertyIconRef"
    /// The icon image file (a URL).
    case iconImageURL = "TISPropertyIconImageURL"

    /// Whether a list filter may name the key. The others are skipped when
    /// they appear in a filter.
    public var filters: Bool {
        switch self {
        case .languages, .unicodeKeyLayoutData, .icon, .iconImageURL: false
        default: true
        }
    }
}

/// The value of one input source property.
public enum InputSourceValue: Sendable, Hashable {
    /// A string.
    case string(String)
    /// A Boolean.
    case boolean(Bool)
    /// An array of strings.
    case strings([String])
    /// Bytes.
    case data([UInt8])
    /// A value of a type no property holds, which matches nothing.
    case unsupported
}
