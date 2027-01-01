// The Dialog Manager's bookkeeping: GraphiteDialogs keeps each dialog's
// items, their text and the default and cancel items; this keeps what the
// C interface hands out for them. A DialogRef is its window's WindowRef,
// and each item may have a handle the program was given: a control's
// ControlRef, a text item's handle, or a user item's drawing procedure.

import GraphiteCore
import GraphiteDialogs

/// A dialog as the C interface knows it.
public final class DialogModel {
    /// The WindowRef's address, which is also the DialogRef's.
    public let window: UInt
    public let dialog: Dialog
    /// The handles GetDialogItem gave out for text items, by item number.
    public var textHandles: [Int: UInt] = [:]
    /// The ControlRefs of the dialog's control items, by item number.
    public var controls: [Int: UInt] = [:]
    /// User items' drawing procedures, by item number, as SetDialogItem
    /// gave them.
    public var userProcedures: [Int: UInt] = [:]
    /// CreateStandardAlert's flags, for an alert it made; nil for any
    /// other dialog.
    public var standardAlertFlags: UInt32?
    /// What CreateStandardSheet was given, for a sheet it made.
    public var sheet: StandardSheet?
    /// SetDialogTimeout's countdown, nil for none.
    public var timeout: DialogTimeout?
    /// SetModalDialogEventMask's mask: every event but disk-inserted
    /// (bit 7) and operating-system (bit 15) ones until it is set.
    public var eventMask: UInt16 = 0x7F7F
    /// SetDialogTracksCursor's setting.
    public var tracksCursor = false
    /// The text services document and record a program gave the dialog.
    public var textServices: (document: UInt, record: UInt) = (0, 0)
    /// The TextEdit record GetDialogTextEditHandle made for the dialog, 0
    /// until it is asked for.
    public var textEdit: UInt = 0

    public init(window: UInt, dialog: Dialog) {
        self.window = window
        self.dialog = dialog
    }

    /// GetDialogKeyboardFocusItem: the editable text item with the focus,
    /// or -1 for none, as the classic dialog record's edit field held it.
    public var keyboardFocusItem: Int16 {
        dialog.keyboardFocus.map { Int16(clamping: $0) } ?? -1
    }

    /// FindDialogItem: the index from 0 of the first shown item a point
    /// is in, enabled or not; -1 for none.
    public func findItem(at point: Point) -> Int16 {
        dialog.findItem(at: point).map { Int16(clamping: $0) } ?? -1
    }

    /// What the program was given for items past the dialog's last goes,
    /// as ShortenDITL leaves it; the text handles' addresses come back
    /// for the caller to dispose of.
    public func forgetItems(past count: Int) -> [UInt] {
        let gone = textHandles.filter { $0.key > count }.map(\.value)
        textHandles = textHandles.filter { $0.key <= count }
        userProcedures = userProcedures.filter { $0.key <= count }
        return gone
    }

    /// What the program was given for items goes with them to their new
    /// numbers, as InsertDialogItem and RemoveDialogItems change them: a
    /// function maps each old number, and to nil for an item that is gone.
    /// The text handles and the ControlRefs of the items that are gone come
    /// back, for the caller to let go of.
    public func renumberItems(_ renumbered: (Int) -> Int?) -> (textHandles: [UInt], controls: [UInt]) {
        func moved(_ values: [Int: UInt]) -> (kept: [Int: UInt], gone: [UInt]) {
            var kept: [Int: UInt] = [:], gone: [UInt] = []
            for (number, value) in values.sorted(by: { $0.key < $1.key }) {
                if let new = renumbered(number) { kept[new] = value } else { gone.append(value) }
            }
            return (kept, gone)
        }
        let text = moved(textHandles), views = moved(controls)
        textHandles = text.kept
        controls = views.kept
        userProcedures = moved(userProcedures).kept
        return (text.gone, views.gone)
    }

    /// The item number whose text handle is at an address.
    public func item(ofTextHandle handle: UInt) -> Int? {
        textHandles.first { $0.value == handle }?.key
    }
}

/// A standard sheet's settings.
public struct StandardSheet {
    /// kStdAlertDoNotDisposeSheet: closed, the sheet is hidden and can be
    /// shown again.
    public let isReusable: Bool
    /// Who is told of the button that closed it, nil for nobody.
    public let notified: EventDispatchTarget?

    public init(flags: UInt32, notified: EventDispatchTarget?) {
        isReusable = flags & 1 != 0
        self.notified = notified
    }

    /// The command of a button, by its item number: kHICommandOK,
    /// kHICommandCancel and kHICommandOther.
    public static func command(ofItem item: Int) -> FourCharCode? {
        switch item {
        case 1: return "ok  "
        case 2: return "not!"
        case 3: return "othr"
        default: return nil
        }
    }

