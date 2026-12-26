import CoreGraphics
import Foundation
import QuartzCorePrivate

// The shape of a layer and how the whole of it is laid over what is behind it.

@objc(CompatDrawing) @implementation
extension CALayer {
    /// The outline of a rectangle with the layer's corners, or of the one `inset` inside it.
    @objc(_compatOutlineInRect:inset:) func _compatOutline(in rect: CGRect, inset: CGFloat) -> CGPath {
        let rect = rect.insetBy(dx: inset, dy: inset)
        let sizes = cornerRadii, own = [sizes.minXMinY, sizes.maxXMinY, sizes.maxXMaxY, sizes.minXMaxY]
        let masks: [CACornerMask] = [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMaxXMaxYCorner, .layerMinXMaxYCorner]
        // QUIRK: the four radii, once one is set, take the place of the one radius and of the masked corners; observed
        // with CARenderer on macOS 27.0, pinned by runCornerCurveTests.
        let four = own.contains { $0.width > 0 && $0.height > 0 }
        // Half the shorter side is the most a radius can be, before the outline inside is made.
        let half = Double(min(rect.width, rect.height) / 2 + inset)
        let radii = zip(own, masks).map { size, mask -> CornerOutline.Radius in
            let radius = four ? CornerOutline.Radius(Double(size.width), Double(size.height))
                : CornerOutline.Radius(maskedCorners.contains(mask) ? Double(cornerRadius) : 0)
            return CornerOutline.Radius(min(radius.x, half), min(radius.y, half)).inset(by: Double(inset))
        }
        guard !rect.isNull, radii.contains(where: { !$0.isSquare }) else { return CGPath(rect: rect.isNull ? .zero : rect, transform: nil) }
        let continuous = cornerCurve == .continuous
        if !continuous, let first = radii.first, first.x == first.y, radii.allSatisfy({ $0 == first }) {
            return CGPath(roundedRect: rect, cornerWidth: first.x, cornerHeight: first.y, transform: nil)
        }
        let outline = CornerOutline(x: Double(rect.minX), y: Double(rect.minY), width: Double(rect.width), height: Double(rect.height),
                                    radii: radii, continuous: continuous)
        let path = CGMutablePath()
        func point(_ p: CornerOutline.Point) -> CGPoint { CGPoint(x: p.x, y: p.y) }
        for corner in outline.corners {
            if path.isEmpty { path.move(to: point(corner[0])) } else { path.addLine(to: point(corner[0])) }
            for step in stride(from: 1, to: corner.count, by: 3) {
                path.addCurve(to: point(corner[step + 2]), control1: point(corner[step]), control2: point(corner[step + 1]))
            }
        }
        path.closeSubpath()
        return path
    }

    /// Draws the layer's border inside its bounds.
    @objc(_compatDrawBorderInContext:) func _compatDrawBorder(in ctx: CGContext) {
        guard borderWidth > 0, let color = borderColor, !bounds.isEmpty else { return }
        ctx.saveGState()
        ctx.setStrokeColor(color)
        ctx.setLineWidth(borderWidth)
        // QUIRK: a border is a line along the outline half its width inside, with radii less by as much, also where the
        // corners are continuous; observed by drawing one with renderInContext: on macOS 27.0, pinned by
        // runCornerCurveTests.
        ctx.addPath(_compatOutline(in: bounds, inset: borderWidth / 2))
        ctx.strokePath()
        ctx.restoreGState()
    }

    /// How the layer and what is in it are laid over what is behind them, by its compositing filter.
    @objc var _compatBlendMode: CGBlendMode {
        guard let filter = compositingFilter else { return .normal }
        if let filter = filter as? CAFilter { return filter.isEnabled ? CompositingNames.mode(filter.name) : .normal }
        if let name = filter as? String { return CompositingNames.mode(name) }
        // A Core Image filter is known by its name, without a link to that framework.
        guard let object = filter as? NSObject, object.responds(to: NSSelectorFromString("inputKeys")),
              object.responds(to: NSSelectorFromString("name")) else { return .normal }
        return CompositingNames.mode(object.value(forKey: "name") as? String ?? "")
    }
}
