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

    /// Sets the accessory, which fades in while the content makes room for it when that is to be animated.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(setBottomAccessory:animated:) func setBottomAccessory(_ bottomAccessory: UITabAccessory?, animated: Bool) {
        showAccessory(bottomAccessory, animated: animated)
    }

    /// Sets the prominent tab's identifier. The bar draws its items at their new places at once.
    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc(setProminentTabIdentifier:animated:) func setProminentTabIdentifier(_ identifier: String?, animated: Bool) {
        prominentTabIdentifier = identifier
    }
}

extension UIBarItem {
    /// Where the bar that shows the item has it, in another view's coordinates.
    ///
    /// QUIRK: an item in no bar on screen answers the zero rectangle; observed on Mac Catalyst 27.0, pinned by
    /// `testTabBarUpdates` and runTabBarItemTests.
    @nonobjc final func frameInBar(_ referenceView: UIView?) -> CGRect {
        guard let bar = holder, bar.window != nil, !bar.isHidden, let frame = (bar as? any ItemPlacingBar)?.frame(of: self) else { return .zero }
        return bar.convert(frame, to: referenceView)
    }
}

/// A bar that knows where its items are.
protocol ItemPlacingBar: UIView {
    /// The frame of an item in the bar's coordinates, nil for one it does not show.
    func frame(of item: UIBarItem) -> CGRect?
}

@objc(UIBarItemFrames) @implementation
extension UIBarButtonItem {
    /// Where the item is in a view's coordinates, nil standing for its window's.
    @objc(frameInView:) func frame(in referenceView: UIView?) -> CGRect { frameInBar(referenceView) }
}

@objc(UIBarItemFrames) @implementation
extension UITabBarItem {
    /// Where the item is in a view's coordinates, nil standing for its window's.
    @objc(frameInView:) func frame(in referenceView: UIView?) -> CGRect { frameInBar(referenceView) }
}

@objc(UIBarItemFrames) @implementation
extension UITab {
    /// The zero rectangle, wherever the tab is.
    ///
    /// QUIRK: a tab on screen answers it too, unlike its item; observed on Mac Catalyst 27.0, pinned by
    /// runTabBarItemTests.
    @objc(frameInView:) func frame(in referenceView: UIView?) -> CGRect { .zero }
}