    public static func isButton(_ command: UInt32) -> Bool {
        (1 ... 3).contains { Self.command(ofItem: $0)?.rawValue == command }
    }
}

/// SetDialogTimeout's countdown: an item to choose once a number of
/// seconds pass with no event for the dialog. Times are in ticks,
/// sixtieths of a second.
public struct DialogTimeout: Equatable, Sendable {
    public let item: Int16
    public let seconds: UInt32
    public private(set) var start: UInt32

    public init(item: Int16, seconds: UInt32, start: UInt32) {
        self.item = item
        self.seconds = seconds
        self.start = start
    }

    /// The whole seconds left at a time, 0 once the countdown is over.
    public func remaining(at ticks: UInt32) -> UInt32 {
        let passed = (ticks &- start) / 60
        return passed >= seconds ? 0 : seconds - passed
    }

    public func hasElapsed(at ticks: UInt32) -> Bool { remaining(at: ticks) == 0 }

    /// An event for the dialog starts the countdown again.
    public mutating func restart(at ticks: UInt32) { start = ticks }
}

/// AppendDITL's method as GraphiteDialogs has it: overlayDITL (0),
/// appendDITLRight (1), appendDITLBottom (2), or the negative of the item
/// the new ones are placed from. Nil for anything else.
public func appendPosition(method: Int16) -> Dialog.AppendPosition? {
    switch method {
    case 0: return .overlay
    case 1: return .right
    case 2: return .bottom
    case ..<0: return .relativeToItem(-Int(method))
    default: return nil
    }
}

/// The dialog window kind a classic definition ID makes: the modal kinds
/// for the dialog box procedures, the movable modal one for its own, and
/// modeless for the document ones.
public func dialogKind(procID: Int16) -> DialogKind {
    switch procID {
    case 1, 2, 3: return .modal
    case 5: return .movableModal
    default: return .modeless
    }
}

/// Every dialog the program has, by its window's address, and the
/// ParamText strings they share.
public final class DialogRegistry {
    nonisolated(unsafe) public static let shared = DialogRegistry()

    private var dialogs: [UInt: DialogModel] = [:]

    /// ParamText's four strings, for every dialog: each draws them in
    /// place of ^0 through ^3.
    public private(set) var paramText: [PascalString] = ["", "", "", ""]

    /// SetDialogFont's font family, for the dialogs made from now on; nil
    /// for the system font.
    public var textFont: Int16?

    public init() {}

    public func add(_ model: DialogModel) {
        dialogs[model.window] = model
        model.dialog.textFont = textFont
        let strings = paramText
        model.dialog.setParamText(strings[0], strings[1], strings[2], strings[3])
    }

    public func model(ofWindow window: UInt) -> DialogModel? {
        dialogs[window]
    }

    /// The dialog's model goes; the caller disposes of what it held.
    @discardableResult
    public func remove(window: UInt) -> DialogModel? {
        dialogs.removeValue(forKey: window)
    }

    /// The dialog that gave out a text handle, and the item it is for.
    public func owner(ofTextHandle handle: UInt) -> (model: DialogModel, item: Int)? {
        for model in dialogs.values {
            if let item = model.item(ofTextHandle: handle) { return (model, item) }
        }
        return nil
    }

    public func setParamText(_ strings: [PascalString]) {
        paramText = (strings + Array(repeating: "", count: 4)).prefix(4).map { $0 }
        let set = paramText
        for model in dialogs.values { model.dialog.setParamText(set[0], set[1], set[2], set[3]) }
    }
}

// MARK: Alerts

/// GetAlertStage's counter, which Alert, StopAlert, NoteAlert and
/// CautionAlert share: shown again, the same alert goes on to its next
/// stage; another alert starts at the first.
public final class AlertStages {
    nonisolated(unsafe) public static let shared = AlertStages()

    private var counter = AlertStageCounter()
    private var lastID: Int16?

    public init() {}

    /// GetAlertStage: the last alert's stage, 0 through 3.
    public var stage: Int16 { Int16(counter.stage) }

    /// ResetAlertStage: the next alert starts at the first stage.
    public func reset() {
        counter.reset()
        lastID = nil
    }

    /// The settings of the stage an alert is at, shown once more.
    public func advance(id: Int16, resource: AlertResource) -> AlertStage {
        if lastID != id {
            counter.reset()
            lastID = id
        }
        counter.advance()
        return resource.stage(counter.stage + 1)
    }
}

