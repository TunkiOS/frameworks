#if os(macOS)
import Foundation

// A selection manager keeps its mode, delegate and data source. Selecting
// with the mouse is done by the text views themselves here, so it has no
// gesture recognizers. Defaults were read from macOS 27.0.1 and are pinned
// by TextKit2Tests.

@objc @implementation
extension NSTextSelectionManager {
    private var mode: NSTextSelectionManager.Mode = .editable

    @objc var textSelectionMode: NSTextSelectionManager.Mode {
        get { mode }
        set { mode = newValue }
    }

    @objc weak var delegate: (any NSTextSelectionManagerDelegate)?
    @objc weak var textSelectionDataSource: (any NSTextSelectionDataSource)?
    @objc var gesturesForFailureRequirements: [NSGestureRecognizer] { [] }
}
#endif
