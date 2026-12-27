// The Control Manager of the 32-bit HIToolbox, off Apple platforms. Each
// ControlRef is an HIObject whose model, kept by its address, is
// HIToolboxPrivate's ControlModel over GraphiteControls' control; a
// window's controls and their embedding are GraphiteControls' list. These
// functions convert arguments and keep what only C has: the objects, Pascal
// and Core Foundation strings, the records programs pass.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteControls
import GraphiteViews
import GraphiteAppearance
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

// MARK: Controls and their objects

enum Controls {
    /// The controls' object finalizer, installed with the first control, and
    /// the events about their changes.
    static let setUp: Void = {
        sendControlChanges()
        addToolboxObjectFinalizer(finalize)
    }()

    private static func finalize(_ address: UInt) {
        guard let found = ControlRegistry.shared.model(at: address) else { return }
        tellDefinitions(disposing: ControlRegistry.shared.drawingOrder(from: found))
        guard controlModel(at: address) === found else { return }
        free(ControlRegistry.shared.remove(found).filter { $0 != address })
        disposeListBox(at: address)
    }

    /// A new control in a window, with its object.
    static func make(in window: OpaquePointer?, bounds: GraphiteCore.Rect, kind: GraphiteControls.ControlKind, title: PascalString,
                     procID: Int16? = nil) -> ControlModel? {
        add(Control(kind: kind, bounds: bounds, title: title), to: window, procID: procID)
    }

    /// Gives a control an object and puts it in a window.
    static func add(_ control: GraphiteControls.Control, to window: OpaquePointer?, procID: Int16?) -> ControlModel? {
        _ = setUp
        guard let owner = windowModel(window),
              let object = makeToolboxObject(classIdentifier: "com.apple.HIView") else { return nil }
        let model = ControlModel(address: object.address, window: owner.address, control: control, procID: procID)
        ControlRegistry.shared.add(model)
        return model
    }

    /// The objects of controls that have left their window.
    static func free(_ addresses: [UInt]) {
        for address in addresses {
            disposeListBox(at: address)
            release(address)
        }
    }
}

/// The definition ID a 'CNTL' resource gives, with its variation; nil if
/// it is too short.
private func definitionID(resource bytes: [UInt8]) -> Int16? {
    guard bytes.count >= 18 else { return nil }
    return Int16(bitPattern: UInt16(bytes[16]) << 8 | UInt16(bytes[17]))
}

/// A control GraphiteDialogs made for a dialog's item, given an object
/// and kept with its window's controls, for the Dialog Manager. `resource`
/// is the 'CNTL' resource it was made from, if it was.
func adoptControl(_ control: GraphiteControls.Control, in window: OpaquePointer?, resource: [UInt8] = []) -> UInt? {
    _ = Controls.setUp
    guard let owner = windowModel(window),
          let object = makeToolboxObject(classIdentifier: "com.apple.HIView") else { return nil }
    let model = ControlModel(address: object.address, window: owner.address, control: control,
                             procID: definitionID(resource: resource) ?? control.kind?.definitionID)
    ControlRegistry.shared.add(model)
    takeInitialValue(resource: resource, model)
    return object.address
}

/// The control an object address is, for the Dialog Manager.
func controlModel(at address: UInt) -> ControlModel? {
    ControlRegistry.shared.model(at: address)
}

/// Takes a control out of its window and releases its object, for the
/// Dialog Manager when an item stops being a control.
func dropControl(at address: UInt) {
    guard let found = ControlRegistry.shared.model(at: address) else { return }
    tellEmbedder(of: found, added: false)
    tellDefinitions(disposing: ControlRegistry.shared.drawingOrder(from: found))
    guard controlModel(at: address) === found else { return }
    Controls.free(ControlRegistry.shared.remove(found))
}

/// Disposes of a window's controls as the window goes, for the Window
/// Manager.
func disposeControls(ofWindow window: UInt) {
    tellDefinitions(disposing: ControlRegistry.shared.drawingOrder(of: window))
    Controls.free(ControlRegistry.shared.forgetWindow(window))
}

private func model(_ control: OpaquePointer?) -> ControlModel? {
    control.flatMap { ControlRegistry.shared.model(at: UInt(bitPattern: UnsafeRawPointer($0))) }
}

/// The control a ControlRef names, for the other managers.
func controlModel(_ control: OpaquePointer?) -> ControlModel? { model(control) }

private func pointer(_ model: ControlModel?) -> OpaquePointer? {
    model.flatMap { OpaquePointer(bitPattern: $0.address) }
}

/// Runs a call on a control, answering errUnknownControl for anything that
/// isn't one.
private func with(_ control: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = model(control) else { return ControlStatus.unknownControl }
    return body(found)
}

private func rect(_ rect: HIToolboxHeaders.Rect) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func rect(_ rect: GraphiteCore.Rect) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func pascal(_ string: UnsafePointer<UInt8>?) -> PascalString {
    guard let string else { return PascalString() }
    return PascalString(bytes: UnsafeBufferPointer(start: string + 1, count: Int(string[0])))
}

private func pascal(cfString: UnsafeRawPointer?) -> PascalString? {
    guard let value = string(cfString) else { return nil }
    let bytes = value.map { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }.joined()
    return PascalString(bytes: bytes.prefix(PascalString.maximumLength))
}

// MARK: Making and disposing

/// What the initial value says for the kinds it isn't a value for: a user
/// pane's features, a clock's flags, a scrolling text box's text, whose
/// range is its delays, and a list box's list.
private func takeInitialValue(_ value: Int16, minimum: Int16, maximum: Int16, _ model: ControlModel) {
    if model.control.kind == .userPane { setUpPane(model, UserPane(initialValue: value)) }
    model.takeInitialClockValue(value)
    if model.takeScrollingTextValues(minimum: minimum, maximum: maximum) { loadScrollingText(value, into: model) }
    if model.control.isListBox {
        model.control.minimum = 0
        model.control.maximum = 0
        model.control.value = 0
        loadListBox(value, into: model)
    }
    setUpDataBrowser(model)
}

/// The same for a control from a 'CNTL' resource, before the range pins
/// the value: the value is after the rectangle, and the range after the
/// word that says whether the control is visible.
private func takeInitialValue(resource bytes: [UInt8], _ model: ControlModel) {
    guard bytes.count >= 16 else { return }
    func word(_ offset: Int) -> Int16 { Int16(bitPattern: UInt16(bytes[offset]) << 8 | UInt16(bytes[offset + 1])) }
    takeInitialValue(word(8), minimum: word(14), maximum: word(12), model)
}

@c(NewControl)
public func newControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ title: UnsafePointer<UInt8>?,
                       _ visible: UInt8, _ value: Int16, _ minimum: Int16, _ maximum: Int16, _ procID: Int16,
                       _ reference: UInt) -> OpaquePointer? {
    guard let bounds else { return nil }
    // A definition the program registered comes first.
    let request = ControlRequest(bounds: rect(bounds.pointee), value: value, isVisible: visible != 0, maximum: maximum,
                                 minimum: minimum, procID: procID, reference: reference, title: pascal(title))
    if hasRegisteredDefinition(request) { return pointer(makeRegisteredControl(request, in: window)) }
    // A definition ID of a control definition this Toolbox doesn't have
    // makes no control.
    guard let kind = GraphiteControls.ControlKind(definitionID: procID),
          let made = Controls.make(in: window, bounds: rect(bounds.pointee), kind: kind, title: pascal(title), procID: procID)
    else { return nil }
    made.control.minimum = Int32(minimum)
    made.control.maximum = Int32(maximum)
    made.control.value = Int32(value)
    made.reference = reference
    takeInitialValue(value, minimum: minimum, maximum: maximum, made)
    if visible == 0 { made.control.hide() }
    return pointer(made)
}

/// The Create… calls' common work: a visible control with a Core
/// Foundation title.
private func create(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ title: UnsafeRawPointer?,
                    _ kind: GraphiteControls.ControlKind, _ output: UnsafeMutablePointer<OpaquePointer?>?,
                    _ configure: (ControlModel) -> Void = { _ in }) -> Int32 {
    guard let bounds, let output else { return parameterError }
    guard windowModel(window) != nil else { return WindowStatus.invalidWindow }
    let name = title == nil ? PascalString() : pascal(cfString: title)
    guard let name else { return parameterError }
    guard let made = Controls.make(in: window, bounds: rect(bounds.pointee), kind: kind, title: name) else { return memoryFullError }
    configure(made)
    output.pointee = pointer(made)
    return noError
}

@c(CreatePushButtonControl)
public func createPushButtonControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                    _ title: UnsafeRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, title, .button, output)
}

@c(CreateCheckBoxControl)
public func createCheckBoxControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                  _ title: UnsafeRawPointer?, _ value: Int32, _ autoToggle: UInt8,
                                  _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, title, .checkBox, output) { made in
        // A checkbox's values are 0, 1 and 2, the mixed state.
        made.control.maximum = 2
        made.control.value = value
        made.togglesItself = autoToggle != 0
    }
}