/// StandardAlert's buttons, from what an AlertStdAlertParamRec holds.
/// An AlertStdCFStringAlertParamRec as its bytes: a version (4 bytes),
/// the movable and help button flags (1 each), the three buttons' texts
/// (a pointer each), the default and cancel buttons and the position (2
/// each), the flags (4) and, from version two, an icon (a pointer). The
/// record is packed to 2 bytes, so nothing is padded.
public struct StandardAlertParameters: Equatable, Sendable {
    public var version: UInt32 = 1
    public var isMovable = false
    public var hasHelpButton = false
    /// The texts as addresses: 0 for no button, all ones for the
    /// standard text, else a string.
    public var defaultText: UInt = .max
    public var cancelText: UInt = 0
    public var otherText: UInt = 0
    public var defaultButton: Int16 = 1
    public var cancelButton: Int16 = 0
    public var position: UInt16 = 0
    public var flags: UInt32 = 0

    /// GetStandardAlertDefaultParams' record: not movable, no help
    /// button, the standard OK button as the default, and no others.
    public init(version: UInt32 = 1) { self.version = version }

    /// The record's size for a version: nil for one that isn't 1 or 2.
    public static func size(version: UInt32, pointerBytes: Int = MemoryLayout<UInt>.size) -> Int? {
        switch version {
        case 1: return 16 + 3 * pointerBytes
        case 2: return 16 + 4 * pointerBytes
        default: return nil
        }
    }

    /// The record's bytes, in the machine's byte order; a version two
    /// record ends with no icon.
    public func bytes(pointerBytes: Int = MemoryLayout<UInt>.size) -> [UInt8] {
        var output: [UInt8] = []
        func put<Value: FixedWidthInteger>(_ value: Value) { withUnsafeBytes(of: value) { output += $0 } }
        func putPointer(_ value: UInt) {
            if pointerBytes == 4 { put(UInt32(truncatingIfNeeded: value)) } else { put(UInt64(truncatingIfNeeded: value)) }
        }
        put(version)
        output += [isMovable ? 1 : 0, hasHelpButton ? 1 : 0]
        putPointer(defaultText); putPointer(cancelText); putPointer(otherText)
        put(defaultButton); put(cancelButton); put(position); put(flags)
        if version >= 2 { putPointer(0) }
        return output
    }

    /// Reads a record of the version its first field names; nil for a
    /// version that isn't known or bytes that are too few.
    public init?(bytes: [UInt8], pointerBytes: Int = MemoryLayout<UInt>.size) {
        func get<Value: FixedWidthInteger>(_ type: Value.Type, at offset: Int) -> Value? {
            guard offset + MemoryLayout<Value>.size <= bytes.count else { return nil }
            return bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: offset, as: Value.self) }
        }
        func pointer(at offset: Int) -> UInt? {
            if pointerBytes == 4 {
                // All ones stays all ones whatever the pointer's size.
                return get(UInt32.self, at: offset).map { $0 == .max ? UInt.max : UInt($0) }
            }
            return get(UInt64.self, at: offset).map { UInt(truncatingIfNeeded: $0) }
        }
        guard let version = get(UInt32.self, at: 0), let size = Self.size(version: version, pointerBytes: pointerBytes),
              bytes.count >= size else { return nil }
        let after = 6 + 3 * pointerBytes
        guard let first = pointer(at: 6), let second = pointer(at: 6 + pointerBytes),
              let third = pointer(at: 6 + 2 * pointerBytes), let defaultButton = get(Int16.self, at: after),
              let cancelButton = get(Int16.self, at: after + 2), let position = get(UInt16.self, at: after + 4),
              let flags = get(UInt32.self, at: after + 6) else { return nil }
        self.version = version
        isMovable = bytes[4] != 0
        hasHelpButton = bytes[5] != 0
        defaultText = first
        cancelText = second
        otherText = third
        self.defaultButton = defaultButton
        self.cancelButton = cancelButton
        self.position = position
        self.flags = flags
    }
}

public enum StandardAlertButtons {

    /// The selector a field holds for its button's standard text.
    public static let defaultTextSelector = -1

    /// A button's text: the standard text for the selector, none for no
    /// button (NULL), or the program's own string.
    public static func text(_ address: Int, standard: PascalString, read: (Int) -> PascalString) -> PascalString? {
        switch address {
        case 0: return nil
        case defaultTextSelector: return standard
        default: return read(address)
        }
    }

    public static let okText: PascalString = "OK"
    public static let cancelText: PascalString = "Cancel"
    public static let otherText: PascalString = "Don't Save"

    /// The kind an AlertType constant names: stop, note, caution or plain.
    public static func kind(_ type: Int16) -> AlertKind {
        switch type {
        case 0: return .stop
        case 1: return .note
        case 2: return .caution
        default: return .plain
        }
    }
}
