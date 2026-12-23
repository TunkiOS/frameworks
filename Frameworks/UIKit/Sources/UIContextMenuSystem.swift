import Foundation

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UIContextMenuSystem {
    /// The context menu system.
    ///
    /// QUIRK: the same object as `UIMenuSystem.context`; observed on Mac
    /// Catalyst 27.0, pinned by `testMainMenuSystem`.
    @objc(sharedSystem) class var shared: UIContextMenuSystem { UIMenuSystem.context as! UIContextMenuSystem }
}