@c(CreateRadioButtonControl)
public func createRadioButtonControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                     _ title: UnsafeRawPointer?, _ value: Int32, _ autoToggle: UInt8,
                                     _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, title, .radioButton, output) { made in
        made.control.maximum = 2
        made.control.value = value
        made.togglesItself = autoToggle != 0
    }
}

@c(DisposeControl)
public func disposeControl(_ control: OpaquePointer?) {
    guard let found = model(control) else { return }
    tellEmbedder(of: found, added: false)
    tellDefinitions(disposing: ControlRegistry.shared.drawingOrder(from: found))
    // A definition may have disposed of it.
    guard model(control) === found else { return }
    // It leaves the screen first, with what is embedded in it.
    if found.control.isVisibleInHierarchy { eraseControl(found) }
    Controls.free(ControlRegistry.shared.remove(found))
}

@c(KillControls)
public func killControls(_ window: OpaquePointer?) {
    guard let owner = windowModel(window) else { return }
    tellDefinitions(disposing: ControlRegistry.shared.drawingOrder(of: owner.address))
    for each in ControlRegistry.shared.drawingOrder(of: owner.address) where each.control.isVisibleInHierarchy {
        eraseControl(each)
    }
    Controls.free(ControlRegistry.shared.removeAll(ofWindow: owner.address))
}

@c(IsValidControlHandle)
public func isValidControlHandle(_ control: OpaquePointer?) -> UInt8 {
    model(control) == nil ? 0 : 1
}

@c(GetControlOwner)
public func getControlOwner(_ control: OpaquePointer?) -> OpaquePointer? {
    model(control).flatMap { OpaquePointer(bitPattern: $0.window) }
}

@c(GetControlVariant)
public func getControlVariant(_ control: OpaquePointer?) -> Int16 {
    model(control)?.variant ?? 0
}

// MARK: Values

@c(GetControlValue)
public func getControlValue(_ control: OpaquePointer?) -> Int16 {
    model(control).map { ControlModel.short($0.control.value) } ?? 0
}

@c(SetControlValue)
public func setControlValue(_ control: OpaquePointer?, _ value: Int16) {
    guard let found = model(control) else { return }
    found.control.value = Int32(value)
    redrawControl(found)
}

@c(GetControlMinimum)
public func getControlMinimum(_ control: OpaquePointer?) -> Int16 {
    model(control).map { ControlModel.short($0.control.minimum) } ?? 0
}

@c(SetControlMinimum)
public func setControlMinimum(_ control: OpaquePointer?, _ minimum: Int16) {
    guard let found = model(control) else { return }
    found.control.minimum = Int32(minimum)
    redrawControl(found)
}

@c(GetControlMaximum)
public func getControlMaximum(_ control: OpaquePointer?) -> Int16 {
    model(control).map { ControlModel.short($0.control.maximum) } ?? 0
}

@c(SetControlMaximum)
public func setControlMaximum(_ control: OpaquePointer?, _ maximum: Int16) {
    guard let found = model(control) else { return }
    found.control.maximum = Int32(maximum)
    redrawControl(found)
}

@c(GetControl32BitValue)
public func getControl32BitValue(_ control: OpaquePointer?) -> Int32 {
    model(control)?.control.value ?? 0
}

@c(SetControl32BitValue)
public func setControl32BitValue(_ control: OpaquePointer?, _ value: Int32) {
    guard let found = model(control) else { return }
    found.control.value = value
    redrawControl(found)
}

@c(GetControl32BitMinimum)
public func getControl32BitMinimum(_ control: OpaquePointer?) -> Int32 {
    model(control)?.control.minimum ?? 0
}

@c(SetControl32BitMinimum)
public func setControl32BitMinimum(_ control: OpaquePointer?, _ minimum: Int32) {
    guard let found = model(control) else { return }
    found.control.minimum = minimum
    redrawControl(found)
}

@c(GetControl32BitMaximum)
public func getControl32BitMaximum(_ control: OpaquePointer?) -> Int32 {
    model(control)?.control.maximum ?? 0
}

@c(SetControl32BitMaximum)
public func setControl32BitMaximum(_ control: OpaquePointer?, _ maximum: Int32) {
    guard let found = model(control) else { return }
    found.control.maximum = maximum
    redrawControl(found)
}

@c(GetControlReference)
public func getControlReference(_ control: OpaquePointer?) -> UInt {
    model(control)?.reference ?? 0
}

@c(SetControlReference)
public func setControlReference(_ control: OpaquePointer?, _ reference: UInt) {
    model(control)?.reference = reference
}

@c(GetControlAction)
public func getControlAction(_ control: OpaquePointer?) -> UnsafeRawPointer? {
    model(control).flatMap { UnsafeRawPointer(bitPattern: $0.action) }
}

@c(SetControlAction)
public func setControlAction(_ control: OpaquePointer?, _ action: UnsafeRawPointer?) {
    model(control)?.action = UInt(bitPattern: action)
}

// MARK: Titles

@c(GetControlTitle)
public func getControlTitle(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<UInt8>?) {
    guard let found = model(control), let output else { return }
    let bytes = found.control.title.bytes
    output[0] = UInt8(bytes.count)
    for index in bytes.indices { output[index + 1] = bytes[index] }
}

@c(SetControlTitle)
public func setControlTitle(_ control: OpaquePointer?, _ title: UnsafePointer<UInt8>?) {
    guard let found = model(control) else { return }
    found.control.title = pascal(title)
    redrawControlText(found)
}

@c(SetControlTitleWithCFString)
public func setControlTitleWithCFString(_ control: OpaquePointer?, _ title: UnsafeRawPointer?) -> Int32 {
    with(control) { found in
        guard let name = pascal(cfString: title) else { return parameterError }
        found.control.title = name
        redrawControlText(found)
        return noError
    }
}

@c(CopyControlTitleAsCFString)
public func copyControlTitleAsCFString(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    with(control) { found in
        guard let output else { return parameterError }
        output.pointee = createString(MacRoman.decode(found.control.title.bytes))
        return noError
    }
}

// MARK: Bounds

