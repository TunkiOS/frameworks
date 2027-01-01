import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UIPreviewParameters {
    @nonobjc final let previewRecord = PreviewParametersRecord()

    /// Parameters that show the whole view.
    @objc override init() {
        super.init()
    }

    /// Parameters whose visible path is a rounded outline around each line.
    @objc(initWithTextLineRects:) convenience init(textLineRects: [NSValue]) {
        self.init()
        let lines = textLineRects.map { value -> LayoutRect in
            var rect = CGRect.zero
            value.getValue(&rect, size: MemoryLayout<CGRect>.size)
            return LayoutRect(x: rect.origin.x, y: rect.origin.y, width: rect.size.width, height: rect.size.height)
        }
        let outlines = PreviewOutline.textLines(lines)
        guard !outlines.isEmpty else { return }
        let path = UIBezierPath()
        for outline in outlines {
            let rect = CGRect(x: outline.rect.x, y: outline.rect.y, width: outline.rect.width, height: outline.rect.height)
            path.append(UIBezierPath._compatPath(roundedRect: rect, cornerRadius: outline.cornerRadius))
        }
        previewRecord.visiblePath = path
    }

    /// The part of the view shown; a copy of the path that was set.
    @objc var visiblePath: UIBezierPath? {
        get { previewRecord.visiblePath }
        set { previewRecord.visiblePath = newValue?.copy() as? UIBezierPath }
    }

    /// The outline of the shadow; a copy of the path that was set.
    @objc var shadowPath: UIBezierPath? {
        get { previewRecord.shadowPath }
        set { previewRecord.shadowPath = newValue?.copy() as? UIBezierPath }
    }

    /// The color behind the view: the system background color until another is set.
    @objc var backgroundColor: UIColor! {
        get { previewRecord.backgroundColor ?? UIColor.systemBackground }
        set { previewRecord.backgroundColor = newValue }
    }

    /// The color, and the paths that were set; the words were observed on Mac Catalyst 27.0, and runObjectDescriptionTests pins them.
    @objc(_compatDescription) private func compatDescription() -> String {
        var parts = ["\(briefly(self).dropLast())", "backgroundColor = \(backgroundColor.description)"]
        if let visiblePath = previewRecord.visiblePath { parts.append("visiblePath = \(visiblePath.description)") }
        if let shadowPath = previewRecord.shadowPath { parts.append("shadowPath = \(shadowPath.description)") }
        return parts.joined(separator: "; ") + ">"
    }

    /// A copy of the same class with the same paths and color.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! UIPreviewParameters
        copy.previewRecord.visiblePath = previewRecord.visiblePath?.copy() as? UIBezierPath
        copy.previewRecord.shadowPath = previewRecord.shadowPath?.copy() as? UIBezierPath
        copy.previewRecord.backgroundColor = previewRecord.backgroundColor
        return copy
    }
}

/// The values of preview parameters, in an object of their own.
final class PreviewParametersRecord {
    var visiblePath: UIBezierPath?
    var shadowPath: UIBezierPath?
    var backgroundColor: UIColor?
}

@objc @implementation
extension UIPreviewTarget {
    @nonobjc final let targetRecord = PreviewTargetRecord()

    /// A target in the container, which must be in a window.
    ///
    /// QUIRK: a container in no window raises
    /// NSInternalInconsistencyException; observed through
    /// -[UIPreviewTarget initWithContainer:center:] on Mac Catalyst 27.0, as
    /// the documentation asks for a container in a window.
    @objc(initWithContainer:center:transform:) init(container: UIView, center: CGPoint, transform: CGAffineTransform) {
        if container.window == nil {
            NSException(name: .internalInconsistencyException,
                        reason: "UIPreviewTarget requires that the container view is in a window, but it is not. (container: \(container))").raise()
        }
        targetRecord.container = container
        targetRecord.center = center
        targetRecord.transform = transform
        super.init()
    }

    /// A target in the container with no transform.
    @objc(initWithContainer:center:) convenience init(container: UIView, center: CGPoint) {
        self.init(container: container, center: center, transform: .identity)
    }

    /// Raises: a target needs a container.
    @objc override init() {
        refuseInit(Self.self, "Give it a container in a window with init(container:center:).")
    }

    /// The view the preview goes in.
    @objc var container: UIView { targetRecord.container! }
    /// Where the preview's center goes.
    @objc var center: CGPoint { targetRecord.center }
    /// The transform applied to the preview.
    @objc var transform: CGAffineTransform { targetRecord.transform }

