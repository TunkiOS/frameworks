import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

// Which pointer interaction has the pointer, and what its style draws over the view. The pointer itself is drawn by a
// platform layer, which finds its shape in `_compatCurrentStyle`.

/// Moves the pointer over the views' pointer interactions.
@MainActor
enum PointerDelivery {
    /// The interaction whose region the pointer is in.
    private static weak var current: UIPointerInteraction?

    /// The pointer came to a point of a window, over `hit`, or left it when that is nil. The interaction nearest to the
    /// front that gives a region has the pointer, and no other.
    static func deliver(_ pointer: UITouch, modifiers: UIKeyModifierFlags, over hit: UIView?) {
        var view = hit
        while let here = view {
            let point = here.convert(pointer.windowLocation, from: nil)
            for case let interaction as UIPointerInteraction in here.interactions where interaction.isEnabled {
                guard let region = interaction.region(at: point, modifiers: modifiers) else { continue }
                if let current, current !== interaction { current._compatPointerExited() }
                current = interaction
                return interaction.move(to: point, modifiers: modifiers, region: region)
            }
            view = here.superview
        }
        current?._compatPointerExited()
        current = nil
    }
}

/// A layer that draws another view with what is in it, as the view is at the time.
final class ViewCopyLayer: CALayer {
    weak var source: UIView?

    override func _compatDrawOwnContents(in ctx: CGContext) {
        guard let source else { return }
        MainActor.assumeIsolated { LayerCompositing.draw(source.layer, into: ctx, placed: false) }
    }
}

/// What a pointer effect puts over the view it is for: a light plate in the effect's shape, with a shadow around it for
/// an effect that raises the view, and for one that grows it a larger copy of the view, which is drawn in its place.
final class PointerPlate: UIView, MadeBySuperview {
    static let radius: CGFloat = 8
    /// How many points longer the longer side of a view gets, and how much larger the view at most. Apple's
    /// documentation says that such a view grows and not by how much.
    static let growth: CGFloat = 8, largestScale: CGFloat = 1.1

    /// The plate of a style, over the window of the view it is for; nil for a style without an effect, or one that shows
    /// nothing.
    static func over(_ style: UIPointerStyle?) -> PointerPlate? {
        guard let style, style.isEnabled, let effect = style.styleRecord.pointerEffect, let preview = effect.effectPreview, let window = preview.view.window else { return nil }
        var tinted = true, raised = effect is __UIPointerLiftEffect, grows = raised
        if let hover = effect as? __UIPointerHoverEffect {
            tinted = hover.preferredTintMode != .none
            raised = hover.prefersShadow
            grows = hover.prefersScaledContent
        }
        guard tinted || raised || grows else { return nil }
        let outline: UIBezierPath, container: UIView
        if let shape = style.styleRecord.pointerShape, shape._compatKind != 2 {
            // A shape is in the coordinates of the preview's container.
            container = preview.target.container
            if let path = shape._compatPath { outline = path } else {
                let radius = shape._compatCornerRadius
                outline = UIBezierPath._compatPath(roundedRect: shape._compatRect, cornerRadius: radius == .leastNormalMagnitude ? Self.radius : radius)
            }
        } else {
            container = preview.view
            outline = preview.parameters.visiblePath ?? UIBezierPath._compatPath(roundedRect: container.bounds, cornerRadius: max(container.layer.cornerRadius, Self.radius))
        }
        let bounds = outline.bounds
        let plate = PointerPlate(frame: container.convert(bounds, to: nil))
        plate.isUserInteractionEnabled = false
        var toPlate = CGAffineTransform(translationX: -bounds.minX, y: -bounds.minY)
        plate.show(outline.cgPath.copy(using: &toPlate) ?? outline.cgPath, tinted: tinted, raised: raised)
        if grows { plate.grow(preview.view) }
        window.addSubview(plate)
        return plate
    }

    /// Shows everything larger, with a copy of the view under the tint, which hides the view.
    private func grow(_ view: UIView) {
        let longer = max(bounds.width, bounds.height)
        guard longer > 0, !view.bounds.isEmpty else { return }
        let copy = ViewCopyLayer(), scale = min(1 + Self.growth / longer, Self.largestScale)
        copy.source = view
        copy.bounds = view.bounds
        copy.anchorPoint = view.layer.anchorPoint
        copy.position = CGPoint(x: view.layer.position.x, y: view.layer.position.y)
        if let superview = view.superview {
            let corner = superview.convert(copy.position, to: nil)
            copy.position = CGPoint(x: corner.x - frame.minX, y: corner.y - frame.minY)
        }
        copy.transform = view.layer.transform
        copy.zPosition = -1
        layer.addSublayer(copy)
        layer.sublayers?.first { $0 !== copy && $0.mask != nil }?.zPosition = -2
        layer.sublayerTransform = CATransform3DMakeScale(scale, scale, 1)
        view.record.raisedCopy = self
    }

