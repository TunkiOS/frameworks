import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAAnimation {
    @nonobjc final let state = AnimationState()


    /// A new animation of the class it is called on.
    /// Makes an animation with the default settings.
    @objc override init() {
        super.init()
        state.kind = AnimationKind(of: self)
    }

    /// A new animation of the class it is called on.
    @objc class func animation() -> Self { unsafeDowncast((self as NSObject.Type).init(), to: self) }


    /// The nonzero default of a setting by its key.
    @objc(defaultValueForKey:)
    class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "speed": return NSNumber(value: Float(1))
        case "fillMode": return "removed"
        case "removedOnCompletion": return NSNumber(value: true)
        case "calculationMode": return "linear"
        case "type": return "fade"
        case "endProgress": return NSNumber(value: Float(1))
        case "mass" where self is CASpringAnimation.Type: return NSNumber(value: 1.0)
        case "stiffness" where self is CASpringAnimation.Type: return NSNumber(value: 100.0)
        case "damping" where self is CASpringAnimation.Type: return NSNumber(value: 10.0)
        default: return nil
        }
    }

    /// Whether a setting differs from its default.
    @objc(shouldArchiveValueForKey:)
    func shouldArchiveValue(forKey key: String) -> Bool {
        let t = state.timing
        switch key {
        case "duration": return t.duration != 0
        case "speed": return t.speed != 1
        case "beginTime": return t.beginTime != 0
        case "timeOffset": return t.timeOffset != 0
        case "repeatCount": return t.repeatCount != 0
        case "repeatDuration": return t.repeatDuration != 0
        case "autoreverses": return t.autoreverses
        case "fillMode": return t.fillMode != "removed"
        case "removedOnCompletion": return !state.removedOnCompletion
        case "timingFunction": return false
        default: return false
        }
    }

    /// The frame rates the animation asks for.
    @objc var preferredFrameRateRange: CAFrameRateRange {
        get { CAFrameRateRange(minimum: state.frameRate.minimum, maximum: state.frameRate.maximum, __preferred: state.frameRate.preferred) }
        set { state.frameRate = (newValue.minimum, newValue.maximum, newValue.__preferred) }
    }

    // MARK: Archiving

    /// The keys an animation of this class archives: the timing ones, then those of the class's own.
    @nonobjc private final var archivedKeys: [String] {
        var keys = ["duration", "speed", "beginTime", "timeOffset", "repeatCount", "repeatDuration", "autoreverses", "fillMode", "removedOnCompletion"]
        if self is CAPropertyAnimation { keys += ["keyPath", "additive", "cumulative", "valueFunction"] }
        if self is CABasicAnimation { keys += ["fromValue", "toValue", "byValue"] }
        if self is CAKeyframeAnimation {
            keys += ["values", "keyTimes", "timingFunctions", "calculationMode", "tensionValues", "continuityValues", "biasValues", "rotationMode"]
        }
        if self is CASpringAnimation { keys += ["mass", "stiffness", "damping", "initialVelocity", "allowsOverdamping"] }
        if self is CATransition { keys += ["type", "subtype", "startProgress", "endProgress"] }
        if self is CAAnimationGroup { keys += ["animations"] }
        return keys
    }

    /// The classes an archived value may be.
    @nonobjc private static let archivedClasses: [AnyClass] = [
        NSNumber.self, NSString.self, NSValue.self, NSArray.self, NSDictionary.self, NSNull.self, NSData.self, NSDate.self,
        CAMediaTimingFunction.self, CAValueFunction.self, CAAnimation.self,
    ]

    /// Archiving is secure.
    @objc class var supportsSecureCoding: Bool { true }

    /// Archives the settings that differ from the defaults, and those of the class's own. Values that cannot be archived (a color, a path) are left out, and so is the delegate.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        for key in archivedKeys {
            let timing = state.timing
            _ = timing
            guard key.isEmpty == false else { continue }
            let isTimingKey = ["duration", "speed", "beginTime", "timeOffset", "repeatCount", "repeatDuration", "autoreverses", "fillMode", "removedOnCompletion"].contains(key)
            if isTimingKey && !shouldArchiveValue(forKey: key) { continue }
            guard let value = self.value(forKey: key), value is NSSecureCoding else { continue }
            coder.encode(value, forKey: key)
        }
        if let function = timingFunction { coder.encode(function, forKey: "timingFunction") }
    }

    /// Makes the animation from an archive; the settings it has no value for keep their defaults.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        state.kind = AnimationKind(of: self)
        for key in archivedKeys where coder.containsValue(forKey: key) {
            if let value = coder.decodeObject(of: CAAnimation.archivedClasses, forKey: key) { setValue(value, forKey: key) }
        }
        if let function = coder.decodeObject(of: CAMediaTimingFunction.self, forKey: "timingFunction") { timingFunction = function }
    }

    // MARK: CAMediaTiming

    /// When the animation starts on its parent's clock.
    @objc var beginTime: CFTimeInterval {
        get { state.timing.beginTime }
        set { state.timing.beginTime = newValue }
    }

    /// How long one pass lasts; zero means the default for the animation.
    @objc var duration: CFTimeInterval {
        get { state.timing.duration }
        set { state.timing.duration = newValue }
    }

    /// The rate of the animation's time against its parent's.
    @objc var speed: Float {
        get { state.timing.speed }
        set { state.timing.speed = newValue }
    }

    /// How far into its time the animation starts.
    @objc var timeOffset: CFTimeInterval {
        get { state.timing.timeOffset }
        set { state.timing.timeOffset = newValue }
    }

    /// How many passes it makes.
    @objc var repeatCount: Float {
        get { state.timing.repeatCount }
        set { state.timing.repeatCount = newValue }
    }

    /// How long it repeats for.
    @objc var repeatDuration: CFTimeInterval {
        get { state.timing.repeatDuration }
        set { state.timing.repeatDuration = newValue }
    }

    /// Whether every second pass runs backwards.
    @objc var autoreverses: Bool {
        get { state.timing.autoreverses }
        set { state.timing.autoreverses = newValue }
    }

    /// What it shows before it begins and after it ends.
    @objc var fillMode: CAMediaTimingFillMode {
        get { CAMediaTimingFillMode(rawValue: state.timing.fillMode) }
        set { state.timing.fillMode = newValue.rawValue }
    }

    // MARK: Settings

    /// The curve that paces the animation.
    @objc var timingFunction: CAMediaTimingFunction? {
        get { state.timingFunction as? CAMediaTimingFunction }
        set {
            state.timingFunction = newValue
            state.easing = newValue.map { function in { function._compatValue(atProgress: $0) } }
        }
    }

    /// The object told when the animation starts and stops.
    @objc var delegate: (any CAAnimationDelegate)? {
        get { state.delegate as? any CAAnimationDelegate }
        set { state.delegate = newValue }
    }

    /// Whether the object running the animation drops it when it ends.
    @objc(removedOnCompletion) var isRemovedOnCompletion: Bool {
        @objc(isRemovedOnCompletion) get { state.removedOnCompletion }
        @objc(setRemovedOnCompletion:) set { state.removedOnCompletion = newValue }
    }

    // MARK: CAAction

    /// Run as an action, the animation is added to the layer under the key.
    @objc(runActionForKey:object:arguments:)
    func run(forKey event: String, object anObject: Any, arguments dict: [AnyHashable: Any]?) {
        (anObject as? CALayer)?.add(self, forKey: event)
    }

    // MARK: Copying

    /// A copy of the same class with the same settings.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! CAAnimation
        copy.state.assign(from: state)
        return copy
    }

    // MARK: Evaluation

    /// When the animation ends on its parent's clock.
    @objc func _compatEndTime() -> CFTimeInterval {
        state.timing.endTime(duration: AnimationEvaluator.duration(of: state))
    }

    /// The length of one pass as used.
    @objc func _compatResolvedDuration() -> CFTimeInterval { AnimationEvaluator.duration(of: state) }

    /// How far through a pass the animation is at a time.
    @objc(_compatProgressAtTime:)
    func _compatProgress(atTime time: CFTimeInterval) -> NSNumber? {
        state.timing.progress(at: time, duration: AnimationEvaluator.duration(of: state)).map { NSNumber(value: $0) }
    }

    /// The values the animation gives at a time, by key path.
    @objc(_compatValuesAtTime:modelValues:)
    func _compatValues(atTime time: CFTimeInterval, modelValues: [String: Any]) -> [String: Any] {
        var result: [String: Any] = [:]
        AnimationEvaluator.collect(state, at: time, models: modelValues, into: &result)
        return result
    }
}

extension AnimationKind {
    /// The kind of an animation, from its class.
    init(of animation: CAAnimation) {
        if animation is CAAnimationGroup { self = .group }
        else if animation is CASpringAnimation { self = .spring }
        else if animation is CABasicAnimation { self = .basic }
        else if animation is CAKeyframeAnimation { self = .keyframe }
        else if animation is CATransition { self = .transition }
        else if animation is CAPropertyAnimation { self = .property }
        else { self = .base }
    }
}
