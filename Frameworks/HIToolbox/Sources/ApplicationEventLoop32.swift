// The application's event loop for 32-bit programs: RunApplicationEventLoop
// and the application-modal loops take events from the main queue and
// send each to the dispatcher target; windows and controls answer their
// objects' event targets.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteEvents
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

// MARK: Event targets

private func objectTarget(_ pointer: OpaquePointer?) -> OpaquePointer? {
    pointer.flatMap { HIObjectInstance.at(UInt(bitPattern: UnsafeRawPointer($0))) }.map { targetPointer($0.target) }
}

/// GetWindowEventTarget: the event target of a window's object; NULL for
/// what isn't a window.
@c(GetWindowEventTarget)
public func getWindowEventTarget(_ window: OpaquePointer?) -> OpaquePointer? {
    windowModel(window) == nil ? nil : objectTarget(window)
}

/// GetControlEventTarget: the event target of a control's object; NULL
/// for what isn't a control.
@c(GetControlEventTarget)
public func getControlEventTarget(_ control: OpaquePointer?) -> OpaquePointer? {
    controlModel(control) == nil ? nil : objectTarget(control)
}

/// GetUserFocusEventTarget: one target that stands for the user focus,
/// whichever window has it.
@c(GetUserFocusEventTarget)
public func getUserFocusEventTarget() -> OpaquePointer? { targetPointer(EventDispatchTarget.userFocus) }

// MARK: The application's loop

enum StandardApplicationHandler {
    /// Installed once, on the application target. It lets every other
    /// handler answer first, so it acts only on what they leave: a Quit
    /// command asks the application to quit, and that request, left
    /// alone too, ends the application's event loop; an About command
    /// shows the standard about box; the Window menu's commands are
    /// carried out; a mouse down in the menu bar tracks the
    /// menus. A Quit command goes first to the handler of the quit
    /// Apple event, where one is installed.
    static let install: Void = {
        let types: Set<GraphiteEvents.EventType> = [GraphiteEvents.EventType(eventClass: "cmds", kind: 1),
                                                    CommandEvent.applicationQuit, WindowClick.mouseDown]
        let key = EventHandlerKey(procedure: UInt.max, userData: UInt(CommandEvent.quit))
        _ = EventDispatchTarget.application.install(key: key, types: types) { reference, next in
            let result = next(reference)
            guard case .notHandled = result else { return result }
            if reference.event.type == CommandEvent.applicationQuit {
                quitApplicationEventLoop()
                return .handled
            }
            if reference.event.type == WindowClick.mouseDown {
                guard let location = MouseFollowing.location(of: reference.event),
                      WindowList.shared.manager.findWindow(at: location).part == .menuBar else { return result }
                chooseFromMenuBar(at: location)
                return .handled
            }
            if performWindowCommand(reference.event) { return .handled }
            if CommandEvent.commandID(of: reference.event) == 0x6162_6F75 { // kHICommandAbout
                return showAboutBox(nil) == noError ? .handled : result
            }
            guard CommandEvent.commandID(of: reference.event) == CommandEvent.quit else { return result }
            // The quit Apple event's handler, the program's or the loop's own, answers the command where there is one.
            if sendRequiredAppleEvent(quitApplicationID) { return .handled }
            let request = EventReference(CarbonEvent(type: CommandEvent.applicationQuit, time: currentEventTime()))
            return EventDispatchTarget.application.send(request)
        }
    }()
}

/// A mouse down in the menu bar: MenuSelect tracks the menus, and an item
/// chosen that has a command sends it to the user focus, from where it
/// goes on to the application. The menu's title is then unhilited.
private func chooseFromMenuBar(at location: GraphiteCore.Point) {
    let choice = menuSelect(HIToolboxHeaders.Point(v: location.v, h: location.h))
    let menuID = Int16(truncatingIfNeeded: choice >> 16), item = UInt16(truncatingIfNeeded: choice)
    guard menuID != 0 else { return }
    defer { hiliteMenu(0) }
    sendMenuCommand(getMenuHandle(menuID), item)
}

/// Sends the command of an item chosen from a menu, if it has one, to the
/// user focus, from where it goes on to the application.
func sendMenuCommand(_ menu: OpaquePointer?, _ item: UInt16) {
    var command: UInt32 = 0
    guard item != 0, let menu, getMenuItemCommandID(menu, item, &command) == 0, command != 0 else { return }
    let reference = withUnsafeBytes(of: UInt(bitPattern: UnsafeRawPointer(menu))) { Array($0) }
    let record = CommandEvent.menuRecord(commandID: command, menu: reference, item: item, size: MemoryLayout<HICommand>.size)
    _ = StandardRouting.setUp
    _ = EventDispatchTarget.userFocus.sendThroughChain(EventReference(CommandEvent.make(command: record, time: currentEventTime())))
}