@c(GetControlBounds)
public func getControlBounds(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Rect>? {
    guard let output else { return nil }
    if let found = model(control) {
        placeViews(ofWindow: found.window)
        output.pointee = rect(ControlRegistry.shared.pixelFrame(of: found))
    }
    return output
}

@c(SetControlBounds)
public func setControlBounds(_ control: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?) {
    guard let found = model(control), let bounds else { return }
    let new = rect(bounds.pointee)
    if ControlRegistry.shared.isCompositing(found.window) { return setFrame(ViewRect(new), of: found) }
    reshape(found) { ControlRegistry.shared.place(found, new) }
}

/// Moves or sizes a shown control: its old place is erased and its window
/// asked to draw it again, and the control is drawn in its new one.
func reshape(_ model: ControlModel, _ change: () -> Void) {
    let shown = model.control.isVisibleInHierarchy
    if shown { eraseControl(model) }
    change()
    for each in ControlRegistry.shared.drawingOrder(from: model) { syncListBox(each) }
    if shown { redrawControl(model) }
}

@c(MoveControl)
public func moveControl(_ control: OpaquePointer?, _ h: Int16, _ v: Int16) {
    guard let found = model(control) else { return }
    if ControlRegistry.shared.isCompositing(found.window) {
        let origin = ViewPoint(x: Double(h), y: Double(v))
        return setFrame(ViewRect(origin: origin, size: ControlRegistry.shared.frame(of: found).size), of: found)
    }
    reshape(found) {
        ControlRegistry.shared.place(found, found.control.bounds.offsetBy(dh: h &- found.control.bounds.left, dv: v &- found.control.bounds.top))
    }
}

@c(SizeControl)
public func sizeControl(_ control: OpaquePointer?, _ width: Int16, _ height: Int16) {
    guard let found = model(control) else { return }
    if ControlRegistry.shared.isCompositing(found.window) {
        let size = ViewSize(width: Double(width), height: Double(height))
        return setFrame(ViewRect(origin: ControlRegistry.shared.frame(of: found).origin, size: size), of: found)
    }
    let corner = found.control.bounds.topLeft
    reshape(found) {
        ControlRegistry.shared.place(found, GraphiteCore.Rect(top: corner.v, left: corner.h, bottom: corner.v &+ height, right: corner.h &+ width))
    }
}

// MARK: Visibility, activity and highlighting

@c(ShowControl)
public func showControl(_ control: OpaquePointer?) {
    guard let found = model(control) else { return }
    found.control.show()
    redrawControl(found)
}

@c(HideControl)
public func hideControl(_ control: OpaquePointer?) {
    guard let found = model(control), found.control.isVisible else { return }
    found.control.hide()
    eraseControl(found)
}

@c(SetControlVisibility)
public func setControlVisibility(_ control: OpaquePointer?, _ visible: UInt8, _ draw: UInt8) -> Int16 {
    Int16(with(control) { found in
        let wasShown = found.control.isVisibleInHierarchy
        if visible != 0 { found.control.show() } else { found.control.hide() }
        if draw != 0 {
            if found.control.isVisibleInHierarchy { redrawControl(found) } else if wasShown { eraseControl(found) }
        }
        return noError
    })
}

@c(IsControlVisible)
public func isControlVisible(_ control: OpaquePointer?) -> UInt8 {
    model(control)?.control.isVisibleInHierarchy == true ? 1 : 0
}

@c(ActivateControl)
public func activateControl(_ control: OpaquePointer?) -> Int16 {
    Int16(with(control) { found in
        tellPanes(activating: true, found)
        found.control.activate()
        redrawControl(found)
        return noError
    })
}

@c(DeactivateControl)
public func deactivateControl(_ control: OpaquePointer?) -> Int16 {
    Int16(with(control) { found in
        tellPanes(activating: false, found)
        found.control.deactivate()
        redrawControl(found)
        return noError
    })
}

@c(IsControlActive)
public func isControlActive(_ control: OpaquePointer?) -> UInt8 {
    model(control)?.control.isActiveInHierarchy == true ? 1 : 0
}

@c(EnableControl)
public func enableControl(_ control: OpaquePointer?) -> Int32 {
    with(control) { found in
        found.control.enable()
        redrawControl(found)
        return noError
    }
}

@c(DisableControl)
public func disableControl(_ control: OpaquePointer?) -> Int32 {
    with(control) { found in
        found.control.disable()
        redrawControl(found)
        return noError
    }
}

@c(IsControlEnabled)
public func isControlEnabled(_ control: OpaquePointer?) -> UInt8 {
    model(control)?.control.isEnabled == true ? 1 : 0
}

@c(HiliteControl)
public func hiliteControl(_ control: OpaquePointer?, _ state: Int16) {
    guard let found = model(control) else { return }
    // 255 deactivates, and 254 says nothing of activity.
    let part = UInt16(bitPattern: state) & 0xFF
    if part != ControlModel.disabledHilite { tellPanes(activating: part != ControlModel.inactiveHilite, found) }
    found.setHilite(state)
    redrawControl(found)
}

@c(GetControlHilite)
public func getControlHilite(_ control: OpaquePointer?) -> UInt16 {
    model(control)?.hilite ?? 0
}

@c(IsControlHilited)
public func isControlHilited(_ control: OpaquePointer?) -> UInt8 {
    guard let hilite = model(control)?.hilite else { return 0 }
    return hilite != 0 && hilite < ControlModel.disabledHilite ? 1 : 0
}

// MARK: Embedding

@c(CreateRootControl)
public func createRootControl(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int16 {
    guard let owner = windowModel(window) else { return Int16(WindowStatus.invalidWindow) }
    _ = Controls.setUp
    guard let object = makeToolboxObject(classIdentifier: "com.apple.HIView") else { return Int16(memoryFullError) }
    do throws(ToolboxStatus) {
        let root = try ControlRegistry.shared.makeRoot(window: owner.address, address: object.address)
        output?.pointee = pointer(root)
        return Int16(noError)
    } catch {
        release(object.address)
        return Int16(error.status)
    }
}

@c(GetRootControl)
public func getRootControl(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int16 {
    guard let owner = windowModel(window) else { return Int16(WindowStatus.invalidWindow) }
    guard let output else { return Int16(parameterError) }
    output.pointee = pointer(ControlRegistry.shared.root(of: owner.address))
    return Int16(output.pointee == nil ? ControlStatus.noRootControl : noError)
}

@c(EmbedControl)
public func embedControl(_ control: OpaquePointer?, _ container: OpaquePointer?) -> Int16 {
    guard let found = model(control), let inside = model(container), found.window == inside.window else {
        return Int16(ControlStatus.unknownControl)
    }
    // A definition may embed controls as it initializes its own.
    inside.updateDefinitionFeatures()
    // A view keeps its frame in its new superview.
    if ControlRegistry.shared.isCompositing(found.window), inside.control !== found.control.superControl {
        let status = addSubview(container, control)
        return Int16(status == ViewStatus.noView ? ControlStatus.unknownControl : status)
    }
    if inside.control.supportsEmbedding, inside !== found { tellEmbedder(of: found, added: false) }
    do throws(MacError) {
        try ControlRegistry.shared.list(of: found.window).embed(found.control, in: inside.control)
        tellEmbedder(of: found, added: true)
        return Int16(noError)
    } catch {
        return Int16(error.code)
    }
}

@c(AutoEmbedControl)
public func autoEmbedControl(_ control: OpaquePointer?, _ window: OpaquePointer?) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    tellEmbedder(of: found, added: false)
    do throws(MacError) {
        try ControlRegistry.shared.list(of: found.window).autoEmbed(found.control)
        tellEmbedder(of: found, added: true)
        return Int16(noError)
    } catch {
        return Int16(error.code)
    }
}

@c(GetSuperControl)
public func getSuperControl(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    guard let output else { return Int16(parameterError) }
    // A root control is in none, whatever view it is in.
    let registry = ControlRegistry.shared
    output.pointee = found === registry.root(of: found.window) ? nil : pointer(found.control.superControl.flatMap(registry.model(of:)))
    return Int16(noError)
}

@c(CountSubControls)
public func countSubControls(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<UInt16>?) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    guard let output else { return Int16(parameterError) }
    output.pointee = UInt16(clamping: found.control.subControls.count)
    return Int16(noError)
}

@c(GetIndexedSubControl)
public func getIndexedSubControl(_ control: OpaquePointer?, _ index: UInt16,
                                 _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    let children = found.control.subControls
    guard let output, index >= 1, Int(index) <= children.count else { return Int16(parameterError) }
    output.pointee = pointer(ControlRegistry.shared.model(of: children[Int(index) - 1]))
    return Int16(noError)
}

// MARK: Finding

@c(FindControl)
public func findControl(_ point: HIToolboxHeaders.Point, _ window: OpaquePointer?,
                        _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int16 {
    output?.pointee = nil
    guard let owner = windowModel(window),
          let (found, part) = ControlRegistry.shared.find(at: GraphiteCore.Point(v: point.v, h: point.h), in: owner.address)
    else { return 0 }
    output?.pointee = pointer(found)
    return part
}

@c(TestControl)
public func testControl(_ control: OpaquePointer?, _ point: HIToolboxHeaders.Point) -> Int16 {
    model(control)?.part(at: GraphiteCore.Point(v: point.v, h: point.h)) ?? 0
}

/// FindControlUnderMouse: the frontmost visible control a point of the
/// window is in, active or not, and the part it would answer, or 0.
@c(FindControlUnderMouse)
public func findControlUnderMouse(_ point: HIToolboxHeaders.Point, _ window: OpaquePointer?,
                                  _ part: UnsafeMutablePointer<Int16>?) -> OpaquePointer? {
    part?.pointee = 0
    guard let owner = windowModel(window),
          let found = ControlRegistry.shared.underMouse(at: GraphiteCore.Point(v: point.v, h: point.h), in: owner.address)
    else { return nil }
    part?.pointee = found.part
    return pointer(found.model)
}

/// GetControlClickActivation: a standard control has the window come
/// forward and takes no click that does so; a program's own definition can
/// answer otherwise.
@c(GetControlClickActivation)
public func getControlClickActivation(_ control: OpaquePointer?, _ point: HIToolboxHeaders.Point, _ modifiers: UInt16,
                                      _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = model(control) else { return ControlStatus.unknownControl }
    guard let output else { return parameterError }
    if let answer = definedClickActivation(of: found, point, modifiers) {
        output.pointee = answer.result
        return answer.status
    }
    output.pointee = 2 // kActivateAndIgnoreClick
    return noError
}

/// GetControlRegion: a part's shape, a rectangle here. An empty region
/// for a part the control hasn't.
@c(GetControlRegion)
public func getControlRegion(_ control: OpaquePointer?, _ part: Int16, _ region: RgnHandle?) -> Int32 {
    guard let found = model(control) else { return ControlStatus.unknownControl }
    guard let region else { return parameterError }
    if let custom = found.custom { return definedRegion(of: found, custom, part: part, region) }
    if let shape = found.rect(ofPart: part) {
        var bounds = rect(shape)
        RectRgn(region, &bounds)
    } else {
        SetEmptyRgn(region)
    }
    return noError
}

/// GetBestControlRect: of the standard controls here only a segmented view
/// works out a best size, so for the others
/// the control's own rectangle and no baseline, as the call answers then.
/// A program's own definition may work one out.
@c(GetBestControlRect)
public func getBestControlRect(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?,
                               _ baseline: UnsafeMutablePointer<Int16>?) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    let bounds = found.control.bounds, best = definedBestSize(of: found)
    output?.pointee = rect(best.map {
        GraphiteCore.Rect(top: bounds.top, left: bounds.left, bottom: bounds.top &+ $0.height, right: bounds.left &+ $0.width)
    } ?? bounds)
    baseline?.pointee = best?.baseline ?? 0
    return Int16(noError)
}

/// GetControlFeatures: the features this library gives the control.
@c(GetControlFeatures)
public func getControlFeatures(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    guard let output else { return Int16(parameterError) }
    output.pointee = found.features
    return featuresStatus(of: found)
}

/// SetControlSupervisor: keeps the embedder. Clicks aren't sent to it:
/// a radio group here follows its buttons without it.
@c(SetControlSupervisor)
public func setControlSupervisor(_ control: OpaquePointer?, _ supervisor: OpaquePointer?) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    found.supervisor = UInt(bitPattern: supervisor)
    return Int16(noError)
}

