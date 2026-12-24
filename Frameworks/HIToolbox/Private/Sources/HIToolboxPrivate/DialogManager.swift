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
    /// SetDialogTracksCursor's setting.
    public var tracksCursor = false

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

    /// The item number whose text handle is at an address.
    public func item(ofTextHandle handle: UInt) -> Int? {
        textHandles.first { $0.value == handle }?.key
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

    public init() {}

    public func add(_ model: DialogModel) {
        dialogs[model.window] = model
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
