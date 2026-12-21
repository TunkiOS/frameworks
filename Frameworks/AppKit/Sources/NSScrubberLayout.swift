#if os(macOS)
import Foundation

@objc @implementation
extension NSScrubberLayout {
    private var valid = false

    /// Makes a layout, not yet worked out.
    @objc override init() { super.init() }

    /// Marks the layout to be worked out again before it is next used.
    @objc func invalidateLayout() { valid = false }
}

@objc @implementation
extension NSScrubberFlowLayout {
    private var spacing: CGFloat = 0
    private var size = NSSize(width: 50, height: 30)

    /// The gap between items; none unless set.
    @objc var itemSpacing: CGFloat {
        get { spacing }
        set {
            spacing = newValue
            invalidateLayout()
        }
    }

    /// The size of each item; 50 by 30 unless set.
    @objc var itemSize: NSSize {
        get { size }
        set {
            size = newValue
            invalidateLayout()
        }
    }
}
#endif
