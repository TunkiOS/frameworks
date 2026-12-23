import Foundation

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UITabAccessory {
    /// The view shown.
    @objc let contentView: UIView

    /// An accessory that shows a view.
    @objc(initWithContentView:) init(contentView: UIView) {
        self.contentView = contentView
        super.init()
    }
}
