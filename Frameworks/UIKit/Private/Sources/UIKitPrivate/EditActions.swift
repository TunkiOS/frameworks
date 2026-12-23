// The standard editing actions a text field or text view offers (cut, copy,
// paste, delete, select, select all), which of them apply to a text's state,
// and what select picks. A text input is "active" while it is the first
// responder; only copy applies to one that is not, as the system's views
// answer on Mac Catalyst 27.0.

/// One of the standard editing actions of a text.
public enum TextEditAction: String, CaseIterable, Sendable {
    case cut, copy, paste, delete, select, selectAll

    /// The action's selector, as the responder chain sends it.
    public var selectorName: String { rawValue + ":" }

    /// The English title an edit menu shows for it.
    public var title: String {
        switch self {
        case .cut: return "Cut"
        case .copy: return "Copy"
        case .paste: return "Paste"
        case .delete: return "Delete"
        case .select: return "Select"
        case .selectAll: return "Select All"
        }
    }

    /// The action with a selector of that name.
    public init?(selectorName: String) {
        guard selectorName.hasSuffix(":") else { return nil }
        self.init(rawValue: String(selectorName.dropLast()))
    }
}

/// What an editing action needs to know of a text.
public struct TextEditState: Equatable, Sendable {
    /// The selection.
    public var selection: TextSpan
    /// The text's length in UTF-16 units.
    public var length: Int
    /// Whether the text may be changed.
    public var editable: Bool
    /// Whether the text input is the first responder.
    public var active: Bool
    /// Whether the text is hidden, as a password is.
    public var secure: Bool
    /// Whether the pasteboard holds text.
    public var pasteboardHasText: Bool

    public init(selection: TextSpan, length: Int, editable: Bool, active: Bool, secure: Bool = false, pasteboardHasText: Bool = false) {
        self.selection = selection
        self.length = length
        self.editable = editable
        self.active = active
        self.secure = secure
        self.pasteboardHasText = pasteboardHasText
    }

    /// Whether the action applies.
    public func allows(_ action: TextEditAction) -> Bool {
        let selected = !selection.isEmpty
        switch action {
        case .copy: return selected && !secure
        case .cut: return active && editable && selected && !secure
        case .delete: return active && editable && selected
        case .paste: return active && editable && pasteboardHasText
        case .select: return active && length > 0 && !selected
        case .selectAll: return active && length > 0 && selection.length < length
        }
    }

    /// The actions that apply, in menu order.
    public var allowedActions: [TextEditAction] { TextEditAction.allCases.filter(allows) }
}

extension TextBoundaries {
    /// What select picks at a position: the word it is in or ends, else the word before it, else nothing.
    public func selectionSpan(at position: Int) -> TextSpan? {
        let words = self.words()
        if let word = words.first(where: { $0.start <= position && position <= $0.end }) {
            return TextSpan(from: word.start, to: word.end)
        }
        if let word = words.last(where: { $0.end <= position }) {
            return TextSpan(from: word.start, to: word.end)
        }
        return nil
    }
}

/// Text pasted into a one-line field: line breaks become spaces.
public func singleLinePaste(_ text: String) -> String {
    String(text.map { $0.isNewline ? " " : $0 })
}
