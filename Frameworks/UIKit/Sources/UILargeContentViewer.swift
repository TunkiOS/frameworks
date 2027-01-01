import Foundation
import ObjectiveC

@objc(UILargeContentViewer) @implementation
extension UIView {
    /// Whether the view shows a large copy.
    @objc var showsLargeContentViewer: Bool {
        get { largeContent.shows }
        set { largeContent.shows = newValue }
    }

    /// The title in the large copy.
    ///
    /// QUIRK: until one is set, a label's, a text field's and a text view's is its text, and a button's its title;
    /// observed on Mac Catalyst 27.0, pinned by runControlDefaultTests.
    @objc var largeContentTitle: String? {
        get { largeContent.title ?? largeContentOwnTitle }
        set { largeContent.title = newValue }
    }

    /// The image in the large copy.
    ///
    /// QUIRK: until one is set, a button's and an image view's is the one it shows, a button's configuration before the image
    /// set for its state, as with the titles; observed on Mac Catalyst 27.0,
    /// pinned by runControlDefaultTests.
    @objc var largeContentImage: UIImage? {
        get { largeContent.image ?? (self as? UIButton).flatMap { $0.buttonRecord.shownImage(of: $0) } ?? (self as? UIImageView)?.image }
        set { largeContent.image = newValue }
    }

    /// Whether the image is scaled up.
    ///
    /// QUIRK: a button and an image view start with it on; observed on Mac Catalyst 27.0, pinned by
    /// runControlDefaultTests.
    @objc var scalesLargeContentImage: Bool {
        get { largeContent.scales ?? (self is UIButton || self is UIImageView) }
        set { largeContent.scales = newValue }
    }

    /// The insets around the image.
    @objc var largeContentImageInsets: UIEdgeInsets {
        get { largeContent.insets }
        set { largeContent.insets = newValue }
    }
}

extension UIView {
    /// The title a view that shows text has of itself.
    @nonobjc private var largeContentOwnTitle: String? {
        switch self {
        case let button as UIButton:
            let configuration = button.buttonRecord.configuration
            return configuration?.title ?? configuration?.attributedTitle?.string ?? button.currentTitle ?? button.currentAttributedTitle?.string
        case let label as UILabel: return label.text
        case let field as UITextField: return field.text.flatMap { $0.isEmpty ? nil : $0 }
        case let view as UITextView: return view.text
        default: return nil
        }
    }

    @nonobjc var largeContent: LargeContentValues {
        if let values = objc_getAssociatedObject(self, &largeContentKey) as? LargeContentValues { return values }
        let values = LargeContentValues()
        objc_setAssociatedObject(self, &largeContentKey, values, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return values
    }
}

/// A view's large content values.
final class LargeContentValues {
    var shows = false
    var title: String?
    var image: UIImage?
    /// Nil until it is set.
    var scales: Bool?
    var insets = UIEdgeInsets.zero
}

private nonisolated(unsafe) var largeContentKey: UInt8 = 0

@objc @implementation
extension UILargeContentViewerInteraction {
    @nonobjc final weak var interactionView: UIView?
    @nonobjc final private(set) lazy var press = LargeContentRecognizer(self)

    /// An interaction with the delegate.
    @objc(initWithDelegate:) init(delegate: (any UILargeContentViewerInteractionDelegate)?) {
        heldDelegate = delegate
        super.init()
    }

    /// An interaction with no delegate.
    @objc override convenience init() {
        self.init(delegate: nil)
    }

    /// The object that finds items.
    @objc weak var delegate: (any UILargeContentViewerInteractionDelegate)? { heldDelegate }
    @nonobjc private final weak var heldDelegate: (any UILargeContentViewerInteractionDelegate)?

    /// The long press other recognizers can wait on. It takes touches only where the view's traits have an
    /// accessibility text size.
    @objc var gestureRecognizerForExclusionRelationship: UIGestureRecognizer { press }

    /// QUIRK: large content viewing reports off outside the accessibility
    /// text sizes, which the program's own setting never is here; a trait
    /// override of a view does not count. Observed through
    /// +[UILargeContentViewerInteraction isEnabled] on Mac Catalyst 27.0,
    /// pinned by runInteractionTests.
    @objc(enabled) class var isEnabled: Bool { @objc(isEnabled) get { false } }

    /// The view the interaction is in.
    @objc var view: UIView? { interactionView }

    /// Takes the long press off the old view.
    @objc(willMoveToView:) func willMove(to view: UIView?) {
        interactionView?.removeGestureRecognizer(press)
    }

    /// Puts the long press on the new view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionView = view
        view?.addGestureRecognizer(press)
    }

    /// The delegate's item at the point, else the deepest subview there that
    /// shows a large copy.
    @objc(_compatItemAtPoint:) func _compatItem(at point: CGPoint) -> (any UILargeContentViewerItem)? {
        guard let view = interactionView else { return nil }
        if let delegate, delegate.responds(to: #selector(UILargeContentViewerInteractionDelegate.largeContentViewerInteraction(_:itemAt:))) {
            return delegate.largeContentViewerInteraction?(self, itemAt: point)
        }
        var hit = view.hitTest(point, with: nil)
        while let candidate = hit {
            if candidate.showsLargeContentViewer { return candidate }
            if candidate === view { break }
            hit = candidate.superview
        }
        return nil
    }
}
