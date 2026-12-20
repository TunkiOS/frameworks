import CoreGraphics
import Foundation
import QuartzCorePrivate

/// Whether two lists of objects are both absent or equal element by element.
private func sameList(_ a: [Any]?, _ b: [Any]?) -> Bool {
    switch (a, b) {
    case (nil, nil): return true
    case (let a?, let b?): return a.count == b.count && zip(a, b).allSatisfy { sameObject($0, $1) }
    default: return false
    }
}

@objc @implementation
extension CAGradientLayer {
    @nonobjc private let gradient = GradientLayerState()

    /// Makes a gradient layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is: the gradient's values come along.
    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CAGradientLayer { gradient.copyValues(from: other.gradient) }
    }

    /// The values a gradient layer starts with, for the keys it adds.
    @objc(defaultValueForKey:) public override class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "startPoint": return boxedValue(CGPoint(x: 0.5, y: 0))
        case "endPoint": return boxedValue(CGPoint(x: 0.5, y: 1))
        case "type": return "axial"
        default: return super.defaultValue(forKey: key)
        }
    }

    /// Draws the gradient over the bounds, for rendering: axial along the line from the start point to the end point, radial outward from the start point, and conic (not drawn yet) as nothing.
    @objc(_compatDrawOwnContentsInContext:) public override func _compatDrawOwnContents(in ctx: CGContext) {
        let colors = (gradient.colors ?? []).compactMap { value -> CGColor? in
            let object = value as CFTypeRef
            return CFGetTypeID(object) == CGColor.typeID ? (object as! CGColor) : nil
        }
        guard colors.count > 1, let space = CGColorSpace(name: CGColorSpace.sRGB) else { return }
        let stops = gradient.locations?.map { CGFloat($0.doubleValue) }
        let usable = stops.flatMap { $0.count == colors.count ? $0 : nil }
        guard let made = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: usable) else { return }
        let b = bounds
        func point(_ p: CGPoint) -> CGPoint { CGPoint(x: b.minX + p.x * b.width, y: b.minY + p.y * b.height) }
        let start = point(gradient.startPoint), end = point(gradient.endPoint)
        ctx.saveGState()
        defer { ctx.restoreGState() }
        ctx.clip(to: b)
        let extend: CGGradientDrawingOptions = [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        switch gradient.type {
        case "radial":
            // The end point is the corner of the box the circle just fits.
            let radius = hypot((end.x - start.x), (end.y - start.y))
            ctx.drawRadialGradient(made, startCenter: start, startRadius: 0, endCenter: start, endRadius: radius, options: .drawsAfterEndLocation)
        case "axial":
            ctx.drawLinearGradient(made, start: start, end: end, options: extend)
        default: break
        }
    }

    /// The colors of the stops, in order.
    @objc var colors: [Any]? {
        get { gradient.colors }
        set { updateValue("colors", in: gradient, \.colors, to: newValue, equal: sameList) }
    }

    /// Where the stops sit, from 0 to 1; nil spreads them evenly.
    @objc var locations: [NSNumber]? {
        get { gradient.locations }
        set { updateValue("locations", in: gradient, \.locations, to: newValue, equal: { sameList($0, $1) }) }
    }

    /// Where the gradient starts, in unit coordinates of the bounds.
    @objc var startPoint: CGPoint {
        get { gradient.startPoint }
        set { updateValue("startPoint", in: gradient, \.startPoint, to: newValue) }
    }

    /// Where the gradient ends, in unit coordinates of the bounds.
    @objc var endPoint: CGPoint {
        get { gradient.endPoint }
        set { updateValue("endPoint", in: gradient, \.endPoint, to: newValue) }
    }

    /// The kind of gradient.
    @objc var type: CAGradientLayerType {
        get { CAGradientLayerType(rawValue: gradient.type) }
        set { updateValue("type", in: gradient, \.type, to: newValue.rawValue) }
    }
}
