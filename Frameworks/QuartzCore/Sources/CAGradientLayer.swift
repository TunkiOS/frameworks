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
    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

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

    /// Draws the gradient over the bounds, for rendering: axial along the line from the start point to the end point, radial outward from the start point, and conic in wedges turning clockwise from the direction of the end point.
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
        case "conic":
            // Wedges, each the color at its middle, turning clockwise from the direction of the end point.
            let rgb = colors.compactMap { $0.converted(to: space, intent: .defaultIntent, options: nil)?.components?.map(Double.init) }
            guard rgb.count == colors.count, let first = rgb.first else { return }
            let reach = hypot(b.width, b.height) + hypot(start.x - b.midX, start.y - b.midY)
            let origin = atan2(end.y - start.y, end.x - start.x)
            let steps = 360
            for step in 0..<steps {
                let t = (Double(step) + 0.5) / Double(steps)
                let c = GradientSampling.components(at: t, colors: rgb, locations: usable.map { $0.map(Double.init) })
                guard c.count == first.count, c.count >= 4 else { continue }
                let a0 = origin - 2 * Double.pi * Double(step) / Double(steps)
                // Each wedge runs a little into the next, which is drawn over it, so no seam is left between them.
                let a1 = origin - 2 * Double.pi * (Double(step) + 1.5) / Double(steps)
                ctx.setFillColor(CGColor(colorSpace: space, components: c.map { CGFloat($0) })!)
                ctx.move(to: start)
                ctx.addLine(to: CGPoint(x: start.x + reach * cos(a0), y: start.y + reach * sin(a0)))
                ctx.addLine(to: CGPoint(x: start.x + reach * cos(a1), y: start.y + reach * sin(a1)))
                ctx.closePath()
                ctx.fillPath()
            }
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
