// The debugging calls of 32-bit programs: descriptions of windows, window
// groups, controls, dialogs and event queues, and the tracing of events.
// HIToolboxPrivate's DebugListing words them from plain facts gathered
// here. The two the headers say print to standard output do; the others
// go to standard error with the event descriptions.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteControls
import GraphiteDialogs
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private func printError(_ text: String) { FileHandle.standardError.write(Data(text.utf8)) }
private func printOutput(_ text: String) { FileHandle.standardOutput.write(Data(text.utf8)) }

private func facts(_ model: WindowModel) -> DebugListing.WindowFacts {
    let window = model.window
    return DebugListing.WindowFacts(address: model.address, title: window.title.description,
                                    windowClass: window.windowClass.rawValue, attributes: window.attributes.rawValue,
                                    bounds: window.structureBounds, isVisible: window.isVisible, isActive: window.isActive)
}

private func facts(_ group: WindowGroup) -> DebugListing.GroupFacts {
    let list = WindowGroupList.shared
    let windows = list.windows(in: group, from: WindowList.shared.ordered, recurse: false, visibleOnly: false)
    return DebugListing.GroupFacts(address: group.address, name: string(UnsafeRawPointer(bitPattern: group.name)),
                                   level: group.level, attributes: group.attributes, windows: windows.map { facts($0) },
                                   groups: group.children.map { facts($0) })
}

private func facts(_ model: ControlModel) -> DebugListing.ControlFacts {
    let control = model.control
    let embedded = control.subControls.compactMap { ControlRegistry.shared.model(of: $0) }
    return DebugListing.ControlFacts(address: model.address, kind: model.kindCode, title: control.title.description,
                                     bounds: control.bounds, value: control.value, minimum: control.minimum,
                                     maximum: control.maximum, isVisible: control.isVisible, isActive: control.isActive,
                                     embedded: embedded.map { facts($0) })
}

// MARK: Windows

/// DebugPrintWindow: one line for a window on standard error.
@c(DebugPrintWindow)
public func debugPrintWindow(_ window: OpaquePointer?) {
    guard let model = windowModel(window) else { return printError("DebugPrintWindow: not a window\n") }
    printError(DebugListing.text(window: facts(model)))
}

/// DebugPrintWindowList: every window, front to back, on standard output.
@c(DebugPrintWindowList)
public func debugPrintWindowList() {
    printOutput(DebugListing.text(windowList: WindowList.shared.ordered.map { facts($0) }))
}

/// DebugPrintWindowGroup: a group, its windows and the groups in it, on
/// standard output.
@c(DebugPrintWindowGroup)
public func debugPrintWindowGroup(_ group: OpaquePointer?) {
    guard let group, let found = WindowGroupList.shared.group(at: UInt(bitPattern: UnsafeRawPointer(group))) else {
        return printOutput("DebugPrintWindowGroup: not a window group\n")
    }
    printOutput(DebugListing.text(group: facts(found)))
}

/// DebugPrintAllWindowGroups: the root group and all under it.
@c(DebugPrintAllWindowGroups)
public func debugPrintAllWindowGroups() {
    printOutput(DebugListing.text(group: facts(WindowGroupList.shared.root)))
}

/// DebugFlashWindowVisRgn: nothing is flashed here; a window that isn't
/// one is all it tells of.
@c(DebugFlashWindowVisRgn)
public func debugFlashWindowVisibleRegion(_ window: OpaquePointer?) {
    if windowModel(window) == nil { printError("DebugFlashWindowVisRgn: not a window\n") }
}

/// DebugFlashWindowUpdateRgn: nothing is flashed here either.
@c(DebugFlashWindowUpdateRgn)
public func debugFlashWindowUpdateRegion(_ window: OpaquePointer?) {
    if windowModel(window) == nil { printError("DebugFlashWindowUpdateRgn: not a window\n") }
}

// MARK: Controls and dialogs

/// DebugPrintControl: one line for a control on standard error.
@c(DebugPrintControl)
public func debugPrintControl(_ control: OpaquePointer?) {
    guard let model = controlModel(control) else { return printError("DebugPrintControl: not a control\n") }
    printError(DebugListing.text(control: facts(model), embedded: false))
}

