#if os(macOS)
import Foundation

private final class CustomTouchBarItemState {
    var view: NSView?
    var viewController: NSViewController?
    var customizationLabel = ""
}

@objc @implementation
extension NSCustomTouchBarItem {
    @nonobjc private var custom = CustomTouchBarItemState()

    /// The view set, the controller's, or an empty view made the first time.
    @objc public override var view: NSView {
        get {
            if let controller = custom.viewController { return controller.view }
            if let view = custom.view { return view }
            let made = NSView()
            custom.view = made
            return made
        }
        set {
            custom.view = newValue
            custom.viewController = nil
        }
    }

    /// The controller whose view is shown.
    @objc public override var viewController: NSViewController? {
        get { custom.viewController }
        set {
            custom.viewController = newValue
            if newValue != nil { custom.view = nil }
        }
    }

    /// The palette name; nil sets it back to empty.
    @objc public override var customizationLabel: String {
        get { custom.customizationLabel }
        set { custom.customizationLabel = newValue }
    }
}
#endif
