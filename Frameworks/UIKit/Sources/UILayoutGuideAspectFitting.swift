import Foundation
import CoreGraphics
import ObjectiveC
import UIKitPrivate

private nonisolated(unsafe) var guideKey: UInt8 = 0

@objc(UILayoutGuideAspectFitting) @implementation
extension UIWindow {
    /// The guide, made when first asked for and placed again whenever the window or its safe area changes.
    @objc var safeAreaAspectFitLayoutGuide: UILayoutGuide & UILayoutGuideAspectFitting {
        if let made = objc_getAssociatedObject(self, &guideKey) as? AspectFitLayoutGuide { return made }
        let guide = AspectFitLayoutGuide()
        guide.identifier = "UIWindowSafeAreaAspectFitLayoutGuide"
        guide.role = .aspectFit(ratio: 1)
        addLayoutGuide(guide)
        guide.solvedFrame = guideRect(guide.role)
        objc_setAssociatedObject(self, &guideKey, guide, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return guide
    }
}

/// A guide its window places by a ratio.
final class AspectFitLayoutGuide: UILayoutGuide, UILayoutGuideAspectFitting {
    @objc var aspectRatio: CGFloat {
        get {
            guard case .aspectFit(let ratio) = role else { return 1 }
            return ratio
        }
        set {
            guard newValue > 0 else {
                NSException(name: .internalInconsistencyException, reason: "Invalid parameter not satisfying: aspectRatio > 0.0", userInfo: nil).raise()
                return
            }
            guard newValue != aspectRatio, let window = owningView else { return }
            role = .aspectFit(ratio: newValue)
            solvedFrame = window.guideRect(role)
            constraintsChanged(near: window)
        }
    }
}
