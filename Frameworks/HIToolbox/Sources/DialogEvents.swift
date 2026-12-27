// The Dialog Manager's event handling, for the 32-bit HIToolbox off Apple
// platforms: ModalDialog's loop over the original Event Manager,
// DialogSelect's handling of one event, and the alerts that run over
// them. GraphiteDialogs edits the text items and keeps the standard
// filter's rules (Return and Enter, Escape and Command-period);
// HIToolboxPrivate counts the alert stages.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteDialogs
import GraphiteEvents
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int16 = 0
private let parameterError: Int16 = -50
/// FindWindow's part for a window's content.
private let inContent: Int16 = 3
/// kWindowAlertPositionOnMainScreen.
private let alertPosition: UInt32 = 7
/// dBoxProc, the modal dialog frame alerts have.
private let alertProcID: Int16 = 1

private func address(_ window: OpaquePointer?) -> UInt { UInt(bitPattern: window.map { UnsafeRawPointer($0) }) }

private func key(of event: EventRecord) -> DialogEvent? {
    guard event.what == ClassicEventKind.keyDown || event.what == ClassicEventKind.autoKey else { return nil }
    return .key(characters: PascalString(bytes: [UInt8(truncatingIfNeeded: event.message)]),
                modifiers: Int16(bitPattern: event.modifiers))
}

/// The window an event is for: the one its message names for an update or
/// an activation, else the front one.
private func window(of event: EventRecord) -> OpaquePointer? {
    switch event.what {
    case ClassicEventKind.update, ClassicEventKind.activate: return OpaquePointer(bitPattern: UInt(event.message))
    default: return frontWindow()
    }
}

/// Runs with a dialog's port current, putting the program's back after.
private func inPort<T>(of found: DialogModel, _ body: () -> T) -> T {
    var previous: GrafPtr?
    GetPort(&previous)
    setPortDialogPort(OpaquePointer(bitPattern: found.window))
    defer { if let previous { SetPort(previous) } }
    return body()
}

/// The standard filter: Return or Enter choose the default item, Escape
/// or Command-period the cancel item, when that item is enabled.
private func standardFilter(_ found: DialogModel, _ event: EventRecord, _ itemHit: inout Int16) -> Bool {
    guard let key = key(of: event) else { return false }
    var hit = 0
    guard StandardDialogFilter().filter(found.dialog, key, &hit) else { return false }
    itemHit = Int16(clamping: hit)
    return true
}

/// DialogSelect's handling of an event for a dialog: true, with the item,
/// for a click in an enabled item or a key typed into an enabled text
/// item.
private func select(_ found: DialogModel, _ event: EventRecord, _ itemHit: inout Int16) -> Bool {
    let window = OpaquePointer(bitPattern: found.window)
    let dialog = found.dialog
    switch event.what {
    case ClassicEventKind.update:
        beginUpdate(window)
        inPort(of: found) { drawDialog(window) }
        endUpdate(window)
        return false
    case ClassicEventKind.activate:
        _ = dialog.handle(.activate(event.modifiers & ClassicEventConversion.activeFlag != 0))
        inPort(of: found) { drawDialog(window) }
        return false
    case ClassicEventKind.keyDown, ClassicEventKind.autoKey:
        guard let key = key(of: event), let focus = dialog.keyboardFocus else { return false }
        _ = dialog.handle(key)
        // Tab may have moved the focus on.
        inPort(of: found) {
            drawDialogItem(found, focus)
            if let moved = dialog.keyboardFocus, moved != focus { drawDialogItem(found, moved) }
        }
        guard dialog.item(focus)?.isEnabled == true else { return false }
        itemHit = Int16(clamping: focus)
        return true
    case ClassicEventKind.mouseDown:
        var part: OpaquePointer?
        guard findWindow(event.`where`, &part) == inContent, address(part) == found.window,
              let owner = windowModel(window) else { return false }
        let origin = owner.window.uncollapsedContentBounds
        let local = GraphiteCore.Point(v: event.`where`.v &- origin.top, h: event.`where`.h &- origin.left)
        let index = found.findItem(at: local)
        guard index >= 0, let item = dialog.item(Int(index) + 1) else { return false }
        let number = Int(index) + 1
        if let control = found.controls[number] {
            // The control's own action procedure, if it has one.
            let tracked = inPort(of: found) {
                trackControl(OpaquePointer(bitPattern: control), HIToolboxHeaders.Point(v: local.v, h: local.h),
                             UnsafeRawPointer(bitPattern: UInt.max))
            }
            guard tracked != 0, item.isEnabled else { return false }
        } else if item.kind == .editText {
            let previous = dialog.keyboardFocus
            dialog.focusTextItem(number)
            inPort(of: found) {
                if let previous, previous != number { drawDialogItem(found, previous) }
                drawDialogItem(found, number)
            }
        }
        guard item.isEnabled else { return false }
        itemHit = Int16(clamping: number)
        return true
    default:
        return false
    }
}