// MARK: Drag tracking flags

/// SetControlDragTrackingEnabled: keeps whether the control is to track
/// drags. No standard control here takes one.
@c(SetControlDragTrackingEnabled)
public func setControlDragTrackingEnabled(_ control: OpaquePointer?, _ tracks: UInt8) -> Int32 {
    guard let found = model(control) else { return ControlStatus.unknownControl }
    found.tracksDrags = tracks != 0
    return noError
}

@c(IsControlDragTrackingEnabled)
public func isControlDragTrackingEnabled(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let found = model(control) else { return ControlStatus.unknownControl }
    guard let output else { return parameterError }
    output.pointee = found.tracksDrags ? 1 : 0
    return noError
}

/// SetAutomaticControlDragTrackingEnabledForWindow: keeps the window's
/// flag, off at first.
@c(SetAutomaticControlDragTrackingEnabledForWindow)
public func setAutomaticControlDragTrackingEnabled(_ window: OpaquePointer?, _ tracks: UInt8) -> Int32 {
    guard let owner = windowModel(window) else { return WindowStatus.invalidWindow }
    ControlRegistry.shared.setTracksDragsAutomatically(tracks != 0, for: owner.address)
    return noError
}

@c(IsAutomaticControlDragTrackingEnabledForWindow)
public func isAutomaticControlDragTrackingEnabled(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let owner = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let output else { return parameterError }
    output.pointee = ControlRegistry.shared.tracksDragsAutomatically(owner.address) ? 1 : 0
    return noError
}

// MARK: Pop-up menu settings

/// GetControlPopupMenuHandle: the menu last set, NULL at first.
@c(GetControlPopupMenuHandle)
public func getControlPopupMenuHandle(_ control: OpaquePointer?) -> OpaquePointer? {
    OpaquePointer(bitPattern: model(control)?.popupMenu ?? 0)
}

/// GetControlPopupMenuID: the menu ID last set, 0 at first.
@c(GetControlPopupMenuID)
public func getControlPopupMenuID(_ control: OpaquePointer?) -> Int16 { model(control)?.popupMenuID ?? 0 }

@c(SetControlPopupMenuHandle)
public func setControlPopupMenuHandle(_ control: OpaquePointer?, _ menu: OpaquePointer?) {
    guard let found = model(control) else { return }
    found.popupMenu = UInt(bitPattern: menu)
    if found.isPopupButton { redrawControl(found) }
}

/// CreatePopupButtonControl: a button that shows its menu's chosen item
/// and opens the menu over itself when clicked. The menu is the one in
/// the menu list with the ID, unless the ID is -12345, when the program
/// gives one later; its items number the values from 1. The title's
/// width, justification and style, and the variable width, aren't used:
/// the title isn't drawn.
@c(CreatePopupButtonControl)
public func createPopupButtonControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                     _ title: UnsafeRawPointer?, _ menuID: Int16, _ variableWidth: UInt8,
                                     _ titleWidth: Int16, _ titleJustification: Int16, _ titleStyle: UInt8,
                                     _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, title, .popUpMenu, output) { made in setUpPopup(made, menuID) }
}

/// Gives a new control the menu in the menu list with an ID, unless the ID
/// says the menu comes later.
private func setUpPopup(_ made: ControlModel, _ menuID: Int16) {
    made.popupMenuID = menuID
    if menuID != ControlModel.delayedPopupMenuID { made.popupMenu = UInt(bitPattern: getMenuHandle(menuID)) }
    made.syncPopup(with: popupMenu(of: made))
}

/// CreatePushButtonWithIconControl: a push button. Its icon content and
/// the alignment are kept with it, but the icon isn't drawn and no data
/// tag reads them back.
@c(CreatePushButtonWithIconControl)
public func createPushButtonWithIconControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                            _ title: UnsafeRawPointer?, _ icon: UnsafeRawPointer?, _ alignment: UInt16,
                                            _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, title, .button, output) { made in
        if let icon { made.settings[ControlDataTag.content] = contentBytes(icon) }
        made.settings[ControlDataTag.pushButtonIconAlignment] = withUnsafeBytes(of: alignment) { Array($0) }
    }
}

@c(SetControlPopupMenuID)
public func setControlPopupMenuID(_ control: OpaquePointer?, _ menuID: Int16) { model(control)?.popupMenuID = menuID }

// MARK: IDs and commands

@c(SetControlID)
public func setControlID(_ control: OpaquePointer?, _ identifier: UnsafeRawPointer?) -> Int32 {
    with(control) { found in
        guard let identifier else { return parameterError }
        found.control.identifier = (GraphiteCore.FourCharCode(rawValue: identifier.loadUnaligned(as: UInt32.self)),
                                    identifier.loadUnaligned(fromByteOffset: 4, as: Int32.self))
        return noError
    }
}

@c(GetControlID)
public func getControlID(_ control: OpaquePointer?, _ output: UnsafeMutableRawPointer?) -> Int32 {
    with(control) { found in
        guard let output else { return parameterError }
        let identifier = found.control.identifier
        output.storeBytes(of: identifier?.signature.rawValue ?? 0, as: UInt32.self)
        output.storeBytes(of: identifier?.id ?? 0, toByteOffset: 4, as: Int32.self)
        return noError
    }
}

@c(GetControlByID)
public func getControlByID(_ window: OpaquePointer?, _ identifier: UnsafeRawPointer?,
                           _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let owner = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let identifier, let output else { return parameterError }
    let found = ControlRegistry.shared.control(signature: identifier.loadUnaligned(as: UInt32.self),
                                               id: identifier.loadUnaligned(fromByteOffset: 4, as: Int32.self),
                                               in: owner.address)
    output.pointee = pointer(found)
    return found == nil ? ControlStatus.unknownControl : noError
}

@c(SetControlCommandID)
public func setControlCommandID(_ control: OpaquePointer?, _ command: UInt32) -> Int32 {
    with(control) { found in
        found.control.commandID = GraphiteCore.FourCharCode(rawValue: command)
        return noError
    }
}

@c(GetControlCommandID)
public func getControlCommandID(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(control) { found in
        guard let output else { return parameterError }
        output.pointee = found.control.commandID.rawValue
        return noError
    }
}
// MARK: Resources and other kinds

/// GetNewControl: a control from the 'CNTL' resource of an ID, read through
/// CarbonCore's Resource Manager and GraphiteControls' reading of its
/// layout. NULL if no open file has it, it is too short, or its definition
/// ID is neither a standard kind's nor one with a registered definition.
@c(GetNewControl)
public func getNewControl(_ id: Int16, _ window: OpaquePointer?) -> OpaquePointer? {
    guard let owner = windowModel(window),
          let handle = HIToolboxHeaders.GetResource(0x434E_544C, id), let block = handle.pointee else { return nil }
    let size = Int(HIToolboxHeaders.GetHandleSize(handle))
    let bytes = UnsafeRawBufferPointer(start: UnsafeRawPointer(block), count: max(size, 0))
    if let request = ControlRequest(resource: Array(bytes)), hasRegisteredDefinition(request) {
        guard let made = makeRegisteredControl(request, in: window) else { return nil }
        redrawControl(made)
        return pointer(made)
    }
    guard let control = try? Control.make(bytes: bytes), let kind = control.kind,
          let made = Controls.make(in: window, bounds: control.bounds, kind: kind, title: control.title,
                                   procID: definitionID(resource: Array(bytes)) ?? kind.definitionID) else { return nil }
    _ = owner
    made.control.maximum = control.maximum
    made.control.minimum = control.minimum
    made.control.value = control.value
    made.reference = UInt(bitPattern: Int(control.reference))
    takeInitialValue(resource: Array(bytes), made)
    if !control.isVisible { made.control.hide() }
    redrawControl(made)
    return pointer(made)
}

