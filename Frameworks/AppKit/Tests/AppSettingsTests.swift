import AppKit
import Foundation

// Application settings and the modal loop. Defaults were read back from the
// system AppKit (macOS 27.0.1).

func runAppSettingsTests() {
    let app = NSApplication.shared
    check(app.presentationOptions.rawValue == 0 && app.userInterfaceLayoutDirection == .leftToRight && !app.isFullKeyboardAccessEnabled, "default presentation")
    check(app.occlusionState.rawValue == 8192 && app.isProtectedDataAvailable && app.modalWindow == nil, "QUIRK: occlusion is visible without windows")
    let informational = app.requestUserAttention(.informationalRequest), critical = app.requestUserAttention(.criticalRequest)
    check(critical == informational + 1, "QUIRK: attention requests of either kind are numbered in order")
    app.cancelUserAttentionRequest(informational)
    app.cancelUserAttentionRequest(critical)

    let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 100, height: 100), styleMask: [.titled], backing: .buffered, defer: true)
    func run(_ end: @escaping () -> Void) -> Int {
        app._compatSetEventSource { _ in
            check(app.modalWindow === w, "the modal window is set while running")
            end()
        }
        defer { app._compatSetEventSource(nil) }
        return app.runModal(for: w).rawValue
    }
    check(run { app.stopModal(withCode: .init(7)) } == 7, "stopModal(withCode:) is the result")
    check(run { app.stopModal() } == -1000, "stopModal is the stop response")
    check(run { app.abortModal() } == -1001, "abortModal is the abort response")
    check(app.modalWindow == nil, "no modal window after the loop")
    var seen = 0
    app.enumerateWindows(options: []) { _, _ in seen += 1 }
    check(seen == app.windows.count, "every window is enumerated")
}
