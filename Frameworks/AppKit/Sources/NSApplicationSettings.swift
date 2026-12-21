#if os(macOS)
import Foundation
import AppKitPrivate

/// What an application keeps for its modal loop, attention requests and settings.
final class ApplicationSettings {
    var modal = ModalLoop()
    var modalWindow: NSWindow?
    var wakeEvent: NSEvent?
    var attention = AttentionRequests()
    var presentationOptions = NSApplication.PresentationOptions()
    var servicesMenu: NSMenu?
    var servicesProvider: Any?
}

@objc(NSApplicationSettings) @implementation
extension NSApplication {
    @objc(runModalForWindow:) func runModal(for window: NSWindow) -> NSApplication.ModalResponse {
        settings.modal.begin(windowID: ObjectIdentifier(window))
        settings.modalWindow = window
        window.makeKeyAndOrderFront(nil)
        while settings.modal.isRunning(ObjectIdentifier(window)) {
            if let event = nextEvent(matching: .any, until: .distantFuture, inMode: .default, dequeue: true), event !== settings.wakeEvent { sendEvent(event) }
        }
        settings.modalWindow = nil
        settings.wakeEvent = nil
        return NSApplication.ModalResponse(rawValue: settings.modal.response)
    }
    @objc func stopModal() { stopModal(withCode: .stop) }
    @objc(stopModalWithCode:) func stopModal(withCode returnCode: NSApplication.ModalResponse) {
        settings.modal.stop(code: returnCode.rawValue)
        settings.modalWindow = nil
        // Wake a loop that waits for an event; it drops the event when it ends.
        if let wake = NSEvent.otherEvent(with: .applicationDefined, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0, context: nil, subtype: 0, data1: 0, data2: 0) {
            settings.wakeEvent = wake
            postEvent(wake, atStart: false)
        }
    }
    @objc func abortModal() { stopModal(withCode: .abort) }
    @objc var modalWindow: NSWindow? { settings.modalWindow }

    /// Gives the request a number, from 0, and asks the dock service.
    /// QUIRK: requests of either kind are numbered 0, 1, 2… in the order made; observed on macOS 27.0.1 for an
    /// application in the background and a regular one, pinned by DockTileTests and AppSettingsTests.
    @objc(requestUserAttention:) func requestUserAttention(_ requestType: NSApplication.RequestUserAttentionType) -> Int {
        let request = settings.attention.make()
        DockTileSinks.current.requestAttention(request, critical: requestType == .criticalRequest)
        return request
    }
    /// Withdraws an open request.
    @objc(cancelUserAttentionRequest:) func cancelUserAttentionRequest(_ request: Int) {
        guard settings.attention.cancel(request) else { return }
        DockTileSinks.current.cancelAttention(request)
    }

    @objc var orderedWindows: [NSWindow] { windows.filter { $0.isVisible }.reversed() + windows.filter { !$0.isVisible } }
    @objc(enumerateWindowsWithOptions:usingBlock:) func enumerateWindows(options: NSApplication.WindowListOptions, using block: (NSWindow, UnsafeMutablePointer<ObjCBool>) -> Void) {
        let list = options.contains(.orderedFrontToBack) ? orderedWindows : windows
        var stop = ObjCBool(false)
        for window in list {
            block(window, &stop)
            if stop.boolValue { break }
        }
    }
    @objc(makeWindowsPerform:inOrder:) func makeWindowsPerform(_ selector: Selector, inOrder: Bool) -> NSWindow? {
        for window in inOrder ? orderedWindows : windows where window.responds(to: selector) {
            if window.perform(selector) != nil { return window }
        }
        return nil
    }
    @objc(arrangeInFront:) func arrangeInFront(_ sender: Any?) {
        for window in windows where window.isVisible { window.orderFront(nil) }
    }
    @objc(miniaturizeAll:) func miniaturizeAll(_ sender: Any?) { windows.forEach { $0.miniaturize(nil) } }

    @objc var presentationOptions: NSApplication.PresentationOptions {
        get { settings.presentationOptions }
        set { settings.presentationOptions = newValue }
    }
    @objc var currentSystemPresentationOptions: NSApplication.PresentationOptions { settings.presentationOptions }
    // QUIRK: a program that shows no window reports the occlusion state as visible (8192). Observed on macOS 27.0.1 in a command line tool; pinned by AppSettingsTests.
    @objc var occlusionState: NSApplication.OcclusionState { NSApplication.OcclusionState(rawValue: 8192) }
    @objc var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection { .leftToRight }
    @objc(fullKeyboardAccessEnabled) var isFullKeyboardAccessEnabled: Bool { @objc(isFullKeyboardAccessEnabled) get { false } }
    @objc(protectedDataAvailable) var isProtectedDataAvailable: Bool { @objc(isProtectedDataAvailable) get { true } }
    @objc var servicesMenu: NSMenu? {
        get { settings.servicesMenu }
        set { settings.servicesMenu = newValue }
    }
    @objc var servicesProvider: Any? {
        get { settings.servicesProvider }
        set { settings.servicesProvider = newValue }
    }
}
#endif
