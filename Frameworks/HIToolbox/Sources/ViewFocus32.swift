// The HIView focus calls of the 32-bit HIToolbox, off Apple platforms.
// GraphiteControls moves the focus through a window's hierarchy; these
// functions draw the controls that lost it and have it.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private var registry: ControlRegistry { .shared }

/// Runs a change of the focus in a view's window. A view in no window has
/// nothing to have the focus of.
private func changeFocus(by view: OpaquePointer?, _ change: (ControlModel, ControlList) throws(MacError) -> Void) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    guard let window = OpaquePointer(bitPattern: found.window) else { return MacError.couldntSetFocus.code }
    return Int32(changeFocus(of: window) { list throws(MacError) in try change(found, list) })
}

/// HIViewSetFocus. The options say which kinds of control may have the focus;
/// here every one that takes it may.
@c(HIViewSetFocus)
public func setViewFocus(_ view: OpaquePointer?, _ part: Int16, _ options: UInt32) -> Int32 {
    guard controlModel(view) != nil else { return ViewStatus.noView }
    guard let options = ViewFocusOptions(options), !options.contains(.withoutWrapping) else { return parameterError }
    return changeFocus(by: view) { found, list throws(MacError) in try list.setViewFocus(found.control, part: ControlPart(rawValue: part)) }
}

@c(HIViewGetFocus)
public func viewFocus(_ window: OpaquePointer?, _ view: UnsafeMutablePointer<OpaquePointer?>?,
                      _ part: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let owner = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let view else { return parameterError }
    let focus = registry.focus(of: owner.address)
    view.pointee = focus.flatMap { OpaquePointer(bitPattern: $0.address) }
    part?.pointee = focus?.control.focusedPart.rawValue ?? 0
    return noError
}

/// HIViewShowsFocus: whether the part, or any for 0, has the focus in a view
/// that is active and enabled, in a window that shows it.
@c(HIViewShowsFocus)
public func viewShowsFocus(_ view: OpaquePointer?, _ part: Int16) -> UInt8 {
    guard let found = controlModel(view), found.showsFocus(part: part) else { return 0 }
    return hiWindowShowsFocus(OpaquePointer(bitPattern: found.window))
}

@c(HIViewAdvanceFocus)
public func advanceViewFocus(_ root: OpaquePointer?, _ modifiers: UInt16) -> Int32 {
    advanceViewFocus(root, UInt32(modifiers), options: 0)
}

@c(HIViewAdvanceFocusWithOptions)
public func advanceViewFocus(_ root: OpaquePointer?, _ modifiers: UInt32, options: UInt32) -> Int32 {
    guard controlModel(root) != nil else { return ViewStatus.noView }
    guard let options = ViewFocusOptions(options) else { return parameterError }
    let backwards = modifiers & 0x200 != 0 // shiftKey
    return changeFocus(by: root) { found, list throws(MacError) in
        try list.advanceViewFocus(in: found.control, backwards: backwards, wraps: !options.contains(.withoutWrapping))
    }
}

@c(HIViewSetNextFocus)
public func setNextViewFocus(_ view: OpaquePointer?, _ next: OpaquePointer?) -> Int32 {
    chooseFocus(view, next) { found, other throws(MacError) in try found.setNextFocus(other) }
}

@c(HIViewSetFirstSubViewFocus)
public func setFirstSubviewFocus(_ parent: OpaquePointer?, _ view: OpaquePointer?) -> Int32 {
    chooseFocus(parent, view) { found, other throws(MacError) in try found.setFirstFocus(other) }
}

private func chooseFocus(_ view: OpaquePointer?, _ other: OpaquePointer?,
                         _ choose: (GraphiteControls.Control, GraphiteControls.Control?) throws(MacError) -> Void) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    let chosen = controlModel(other)
    guard other == nil || chosen != nil else { return parameterError }
    do throws(MacError) { try choose(found.control, chosen?.control) } catch { return error.code }
    return noError
}
#endif