@c(CreateScrollBarControl)
public func createScrollBarControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                   _ value: Int32, _ minimum: Int32, _ maximum: Int32, _ viewSize: Int32,
                                   _ liveTracking: UInt8, _ action: UnsafeRawPointer?,
                                   _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, .scrollBar, output) { made in
        made.control.minimum = minimum
        made.control.maximum = maximum
        made.control.value = value
        made.viewSize = viewSize
        made.action = UInt(bitPattern: action)
    }
}

@c(GetControlViewSize)
public func getControlViewSize(_ control: OpaquePointer?) -> Int32 {
    model(control)?.viewSize ?? 0
}

@c(SetControlViewSize)
public func setControlViewSize(_ control: OpaquePointer?, _ viewSize: Int32) {
    guard let found = model(control) else { return }
    found.viewSize = viewSize
    redrawControl(found)
}

/// GetControlKind: Apple's signature and the kind's code, as a
/// ControlKind record.
@c(GetControlKind)
public func getControlKind(_ control: OpaquePointer?, _ output: UnsafeMutableRawPointer?) -> Int32 {
    with(control) { found in
        guard let output else { return parameterError }
        output.storeBytes(of: found.kindCodes.signature, as: UInt32.self)
        output.storeBytes(of: found.kindCodes.kind, toByteOffset: 4, as: UInt32.self)
        return noError
    }
}

// MARK: Properties

private func status(_ body: () throws(ToolboxStatus) -> Void) -> Int32 {
    do { try body() } catch { return error.status }
    return noError
}

@c(SetControlProperty)
public func setControlProperty(_ control: OpaquePointer?, _ creator: UInt32, _ tag: UInt32, _ size: UInt,
                               _ buffer: UnsafeRawPointer?) -> Int32 {
    with(control) { found in
        guard size == 0 || buffer != nil else { return parameterError }
        let bytes = buffer.map { Array(UnsafeRawBufferPointer(start: $0, count: Int(size))) } ?? []
        return status { () throws(ToolboxStatus) in try found.properties.set(bytes, creator: creator, tag: tag) }
    }
}

@c(GetControlProperty)
public func getControlProperty(_ control: OpaquePointer?, _ creator: UInt32, _ tag: UInt32, _ size: UInt,
                               _ actualSize: UnsafeMutablePointer<UInt>?, _ buffer: UnsafeMutableRawPointer?) -> Int32 {
    with(control) { found in
        status { () throws(ToolboxStatus) in
            let bytes = try found.properties.value(creator: creator, tag: tag)
            let count = min(bytes.count, Int(size))
            if let buffer, count > 0 { bytes.withUnsafeBytes { buffer.copyMemory(from: $0.baseAddress!, byteCount: count) } }
            actualSize?.pointee = UInt(count)
        }
    }
}

@c(GetControlPropertySize)
public func getControlPropertySize(_ control: OpaquePointer?, _ creator: UInt32, _ tag: UInt32,
                                   _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    with(control) { found in
        status { () throws(ToolboxStatus) in
            output?.pointee = UInt(try found.properties.value(creator: creator, tag: tag).count)
        }
    }
}

@c(RemoveControlProperty)
public func removeControlProperty(_ control: OpaquePointer?, _ creator: UInt32, _ tag: UInt32) -> Int32 {
    with(control) { found in
        status { () throws(ToolboxStatus) in try found.properties.remove(creator: creator, tag: tag) }
    }
}

@c(GetControlPropertyAttributes)
public func getControlPropertyAttributes(_ control: OpaquePointer?, _ creator: UInt32, _ tag: UInt32,
                                         _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(control) { found in
        status { () throws(ToolboxStatus) in
            output?.pointee = try found.properties.attributes(creator: creator, tag: tag)
        }
    }
}

@c(ChangeControlPropertyAttributes)
public func changeControlPropertyAttributes(_ control: OpaquePointer?, _ creator: UInt32, _ tag: UInt32,
                                            _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(control) { found in
        status { () throws(ToolboxStatus) in
            try found.properties.changeAttributes(creator: creator, tag: tag, set: set, clear: clear)
        }
    }
}

// MARK: Panes, group boxes and static text

private typealias PaneHitTestProcedure = @convention(c) (OpaquePointer?, HIToolboxHeaders.Point) -> Int16

@c(CreateUserPaneControl)
public func createUserPaneControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ features: UInt32,
                                  _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, .userPane, output) { made in
        setUpPane(made, UserPane(features: features))
    }
}

@c(CreateGroupBoxControl)
public func createGroupBoxControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                  _ title: UnsafeRawPointer?, _ primary: UInt8,
                                  _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, title, primary != 0 ? .groupBox : .secondaryGroupBox, output)
}

// MARK: Image wells, pictures and icons

/// The bytes of a content record a caller passed.
private func contentBytes(_ content: UnsafeRawPointer) -> [UInt8] {
    Array(UnsafeRawBufferPointer(start: content, count: ControlContent.size))
}

/// CreateImageWellControl: a framed well showing its content. A picture is
/// drawn; other content is kept and not drawn.
@c(CreateImageWellControl)
public func createImageWellControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                   _ content: UnsafeRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let content else { return parameterError }
    return create(window, bounds, nil, .imageWell, output) { made in
        made.settings[ControlDataTag.content] = contentBytes(content)
        loadPicture(of: made)
    }
}

/// The image well a reference names, or nil.
private func imageWell(_ control: OpaquePointer?) -> ControlModel? {
    guard let found = model(control), found.control.kind == .imageWell else { return nil }
    return found
}

/// GetImageWellContentInfo: the content the well was last given.
@c(GetImageWellContentInfo)
public func getImageWellContentInfo(_ control: OpaquePointer?, _ output: UnsafeMutableRawPointer?) -> Int16 {
    guard let output else { return Int16(parameterError) }
    guard let found = imageWell(control) else { return Int16(ControlDataTag.notSupported) }
    let bytes = found.settings[ControlDataTag.content] ?? ControlContent.none
    bytes.withUnsafeBytes { output.copyMemory(from: $0.baseAddress!, byteCount: bytes.count) }
    return Int16(noError)
}

/// SetImageWellContentInfo: gives the well other content and draws it.
@c(SetImageWellContentInfo)
public func setImageWellContentInfo(_ control: OpaquePointer?, _ content: UnsafeRawPointer?) -> Int16 {
    guard let content else { return Int16(parameterError) }
    guard let found = imageWell(control) else { return Int16(ControlDataTag.notSupported) }
    found.settings[ControlDataTag.content] = contentBytes(content)
    loadPicture(of: found)
    redrawControl(found)
    return Int16(noError)
}

/// SetImageWellTransform: keeps the transform an icon in the well would be
/// drawn with.
@c(SetImageWellTransform)
public func setImageWellTransform(_ control: OpaquePointer?, _ transform: Int16) -> Int16 {
    guard let found = imageWell(control) else { return Int16(ControlDataTag.notSupported) }
    found.settings[ControlDataTag.imageWellTransform] = withUnsafeBytes(of: transform) { Array($0) }
    return Int16(noError)
}

// MARK: Tabs

/// CreateTabsControl: a pane with tabs on one side, the first in front.
/// Each entry is an icon's content, a title and whether the tab is
/// enabled; the icons aren't read.
@c(CreateTabsControl)
public func createTabsControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ size: UInt16,
                              _ direction: UInt16, _ count: UInt16, _ entries: UnsafeRawPointer?,
                              _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard direction <= 3, count == 0 || entries != nil else { return parameterError }
    // A ControlTabEntry is two pointers and a Boolean, packed to two bytes.
    let pointerSize = MemoryLayout<UInt>.size, stride = 2 * pointerSize + 2
    var tabs: [GraphiteControls.Control.Tab] = []
    for index in 0 ..< Int(count) {
        guard let entry = entries?.advanced(by: index * stride) else { break }
        let name = UnsafeRawPointer(bitPattern: entry.loadUnaligned(fromByteOffset: pointerSize, as: UInt.self))
        let title = name == nil ? PascalString() : pascal(cfString: name)
        guard let title else { return parameterError }
        tabs.append(GraphiteControls.Control.Tab(title: Array(title.bytes),
                                isEnabled: entry.load(fromByteOffset: 2 * pointerSize, as: UInt8.self) != 0))
    }
    return create(window, bounds, nil, .tabs(direction: UInt8(direction), isSmall: size != 0), output) { made in
        made.control.tabs = tabs
    }
}

/// The tabs control a reference names, or nil.
private func tabsControl(_ control: OpaquePointer?) -> ControlModel? {
    guard let found = model(control), case .tabs = found.control.kind else { return nil }
    return found
}

