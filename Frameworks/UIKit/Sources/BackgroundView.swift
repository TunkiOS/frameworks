import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

/// Draws a background configuration under the content of a cell, a header or a button: a view for each part the
/// configuration has.
///
/// QUIRK: from back to front, the parts are the shadow, the color (or the effect with the color over it), the image, the
/// program's own view and the outline. Observed as the subviews of a cell's and a button's background on Mac Catalyst 27.0, pinned by runBackgroundDrawingTests in Tests/BackgroundDrawingTests.swift.
final class BackgroundView: UIView {
    private var shadow: UIView?
    private var fill: UIView?
    private var effect: UIVisualEffectView?
    private var image: UIImageView?
    private var custom: UIView?
    private var customHolder: CustomViewHolder?
    private var outline: UIView?

    /// Shows a configuration in the view that holds this one.
    /// - Parameter radius: the corner radius, which a button's corner style can choose.
    func show(_ configuration: __UIBackgroundConfiguration, in host: UIView, radius: CGFloat) {
        // QUIRK: a cell's or header's background takes the touches that no view over it does, and a button's takes none;
        // observed with hitTest on Mac Catalyst 27.0, pinned by runBackgroundCustomViewTests in Tests/BackgroundDrawingTests.swift.
        isUserInteractionEnabled = !(host is UIButton)
        frame = configuration.placement(in: host)
        let tint: UIColor = host.tintColor
        let color = configuration.resolvedBackgroundColor(forTintColor: tint)
        let shows = color.cgColor.alpha > 0

        let shadowed = configuration.shadowProperties.opacity > 0
        shadow = part(shadow, shadowed) { UIView(frame: .zero) }
        if let shadow { cast(configuration.shadowProperties, by: shadow, filled: shows || configuration.visualEffect != nil, radius: radius) }

        effect = part(effect, configuration.visualEffect != nil) { UIVisualEffectView(effect: nil) }
        if let effect {
            if effect.effect != configuration.visualEffect { effect.effect = configuration.visualEffect }
            effect.contentView.backgroundColor = shows ? color : nil
            round(effect, radius)
        }
        fill = part(fill, shows && configuration.visualEffect == nil) { UIView(frame: .zero) }
        if let fill {
            fill.backgroundColor = color
            round(fill, radius)
        }
        image = part(image, configuration.image != nil) { UIImageView(frame: .zero) }
        if let image {
            image.image = configuration.image
            image.contentMode = configuration.imageContentMode
            round(image, radius)
            image.clipsToBounds = true
        }
        if custom !== configuration.customView {
            if let custom, custom.superview === customHolder { custom.removeFromSuperview() }
            custom = configuration.customView
            // QUIRK: the program's view stops taking touches when it is put in, stays so when it is taken out, and takes them
            // again if the program says so; observed on Mac Catalyst 27.0, pinned by runBackgroundCustomViewTests.
            custom?.isUserInteractionEnabled = false
        }
        if let custom {
            // The holder has the round corners, so that the program's view keeps its own layer's values.
            let holder = customHolder ?? CustomViewHolder(frame: .zero)
            customHolder = holder
            holder.frame = bounds
            round(holder, radius)
            if custom.superview !== holder { holder.addSubview(custom) }
            custom.frame = holder.bounds
        } else {
            customHolder?.removeFromSuperview()
            customHolder = nil
        }
        outline = part(outline, configuration.strokeWidth > 0) { UIView(frame: .zero) }
        if let outline {
            outline.frame = BackgroundPlacement.stroke(around: bounds, outset: configuration.strokeOutset)
            outline.layer.borderWidth = configuration.strokeWidth
            outline.layer.borderColor = configuration.resolvedStrokeColor(forTintColor: tint).cgColor
            outline.layer.cornerRadius = radius > 0 ? max(0, radius + configuration.strokeOutset) : 0
            outline.layer.cornerCurve = .continuous
        }
        let parts = [shadow, effect, fill, image, customHolder, outline]
        for (index, view) in parts.compactMap({ $0 }).enumerated() where subviews.count <= index || subviews[index] !== view {
            insertSubview(view, at: index)
        }
    }

    /// The view of a part, made or taken away as the configuration has the part or not, and filling this one.
    private func part<View: UIView>(_ view: View?, _ shown: Bool, _ make: () -> View) -> View? {
        guard shown else {
            view?.removeFromSuperview()
            return nil
        }
        let view = view ?? make()
        view.isUserInteractionEnabled = false
        view.frame = bounds
        return view
    }

    private func round(_ view: UIView, _ radius: CGFloat) {
        view.layer.cornerRadius = radius
        view.layer.cornerCurve = .continuous
        view.clipsToBounds = radius > 0
    }

    /// Has a view that shows nothing itself cast the shadow, along the path given or the background's own outline.
    private func cast(_ properties: __UIShadowProperties, by view: UIView, filled: Bool, radius: CGFloat) {
        let layer = view.layer
        layer.shadowColor = properties.color.cgColor
        layer.shadowOpacity = Float(properties.opacity)
        layer.shadowRadius = properties.radius
        layer.shadowOffset = properties.offset
        let own = filled ? (radius > 0 ? UIBezierPath(roundedRect: bounds, cornerRadius: radius) : UIBezierPath(rect: bounds)) : nil
        layer.shadowPath = (properties.path ?? own)?.cgPath
    }
}

/// Holds the program's own view and clips it to the background's corners. Touches go to the program's view or past both.
private final class CustomViewHolder: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}

extension __UIBackgroundConfiguration {
    /// Where the background is in the coordinates of the view that shows it.
    func placement(in host: UIView) -> CGRect {
        let insets = backgroundInsets, margins = host.layoutMargins
        return BackgroundPlacement.frame(
            in: host.bounds, insets: (insets.top, insets.leading, insets.bottom, insets.trailing),
            margins: LayoutInsets(top: Double(margins.top), left: Double(margins.left), bottom: Double(margins.bottom), right: Double(margins.right)),
            edges: edgesAddingLayoutMarginsToBackgroundInsets.rawValue,
            rightToLeft: host.effectiveUserInterfaceLayoutDirection == .rightToLeft)
    }

    /// Whether the background has a part that only views can show under a button's title.
    var needsViews: Bool {
        customView != nil || visualEffect != nil || image != nil || strokeWidth > 0 || shadowProperties.opacity > 0
    }
}
