#if os(macOS)
import Foundation
import AppKitPrivate

/// The window a modal session runs for.
private final class ModalSessionToken {
    let window: NSWindow
    init(window: NSWindow) { self.window = window }
}

@objc(NSApplicationMore) @implementation
extension NSApplication {
    @objc(yieldActivationToApplication:) func yieldActivation(to application: NSRunningApplication) {}

    @objc(beginModalSessionForWindow:) func beginModalSession(for window: NSWindow) -> NSApplication.ModalSession {
        settings.modal.begin(windowID: ObjectIdentifier(window))
        settings.modalWindow = window
        window.makeKeyAndOrderFront(nil)
        return OpaquePointer(Unmanaged.passRetained(ModalSessionToken(window: window)).toOpaque())
    }

    @objc(runModalSession:) func runModalSession(_ session: NSApplication.ModalSession) -> NSApplication.ModalResponse {
        let token = Unmanaged<ModalSessionToken>.fromOpaque(UnsafeRawPointer(session)).takeUnretainedValue()
        let id = ObjectIdentifier(token.window)
        while settings.modal.isRunning(id),
              let event = nextEvent(matching: .any, until: .distantPast, inMode: RunLoop.Mode("NSModalPanelRunLoopMode"), dequeue: true) {
            if event !== settings.wakeEvent { sendEvent(event) }
        }
        if settings.modal.isRunning(id) { return NSApplication.ModalResponse(rawValue: ModalLoop.continueCode) }
        settings.wakeEvent = nil
        return NSApplication.ModalResponse(rawValue: settings.modal.response)
    }

    @objc(endModalSession:) func endModalSession(_ session: NSApplication.ModalSession) {
        let token = Unmanaged<ModalSessionToken>.fromOpaque(UnsafeRawPointer(session)).takeRetainedValue()
        if settings.modal.isRunning(ObjectIdentifier(token.window)) { settings.modal.stop(code: ModalLoop.abortCode) }
        if settings.modalWindow === token.window { settings.modalWindow = nil }
    }

    @objc(reportException:) func reportException(_ exception: NSException) {
        if let reason = exception.reason { NSLog("%@: %@", exception.name.rawValue, reason) } else { NSLog("%@", exception.name.rawValue) }
    }

    @objc(replyToOpenOrPrint:) func reply(toOpenOrPrint reply: NSApplication.DelegateReply) {}

    @objc(changeWindowsItem:title:filename:) func changeWindowsItem(_ win: NSWindow, title string: String, filename isFilename: Bool) {
        guard let menu = windowsMenu else { return }
        let shown = isFilename ? (string as NSString).lastPathComponent : string
        for item in menu.items where item.target as AnyObject? === win { item.title = shown }
    }

    @objc(registerServicesMenuSendTypes:returnTypes:)
    func registerServicesMenuSendTypes(_ sendTypes: [NSPasteboard.PasteboardType], returnTypes: [NSPasteboard.PasteboardType]) {}

    @objc(orderFrontStandardAboutPanel:) func orderFrontStandardAboutPanel(_ sender: Any?) {}
    @objc(orderFrontStandardAboutPanelWithOptions:) func orderFrontStandardAboutPanel(options optionsDictionary: [NSApplication.AboutPanelOptionKey: Any]) {}

    @objc func registerForRemoteNotifications() {}
    @objc func unregisterForRemoteNotifications() {}
    @objc(registeredForRemoteNotifications) var isRegisteredForRemoteNotifications: Bool { @objc(isRegisteredForRemoteNotifications) get { false } }
    @objc(registerForRemoteNotificationTypes:) func registerForRemoteNotifications(matching types: NSApplication.RemoteNotificationType) {}
    @objc var enabledRemoteNotificationTypes: NSApplication.RemoteNotificationType { [] }

    @objc(beginSheet:modalForWindow:modalDelegate:didEndSelector:contextInfo:)
    func beginSheet(_ sheet: NSWindow, modalFor docWindow: NSWindow, modalDelegate: Any?, didEnd didEndSelector: Selector?, contextInfo: UnsafeMutableRawPointer!) {
        let delegate = modalDelegate as AnyObject?
        docWindow.beginSheet(sheet) { code in
            guard let delegate, let didEndSelector, delegate.responds(to: didEndSelector) else { return }
            typealias DidEnd = @convention(c) (AnyObject, Selector, NSWindow, Int, UnsafeMutableRawPointer?) -> Void
            guard let method = (delegate as? NSObject)?.method(for: didEndSelector) else { return }
            unsafeBitCast(method, to: DidEnd.self)(delegate, didEndSelector, sheet, code.rawValue, contextInfo)
        }
    }

    @objc(endSheet:) func endSheet(_ sheet: NSWindow) { sheet.sheetParent?.endSheet(sheet) }
    @objc(endSheet:returnCode:) func endSheet(_ sheet: NSWindow, returnCode: Int) {
        sheet.sheetParent?.endSheet(sheet, returnCode: NSApplication.ModalResponse(rawValue: returnCode))
    }

    @objc var context: NSGraphicsContext? { nil }

    @objc(automaticCustomizeTouchBarMenuItemEnabled) var isAutomaticCustomizeTouchBarMenuItemEnabled: Bool {
        @objc(isAutomaticCustomizeTouchBarMenuItemEnabled) get { false }
        set {}
    }

    @objc(orderFrontColorPanel:) func orderFrontColorPanel(_ sender: Any?) { NSColorPanel.shared.orderFront(sender) }

    @objc var orderedDocuments: [NSDocument] { NSDocumentController.shared.documents.reversed() }

    @objc(registerUserInterfaceItemSearchHandler:) func registerUserInterfaceItemSearchHandler(_ handler: any NSUserInterfaceItemSearching) {}
    @objc(unregisterUserInterfaceItemSearchHandler:) func unregisterUserInterfaceItemSearchHandler(_ handler: any NSUserInterfaceItemSearching) {}
}
#endif
