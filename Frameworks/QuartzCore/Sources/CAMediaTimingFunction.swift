import Foundation
import ObjectiveC
import QuartzCorePrivate

@objc @implementation
extension CAMediaTimingFunction {
    @nonobjc private var curve = CurveBox()

    /// Makes the linear curve.
    @objc override init() { super.init() }

    /// Makes a curve through the two control points. SharedTimingFunctions.m has a standard curve's give the one object of that curve.
    @objc(initWithControlPoints::::)
    init(controlPoints c1x: Float, _ c1y: Float, _ c2x: Float, _ c2y: Float) {
        super.init()
        curve.value = BezierCurve(x1: Double(c1x), y1: Double(c1y), x2: Double(c2x), y2: Double(c2y))
    }

    /// Makes the standard curve with a name. An unknown name raises an exception.
    @objc(initWithName:)
    convenience init(name: CAMediaTimingFunctionName) {
        let known = CAMediaTimingFunction.function(withName: name)
        var point: [Float] = [0, 0]
        var coordinates: [Float] = []
        for index in 1...2 {
            known.getControlPoint(at: index, values: &point)
            coordinates += point
        }
        self.init(controlPoints: coordinates[0], coordinates[1], coordinates[2], coordinates[3])
    }

    /// The standard curve with a name. An unknown name raises an exception.
    @objc(functionWithName:)
    class func function(withName name: CAMediaTimingFunctionName) -> Self {
        guard let known = BezierCurve.named(name.rawValue) else {
            NSException(name: NSExceptionName("CAMediaTimingFunctionInvalid"), reason: "unknown timing function name: \(name.rawValue)").raise()
            fatalError("unknown timing function name")
        }
        return function(controlPoints: Float(known.x1), Float(known.y1), Float(known.x2), Float(known.y2))
    }

    /// A curve through the two control points.
    @objc(functionWithControlPoints::::)
    class func function(controlPoints c1x: Float, _ c1y: Float, _ c2x: Float, _ c2y: Float) -> Self {
        let selector = sel_registerName("initWithControlPoints::::")
        typealias Initialize = @convention(c) (UnsafeRawPointer, Selector, Float, Float, Float, Float) -> UnsafeRawPointer
        let initialize = unsafeBitCast(class_getMethodImplementation(self, selector)!, to: Initialize.self)
        let raw = allocateForFactory(self)
        return Unmanaged<Self>.fromOpaque(initialize(raw, selector, c1x, c1y, c2x, c2y)).takeRetainedValue()
    }

    /// Writes the x and y of the curve's point at an index; indexes past 3 give the end point.
    @objc(getControlPointAtIndex:values:)
    func getControlPoint(at index: Int, values pointer: UnsafeMutablePointer<Float>) {
        let c = curve.value
        let point: (Double, Double)
        switch index {
        case 0: point = (0, 0)
        case 1: point = (c.x1, c.y1)
        case 2: point = (c.x2, c.y2)
        default: point = (1, 1)
        }
        pointer[0] = Float(point.0)
        pointer[1] = Float(point.1)
    }

    /// The curve's y where its x is `progress`.
    @objc(_compatValueAtProgress:)
    func _compatValue(atProgress progress: Double) -> Double { curve.value.value(at: progress) }

    /// Archiving is secure.
    @objc class var supportsSecureCoding: Bool { true }

    /// Archives the four control numbers.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        var point: [Float] = [0, 0]
        for index in 1...2 {
            self.getControlPoint(at: index, values: &point)
            coder.encode(point[0], forKey: "c\(index)x")
            coder.encode(point[1], forKey: "c\(index)y")
        }
    }

    /// Makes the curve from an archive; nil when it has no control numbers.
    @objc(initWithCoder:) public required convenience init?(coder: NSCoder) {
        guard coder.containsValue(forKey: "c1x"), coder.containsValue(forKey: "c2y") else { return nil }
        self.init(controlPoints: coder.decodeFloat(forKey: "c1x"), coder.decodeFloat(forKey: "c1y"),
                  coder.decodeFloat(forKey: "c2x"), coder.decodeFloat(forKey: "c2y"))
    }
}

/// A curve in an object of its own.
final class CurveBox { var value = BezierCurve(x1: 0, y1: 0, x2: 1, y2: 1) }