/// GetTabContentRect: where the controls of the tab in front go.
@c(GetTabContentRect)
public func getTabContentRect(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int16 {
    guard let output else { return Int16(parameterError) }
    guard let found = tabsControl(control) else { return Int16(ControlDataTag.notSupported) }
    output.pointee = rect(found.control.tabContent)
    return Int16(noError)
}

/// SetTabEnabled: lets a tab, numbered from 1, answer clicks or not.
@c(SetTabEnabled)
public func setTabEnabled(_ control: OpaquePointer?, _ tab: Int16, _ enabled: UInt8) -> Int16 {
    guard let found = tabsControl(control) else { return Int16(ControlDataTag.notSupported) }
    guard tab >= 1, Int(tab) <= found.control.tabs.count else { return Int16(parameterError) }
    found.control.tabs[Int(tab) - 1].isEnabled = enabled != 0
    redrawControl(found)
    return Int16(noError)
}

// MARK: Bevel buttons

/// CreateBevelButtonControl: a button that pushes, toggles or stays down.
/// A picture given as its content is drawn; its menu is kept and not
/// shown.
@c(CreateBevelButtonControl)
public func createBevelButtonControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                     _ title: UnsafeRawPointer?, _ thickness: UInt16, _ behavior: UInt16,
                                     _ content: UnsafeRawPointer?, _ menuID: Int16, _ menuBehavior: UInt16,
                                     _ menuPlacement: UInt16, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard thickness <= 2 else { return parameterError }
    return create(window, bounds, title, .bevelButton(bevel: UInt8(thickness)), output) { made in
        made.control.bevelBehavior = ControlModel.bevelBehavior(flags: behavior)
        made.bevelMenuID = menuID
        if let content {
            made.settings[ControlDataTag.content] = contentBytes(content)
            loadPicture(of: made)
        }
    }
}

/// The bevel button a reference names, or nil.
private func bevelButton(_ control: OpaquePointer?) -> ControlModel? {
    guard let found = model(control), case .bevelButton = found.control.kind else { return nil }
    return found
}

/// Keeps a 16-bit setting of a bevel button.
private func setBevel(_ control: OpaquePointer?, _ values: [(tag: UInt32, value: Int16)]) -> Int16 {
    guard let found = bevelButton(control) else { return Int16(ControlDataTag.notSupported) }
    for each in values { found.settings[each.tag] = withUnsafeBytes(of: each.value) { Array($0) } }
    return Int16(noError)
}

/// GetBevelButtonMenuValue: the menu item last set, 0 at first.
@c(GetBevelButtonMenuValue)
public func getBevelButtonMenuValue(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<UInt16>?) -> Int16 {
    guard let output else { return Int16(parameterError) }
    guard let found = bevelButton(control) else { return Int16(ControlDataTag.notSupported) }
    let bytes = found.settings[ControlDataTag.bevelMenuValue] ?? [0, 0]
    output.pointee = bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt16.self) }
    return Int16(noError)
}

/// SetBevelButtonMenuValue: keeps the menu's chosen item.
@c(SetBevelButtonMenuValue)
public func setBevelButtonMenuValue(_ control: OpaquePointer?, _ value: UInt16) -> Int16 {
    setBevel(control, [(ControlDataTag.bevelMenuValue, Int16(bitPattern: value))])
}

/// GetBevelButtonMenuHandle: the menu of the ID the button was made with,
/// if it is in the menu list; NULL otherwise.
@c(GetBevelButtonMenuHandle)
public func getBevelButtonMenuHandle(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int16 {
    guard let output else { return Int16(parameterError) }
    guard let found = bevelButton(control) else { return Int16(ControlDataTag.notSupported) }
    output.pointee = found.bevelMenuID == 0 ? nil : getMenuHandle(found.bevelMenuID)
    return Int16(noError)
}

/// GetBevelButtonContentInfo: the content the button was last given.
@c(GetBevelButtonContentInfo)
public func getBevelButtonContentInfo(_ control: OpaquePointer?, _ output: UnsafeMutableRawPointer?) -> Int16 {
    guard let output else { return Int16(parameterError) }
    guard let found = bevelButton(control) else { return Int16(ControlDataTag.notSupported) }
    let bytes = found.settings[ControlDataTag.content] ?? ControlContent.none
    bytes.withUnsafeBytes { output.copyMemory(from: $0.baseAddress!, byteCount: bytes.count) }
    return Int16(noError)
}

/// SetBevelButtonContentInfo: gives the button other content and draws it.
@c(SetBevelButtonContentInfo)
public func setBevelButtonContentInfo(_ control: OpaquePointer?, _ content: UnsafeRawPointer?) -> Int16 {
    guard let content else { return Int16(parameterError) }
    guard let found = bevelButton(control) else { return Int16(ControlDataTag.notSupported) }
    found.settings[ControlDataTag.content] = contentBytes(content)
    loadPicture(of: found)
    redrawControl(found)
    return Int16(noError)
}

/// SetBevelButtonTransform: keeps the transform an icon would be drawn
/// with.
@c(SetBevelButtonTransform)
public func setBevelButtonTransform(_ control: OpaquePointer?, _ transform: Int16) -> Int16 {
    setBevel(control, [(ControlDataTag.imageWellTransform, transform)])
}

/// SetBevelButtonGraphicAlignment: keeps where the graphic goes.
@c(SetBevelButtonGraphicAlignment)
public func setBevelButtonGraphicAlignment(_ control: OpaquePointer?, _ alignment: Int16, _ horizontal: Int16,
                                           _ vertical: Int16) -> Int16 {
    guard let found = bevelButton(control) else { return Int16(ControlDataTag.notSupported) }
    // The offset is a Point: down, then across.
    found.settings[ControlDataTag.bevelGraphicOffset] =
        withUnsafeBytes(of: vertical) { Array($0) } + withUnsafeBytes(of: horizontal) { Array($0) }
    return setBevel(control, [(ControlDataTag.bevelGraphicAlignment, alignment)])
}

/// SetBevelButtonTextAlignment: keeps how the title is aligned.
@c(SetBevelButtonTextAlignment)
public func setBevelButtonTextAlignment(_ control: OpaquePointer?, _ alignment: Int16, _ horizontal: Int16) -> Int16 {
    setBevel(control, [(ControlDataTag.bevelTextAlignment, alignment), (ControlDataTag.bevelTextOffset, horizontal)])
}

/// SetBevelButtonTextPlacement: keeps where the title goes by the graphic.
@c(SetBevelButtonTextPlacement)
public func setBevelButtonTextPlacement(_ control: OpaquePointer?, _ placement: Int16) -> Int16 {
    setBevel(control, [(ControlDataTag.bevelTextPlacement, placement)])
}

/// CreatePictureControl: a picture stretched over the control, from a
/// picture handle or a 'PICT' resource. paramErr for other content.
@c(CreatePictureControl)
public func createPictureControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                 _ content: UnsafeRawPointer?, _ dontTrack: UInt8,
                                 _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let content, let source = ControlContent(bytes: contentBytes(content))?.picture else { return parameterError }
    return create(window, bounds, nil, .picture(tracks: dontTrack == 0), output) { made in
        made.settings[ControlDataTag.pictureHandle] = withUnsafeBytes(of: pictureHandle(source)) { Array($0) }
        loadPicture(of: made)
    }
}

/// CreateIconControl: an icon control with its content kept. The icon
/// isn't drawn.
@c(CreateIconControl)
public func createIconControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                              _ content: UnsafeRawPointer?, _ dontTrack: UInt8,
                              _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let content else { return parameterError }
    return create(window, bounds, nil, .icon(tracks: dontTrack == 0), output) { made in
        made.settings[ControlDataTag.content] = contentBytes(content)
    }
}

/// CreateRelevanceBarControl: a bar filled as far as its value.
@c(CreateRelevanceBarControl)
public func createRelevanceBarControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                      _ value: Int32, _ minimum: Int32, _ maximum: Int32,
                                      _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, .relevanceBar, output) { made in
        made.control.minimum = minimum
        made.control.maximum = maximum
        made.control.value = value
    }
}

/// CreateRadioGroupControl: a control that keeps one of the radio buttons
/// embedded in it on. Its value is that button's place, from 1.
@c(CreateRadioGroupControl)
public func createRadioGroupControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                    _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, .radioGroup, output)
}

/// CreateCheckGroupBoxControl: a group box with a checkbox for its title.
@c(CreateCheckGroupBoxControl)
public func createCheckGroupBoxControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                       _ title: UnsafeRawPointer?, _ value: Int32, _ primary: UInt8, _ autoToggle: UInt8,
                                       _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, title, .checkGroupBox(isSecondary: primary == 0), output) { made in
        made.control.value = value
        made.togglesItself = autoToggle != 0
    }
}

/// CreatePopupGroupBoxControl: a group box with a pop-up button for its
/// title, its menu given as CreatePopupButtonControl's is. The title is
/// shown only while there is no chosen item, and its width, justification
/// and style aren't used.
@c(CreatePopupGroupBoxControl)
public func createPopupGroupBoxControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                       _ title: UnsafeRawPointer?, _ primary: UInt8, _ menuID: Int16, _ variableWidth: UInt8,
                                       _ titleWidth: Int16, _ titleJustification: Int16, _ titleStyle: UInt8,
                                       _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, title, .popUpGroupBox(isSecondary: primary == 0), output) { made in setUpPopup(made, menuID) }
}

