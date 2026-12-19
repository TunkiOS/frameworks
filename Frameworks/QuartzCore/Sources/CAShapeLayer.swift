import CoreGraphics
import Foundation
import QuartzCorePrivate

/// The values of a shape layer, apart from the layer's own.
private final class ShapeLayerState {
    var path: CGPath?
    var fillColor: CGColor? = sRGBColor(0, 0, 0)
    var fillRule = CAShapeLayerFillRule(rawValue: "non-zero")
    var strokeColor: CGColor?
    var strokeStart: CGFloat = 0
    var strokeEnd: CGFloat = 1
    var lineWidth: CGFloat = 1
    var miterLimit: CGFloat = 10
    var lineCap = CAShapeLayerLineCap(rawValue: "butt")
    var lineJoin = CAShapeLayerLineJoin(rawValue: "miter")
    var lineDashPhase: CGFloat = 0
    var lineDashPattern: [NSNumber]?

    func copyValues(from other: ShapeLayerState) {
        path = other.path; fillColor = other.fillColor; fillRule = other.fillRule
        strokeColor = other.strokeColor; strokeStart = other.strokeStart; strokeEnd = other.strokeEnd
        lineWidth = other.lineWidth; miterLimit = other.miterLimit
        lineCap = other.lineCap; lineJoin = other.lineJoin
        lineDashPhase = other.lineDashPhase; lineDashPattern = other.lineDashPattern
    }
}

@objc @implementation
extension CAShapeLayer {
    @nonobjc private let shape = ShapeLayerState()

    /// Makes a shape layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is: the shape's values come along.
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
        get { shape.fillRule }
        set { updateValue("fillRule", in: shape, \.fillRule, to: newValue) }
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
        get { shape.lineCap }
        set { updateValue("lineCap", in: shape, \.lineCap, to: newValue) }
    }

    /// The shape of the stroke where segments meet.
    @objc var lineJoin: CAShapeLayerLineJoin {
        get { shape.lineJoin }
        set { updateValue("lineJoin", in: shape, \.lineJoin, to: newValue) }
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
