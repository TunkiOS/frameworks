import CoreGraphics
import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAShapeLayer {
    @nonobjc private let shape = ShapeLayerState()

    /// Makes a shape layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is: the shape's values come along.
    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CAShapeLayer { shape.copyValues(from: other.shape) }
    }

    /// The values a shape layer starts with, for the keys it adds.
    @objc(defaultValueForKey:) public override class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "fillColor": return sRGBColor(0, 0, 0)
        case "lineWidth": return NSNumber(value: Double(1))
        case "miterLimit": return NSNumber(value: Double(10))
        case "strokeEnd": return NSNumber(value: Double(1))
        case "lineCap": return "butt"
        case "lineJoin": return "miter"
        case "fillRule": return "non-zero"
        default: return super.defaultValue(forKey: key)
        }
    }

    /// Fills and strokes the path, for rendering. The stroke covers the part of the path's length between start and end.
    @objc(_compatDrawOwnContentsInContext:) public override func _compatDrawOwnContents(in ctx: CGContext) {
        guard let path = shape.path else { return }
        ctx.saveGState()
        defer { ctx.restoreGState() }
        if let fill = shape.fillColor {
            ctx.setFillColor(fill)
            ctx.addPath(path)
            ctx.fillPath(using: shape.fillRule == "even-odd" ? .evenOdd : .winding)
        }
        guard let stroke = shape.strokeColor, shape.lineWidth > 0 else { return }
        ctx.setStrokeColor(stroke)
        ctx.setLineWidth(shape.lineWidth)
        ctx.setMiterLimit(shape.miterLimit)
        ctx.setLineCap(shape.lineCap == "round" ? .round : shape.lineCap == "square" ? .square : .butt)
        ctx.setLineJoin(shape.lineJoin == "round" ? .round : shape.lineJoin == "bevel" ? .bevel : .miter)
        if let dashes = shape.lineDashPattern, !dashes.isEmpty {
            ctx.setLineDash(phase: shape.lineDashPhase, lengths: dashes.map { CGFloat($0.doubleValue) })
        }
        let start = min(max(shape.strokeStart, 0), 1), end = min(max(shape.strokeEnd, 0), 1)
        guard end > start else { return }
        if start > 0 || end < 1 {
            // Cut the stretch out of the path by length; curves become short straight pieces.
            let trimmed = CGMutablePath()
            for line in PathTrimming.trim(PathTrimming.polylines(of: path), from: start, to: end) {
                trimmed.addLines(between: line)
            }
            ctx.addPath(trimmed)
        } else {
            ctx.addPath(path)
        }
        ctx.strokePath()
    }

    /// The outline that is filled and stroked.
    @objc var path: CGPath? {
        get { shape.path }
        set { updateValue("path", in: shape, \.path, to: newValue) }
    }

    /// The fill color.
    @objc var fillColor: CGColor? {
        get { shape.fillColor }
        set { updateValue("fillColor", in: shape, \.fillColor, to: newValue) }
    }

    /// The rule that decides what a self-crossing path fills.
    @objc var fillRule: CAShapeLayerFillRule {
        get { CAShapeLayerFillRule(rawValue: shape.fillRule) }
        set { updateValue("fillRule", in: shape, \.fillRule, to: newValue.rawValue) }
    }

    /// The stroke color.
    @objc var strokeColor: CGColor? {
        get { shape.strokeColor }
        set { updateValue("strokeColor", in: shape, \.strokeColor, to: newValue) }
    }

    /// Where along the path the stroke starts, from 0 to 1.
    @objc var strokeStart: CGFloat {
        get { shape.strokeStart }
        set { updateValue("strokeStart", in: shape, \.strokeStart, to: newValue) }
    }

    /// Where along the path the stroke ends, from 0 to 1.
    @objc var strokeEnd: CGFloat {
        get { shape.strokeEnd }
        set { updateValue("strokeEnd", in: shape, \.strokeEnd, to: newValue) }
    }

    /// The width of the stroke.
    @objc var lineWidth: CGFloat {
        get { shape.lineWidth }
        set { updateValue("lineWidth", in: shape, \.lineWidth, to: newValue) }
    }

    /// The longest a mitered join gets, as a multiple of the line width.
    @objc var miterLimit: CGFloat {
        get { shape.miterLimit }
        set { updateValue("miterLimit", in: shape, \.miterLimit, to: newValue) }
    }

    /// The shape of the stroke's ends.
    @objc var lineCap: CAShapeLayerLineCap {
        get { CAShapeLayerLineCap(rawValue: shape.lineCap) }
        set { updateValue("lineCap", in: shape, \.lineCap, to: newValue.rawValue) }
    }

    /// The shape of the stroke where segments meet.
    @objc var lineJoin: CAShapeLayerLineJoin {
        get { CAShapeLayerLineJoin(rawValue: shape.lineJoin) }
        set { updateValue("lineJoin", in: shape, \.lineJoin, to: newValue.rawValue) }
    }

    /// How far into the dash pattern the stroke starts.
    @objc var lineDashPhase: CGFloat {
        get { shape.lineDashPhase }
        set { updateValue("lineDashPhase", in: shape, \.lineDashPhase, to: newValue) }
    }

    /// Alternating dash and gap lengths; nil for a solid line.
    @objc var lineDashPattern: [NSNumber]? {
        get { shape.lineDashPattern }
        set { updateValue("lineDashPattern", in: shape, \.lineDashPattern, to: newValue, equal: { sameObject($0, $1) }) }
    }
}
