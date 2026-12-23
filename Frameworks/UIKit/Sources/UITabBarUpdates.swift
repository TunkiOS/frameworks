import Foundation
import CoreGraphics

nonisolated(unsafe) private var sidebarKey: UInt8 = 0

@objc(UITabBarControllerUpdates) @implementation
extension UITabBarController {
    /// The sidebar, made when first asked for.
    @available(iOS 18.0, macCatalyst 18.0, *)
    @objc var sidebar: UITabBarController.Sidebar {
        if let made = objc_getAssociatedObject(self, &sidebarKey) as? UITabBarController.Sidebar { return made }
        let made = UITabBarController.Sidebar(forCompatTabBarController: self)
        objc_setAssociatedObject(self, &sidebarKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return made
    }

    /// Runs the block at once: there are no animations to group.
    ///
    /// QUIRK: the block runs before the call returns; observed on Mac
    /// Catalyst 27.0, pinned by `testTabBarUpdates`.
    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc func performBatchUpdates(_ updates: () -> Void) { updates() }

    /// Sets the accessory; there is nothing drawn to animate.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(setBottomAccessory:animated:) func setBottomAccessory(_ bottomAccessory: UITabAccessory?, animated: Bool) {
        self.bottomAccessory = bottomAccessory
    }

    /// Sets the prominent tab's identifier; there is nothing drawn to animate.
    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc(setProminentTabIdentifier:animated:) func setProminentTabIdentifier(_ identifier: String?, animated: Bool) {
        prominentTabIdentifier = identifier
    }
}

/// QUIRK: an item in no bar on screen answers the zero rectangle; observed on
/// Mac Catalyst 27.0, pinned by `testTabBarUpdates`. Bars are not laid out on
/// screen here, so every item answers it.
@objc(UIBarItemFrames) @implementation
extension UIBarButtonItem {
    /// The zero rectangle: the item is not placed on screen.
    @objc(frameInView:) func frame(in referenceView: UIView?) -> CGRect { .zero }
}

@objc(UIBarItemFrames) @implementation
extension UITabBarItem {
    /// The zero rectangle: the item is not placed on screen.
    @objc(frameInView:) func frame(in referenceView: UIView?) -> CGRect { .zero }
}

@objc(UIBarItemFrames) @implementation
extension UITab {
    /// The zero rectangle: the tab is not placed on screen.
    @objc(frameInView:) func frame(in referenceView: UIView?) -> CGRect { .zero }
}
