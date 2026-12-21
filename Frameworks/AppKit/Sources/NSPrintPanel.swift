#if os(macOS)
import Foundation

private final class PrintPanelState {
    var accessoryControllers: [NSViewController] = []
    var options: NSPrintPanel.Options = [.showsCopies, .showsPageRange]
    var defaultButtonTitle: String?
    var helpAnchor: NSHelpManager.AnchorName?
    var jobStyleHint: NSPrintPanel.JobStyleHint?
    var printInfo: NSPrintInfo?
}

@objc @implementation
extension NSPrintPanel {
    @nonobjc private var state = PrintPanelState()

    /// Adds a view controller once.
    @objc(addAccessoryController:) func addAccessoryController(_ accessoryController: NSViewController & NSPrintPanelAccessorizing) {
        if !state.accessoryControllers.contains(where: { $0 === accessoryController }) { state.accessoryControllers.append(accessoryController) }
    }

    /// Removes a view controller.
    @objc(removeAccessoryController:) func removeAccessoryController(_ accessoryController: NSViewController & NSPrintPanelAccessorizing) {
        state.accessoryControllers.removeAll { $0 === accessoryController }
    }

    /// The view controllers, in the order they were added.
    @objc var accessoryControllers: [NSViewController] { state.accessoryControllers }

    /// What the panel shows; copies and the page range by default, as the system's.
    @objc var options: NSPrintPanel.Options {
        get { state.options }
        set { state.options = newValue }
    }

    /// Sets the default button's title.
    @objc(setDefaultButtonTitle:) func setDefaultButtonTitle(_ defaultButtonTitle: String?) { state.defaultButtonTitle = defaultButtonTitle }

    /// The default button's title, nil until one is set.
    @objc func defaultButtonTitle() -> String? { state.defaultButtonTitle }

    /// The help anchor.
    @objc var helpAnchor: NSHelpManager.AnchorName? {
        get { state.helpAnchor }
        set { state.helpAnchor = newValue }
    }

    /// The kind of job.
    @objc var jobStyleHint: NSPrintPanel.JobStyleHint? {
        get { state.jobStyleHint }
        set { state.jobStyleHint = newValue }
    }

    /// Keeps the settings and answers that the panel was cancelled, as nobody can be asked here.
    @objc(beginSheetUsingPrintInfo:onWindow:completionHandler:)
    func beginSheet(using printInfo: NSPrintInfo, on parentWindow: NSWindow, completionHandler handler: ((NSPrintPanel.Result) -> Void)?) {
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

    /// The settings of the last run, or the shared ones.
    @objc var printInfo: NSPrintInfo { state.printInfo ?? NSPrintInfo.shared }
}
#endif
