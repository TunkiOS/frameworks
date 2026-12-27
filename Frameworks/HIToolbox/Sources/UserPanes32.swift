// A user pane's focus, key, tracking, idle and activation procedures in the
// 32-bit HIToolbox, off Apple platforms. HIToolboxPrivate's UserPanes says
// when each is called; these functions call it, with the pane's window's
// port current.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import HIToolboxPrivate
import HIToolboxHeaders

private typealias FocusProcedure = @convention(c) (OpaquePointer?, Int16) -> Int16
private typealias KeyDownProcedure = @convention(c) (OpaquePointer?, Int16, Int16, Int16) -> Int16
private typealias TrackingProcedure = @convention(c) (OpaquePointer?, HIToolboxHeaders.Point, UnsafeRawPointer?) -> Int16
private typealias IdleProcedure = @convention(c) (OpaquePointer?) -> Void
private typealias ActivateProcedure = @convention(c) (OpaquePointer?, UInt8) -> Void

private func reference(_ model: ControlModel) -> OpaquePointer? { OpaquePointer(bitPattern: model.address) }

private func procedure(_ call: UserPaneCall, of model: ControlModel) -> UnsafeRawPointer? {
    model.paneProcedure(call).flatMap { UnsafeRawPointer(bitPattern: $0) }
}

/// Runs a call on a control with its window's QuickDraw port current.
func withPort<Result>(of model: ControlModel, _ body: () -> Result) -> Result {
    guard let owner = windowModel(OpaquePointer(bitPattern: model.window)), let port = windowPort(owner) else { return body() }
    var previous: GrafPtr?
    GetPort(&previous)
    SetPort(port)
    let result = body()
    if let previous { SetPort(previous) }
    return result
}

/// Makes a control a user pane with these features. Its focus is its
/// procedure's to give; a pane with no procedure can't be focused.
func setUpPane(_ model: ControlModel, _ pane: UserPane) {
    model.pane = pane
    model.control.takesFocus = pane.features & UserPaneCall.focus.feature != 0
    model.control.focusHandler = { [unowned model] part in
        guard let address = procedure(.focus, of: model) else { return .none }
        let call = unsafeBitCast(address, to: FocusProcedure.self)
        return ControlPart(rawValue: withPort(of: model) { call(reference(model), part.rawValue) })
    }
}

/// A key for a pane, or a control with a program's own definition: the
/// part that took it, or 0.
func sendKey(to model: ControlModel, keyCode: Int16, character: Int16, modifiers: UInt16) -> Int16 {
    guard model.isLive else { return 0 }
    if let custom = model.custom { return sendDefinedKey(to: custom, keyCode: keyCode, character: character, modifiers: modifiers) }
    guard let address = procedure(.keyDown, of: model) else { return 0 }
    let call = unsafeBitCast(address, to: KeyDownProcedure.self)
    return withPort(of: model) { call(reference(model), keyCode, character, Int16(bitPattern: modifiers)) }
}

/// TrackControl for a pane that handles its own tracking: the part it
/// tracked, or nil for a pane that doesn't.
func trackPane(_ model: ControlModel, from start: HIToolboxHeaders.Point, _ action: UnsafeRawPointer?) -> Int16? {
    guard model.isLive, let address = procedure(.tracking, of: model) else { return nil }
    let call = unsafeBitCast(address, to: TrackingProcedure.self)
    return withPort(of: model) { call(reference(model), start, action) }
}

/// Tells the panes a control's activation will change, before it does.
func tellPanes(activating: Bool, _ model: ControlModel) {
    for pane in ControlRegistry.shared.panesToTell(activating: activating, model) {
        // One told earlier may have disposed of it.
        guard controlModel(at: pane.address) === pane else { continue }
        pane.custom?.tell(ControlDefinitionMessage.activate, activating ? 1 : 0)
        guard let address = procedure(.activate, of: pane) else { continue }
        let call = unsafeBitCast(address, to: ActivateProcedure.self)
        withPort(of: pane) { call(reference(pane), activating ? 1 : 0) }
    }
}

/// IdleControls: the panes that want idle time get it, a live clock that
/// shows an older time is drawn again, text that scrolls itself moves, and a
/// text view's caret blinks.
@c(IdleControls)
public func idleControls(_ window: OpaquePointer?) {
    guard let owner = windowModel(window) else { return }
    for pane in ControlRegistry.shared.drawingOrder(of: owner.address) {
        guard controlModel(at: pane.address) === pane else { continue }
        if pane.clockFaceChanged() { redrawControl(pane) }
        idleScrollingText(pane)
        idleTextView(pane)
        if let custom = pane.custom, custom.supports(ControlFeature.idle) { custom.tell(ControlDefinitionMessage.idle) }
        guard let address = procedure(.idle, of: pane) else { continue }
        let call = unsafeBitCast(address, to: IdleProcedure.self)
        withPort(of: pane) { call(reference(pane)) }
    }
}
#endif
