import Foundation
import CoreGraphics
import QuartzCore
import ObjectiveC
import UIKitPrivate

// What a view's content is made of, and drawing a view with its subviews into
// the current context: the part of UIView that turns layers into pixels.

extension UIView {
    /// Whether a subclass overrides `drawRect:`, which is what makes a view draw its own contents.
    @nonobjc var drawsItself: Bool {
        let selector = NSSelectorFromString("drawRect:")
        return class_getMethodImplementation(type(of: self), selector) != class_getMethodImplementation(UIView.self, selector)
    }

    /// Calls `drawRect:` for a part of the view with `ctx` current and turned to UIKit's top-left orientation.
    /// `ctx` is in layer coordinates with y up, `rect` in the view's with y down.
    @nonobjc func drawContents(in ctx: CGContext, bounds: CGRect, rect: CGRect) {
        ctx.translateBy(x: 0, y: bounds.minY + bounds.maxY)
        ctx.scaleBy(x: 1, y: -1)
        GraphicsContexts.drawing(in: ctx) { draw(rect) }
    }

    /// The image the layer shows, when its contents are one.
    @nonobjc fileprivate var contentsImage: CGImage? {
        guard let contents = layer.contents, CFGetTypeID(contents as CFTypeRef) == CGImage.typeID else { return nil }
        return (contents as! CGImage)
    }

    /// Draws the view and what is in it into `ctx`, in UIKit's orientation, with the view's bounds origin at the
    /// current origin: its background color, its contents, then its subviews each placed by the layer's position,
    /// anchor point and affine transform. Hidden and fully transparent views draw nothing, subviews of a view with
    /// opacity are drawn as a group, and `clipsToBounds` clips. Borders, shadows, masks, sublayers that are not
    /// views and 3D transforms are not drawn.
    @nonobjc func renderTree(into ctx: CGContext, placed: Bool) {
        guard !isHidden, layer.opacity > 0 else { return }
        let bounds = layer.bounds
        ctx.saveGState()
        defer { ctx.restoreGState() }
        if placed {
            let anchor = layer.anchorPoint
            ctx.translateBy(x: layer.position.x, y: layer.position.y)
            ctx.concatenate(layer.affineTransform())
            ctx.translateBy(x: -(bounds.minX + anchor.x * bounds.width), y: -(bounds.minY + anchor.y * bounds.height))
        }
        let grouped = layer.opacity < 1
        if grouped {
            ctx.setAlpha(CGFloat(layer.opacity))
            ctx.beginTransparencyLayer(in: bounds, auxiliaryInfo: nil)
            ctx.setAlpha(1)
        }
        let radius = layer.masksToBounds ? layer.cornerRadius : 0
        if layer.masksToBounds {
            if radius > 0 {
                ctx.addPath(CGPath(roundedRect: bounds, cornerWidth: min(radius, bounds.width / 2), cornerHeight: min(radius, bounds.height / 2), transform: nil))
                ctx.clip()
            } else {
                ctx.clip(to: bounds)
            }
        }
        if drawsItself, layer.contents == nil || layer.needsDisplay() { layer.display() }
        if let color = layer.backgroundColor {
            ctx.setFillColor(color)
            if layer.cornerRadius > 0 {
                let r = min(layer.cornerRadius, min(bounds.width, bounds.height) / 2)
                ctx.addPath(CGPath(roundedRect: bounds, cornerWidth: r, cornerHeight: r, transform: nil))
                ctx.fillPath()
            } else {
                ctx.fill(bounds)
            }
        }
        if let image = contentsImage {
            // The contents go where the layer's gravity puts them, at the layer's contents scale.
            let scale = max(layer.contentsScale, 1)
            let placed = ContentGravity.frame(
                size: (Double(image.width) / scale, Double(image.height) / scale),
                bounds: LayoutRect(x: bounds.minX, y: bounds.minY, width: bounds.width, height: bounds.height),
                gravity: layer.contentsGravity.rawValue)
            let rect = CGRect(x: placed.x, y: placed.y, width: placed.width, height: placed.height)
            ctx.saveGState()
            ctx.clip(to: bounds)
            ctx.translateBy(x: 0, y: rect.minY + rect.maxY)
            ctx.scaleBy(x: 1, y: -1)
            ctx.draw(image, in: rect)
            ctx.restoreGState()
        }
        for subview in subviews { subview.renderTree(into: ctx, placed: true) }
        if grouped { ctx.endTransparencyLayer() }
    }
}
