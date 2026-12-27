// Keyboard focus and edit text controls in the 32-bit HIToolbox, off Apple
// platforms. GraphiteControls keeps the focus of a window's controls and an
// edit text control's text; HIToolboxPrivate's EditTextControls has the
// data tags and the rules for keys. These functions find the window and the
// control, call the program's key filter and draw what changed. A clock's
// fields take the focus and keys the same way.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteControls
import GraphiteEvents
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int16 = 0
private let parameterError: Int32 = -50

private typealias KeyFilterProcedure = @convention(c) (OpaquePointer?, UnsafeMutablePointer<Int16>?, UnsafeMutablePointer<Int16>?,
                                                       UnsafeMutablePointer<UInt16>?) -> Int16

/// Runs a change of a window's focus, then draws the control that lost it
/// and the one that has it.
func changeFocus(of window: OpaquePointer?, _ change: (ControlList) throws(MacError) -> Void) -> Int16 {
    guard let owner = windowModel(window) else { return Int16(WindowStatus.invalidWindow) }
    let before = ControlRegistry.shared.focus(of: owner.address), part = before?.control.focusedPart
    var status = noError
    do { try change(ControlRegistry.shared.list(of: owner.address)) } catch { status = Int16(truncatingIfNeeded: error.code) }
    let after = ControlRegistry.shared.focus(of: owner.address)
    if before !== after || part != after?.control.focusedPart {
        // A pane's procedure may have disposed of the control.
        if let before, before !== after, controlModel(at: before.address) === before { redrawControl(before) }
        if let after { redrawControl(after) }
        if before !== after {
            after?.noteAcceptedText()
            // Text changed since the field got the focus is accepted as it
            // loses it.
            if let before, controlModel(at: before.address) === before, before.hasUnacceptedText { _ = tellTextAccepted(before) }
        }
    }
    return status
}

/// Tells a field's own handlers that its text was accepted. Whether one of
/// them took the event.
private func tellTextAccepted(_ model: ControlModel) -> Bool {
    model.noteAcceptedText()
    return tellField(model, TextFieldEvent.accepted)
}

/// Sends a field's own handlers one of its events, whose only parameter is
/// the field. Whether one of them took it.
func tellField(_ model: ControlModel, _ type: GraphiteEvents.EventType) -> Bool {
    var event = CarbonEvent(type: type, time: currentEventTime())
    event.setParameter("----", type: "ctrl", bytes: withUnsafeBytes(of: model.address) { Array($0) })
    guard let target = HIObjectInstance.at(model.address)?.target, case .handled = target.send(EventReference(event)) else { return false }
    return true
}

/// Gives a part of a control the focus as a click does; nothing for one
/// that can't have it.
func focusControl(_ model: ControlModel, part: Int16) {
    _ = changeFocus(of: OpaquePointer(bitPattern: model.window)) { list throws(MacError) in
        try list.setFocus(model.control, part: ControlPart(rawValue: part))
    }
}

/// SetKeyboardFocus: no control, or no part, clears the focus.
@c(SetKeyboardFocus)
public func setKeyboardFocus(_ window: OpaquePointer?, _ control: OpaquePointer?, _ part: Int16) -> Int16 {
    changeFocus(of: window) { list throws(MacError) in
        guard control != nil, part != 0 else {
            list.clearFocus()
            return
        }
        guard let model = controlModel(control) else { throw .unknownControl }
        try list.setFocus(model.control, part: ControlPart(rawValue: part))
    }
}