/// IsDialogEvent: whether an event, a null one too, is for a dialog: the
/// one an update or activation names, else the front window.
@c(IsDialogEvent)
public func isDialogEvent(_ event: UnsafePointer<EventRecord>?) -> UInt8 {
    guard let event else { return 0 }
    return dialogModel(window(of: event.pointee)) == nil ? 0 : 1
}

/// DialogSelect: handles an event for the dialog it is for, which it
/// gives back; true, with the item, as `select` answers.
@c(DialogSelect)
public func dialogSelect(_ event: UnsafePointer<EventRecord>?, _ dialog: UnsafeMutablePointer<OpaquePointer?>?,
                         _ itemHit: UnsafeMutablePointer<Int16>?) -> UInt8 {
    guard let event, let target = window(of: event.pointee), let found = dialogModel(target) else { return 0 }
    dialog?.pointee = target
    var hit: Int16 = 0
    guard select(found, event.pointee, &hit) else { return 0 }
    itemHit?.pointee = hit
    return 1
}

// MARK: The modal loop

/// The front-most dialog, which ModalDialog runs.
private func frontDialog() -> DialogModel? {
    WindowList.shared.ordered.lazy.compactMap { DialogRegistry.shared.model(ofWindow: $0.address) }.first
}

/// ModalDialog's loop for a dialog: the filter sees each event first, the
/// standard one for none; then DialogSelect's handling, until one of them
/// names an item. A click outside the dialog is ignored. 0 if the dialog
/// goes while it runs.
private func runModal(_ found: DialogModel, filter: ModalFilterUPP?) -> Int16 {
    let dialogWindow = OpaquePointer(bitPattern: found.window)
    if windowModel(dialogWindow)?.window.isVisible == false {
        showWindow(dialogWindow)
        selectWindow(dialogWindow)
        inPort(of: found) { drawDialog(dialogWindow) }
    }
    var event = EventRecord()
    while DialogRegistry.shared.model(ofWindow: found.window) === found {
        _ = waitNextEvent(found.eventMask, &event, 6, nil)
        var hit: Int16 = 0
        // SetDialogTimeout: any event starts the countdown again, and a
        // null event after it is over chooses the item.
        if var timeout = found.timeout {
            let now = ClassicEventSource.ticks
            if event.what != ClassicEventKind.null {
                timeout.restart(at: now)
                found.timeout = timeout
            } else if timeout.hasElapsed(at: now) {
                timeout.restart(at: now)
                found.timeout = timeout
                return timeout.item
            }
        }
        if let filter {
            if filter(dialogWindow, &event, &hit) { return hit }
            guard DialogRegistry.shared.model(ofWindow: found.window) === found else { return 0 }
        } else if standardFilter(found, event, &hit) {
            return hit
        }
        if event.what == ClassicEventKind.mouseDown {
            var part: OpaquePointer?
            guard findWindow(event.`where`, &part) == inContent, address(part) == found.window else { continue }
        }
        // Updates for other windows are the filter's.
        guard window(of: event) == dialogWindow || event.what != ClassicEventKind.update else { continue }
        if select(found, event, &hit) { return hit }
    }
    return 0
}

@c(ModalDialog)
public func modalDialog(_ filter: ModalFilterUPP?, _ itemHit: UnsafeMutablePointer<Int16>?) {
    itemHit?.pointee = 0
    guard let found = frontDialog() else { return }
    itemHit?.pointee = runModal(found, filter: filter)
}