    private func show(_ outline: CGPath, tinted: Bool, raised: Bool) {
        if raised {
            // The shadow falls around the view, not on it.
            let shadow = CALayer(), around = CAShapeLayer(), reach: CGFloat = 40
            shadow.frame = bounds
            shadow.shadowColor = CGColor(gray: 0, alpha: 1)
            shadow.shadowOpacity = 0.25
            shadow.shadowRadius = 8
            shadow.shadowOffset = CGSize(width: 0, height: 4)
            shadow.shadowPath = outline
            let ground = CALayer()
            ground.frame = bounds.insetBy(dx: -reach, dy: -reach)
            shadow.frame.origin = CGPoint(x: reach, y: reach)
            var shift = CGAffineTransform(translationX: reach, y: reach)
            let hole = CGMutablePath()
            hole.addRect(CGRect(origin: .zero, size: ground.frame.size))
            hole.addPath(outline.copy(using: &shift) ?? outline)
            around.frame = CGRect(origin: .zero, size: ground.frame.size)
            around.path = hole
            around.fillRule = .evenOdd
            ground.mask = around
            ground.addSublayer(shadow)
            layer.addSublayer(ground)
        }
        if tinted {
            let tint = CAShapeLayer()
            tint.frame = bounds
            tint.path = outline
            tint.fillColor = CGColor(gray: 0.5, alpha: 0.18)
            layer.addSublayer(tint)
        }
    }
}

/// Gives the style of a view's own pointer interaction: a button's, or that of a view with a hover style.
final class OwnPointer: NSObject, UIPointerInteractionDelegate {
    private let style: (UIView) -> UIPointerStyle?
    private(set) var interaction: UIPointerInteraction!

    /// Puts an interaction on a view.
    init(_ view: UIView, style: @escaping (UIView) -> UIPointerStyle?) {
        self.style = style
        super.init()
        interaction = UIPointerInteraction(delegate: self)
        view.addInteraction(interaction)
    }

    func remove() { interaction.view?.removeInteraction(interaction) }

    func pointerInteraction(_ interaction: UIPointerInteraction, styleFor region: UIPointerRegion) -> UIPointerStyle? {
        guard let view = interaction.view, view.window != nil else { return nil }
        return style(view)
    }
}

extension UIButton {
    /// The style of a button: the one its provider gives, asked with the effect and shape it would have without one.
    @nonobjc final func pointerStyle() -> UIPointerStyle? {
        let effect = __UIPointerEffect._compatEffect(preview: UITargetedPreview(view: self))
        let shape = __UIPointerShape._compatShape(roundedRect: frame, cornerRadius: max(layer.cornerRadius, PointerPlate.radius))
        if let provider = __pointerStyleProvider { return provider(self, effect, shape) }
        return UIPointerStyle._compatStyle(effect: effect, shape: shape)
    }
}

extension UIHoverStyle {
    /// The pointer style that shows this style over a view.
    @nonobjc final func pointerStyle(over view: UIView) -> UIPointerStyle? {
        guard isEnabled else { return nil }
        let preview = UITargetedPreview(view: view), effect: __UIPointerEffect
        switch __effect {
        case is __UIHoverHighlightEffect: effect = __UIPointerHighlightEffect.make(preview: preview)
        case is __UIHoverLiftEffect: effect = __UIPointerLiftEffect.make(preview: preview)
        default: effect = __UIPointerEffect.make(preview: preview)
        }
        let shape = __shape.map { shape -> __UIPointerShape in
            let resolved = shape.resolvedShape(in: __UIShapeResolutionContext(compatContentBounds: view.bounds)).path.copy() as! UIBezierPath
            resolved.apply(CGAffineTransform(translationX: view.frame.minX - view.bounds.minX, y: view.frame.minY - view.bounds.minY))
            return __UIPointerShape._compatShape(path: resolved)
        }
        return UIPointerStyle._compatStyle(effect: effect, shape: shape)
    }
}
