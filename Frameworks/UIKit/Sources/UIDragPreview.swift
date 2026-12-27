import Foundation
import CoreGraphics

@objc @implementation
extension UIDragPreviewParameters {}

@objc @implementation
extension UIDragPreviewTarget {}

@objc @implementation
extension UIDragPreview {
    @nonobjc final let previewRecord = DragPreviewRecord()

    /// A preview of the view drawn with the parameters, which are kept as given.
    @objc(initWithView:parameters:) init(view: UIView, parameters: UIDragPreviewParameters) {
        previewRecord.view = view
        previewRecord.parameters = parameters
        super.init()
    }

    /// A preview of the view with default parameters.
    @objc(initWithView:) convenience init(view: UIView) {
        self.init(view: view, parameters: UIDragPreviewParameters())
    }

    /// A preview of nothing.
    ///
    /// QUIRK: it has neither a view nor parameters, though the properties are not declared nullable, and neither has its
    /// copy; observed on Mac Catalyst 27.0, pinned by runMadeInteractionTests.
    @objc override init() {
        super.init()
    }

    /// The view drawn.
    @objc var view: UIView! { previewRecord.view }
    /// How the view is drawn.
    @objc var parameters: UIDragPreviewParameters! { previewRecord.parameters }

    /// A new preview of the same view, with a copy of the parameters.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        guard let view = previewRecord.view, let parameters = previewRecord.parameters else { return (UIDragPreview.self as NSObject.Type).init() }
        return UIDragPreview(view: view, parameters: parameters.copy() as! UIDragPreviewParameters)
    }
}

/// What a drag preview was made with.
final class DragPreviewRecord {
    var view: UIView?
    var parameters: UIDragPreviewParameters?
}

@objc @implementation
extension UITargetedDragPreview {}

@objc(URLPreviews) @implementation
extension UIDragPreview {
    /// A preview showing the link's address.
    @objc(previewForURL:) class func preview(for url: URL) -> Self {
        preview(for: url, title: nil)
    }

    /// A preview showing the title above the link's address.
    @objc(previewForURL:title:) class func preview(for url: URL, title: String?) -> Self {
        retyped(UIDragPreview(view: URLPreviewView.make(url: url, title: title)), as: self)
    }
}

@objc(URLPreviews) @implementation
extension UITargetedDragPreview {
    /// A preview showing the link's address, at the target.
    @objc(previewForURL:target:) class func preview(for url: URL, target: UIDragPreviewTarget) -> Self {
        preview(for: url, title: nil, target: target)
    }

    /// A preview showing the title above the link's address, at the target.
    @objc(previewForURL:title:target:) class func preview(for url: URL, title: String?, target: UIDragPreviewTarget) -> Self {
        retyped(UITargetedDragPreview(view: URLPreviewView.make(url: url, title: title), parameters: UIDragPreviewParameters(), target: target), as: self)
    }
}

/// The view a link preview draws: the title, if there is one, over the address.
enum URLPreviewView {
    static let padding: CGFloat = 8

    @MainActor static func make(url: URL, title: String?) -> UIView {
        var lines: [UILabel] = []
        if let title, !title.isEmpty {
            let label = UILabel()
            label.text = title
            lines.append(label)
        }
        let address = UILabel()
        address.text = url.absoluteString
        lines.append(address)
        let view = UIView()
        var y = padding
        var width: CGFloat = 0
        for label in lines {
            label.sizeToFit()
            label.frame.origin = CGPoint(x: padding, y: y)
            y += label.frame.height
            width = max(width, label.frame.width)
            view.addSubview(label)
        }
        view.frame = CGRect(x: 0, y: 0, width: width + 2 * padding, height: y + padding)
        return view
    }
}
