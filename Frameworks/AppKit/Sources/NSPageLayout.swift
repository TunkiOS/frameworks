#if os(macOS)
import Foundation

private final class PageLayoutState {
    var accessoryControllers: [NSViewController] = []
    var printInfo: NSPrintInfo?
}

@objc @implementation
extension NSPageLayout {
    @nonobjc private var state = PageLayoutState()

    /// Adds a view controller once.
    @objc(addAccessoryController:) func addAccessoryController(_ accessoryController: NSViewController) {
        if !state.accessoryControllers.contains(where: { $0 === accessoryController }) { state.accessoryControllers.append(accessoryController) }
    }

    /// Removes a view controller.
    @objc(removeAccessoryController:) func removeAccessoryController(_ accessoryController: NSViewController) {
        state.accessoryControllers.removeAll { $0 === accessoryController }
    }

    /// The view controllers, in the order they were added.
    @objc var accessoryControllers: [NSViewController] { state.accessoryControllers }

    /// Keeps the settings and answers that the panel was cancelled, as nobody can be asked here.
    @objc(beginSheetUsingPrintInfo:onWindow:completionHandler:)
    func beginSheet(using printInfo: NSPrintInfo, on parentWindow: NSWindow, completionHandler handler: ((NSPageLayout.Result) -> Void)?) {
        state.printInfo = printInfo
        handler?(.cancelled)
    }

    /// Keeps the settings and answers that the panel was cancelled.
    @objc(runModalWithPrintInfo:) func runModal(with printInfo: NSPrintInfo) -> Int {
        state.printInfo = printInfo
        return NSApplication.ModalResponse.cancel.rawValue
    }

    /// Runs the panel for the shared settings.
    @objc func runModal() -> Int { runModal(with: NSPrintInfo.shared) }

    /// The settings of the last run.
    @objc var printInfo: NSPrintInfo? { state.printInfo }
}
#endif