/// CreateClockControl: a time or a date of one of the four types, showing
/// now at first. Another type is paramErr, which is our choice.
@c(CreateClockControl)
public func createClockControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ type: UInt16,
                               _ flags: UInt32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let type = UInt8(exactly: type).flatMap(ClockType.init(rawValue:)) else { return parameterError }
    return create(window, bounds, nil, .clock(type), output) { made in made.setClockFlags(flags) }
}

/// CreateStaticTextControl. A NULL style is the system font.
@c(CreateStaticTextControl)
public func createStaticTextControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                    _ text: UnsafeRawPointer?, _ style: UnsafeRawPointer?,
                                    _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    var bytes: [UInt8] = []
    if text != nil {
        guard let value = string(text) else { return parameterError }
        bytes = Array(value.map { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }.joined())
    }
    return create(window, bounds, nil, .staticText, output) { made in
        made.control.text = bytes
        if let style = controlFontStyle(style) { made.control.fontStyle = style }
    }
}

// MARK: Controls that show something

@c(CreateSeparatorControl)
public func createSeparatorControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                   _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, .separator, output)
}

@c(CreatePlacardControl)
public func createPlacardControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                 _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, .placard, output)
}

@c(CreateWindowHeaderControl)
public func createWindowHeaderControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                      _ isListHeader: UInt8, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, isListHeader != 0 ? .windowListViewHeader : .windowHeader, output)
}

/// CreateChasingArrowsControl. The arrows are drawn still.
@c(CreateChasingArrowsControl)
public func createChasingArrowsControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                       _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, .chasingArrows, output)
}

/// CreateProgressBarControl. An indeterminate bar keeps that it is one,
/// and is drawn as a bar at its value.
@c(CreateProgressBarControl)
public func createProgressBarControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                     _ value: Int32, _ minimum: Int32, _ maximum: Int32, _ indeterminate: UInt8,
                                     _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, .progressBar, output) { made in
        made.control.minimum = minimum
        made.control.maximum = maximum
        made.control.value = value
        made.settings[ControlDataTag.indeterminate] = [indeterminate != 0 ? 1 : 0]
    }
}

/// CreateLittleArrowsControl. The increment is kept for the action
/// procedure to read; the arrows don't change the value themselves.
@c(CreateLittleArrowsControl)
public func createLittleArrowsControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                      _ value: Int32, _ minimum: Int32, _ maximum: Int32, _ increment: Int32,
                                      _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, .littleArrows, output) { made in
        made.control.minimum = minimum
        made.control.maximum = maximum
        made.control.value = value
        made.settings[ControlDataTag.increment] = withUnsafeBytes(of: increment) { Array($0) }
    }
}

/// CreateDisclosureTriangleControl: closed (0) or open (1), pointing left
/// for the left orientation and right otherwise.
@c(CreateDisclosureTriangleControl)
public func createDisclosureTriangleControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                            _ orientation: UInt16, _ title: UnsafeRawPointer?, _ value: Int32,
                                            _ drawsTitle: UInt8, _ autoToggles: UInt8,
                                            _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    // kControlDisclosureTrianglePointLeft is 2.
    create(window, bounds, title, .disclosureTriangle(isLeftFacing: orientation == 2), output) { made in
        made.displaysTitle = drawsTitle != 0
        made.control.maximum = 1
        made.control.value = value
        made.togglesItself = autoToggles != 0
    }
}

/// CreateDisclosureButtonControl: an arrow button that is closed (0) or
/// disclosed (1), and turns over when clicked if it toggles itself.
@c(CreateDisclosureButtonControl)
public func createDisclosureButtonControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                          _ value: Int32, _ autoToggles: UInt8,
                                          _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(window, bounds, nil, .disclosureButton, output) { made in
        made.control.maximum = 1
        made.control.value = value
        made.togglesItself = autoToggles != 0
    }
}

/// CreateRoundButtonControl: a round button of the normal or the large
/// size. Its content is kept and not drawn; another size is an error.
@c(CreateRoundButtonControl)
public func createRoundButtonControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                     _ size: Int16, _ content: UnsafeRawPointer?,
                                     _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard size == 0 || size == ControlDataTag.largeSize else { return parameterError }
    return create(window, bounds, nil, .roundButton(isLarge: size == ControlDataTag.largeSize), output) { made in
        made.settings[ControlDataTag.size] = withUnsafeBytes(of: size) { Array($0) }
        if let content { made.settings[ControlDataTag.content] = contentBytes(content) }
    }
}

// MARK: Sliders and pop-up arrows

/// A slider's thumb direction for ControlSliderOrientation: down or right
/// (0), up or left (1), or neither (2).
private func thumbDirection(_ orientation: UInt16) -> GraphiteAppearance.ThemeThumbDirection? {
    switch orientation {
    case 0: return .downward
    case 1: return .upward
    case 2: return .plain
    default: return nil
    }
}

/// CreateSliderControl: a slider along the longer side of its bounds. The
/// live tracking procedure is the control's action procedure.
@c(CreateSliderControl)
public func createSliderControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ value: Int32,
                                _ minimum: Int32, _ maximum: Int32, _ orientation: UInt16, _ tickMarks: UInt16,
                                _ liveTracking: UInt8, _ liveTrackingProcedure: UnsafeRawPointer?,
                                _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let direction = thumbDirection(orientation) else { return parameterError }
    return create(window, bounds, nil, .slider, output) { made in
        made.control.minimum = minimum
        made.control.maximum = maximum
        made.control.value = value
        made.control.thumbDirection = direction
        made.control.tickMarkCount = Int(tickMarks)
        if liveTracking != 0 { made.action = UInt(bitPattern: liveTrackingProcedure) }
    }
}

/// The slider a view reference names, or nil.
private func slider(_ control: OpaquePointer?) -> ControlModel? {
    guard let found = model(control), found.control.kind == .slider else { return nil }
    return found
}

/// HISliderGetThumbOrientation: which way the thumb points.
@c(HISliderGetThumbOrientation)
public func sliderThumbOrientation(_ control: OpaquePointer?) -> UInt16 {
    switch slider(control)?.control.thumbDirection {
    case .upward: return 1
    case .plain: return 2
    default: return 0
    }
}

/// HISliderSetThumbOrientation: points the thumb another way.
@c(HISliderSetThumbOrientation)
public func setSliderThumbOrientation(_ control: OpaquePointer?, _ orientation: UInt16) -> Int32 {
    guard let found = slider(control), let direction = thumbDirection(orientation) else { return parameterError }
    found.control.thumbDirection = direction
    redrawControl(found)
    return noError
}

/// HISliderGetTickMarkCount: the number of tick marks.
@c(HISliderGetTickMarkCount)
public func sliderTickMarkCount(_ control: OpaquePointer?) -> UInt {
    UInt(max(slider(control)?.control.tickMarkCount ?? 0, 0))
}

/// HISliderSetTickMarkCount: draws so many tick marks.
@c(HISliderSetTickMarkCount)
public func setSliderTickMarkCount(_ control: OpaquePointer?, _ count: UInt) -> Int32 {
    guard let found = slider(control) else { return parameterError }
    found.control.tickMarkCount = Int(min(count, UInt(Int16.max)))
    redrawControl(found)
    return noError
}

/// CreatePopupArrowControl: an arrow pointing east (0), west (1), north
/// (2) or south (3), normal (0) or small (1).
@c(CreatePopupArrowControl)
public func createPopupArrowControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                    _ orientation: UInt16, _ size: UInt16,
                                    _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard orientation <= 3, size <= 1 else { return parameterError }
    return create(window, bounds, nil, .popupArrow(orientation: UInt8(orientation), isSmall: size == 1), output)
}

/// SetDisclosureTriangleLastValue: the value the triangle would animate
/// from, kept as its last value setting.
@c(SetDisclosureTriangleLastValue)
public func setDisclosureTriangleLastValue(_ control: OpaquePointer?, _ value: Int16) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    guard case .disclosureTriangle = found.control.kind else { return Int16(ControlDataTag.notSupported) }
    found.settings[ControlDataTag.lastValue] = withUnsafeBytes(of: value) { Array($0) }
    return Int16(noError)
}

/// HIDisclosureTriangleSetDisplaysTitle: whether the title is drawn.
@c(HIDisclosureTriangleSetDisplaysTitle)
public func setDisclosureTriangleDisplaysTitle(_ control: OpaquePointer?, _ displays: UInt8) -> Int32 {
    with(control) { found in
        guard case .disclosureTriangle = found.control.kind else { return parameterError }
        found.displaysTitle = displays != 0
        redrawControlText(found)
        return noError
    }
}

