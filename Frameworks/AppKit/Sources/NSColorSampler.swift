#if os(macOS)
import Foundation

// The screen color sampler. There is no screen-wide loupe to show here, so a
// session ends at once as a cancelled one does.

@objc @implementation
extension NSColorSampler {
    /// Ends the session as cancelled: the handler is called with nil on the main thread, after the call returns.
    @objc(showSamplerWithSelectionHandler:) func show(selectionHandler: @escaping (NSColor?) -> Void) {
        DispatchQueue.main.async { selectionHandler(nil) }
    }
}
#endif
