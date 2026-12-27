// The Control Manager's rules for edit text controls: which data tags they
// have and what each reads and sets, and which keys they take. The text,
// its selection and its drawing are GraphiteControls'.

import GraphiteCore
import Graphite2D
import GraphiteControls

/// The data tags of an edit text control.
public enum EditTextTag {
    /// kControlEditTextFixedTextTag: the text, once inline input is
    /// confirmed. There is no inline input here, so it is the text.
    public static let fixedText: UInt32 = 0x6674_7874
    /// kControlEditTextPasswordTag: a password's own characters.
    public static let password: UInt32 = 0x7061_7373
    /// kControlEditTextPasswordCFStringTag: the same, as a string.
    public static let passwordCFString: UInt32 = 0x7077_6366
    /// kControlEditTextSelectionTag: a ControlEditTextSelectionRec, two
    /// SInt16 offsets.
    public static let selection: UInt32 = 0x7365_6C65
    /// kControlEditTextCharCount: how many characters there are. The
    /// headers give no size; four bytes, a 32-bit count, are our choice.
    public static let characterCount: UInt32 = 0x6368_7263
    /// kControlEditTextLockedTag: whether typing is refused, a Boolean.
    public static let locked: UInt32 = 0x6C6F_636B
    /// kControlEditTextSingleLineTag: whether there is only one line, a
    /// Boolean.
    public static let singleLine: UInt32 = 0x7367_6C63
    /// kControlEditTextKeyFilterTag: the program's key filter.
    public static let keyFilter: UInt32 = 0x666C_7472
    /// kControlEditTextValidationProcTag: the program's validation
    /// procedure.
    public static let validation: UInt32 = 0x7661_6C69

    /// How a tag's data is kept.
    static func shape(of tag: UInt32, isPassword: Bool) -> ControlDataTag.Shape {
        switch tag {
        case ControlDataTag.text, fixedText: return .bytes
        case ControlDataTag.cfString: return .pointer
        case password: return isPassword ? .bytes : .unsupported
        case passwordCFString: return isPassword ? .pointer : .unsupported
        case selection, characterCount: return .fixed(size: 4)
        case locked, singleLine: return .fixed(size: 1)
        case keyFilter, validation: return .fixed(size: MemoryLayout<UInt>.size)
        default: return .unsupported
        }
    }
}

public extension ControlModel {

    private func flag(_ tag: UInt32) -> Bool { settings[tag]?.first.map { $0 != 0 } ?? false }

    /// The characters a text tag reads: a password's own only for the
    /// password tags, and its bullets for the others. That the plain tags
    /// give bullets is read from the headers, which keep the clear text to
    /// a tag of its own.
    func characters(for tag: UInt32) -> [UInt8] {
        tag == EditTextTag.password || tag == EditTextTag.passwordCFString ? control.text : control.shownText
    }

    /// The selection or character count as GetControlData gives it; nil
    /// for the tags kept as they were set.
    func editTextData(for tag: UInt32) -> [UInt8]? {
        guard control.isEditText else { return nil }
        switch tag {
        case EditTextTag.selection:
            let offsets = [control.selection.lowerBound, control.selection.upperBound].map { Int16(clamping: $0) }
            return offsets.withUnsafeBytes { Array($0) }
        case EditTextTag.characterCount:
            return withUnsafeBytes(of: UInt32(control.text.count)) { Array($0) }
        default:
            return nil
        }
    }

    /// Whether SetControlData can set the tag: the character count and a
    /// password's string are only read, as are a list box's list and
    /// whether it was clicked twice.
    func canSet(_ tag: UInt32) -> Bool {
        if control.isListBox { return tag != ListBoxTag.listHandle && tag != ListBoxTag.doubleClick }
        return !control.isEditText || (tag != EditTextTag.characterCount && tag != EditTextTag.passwordCFString)
    }

    /// Takes a ControlEditTextSelectionRec as the selection. False for
    /// another tag. Offsets past the text are its end.
    @discardableResult
    func setEditTextData(_ bytes: [UInt8], for tag: UInt32) -> Bool {
        guard control.isEditText, tag == EditTextTag.selection, bytes.count == 4 else { return false }
        let (start, end) = bytes.withUnsafeBytes {
            (Int($0.loadUnaligned(as: Int16.self)), Int($0.loadUnaligned(fromByteOffset: 2, as: Int16.self)))
        }
        control.selection = min(start, end) ..< max(start, end)
        return true
    }

    /// The program's key filter, an address, or 0.
    var keyFilter: UInt {
        guard control.isEditText || control.isListBox || dataBrowser != nil, let bytes = settings[EditTextTag.keyFilter], bytes.count == MemoryLayout<UInt>.size else { return 0 }
        return bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt.self) }
    }

    /// Whether the control can be typed into now.
    var takesKeys: Bool {
        (control.isEditText || control.isEditableClock || control.isListBox || dataBrowser != nil || isTextView) && isLive
    }

    /// HandleControlKey's work once the key filter let the key by: the part
    /// that took the character, or 0; a list box's keys are its list's. Locked text can be moved through but
    /// not changed, and a single line takes no return.
    func typeKey(_ character: UInt8, in port: Port) -> Int16 {
        guard takesKeys, !control.isListBox, dataBrowser == nil, !isTextView else { return 0 }
        if isClock { return control.typeIntoClock(character) ? control.focusedPart.rawValue : 0 }
        if flag(EditTextTag.locked), !(0x1C ... 0x1F).contains(character) { return 0 }
        if flag(EditTextTag.singleLine), character == 0x0D { return 0 }
        return control.type(character, in: port) ? ControlPart.editText.rawValue : 0
    }

    /// TrackControl's selection: from where the mouse went down to where it
    /// is now, whichever comes first.
    func selectText(from anchor: Point, to point: Point, in port: Port) {
        let first = control.textOffset(at: anchor, in: port), last = control.textOffset(at: point, in: port)
        control.selection = min(first, last) ..< max(first, last)
    }

    /// Selects the word a double click is on.
    func selectWord(at point: Point, in port: Port) {
        control.selection = control.word(around: control.textOffset(at: point, in: port))
    }
}

public extension ControlRegistry {
    /// GetKeyboardFocus: the control of the window with the focus.
    func focus(of window: UInt) -> ControlModel? {
        list(of: window).focus.flatMap(model(of:))
    }
}
