import Foundation
import ObjectiveC

// The block a button gives its pointer style from.

@objc(UIButtonPointerStyle) @implementation
extension UIButton {
    /// The block, kept with the button; nil until set.
    @objc(pointerStyleProvider) var __pointerStyleProvider: UIButtonPointerStyleProvider? {
        get { objc_getAssociatedObject(self, &ButtonPointerStyle.key) as? UIButtonPointerStyleProvider }
        set { objc_setAssociatedObject(self, &ButtonPointerStyle.key, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}

enum ButtonPointerStyle {
    nonisolated(unsafe) static var key: UInt8 = 0
}