/// DebugPrintControlHierarchy: a window's root control and every control
/// embedded under it, each a step further in.
@c(DebugPrintControlHierarchy)
public func debugPrintControlHierarchy(_ window: OpaquePointer?) {
    guard let owner = windowModel(window) else { return printError("DebugPrintControlHierarchy: not a window\n") }
    guard let root = ControlRegistry.shared.root(of: owner.address) else {
        return printError("DebugPrintControlHierarchy: the window has no root control\n")
    }
    printError(DebugListing.text(control: facts(root), embedded: true))
}

/// DumpControlHierarchy: the same description in a file, whose text it
/// replaces. Its format was never documented, so this one is our own.
@c(DumpControlHierarchy)
public func dumpControlHierarchy(_ window: OpaquePointer?, _ file: UnsafePointer<FSSpec>?) -> Int16 {
    guard let file else { return -50 }                                  // paramErr
    guard let owner = windowModel(window) else { return -5600 }         // errInvalidWindowPtr
    guard let root = ControlRegistry.shared.root(of: owner.address) else { return -30586 }  // errNoRootControl
    let text = Array(DebugListing.text(control: facts(root), embedded: true).utf8)
    let made = FSpCreate(file, 0x7474_7874, 0x5445_5854, 0)             // 'ttxt', 'TEXT'
    guard made == 0 || made == -48 else { return made }                 // dupFNErr: it is there
    var reference: Int16 = 0
    let opened = FSpOpenDF(file, 3, &reference)
    guard opened == 0 else { return opened }
    var count = text.count
    var status = FSWrite(reference, &count, text)
    if status == 0 { status = SetEOF(reference, count) }
    let closed = FSClose(reference)
    return status == 0 ? closed : status
}

/// DebugPrintDialogInfo: a dialog's window, its default, cancel and
/// focused items, and each item's type and box.
@c(DebugPrintDialogInfo)
public func debugPrintDialogInfo(_ dialog: OpaquePointer?) {
    guard let found = dialogModel(dialog), let owner = windowModel(dialog) else {
        return printError("DebugPrintDialogInfo: not a dialog\n")
    }
    let items = found.dialog.itemList.items.enumerated().map { index, item in
        DebugListing.ItemFacts(number: index + 1, type: item.typeByte, bounds: item.bounds, text: item.text.description)
    }
    printError(DebugListing.text(dialog: DebugListing.DialogFacts(
        window: facts(owner), defaultItem: found.dialog.defaultItem, cancelItem: found.dialog.cancelItem,
        focusItem: found.dialog.keyboardFocus ?? 0, items: items)))
}

// MARK: Events

/// DebugPrintEventQueue: a queue's events on standard error.
@c(DebugPrintEventQueue)
public func debugPrintEventQueue(_ queue: OpaquePointer?) {
    guard let found = loop(queue) else { return printError("DebugPrintEventQueue: not an event queue\n") }
    printError(EventDescription.text(queue: found.events))
}

/// DebugSetEventTraceEnabled: turns the tracing of marked events on or
/// off. A traced event is described on standard error as the event
/// dispatcher gets it.
@c(DebugSetEventTraceEnabled)
public func debugSetEventTraceEnabled(_ enabled: UInt8) {
    EventTrace.shared.isEnabled = enabled != 0
}

/// DebugTraceEvent: marks or unmarks a class and kind of event.
@c(DebugTraceEvent)
public func debugTraceEvent(_ eventClass: UInt32, _ kind: UInt32, _ trace: UInt8) {
    EventTrace.shared.setTraced(trace != 0, eventClass: eventClass, kind: kind)
}

/// DebugTraceEventByName: keeps or drops a name. Names aren't matched to
/// events here, so one is listed and traces nothing.
@c(DebugTraceEventByName)
public func debugTraceEventByName(_ name: UnsafePointer<CChar>?, _ trace: UInt8) {
    guard let name else { return }
    EventTrace.shared.setTraced(trace != 0, name: String(cString: name))
}

/// DebugPrintTracedEvents: whether tracing is on and what is marked.
@c(DebugPrintTracedEvents)
public func debugPrintTracedEvents() {
    printError(EventTrace.shared.text)
}

/// The dispatcher's part: describes an event that is traced.
func traceDispatched(_ reference: EventReference) {
    let type = reference.event.type
    guard EventTrace.shared.traces(eventClass: type.eventClass.rawValue, kind: type.kind) else { return }
    printError(EventDescription.text(reference.event, retainCount: reference.retainCount))
}
#endif
