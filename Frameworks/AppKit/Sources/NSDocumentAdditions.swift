#if os(macOS)
import Foundation

@objc(NSDocumentAdditions) @implementation
extension NSDocument {
    /// The document's file.
    @objc var presentedItemURL: URL? { fileURL }

    /// Never locked.
    @objc(locked) var isLocked: Bool { @objc(isLocked) get { false } }

    /// Nothing to show.
    @objc(runPageLayout:) func runPageLayout(_ sender: Any?) {}

    /// Nothing to print to.
    @objc(printDocument:) func print(_ sender: Any?) {}

    /// The document's own closing for its last window or one that closes it;
    /// yes for any other window.
    @objc(shouldCloseWindowController:delegate:shouldCloseSelector:contextInfo:)
    func shouldCloseWindowController(_ windowController: NSWindowController, delegate: Any?, shouldClose shouldCloseSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        let others = windowControllers.filter { $0 !== windowController }
        if windowController.shouldCloseDocument || others.isEmpty {
            canClose(withDelegate: delegate as Any, shouldClose: shouldCloseSelector, contextInfo: contextInfo)
        } else {
            sendDocumentCallback(delegate, shouldCloseSelector, self, true, contextInfo)
        }
    }
}
#endif