/// StdFilterProc: the standard filter, for a program's filter to call.
@c(StdFilterProc)
public func stdFilterProc(_ dialog: OpaquePointer?, _ event: UnsafeMutablePointer<EventRecord>?,
                          _ itemHit: UnsafeMutablePointer<Int16>?) -> UInt8 {
    guard let found = dialogModel(dialog), let event else { return 0 }
    var hit: Int16 = 0
    guard standardFilter(found, event.pointee, &hit) else { return 0 }
    itemHit?.pointee = hit
    return 1
}

/// GetStdFilterProc: StdFilterProc itself.
@c(GetStdFilterProc)
public func getStdFilterProc(_ output: UnsafeMutablePointer<ModalFilterUPP?>?) -> Int16 {
    guard let output else { return parameterError }
    let standard: @convention(c) (OpaquePointer?, UnsafeMutablePointer<EventRecord>?, UnsafeMutablePointer<Int16>?)
        -> UInt8 = stdFilterProc
    output.pointee = unsafeBitCast(standard, to: ModalFilterUPP.self)
    return noError
}

// MARK: Alerts

/// An alert's dialog, run modally and disposed of: placed as alerts are
/// on the main screen, with its default and cancel items.
private func runAlert(bounds: GraphiteCore.Rect, items: [DialogItem], defaultItem: Int, cancelItem: Int,
                      filter: ModalFilterUPP?) -> Int16? {
    var frame = HIToolboxHeaders.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right)
    guard let alert = makeDialog(bounds: &frame, title: nil, visible: true, procID: alertProcID,
                                 behind: OpaquePointer(bitPattern: UInt.max), goAway: false, reference: 0, list: items,
                                 prepare: { _ = repositionWindow($0, nil, alertPosition) }),
          let found = dialogModel(alert) else { return nil }
    defer { disposeDialog(alert) }
    found.dialog.defaultItem = defaultItem
    found.dialog.cancelItem = cancelItem
    return runModal(found, filter: filter)
}

/// Alert and its kin: the 'ALRT' of an ID at its next stage, and the item
/// chosen; -1 when the stage draws nothing or the resources are missing.
/// No sound plays here, and the kinds draw no icon of their own.
private func alert(_ id: Int16, _ filter: ModalFilterUPP?) -> Int16 {
    guard let resource = HIToolboxHeaders.GetResource(0x414C_5254, id),
          let template = try? AlertResource(bytes: handleBytes(resource)),
          let list = HIToolboxHeaders.GetResource(0x4449_544C, template.itemListID),
          let items = try? DialogItemList(bytes: handleBytes(list)) else { return -1 }
    let stage = AlertStages.shared.advance(id: id, resource: template)
    guard stage.isDrawn else { return -1 }
    return runAlert(bounds: template.bounds, items: items.items, defaultItem: stage.defaultItem, cancelItem: 0,
                    filter: filter) ?? -1
}

@c(Alert)
public func alertWithID(_ id: Int16, _ filter: ModalFilterUPP?) -> Int16 { alert(id, filter) }

@c(StopAlert)
public func stopAlert(_ id: Int16, _ filter: ModalFilterUPP?) -> Int16 { alert(id, filter) }

@c(NoteAlert)
public func noteAlert(_ id: Int16, _ filter: ModalFilterUPP?) -> Int16 { alert(id, filter) }

@c(CautionAlert)
public func cautionAlert(_ id: Int16, _ filter: ModalFilterUPP?) -> Int16 { alert(id, filter) }

@c(GetAlertStage)
public func getAlertStage() -> Int16 { AlertStages.shared.stage }

@c(ResetAlertStage)
public func resetAlertStage() { AlertStages.shared.reset() }