/// Takes each event from the main queue and sends it to the dispatcher
/// target, until told to stop or the main loop is told to quit.
private func runMainLoop(until isDone: () -> Bool) {
    let loop = HIToolboxPrivate.EventLoop.main
    while !isDone() {
        switch loop.receive(matching: [], timeout: -1, pull: true) {
        case .event(let reference): _ = EventDispatchTarget.dispatch(reference)
        case .timedOut: continue
        case .quit: return
        }
    }
}

/// The quit Apple event's handler the loop installs where the program has
/// none: it asks the application to quit, which ends the loop if nothing
/// else answers.
private let quitAppleEventHandler: AEEventHandlerUPP = { _, _, _ in
    let request = EventReference(CarbonEvent(type: CommandEvent.applicationQuit, time: currentEventTime()))
    _ = EventDispatchTarget.application.send(request)
    return 0
}

/// RunApplicationEventLoop: installs the standard application handler,
/// and a quit Apple event handler where the program has none; sends the
/// program the open application Apple event, if it is still to be sent
/// and has a handler; then waits for events and dispatches them until
/// QuitApplicationEventLoop.
@c(RunApplicationEventLoop)
public func runApplicationEventLoop() {
    _ = StandardApplicationHandler.install
    var installed: AEEventHandlerUPP?
    var refcon: UnsafeMutableRawPointer?
    if AEGetEventHandler(0x6165_7674, quitApplicationID, &installed, &refcon, false) != 0 || installed == nil {  // kCoreEventClass
        _ = AEInstallEventHandler(0x6165_7674, quitApplicationID, quitAppleEventHandler, nil, false)
    }
    let run = ApplicationRun.shared
    run.beginRun()
    defer { run.endRun() }
    if run.takeLaunchSend() { _ = sendRequiredAppleEvent(openApplicationID) }
    runMainLoop { run.shouldQuitRun }
}

/// QuitApplicationEventLoop: ends the running RunApplicationEventLoop;
/// nothing with none running.
@c(QuitApplicationEventLoop)
public func quitApplicationEventLoop() {
    if ApplicationRun.shared.quitRun() { HIToolboxPrivate.EventLoop.main.quit() }
}

// MARK: Application-modal windows

/// BeginAppModalStateForWindow: the window becomes application-modal;
/// the caller runs the event loop.
@c(BeginAppModalStateForWindow)
public func beginAppModalStateForWindow(_ window: OpaquePointer?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    return ApplicationRun.shared.beginModalState(for: model.address) ? noError : parameterError
}

/// EndAppModalStateForWindow: the window stops being application-modal.
@c(EndAppModalStateForWindow)
public func endAppModalStateForWindow(_ window: OpaquePointer?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    return ApplicationRun.shared.endModalState(for: model.address) ? noError : parameterError
}

/// RunAppModalLoopForWindow: makes the window application-modal and
/// dispatches events until QuitAppModalLoopForWindow names it.
@c(RunAppModalLoopForWindow)
public func runAppModalLoopForWindow(_ window: OpaquePointer?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    let run = ApplicationRun.shared
    let address = model.address
    // A window made modal already stays so afterwards.
    let entered = run.beginModalState(for: address)
    run.beginModalLoop(for: address)
    runMainLoop { run.shouldQuitModalLoop(for: address) }
    run.endModalLoop(for: address)
    if entered { _ = run.endModalState(for: address) }
    return noError
}

/// QuitAppModalLoopForWindow: ends the window's running modal loop.
@c(QuitAppModalLoopForWindow)
public func quitAppModalLoopForWindow(_ window: OpaquePointer?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    guard ApplicationRun.shared.quitModalLoop(for: model.address) else { return parameterError }
    HIToolboxPrivate.EventLoop.main.quit()
    return noError
}

// MARK: The user's input

/// GetLastUserEventTime: when a mouse or keyboard event last arrived in
/// the main queue; 0 before any.
@c(GetLastUserEventTime)
public func getLastUserEventTime() -> Double { ApplicationRun.shared.lastUserEventTime }

/// IsMouseCoalescingEnabled: the setting, on at first.
@c(IsMouseCoalescingEnabled)
public func isMouseCoalescingEnabled() -> UInt8 { ApplicationRun.shared.coalescesMouse ? 1 : 0 }

/// SetMouseCoalescingEnabled: keeps the setting and answers the one
/// before.
@c(SetMouseCoalescingEnabled)
public func setMouseCoalescingEnabled(_ enabled: UInt8, _ previous: UnsafeMutablePointer<UInt8>?) -> Int32 {
    previous?.pointee = ApplicationRun.shared.coalescesMouse ? 1 : 0
    ApplicationRun.shared.coalescesMouse = enabled != 0
    return noError
}
#endif
