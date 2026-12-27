// The standard Window menu of 32-bit programs, off Apple platforms: made for
// the program, kept up to date as it is shown or searched, and its commands
// carried out by the standard application handler. HIToolboxPrivate's
// WindowMenu has the items and the order of the windows.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteEvents
import GraphiteMenus
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

/// CopyServicesMenuCommandKeys: no keys, as there is no Services menu.
@c(CopyServicesMenuCommandKeys)
public func copyServicesMenuCommandKeys(_ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let output else { return -50 }
    output.pointee = createArray([])
    return 0
}

/// CreateStandardWindowMenu: kWindowMenuIncludeRotate is the one option.
@c(CreateStandardWindowMenu)
public func createStandardWindowMenu(_ options: UInt32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    let status = createNewMenu(0, 0, output)
    guard status == noError, let made = menuModel(output.pointee) else { return status }
    made.menu.title = "Window"
    made.fillAsWindowMenu(includesRotate: options & 1 != 0)
    updateWindowMenus()
    return noError
}

/// Lists the windows there are now in every standard Window menu.
func updateWindowMenus() {
    let menus = MenuList.shared.windowMenus
    guard !menus.isEmpty else { return }
    let windows = WindowList.shared, active = windows.activeNonFloatingWindow
    let entries = windows.menuEntries { model in
        guard let title = string(UnsafeRawPointer(bitPattern: model.alternateTitle)) else { return nil }
        let bytes = title.flatMap { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }
        return PascalString(bytes: bytes.prefix(PascalString.maximumLength))
    }
    let canZoom = active.map { !$0.window.attributes.isDisjoint(with: [.horizontalZoom, .verticalZoom]) } ?? false
    for menu in menus { menu.update(windows: entries, canMinimize: active?.isCollapsable ?? false, canZoom: canZoom) }
}

private func send(_ type: GraphiteEvents.EventType, to model: WindowModel) {
    var event = CarbonEvent(type: type, time: currentEventTime())
    event.setParameter("----", type: "wind", bytes: withUnsafeBytes(of: model.address) { Array($0) })
    _ = HIObjectInstance.at(model.address)?.target.sendThroughChain(EventReference(event))
}

/// The window an item of the Window menu stands for, from the command it
/// sent: the menu and the item's number are in the command's record.
private func selectedWindow(_ event: CarbonEvent) -> WindowModel? {
    let pointer = MemoryLayout<UInt>.size
    guard let bytes = event.parameter("----")?.bytes, bytes.count >= 10 + pointer else { return nil }
    let (attributes, menu, item) = bytes.withUnsafeBytes {
        ($0.loadUnaligned(as: UInt32.self), $0.loadUnaligned(fromByteOffset: 8, as: UInt.self),
         $0.loadUnaligned(fromByteOffset: 8 + pointer, as: UInt16.self))
    }
    guard attributes & 1 != 0, let address = MenuList.shared.model(at: menu)?.listedWindow(of: Int(item)) else { return nil }
    return WindowList.shared.model(at: address)
}

/// What the standard application handler does with a command about windows
/// that nothing else took. False for any other command, or with no window
/// to do it to.
func performWindowCommand(_ event: CarbonEvent) -> Bool {
    guard let command = CommandEvent.commandID(of: event).flatMap(WindowCommand.init(rawValue:)) else { return false }
    let windows = WindowList.shared
    switch command {
    case .minimize:
        guard let active = windows.activeNonFloatingWindow, active.isCollapsable else { return false }
        send(WindowClick.collapse, to: active)
    case .minimizeAll:
        for model in windows.ordered where model.window.isVisible && model.isCollapsable && !model.isCollapsed {
            send(WindowClick.collapse, to: model)
        }
    case .zoom:
        guard let active = windows.activeNonFloatingWindow else { return false }
        send(WindowClick.zoom, to: active)
    case .arrangeInFront:
        // From the back, so that the active window ends in front of the stack.
        for model in windows.ordered.reversed() where model.window.windowClass == .document && model.window.isVisible && !model.isCollapsed {
            _ = repositionWindow(windowPointer(model), nil, 4) // kWindowCascadeOnMainScreen
        }
    case .bringAllToFront:
        // No other application's windows are in this list to come before.
        break
    case .rotateForward, .rotateBackward:
        return windows.rotate(forward: command == .rotateForward) != nil
    case .select:
        guard let chosen = selectedWindow(event) else { return false }
        if chosen.isCollapsed { send(WindowClick.expand, to: chosen) }
        chosen.window.select()
    }
    return true
}
#endif