@c(HIDisclosureTriangleGetDisplaysTitle)
public func getDisclosureTriangleDisplaysTitle(_ control: OpaquePointer?) -> UInt8 {
    guard let found = model(control), case .disclosureTriangle = found.control.kind else { return 0 }
    return found.displaysTitle ? 1 : 0
}

@c(SetControlData)
public func setControlData(_ control: OpaquePointer?, _ part: Int16, _ tag: UInt32, _ size: Int,
                           _ data: UnsafeRawPointer?) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    if let custom = found.custom {
        return accessData(of: custom, setting: true, part: part, tag: tag, size: size, UnsafeMutableRawPointer(mutating: data)).status
    }
    guard found.canSet(tag) else { return Int16(ControlDataTag.notSupported) }
    switch ControlDataTag.shape(of: tag, for: found.control.kind) {
    case .unsupported:
        return Int16(ControlDataTag.notSupported)
    case .bytes:
        guard size >= 0, size == 0 || data != nil else { return Int16(parameterError) }
        found.control.text = data.map { Array(UnsafeRawBufferPointer(start: $0, count: size)) } ?? []
    case .fixed(let fixed):
        guard size == fixed, let data else { return Int16(ControlDataTag.sizeMismatch) }
        let bytes = Array(UnsafeRawBufferPointer(start: data, count: size))
        #if !canImport(Darwin) && !_pointerBitWidth(_64)
        if found.isTextView { return setTextViewData(bytes, for: tag, of: found) }
        #endif
        if !found.setFontStyleData(bytes, for: tag), !found.setEditTextData(bytes, for: tag), !found.setClockData(bytes, for: tag),
           !found.setComboBoxData(bytes, for: tag), !found.setDataBrowserData(bytes, for: tag),
           !found.setScrollingTextData(bytes, for: tag) { found.settings[tag] = bytes }
        #if !canImport(Darwin) && !_pointerBitWidth(_64)
        if tag == ControlDataTag.content { KeptContent.keep(bytes, for: found.address) }
        #endif
        if found.control.isListBox, tag == ListBoxTag.definition {
            setListBoxDefinition(data.loadUnaligned(as: Int16.self), of: found)
        }
        if found.control.isScrollingText, tag == ScrollingTextTag.contents {
            loadScrollingText(data.loadUnaligned(as: Int16.self), into: found)
        }
        if found.isPopupButton, tag == ControlDataTag.popupMenuID {
            // The menu with the ID, if the menu list has it.
            found.popupMenuID = data.loadUnaligned(as: Int16.self)
            if let listed = getMenuHandle(found.popupMenuID) { found.popupMenu = UInt(bitPattern: listed) }
        }
        loadPicture(of: found)
    case .pointer:
        guard size == MemoryLayout<UInt>.size, let data else { return Int16(ControlDataTag.sizeMismatch) }
        let value = data.loadUnaligned(as: UInt.self)
        #if !canImport(Darwin) && !_pointerBitWidth(_64)
        if found.isTextView { return setTextViewText(string(UnsafeRawPointer(bitPattern: value)), for: tag, of: found) }
        #endif
        if tag == ControlDataTag.cfString {
            guard let text = string(UnsafeRawPointer(bitPattern: value)) else { return Int16(parameterError) }
            found.control.text = Array(text.map { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }.joined())
        } else if tag == ComboBoxTag.list {
            guard let items = comboBoxItems(UnsafeRawPointer(bitPattern: value)) else { return Int16(parameterError) }
            found.setComboBoxItems(items)
        } else if found.control.kind == .imageView {
            #if !canImport(Darwin) && !_pointerBitWidth(_64)
            setImage(value, of: found)
            #endif
        } else if found.isPopupButton {
            // Either menu tag; an owned menu isn't released with the control.
            found.setPopupMenu(address: value, menu: menuModel(OpaquePointer(bitPattern: value))?.menu)
        } else {
            found.pane.setCallback(value, for: tag)
            if tag == 0x6869_7474 { // 'hitt'
                let address = found.address
                found.paneHitTest = value == 0 ? nil : { point in
                    let procedure = unsafeBitCast(UnsafeRawPointer(bitPattern: value)!, to: PaneHitTestProcedure.self)
                    return procedure(OpaquePointer(bitPattern: address), HIToolboxHeaders.Point(v: point.v, h: point.h))
                }
            }
        }
    }
    redrawControlText(found)
    return Int16(noError)
}

/// The bytes GetControlData answers for a tag, or its result code.
private func data(of found: ControlModel, _ tag: UInt32) -> Result<[UInt8], ToolboxStatus> {
    #if !canImport(Darwin) && !_pointerBitWidth(_64)
    if let bytes = textViewData(for: tag, of: found) { return .success(bytes) }
    #endif
    switch ControlDataTag.shape(of: tag, for: found.control.kind) {
    case .unsupported:
        return .failure(ToolboxStatus(ControlDataTag.notSupported))
    case .bytes:
        return .success(found.characters(for: tag))
    case .fixed(let fixed):
        if found.isPopupButton, tag == ControlDataTag.popupMenuID {
            return .success(withUnsafeBytes(of: found.popupMenuID) { Array($0) })
        }
        // All of a list is shown until a program says how many items are.
        if tag == ComboBoxTag.visibleItems, found.settings[tag] == nil {
            return .success(withUnsafeBytes(of: UInt32(clamping: found.control.comboBoxList.items.count)) { Array($0) })
        }
        return .success(found.fontStyleData(for: tag) ?? found.editTextData(for: tag) ?? found.clockData(for: tag) ?? found.scrollingTextData(for: tag)
            ?? found.listBoxData(for: tag) ?? found.dataBrowserData(for: tag) ?? found.settings[tag] ?? [UInt8](repeating: 0, count: fixed))
    case .pointer:
        var value: UInt
        if tag == ControlDataTag.cfString || tag == EditTextTag.passwordCFString {
            // A new string the caller releases.
            value = UInt(bitPattern: createString(MacRoman.decode(found.characters(for: tag))))
        } else if tag == ComboBoxTag.list {
            // A new array the caller releases.
            value = UInt(bitPattern: createArray(found.control.comboBoxList.items))
        } else if found.control.kind == .imageView {
            // The view keeps its reference; HIImageViewCopyImage gives one.
            value = found.image
        } else if found.isPopupButton {
            value = found.popupMenu
        } else {
            value = found.pane.callback(for: tag) ?? 0
        }
        return .success(withUnsafeBytes(of: &value) { Array($0) })
    }
}

@c(GetControlData)
public func getControlData(_ control: OpaquePointer?, _ part: Int16, _ tag: UInt32, _ size: Int,
                           _ buffer: UnsafeMutableRawPointer?, _ actualSize: UnsafeMutablePointer<Int>?) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    if let custom = found.custom {
        let answer = accessData(of: custom, setting: false, part: part, tag: tag, size: size, buffer)
        if answer.status == Int16(noError) { actualSize?.pointee = answer.size }
        return answer.status
    }
    guard found.canRead(tag) else { return Int16(ControlDataTag.notSupported) }
    if ControlDataTag.shape(of: tag, for: found.control.kind) == .pointer, size != MemoryLayout<UInt>.size {
        return Int16(ControlDataTag.sizeMismatch)
    }
    if case .fixed(let fixed) = ControlDataTag.shape(of: tag, for: found.control.kind), size != fixed {
        return Int16(ControlDataTag.sizeMismatch)
    }
    switch data(of: found, tag) {
    case .failure(let error):
        return Int16(error.status)
    case .success(let bytes):
        let count = min(bytes.count, max(size, 0))
        if let buffer, count > 0 { bytes.withUnsafeBytes { buffer.copyMemory(from: $0.baseAddress!, byteCount: count) } }
        actualSize?.pointee = bytes.count
        return Int16(noError)
    }
}

@c(GetControlDataSize)
public func getControlDataSize(_ control: OpaquePointer?, _ part: Int16, _ tag: UInt32,
                               _ output: UnsafeMutablePointer<Int>?) -> Int16 {
    guard let found = model(control) else { return Int16(ControlStatus.unknownControl) }
    if let custom = found.custom {
        // A definition asked with no buffer sets the size only.
        let answer = accessData(of: custom, setting: false, part: part, tag: tag, size: 0, nil)
        if answer.status == Int16(noError) { output?.pointee = answer.size }
        return answer.status
    }
    switch ControlDataTag.shape(of: tag, for: found.control.kind) {
    case .unsupported: return Int16(ControlDataTag.notSupported)
    case .bytes: output?.pointee = found.control.text.count
    case .fixed(let fixed): output?.pointee = fixed
    case .pointer: output?.pointee = MemoryLayout<UInt>.size
    }
    return Int16(noError)
}
#endif