@c(GetKeyboardFocus)
public func getKeyboardFocus(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int16 {
    guard let owner = windowModel(window) else { return Int16(WindowStatus.invalidWindow) }
    guard let output else { return Int16(parameterError) }
    output.pointee = ControlRegistry.shared.focus(of: owner.address).flatMap { OpaquePointer(bitPattern: $0.address) }
    return noError
}

@c(ClearKeyboardFocus)
public func clearKeyboardFocus(_ window: OpaquePointer?) -> Int16 {
    changeFocus(of: window) { list throws(MacError) in list.clearFocus() }
}

@c(AdvanceKeyboardFocus)
public func advanceKeyboardFocus(_ window: OpaquePointer?) -> Int16 {
    changeFocus(of: window) { list throws(MacError) in try list.advanceFocus() }
}

@c(ReverseKeyboardFocus)
public func reverseKeyboardFocus(_ window: OpaquePointer?) -> Int16 {
    changeFocus(of: window) { list throws(MacError) in try list.advanceFocus(backwards: true) }
}

/// HandleControlKey: a key for a user pane's own procedure or a program's
/// definition, or typed into
/// a clock's focused field, or, if its key filter lets it by, into an edit
/// text control, a list box, a text view or a data browser. The part that took it, or 0.
@c(HandleControlKey)
public func handleControlKey(_ control: OpaquePointer?, _ keyCode: Int16, _ character: Int16, _ modifiers: UInt16) -> Int16 {
    guard let model = controlModel(control) else { return 0 }
    if model.control.kind == .userPane || model.custom != nil { return sendKey(to: model, keyCode: keyCode, character: character, modifiers: modifiers) }
    guard model.takesKeys else { return 0 }
    var keyCode = keyCode, character = character, modifiers = modifiers
    if let filter = UnsafeRawPointer(bitPattern: model.keyFilter) {
        // The filter may change the key as well as block it (0).
        guard unsafeBitCast(filter, to: KeyFilterProcedure.self)(control, &keyCode, &character, &modifiers) != 0 else { return 0 }
        // It may have disposed of the control.
        guard controlModel(control) === model else { return 0 }
    }
    if model.control.isListBox { return typeIntoListBox(model, UInt8(truncatingIfNeeded: character)) }
    if model.isTextView { return typeIntoTextView(model, UInt8(truncatingIfNeeded: character), modifiers) }
    if model.dataBrowser != nil { return typeIntoDataBrowser(model, UInt8(truncatingIfNeeded: character), modifiers) }
    // The field has no use of its own for the key that accepts its text: a
    // window's default button gets it if no handler takes the event.
    if model.acceptsText(on: UInt8(truncatingIfNeeded: character)) { return tellTextAccepted(model) ? ControlPart.editText.rawValue : 0 }
    guard let owner = windowModel(OpaquePointer(bitPattern: model.window)) else { return 0 }
    let date = model.isClock ? model.control.clockDate : nil
    let part = model.typeKey(UInt8(truncatingIfNeeded: character), in: owner.window.port)
    if part != 0 { redrawControl(model) }
    if let date, date != model.control.clockDate { tellClockChanged(model) }
    return part
}

// MARK: Making

private func createField(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ text: UnsafeRawPointer?,
                         isPassword: Bool, isUnicode: Bool, style: UnsafeRawPointer?,
                         _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let bounds = bounds?.pointee, let output else { return parameterError }
    guard windowModel(window) != nil else { return WindowStatus.invalidWindow }
    var bytes: [UInt8] = []
    if text != nil {
        guard let value = string(text) else { return parameterError }
        bytes = Array(value.map { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }.joined())
    }
    let place = GraphiteCore.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right)
    guard let made = Controls.make(in: window, bounds: place, kind: .editText(isPassword: isPassword), title: PascalString())
    else { return -108 } // memFullErr
    made.control.text = bytes
    made.isUnicodeText = isUnicode
    if let style = controlFontStyle(style) { made.control.fontStyle = style }
    output.pointee = OpaquePointer(bitPattern: made.address)
    return Int32(noError)
}

/// CreateEditTextControl. There is no inline input. A NULL style is the
/// system font.
@c(CreateEditTextControl)
public func createEditTextControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ text: UnsafeRawPointer?,
                                  _ isPassword: UInt8, _ useInlineInput: UInt8, _ style: UnsafeRawPointer?,
                                  _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    createField(window, bounds, text, isPassword: isPassword != 0, isUnicode: false, style: style, output)
}

/// CreateEditUnicodeTextControl: the same control of the other kind. It
/// keeps MacRoman text, and a character that isn't in it becomes "?".
@c(CreateEditUnicodeTextControl)
public func createEditUnicodeTextControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                         _ text: UnsafeRawPointer?, _ isPassword: UInt8, _ style: UnsafeRawPointer?,
                                         _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    createField(window, bounds, text, isPassword: isPassword != 0, isUnicode: true, style: style, output)
}
#endif
