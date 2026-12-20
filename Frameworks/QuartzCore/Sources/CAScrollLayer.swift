import CoreGraphics
import Foundation
import QuartzCorePrivate

/// The nearest scroll layer from a layer up through its superlayers, the layer itself counting.
private func scrollLayer(from layer: CALayer) -> CAScrollLayer? {
    var current: CALayer? = layer
    while let candidate = current {
        if let scroller = candidate as? CAScrollLayer { return scroller }
        current = candidate.superlayer
    }
    return nil
}

@objc @implementation
extension CAScrollLayer {
    @nonobjc private let scroller = ScrollLayerState()

    /// Makes a scroll layer: it clips to its bounds and scrolls both ways.
    @objc override init() {
        super.init()
        masksToBounds = true
    }

    /// Makes the copy a presentation layer is: the scroll mode comes along.
    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CAScrollLayer { scroller.scrollMode = other.scroller.scrollMode }
    }

    /// The values a scroll layer starts with, for the keys it adds.
    @objc(defaultValueForKey:) public override class func defaultValue(forKey key: String) -> Any? {
        key == "scrollMode" ? "both" : super.defaultValue(forKey: key)
    }

    /// The axes scrolling moves along.
    @objc var scrollMode: CAScrollLayerScrollMode {
        get { CAScrollLayerScrollMode(rawValue: scroller.scrollMode) }
        set { updateValue("scrollMode", in: scroller, \.scrollMode, to: newValue.rawValue) }
    }

    /// Moves the bounds' origin to the point on the axes the mode allows.
    @objc(scrollToPoint:) func scroll(to point: CGPoint) {
        var moved = bounds
        let mode = scroller.scrollMode
        if mode == "both" || mode == "horizontally" { moved.origin.x = point.x }
        if mode == "both" || mode == "vertically" { moved.origin.y = point.y }
        if moved != bounds { bounds = moved }
    }

    /// Scrolls the shortest way that brings the rectangle into view: not
    /// at all when it already is, to its near edge when it starts before
    /// the visible part, and otherwise to its far edge, but never past its
    /// near edge when it is larger than the visible part.
    @objc(scrollToRect:) func scroll(to rect: CGRect) {
        let visible = bounds
        func origin(_ near: CGFloat, _ far: CGFloat, _ current: CGFloat, _ length: CGFloat) -> CGFloat {
            if near < current { return near }
            if far > current + length { return min(near, far - length) }
            return current
        }
        scroll(to: CGPoint(x: origin(rect.minX, rect.maxX, visible.minX, visible.width),
                           y: origin(rect.minY, rect.maxY, visible.minY, visible.height)))
    }
}

@objc(CALayerScrolling) @implementation
extension CALayer {
    /// Scrolls the nearest scroll layer so the point, in this layer's coordinates, is at its origin.
    @objc(scrollPoint:) func scroll(_ point: CGPoint) {
        guard let scroller = scrollLayer(from: self) else { return }
        scroller.scroll(to: convert(point, to: scroller))
    }

    /// Scrolls the nearest scroll layer so the rectangle, in this layer's coordinates, comes into view.
    @objc(scrollRectToVisible:) func scrollRectToVisible(_ rect: CGRect) {
        guard let scroller = scrollLayer(from: self) else { return }
        scroller.scroll(to: convert(rect, to: scroller))
    }

    /// The part of the layer the nearest scroll layer shows; all of it when there is none.
    @objc var visibleRect: CGRect {
        guard let scroller = scrollLayer(from: self) else { return bounds }
        let shown = scroller === self ? bounds : convert(scroller.bounds, from: scroller)
        return bounds.intersection(shown)
    }
}
