import CoreGraphics
import Foundation
import QuartzCorePrivate

/// The values of a gradient layer, apart from the layer's own.
private final class GradientLayerState {
    var colors: [Any]?
    var locations: [NSNumber]?
    var startPoint = CGPoint(x: 0.5, y: 0)
    var endPoint = CGPoint(x: 0.5, y: 1)
    var type = CAGradientLayerType(rawValue: "axial")

    func copyValues(from other: GradientLayerState) {
        colors = other.colors; locations = other.locations
        startPoint = other.startPoint; endPoint = other.endPoint; type = other.type
    }
}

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
        get { gradient.type }
        set { updateValue("type", in: gradient, \.type, to: newValue) }
    }
}
