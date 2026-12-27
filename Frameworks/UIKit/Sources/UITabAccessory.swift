import Foundation

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UITabAccessory {
    /// The view shown.
    @objc let contentView: UIView

    /// An accessory that shows nothing; the system's has no view, though declared as never nil, and this one an empty one.
    @objc override init() {
        contentView = UIView()
        super.init()
    }

    /// An accessory that shows a view.
    @objc(initWithContentView:) init(contentView: UIView) {
        self.contentView = contentView
        super.init()
    }
}
