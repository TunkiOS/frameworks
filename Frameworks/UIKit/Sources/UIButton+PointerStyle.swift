import Foundation
import ObjectiveC

// The block a button gives its pointer style from.

@objc(UIButtonPointerStyle) @implementation
extension UIButton {
    /// The block, kept with the button; nil until set. Setting one turns the button's pointer interaction on.
    ///
    /// QUIRK: setting nil leaves the interaction as it is, on or off, and turning the interaction off keeps the block;
    /// observed on Mac Catalyst 27.0 by reading both properties, pinned by runPointerEffectTests.
    @objc(pointerStyleProvider) var __pointerStyleProvider: UIButtonPointerStyleProvider? {
        get { objc_getAssociatedObject(self, &ButtonPointerStyle.key) as? UIButtonPointerStyleProvider }
        set {
            objc_setAssociatedObject(self, &ButtonPointerStyle.key, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            if newValue != nil { isPointerInteractionEnabled = true }
        }
    }
}

enum ButtonPointerStyle {
    nonisolated(unsafe) static var key: UInt8 = 0
}
