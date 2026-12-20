import CoreGraphics
import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAKeyframeAnimation {
    /// Makes an animation with the default settings.
    @objc override init() { super.init() }

    /// Makes the animation from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// The values, in order.
    @objc var values: [Any]? {
        get { state.values }
        set { state.values = newValue }
    }

    /// A path whose points are followed in place of values.
    @objc var path: CGPath? {
        get { state.path }
        set { state.path = newValue }
    }

    /// When each value is reached.
    @objc var keyTimes: [NSNumber]? {
        get { state.keyTimes }
        set { state.keyTimes = newValue }
    }

    /// The pacing between each value and the next.
    @objc var timingFunctions: [CAMediaTimingFunction]? {
        get { state.timingFunctions as? [CAMediaTimingFunction] }
        set {
            state.timingFunctions = newValue
            state.easings = (newValue ?? []).map { function in { function._compatValue(atProgress: $0) } }
        }
    }

    /// How the values in between are found.
    @objc var calculationMode: CAAnimationCalculationMode {
        get { CAAnimationCalculationMode(rawValue: state.calculationMode) }
        set { state.calculationMode = newValue.rawValue }
    }

    /// The tension of a cubic curve at each value.
    @objc var tensionValues: [NSNumber]? {
        get { state.tensionValues }
        set { state.tensionValues = newValue }
    }

    /// The continuity of a cubic curve at each value.
    @objc var continuityValues: [NSNumber]? {
        get { state.continuityValues }
        set { state.continuityValues = newValue }
    }

    /// The bias of a cubic curve at each value.
    @objc var biasValues: [NSNumber]? {
        get { state.biasValues }
        set { state.biasValues = newValue }
    }

    /// How a path animation turns the object.
    @objc var rotationMode: CAAnimationRotationMode? {
        get { state.rotationMode.map { CAAnimationRotationMode(rawValue: $0) } }
        set { state.rotationMode = newValue?.rawValue }
    }
}