/// StandardAlert: an alert of a message and explanation, with the
/// buttons the parameters name, OK alone without them; no stages.
@c(StandardAlert)
public func standardAlert(_ type: Int16, _ error: UnsafePointer<UInt8>?, _ explanation: UnsafePointer<UInt8>?,
                          _ parameters: UnsafePointer<AlertStdAlertParamRec>?,
                          _ itemHit: UnsafeMutablePointer<Int16>?) -> Int16 {
    func text(_ pointer: UnsafePointer<UInt8>?, _ standard: PascalString) -> PascalString? {
        StandardAlertButtons.text(Int(bitPattern: UInt(bitPattern: pointer.map { UnsafeRawPointer($0) })),
                                  standard: standard) { dialogString(UnsafePointer(bitPattern: $0)) }
    }
    let given = parameters?.pointee
    let model = StandardAlert(kind: StandardAlertButtons.kind(type), message: dialogString(error),
                              explanation: dialogString(explanation),
                              defaultText: given.map { text($0.defaultText, StandardAlertButtons.okText) ?? "" }
                                  ?? StandardAlertButtons.okText,
                              cancelText: given.flatMap { text($0.cancelText, StandardAlertButtons.cancelText) },
                              otherText: given.flatMap { text($0.otherText, StandardAlertButtons.otherText) },
                              defaultItem: given.map { Int($0.defaultButton) } ?? 1,
                              cancelItem: given.map { Int($0.cancelButton) } ?? 0)
    let bounds = GraphiteCore.Rect(top: 0, left: 0, bottom: 130, right: 420)
    let layout = model.dialog(bounds: bounds)
    guard let hit = runAlert(bounds: bounds, items: layout.itemList.items, defaultItem: model.defaultItem,
                             cancelItem: model.cancelItem, filter: given?.filterProc) else { return parameterError }
    itemHit?.pointee = hit
    return noError
}

// MARK: Standard alerts in two steps

/// GetStandardAlertDefaultParams: fills a record of version one or two
/// with an alert that isn't movable, has no help button, and has the
/// standard OK button alone.
@c(GetStandardAlertDefaultParams)
public func getStandardAlertDefaultParams(_ parameters: UnsafeMutableRawPointer?, _ version: UInt32) -> Int32 {
    guard let parameters, StandardAlertParameters.size(version: version) != nil else { return Int32(parameterError) }
    let record = StandardAlertParameters(version: version).bytes()
    record.withUnsafeBytes { parameters.copyMemory(from: $0.baseAddress!, byteCount: record.count) }
    return Int32(noError)
}

private func alertText(_ pointer: UnsafeRawPointer?) -> PascalString {
    let bytes = (string(pointer) ?? "").map { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }.joined()
    return PascalString(bytes: bytes.prefix(PascalString.maximumLength))
}

/// A standard alert's dialog, made and not shown, in the window a closure
/// makes or else a classic one, and its parameters' flags. Without
/// parameters it has the OK button alone; nil for ones of no known version.
private func makeStandardAlert(_ type: Int16, _ error: UnsafeRawPointer?, _ explanation: UnsafeRawPointer?,
                               _ parameters: UnsafeRawPointer?,
                               window: (UnsafePointer<HIToolboxHeaders.Rect>) -> OpaquePointer? = { _ in nil })
    -> (found: DialogModel, reference: OpaquePointer, flags: UInt32)? {
    var given = StandardAlertParameters()
    if let parameters {
        let version = parameters.loadUnaligned(as: UInt32.self)
        guard let size = StandardAlertParameters.size(version: version),
              let read = StandardAlertParameters(bytes: Array(UnsafeRawBufferPointer(start: parameters, count: size)))
        else { return nil }
        given = read
    }
    func text(_ address: UInt, _ standard: PascalString) -> PascalString? {
        StandardAlertButtons.text(Int(bitPattern: address), standard: standard) {
            alertText(UnsafeRawPointer(bitPattern: $0))
        }
    }
    let model = StandardAlert(kind: StandardAlertButtons.kind(type), message: alertText(error),
                              explanation: alertText(explanation),
                              defaultText: text(given.defaultText, StandardAlertButtons.okText) ?? "",
                              cancelText: text(given.cancelText, StandardAlertButtons.cancelText),
                              otherText: text(given.otherText, StandardAlertButtons.otherText),
                              defaultItem: Int(given.defaultButton), cancelItem: Int(given.cancelButton))
    let bounds = GraphiteCore.Rect(top: 0, left: 0, bottom: 130, right: 420)
    let layout = model.dialog(bounds: bounds)
    var frame = HIToolboxHeaders.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right)
    guard let alert = makeDialog(bounds: &frame, title: nil, visible: false, procID: given.isMovable ? 5 : alertProcID,
                                 behind: OpaquePointer(bitPattern: UInt.max), goAway: false, reference: 0,
                                 list: layout.itemList.items, in: window(&frame),
                                 prepare: { _ = repositionWindow($0, nil, alertPosition) }),
          let found = dialogModel(alert) else { return nil }
    found.dialog.defaultItem = model.defaultItem
    found.dialog.cancelItem = model.cancelItem
    fitDialogToText(found)
    return (found, alert, given.flags)
}