    /// The container, the center and a transform that is not the identity; the words were observed on Mac Catalyst 27.0, and runObjectDescriptionTests pins them.
    @objc(_compatDescription) private func compatDescription() -> String {
        let t = transform
        let numbers = [t.a, t.b, t.c, t.d, t.tx, t.ty].map { String(format: "%.17g", Double($0)) }.joined(separator: ", ")
        return "\(briefly(self).dropLast()); container = \(briefly(container)); "
            + "center = (\(String(format: "%g %g", Double(center.x), Double(center.y))))\(t.isIdentity ? "" : "; transform = [\(numbers)]")>"
    }

    /// A target cannot change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

/// What a preview target was made with.
final class PreviewTargetRecord {
    var container: UIView?
    var center = CGPoint.zero
    var transform = CGAffineTransform.identity
}

@objc @implementation
extension UITargetedPreview {
    @nonobjc final let previewRecord = TargetedPreviewRecord()

    /// A preview of the view, with the parameters, at the target; the
    /// parameters are kept as given.
    @objc(initWithView:parameters:target:) init(view: UIView, parameters: UIPreviewParameters, target: UIPreviewTarget) {
        previewRecord.view = view
        previewRecord.parameters = parameters
        previewRecord.target = target
        super.init()
    }

    /// A preview of the view where it is now: centered on it in its superview.
    @objc(initWithView:parameters:) convenience init(view: UIView, parameters: UIPreviewParameters) {
        guard let superview = view.superview, view.window != nil else {
            NSException(name: .internalInconsistencyException,
                        reason: "UITargetedPreview requires that the view is in a window, but it is not. (view: \(view))").raise()
            fatalError()
        }
        self.init(view: view, parameters: parameters, target: Self.makeTarget(container: superview, center: view.center))
    }

    /// A preview of the view where it is now, with default parameters.
    ///
    /// QUIRK: the parameters made here have a clear background, where
    /// parameters made with -init have the system background color; observed
    /// through -[UITargetedPreview parameters] on Mac Catalyst 27.0, pinned
    /// by runInteractionTests.
    @objc(initWithView:) convenience init(view: UIView) {
        let parameters = Self.makeParameters()
        parameters.backgroundColor = .clear
        self.init(view: view, parameters: parameters)
    }

    /// Raises: a preview needs a view.
    @objc override init() {
        refuseInit(Self.self, "Give it a view in a window with init(view:), or a view and a target.")
    }

    /// Where the preview is drawn.
    @objc var target: UIPreviewTarget { previewRecord.target! }
    /// The view drawn.
    @objc var view: UIView { previewRecord.view! }
    /// How the view is drawn.
    @objc var parameters: UIPreviewParameters { previewRecord.parameters! }
    /// The size of the view's bounds.
    @objc var size: CGSize { previewRecord.view?.bounds.size ?? .zero }

    /// The same view and parameters at another target, in a preview of the same class.
    @objc(retargetedPreviewWithTarget:) func retargetedPreview(with newTarget: UIPreviewTarget) -> UITargetedPreview {
        if self is UITargetedDragPreview {
            return UITargetedDragPreview(view: view, parameters: parameters, target: newTarget)
        }
        return UITargetedPreview(view: view, parameters: parameters, target: newTarget)
    }

    /// The view, parameters and target by their classes and addresses; the words were observed on Mac Catalyst 27.0, and runObjectDescriptionTests pins them.
    @objc(_compatDescription) private func compatDescription() -> String {
        "\(briefly(self).dropLast()); view = \(briefly(view)); parameters = \(briefly(parameters)); target = \(briefly(target))>"
    }

    /// A preview cannot change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

extension UITargetedPreview {
    /// Default parameters of the kind this class of preview uses.
    @nonobjc class func makeParameters() -> UIPreviewParameters {
        self is UITargetedDragPreview.Type ? UIDragPreviewParameters() : UIPreviewParameters()
    }

    /// The target of a preview made where its view is.
    ///
    /// QUIRK: it is a plain UIPreviewTarget for a drag preview too; observed
    /// through -[UITargetedDragPreview target] on Mac Catalyst 27.0, pinned
    /// by runInteractionTests.
    @nonobjc class func makeTarget(container: UIView, center: CGPoint) -> UIPreviewTarget {
        UIPreviewTarget(container: container, center: center)
    }
}

/// What a targeted preview was made with.
final class TargetedPreviewRecord {
    var view: UIView?
    var parameters: UIPreviewParameters?
    var target: UIPreviewTarget?
}
