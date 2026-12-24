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