/// CreateStandardAlert: a standard alert, made and not shown, for
/// RunStandardAlert.
@c(CreateStandardAlert)
public func createStandardAlert(_ type: Int16, _ error: UnsafeRawPointer?, _ explanation: UnsafeRawPointer?,
                                _ parameters: UnsafeRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return Int32(parameterError) }
    output.pointee = nil
    guard let made = makeStandardAlert(type, error, explanation, parameters) else { return Int32(parameterError) }
    made.found.standardAlertFlags = made.flags
    output.pointee = made.reference
    return Int32(noError)
}

/// RunStandardAlert: shows an alert CreateStandardAlert made, runs it
/// until a button is chosen, and disposes of it.
@c(RunStandardAlert)
public func runStandardAlert(_ alert: OpaquePointer?, _ filter: ModalFilterUPP?,
                             _ itemHit: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let found = dialogModel(alert), found.standardAlertFlags != nil else { return Int32(parameterError) }
    let hit = runModal(found, filter: filter)
    itemHit?.pointee = hit
    if dialogModel(alert) === found { disposeDialog(alert) }
    return Int32(noError)
}

// MARK: Standard sheets

/// CreateStandardSheet: a standard alert in a sheet window, for
/// ShowSheetWindow. Its buttons are commands, which close it and go on to
/// the target given.
@c(CreateStandardSheet)
public func createStandardSheet(_ type: Int16, _ error: UnsafeRawPointer?, _ explanation: UnsafeRawPointer?,
                                _ parameters: UnsafeRawPointer?, _ target: OpaquePointer?,
                                _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return Int32(parameterError) }
    output.pointee = nil
    let made = makeStandardAlert(type, error, explanation, parameters) { bounds in
        var sheet: OpaquePointer?
        // kSheetWindowClass and kWindowStandardHandlerAttribute.
        _ = createNewWindow(11, 1 << 25, bounds, &sheet)
        return sheet
    }
    guard let made else { return Int32(parameterError) }
    let notified = target.map { Unmanaged<EventDispatchTarget>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
    made.found.sheet = StandardSheet(flags: made.flags, notified: notified)
    for (item, address) in made.found.controls {
        guard let command = StandardSheet.command(ofItem: item), let button = controlModel(at: address) else { continue }
        button.control.commandID = command
    }
    output.pointee = made.reference
    return Int32(noError)
}

/// CloseStandardSheet: hides a sheet, disposes of it unless it was made to
/// be used again, and then sends its target a command, or with 0 nothing.
@c(CloseStandardSheet)
public func closeStandardSheet(_ sheet: OpaquePointer?, _ command: UInt32) -> Int32 {
    guard let settings = dialogModel(sheet)?.sheet else { return Int32(parameterError) }
    _ = hideSheetWindow(sheet)
    if !settings.isReusable { disposeDialog(sheet) }
    guard command != 0, let notified = settings.notified else { return Int32(noError) }
    var record = HICommand()
    record.commandID = command
    let bytes = withUnsafeBytes(of: record) { Array($0) }
    _ = notified.sendThroughChain(EventReference(CommandEvent.make(command: bytes, time: currentEventTime())))
    return Int32(noError)
}

/// What a standard sheet does with an event its handlers leave: a button's
/// command closes it, and Return, Enter, Escape and Command-period choose
/// the default and cancel buttons.
func respondAsSheet(_ sheet: OpaquePointer?, _ event: CarbonEvent, modifiers: UInt32) -> EventHandlingResult {
    guard let found = dialogModel(sheet), found.sheet != nil else { return .notHandled }
    if let command = CommandEvent.commandID(of: event), StandardSheet.isButton(command) {
        _ = closeStandardSheet(sheet, command)
        return .handled
    }
    guard event.type == GraphiteEvents.EventType(eventClass: "keyb", kind: 1), let character = event.parameter("kchr")?.bytes.first else { return .notHandled }
    var item = 0
    guard StandardDialogFilter().filter(found.dialog, .key(characters: PascalString(bytes: [character]),
                                                           modifiers: Int16(truncatingIfNeeded: modifiers)), &item),
          let button = found.controls[item] else { return .notHandled }
    controlWasHit(OpaquePointer(bitPattern: button), part: 10, modifiers: modifiers) // kControlButtonPart
    return .handled
}
#endif
