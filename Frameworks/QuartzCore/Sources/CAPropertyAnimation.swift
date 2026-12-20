import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAPropertyAnimation {
    /// Makes an animation with the default settings.
    @objc override init() { super.init() }

    /// Makes the animation from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// Makes an animation of the key path.
    @objc(initWithKeyPath:)
    convenience init(keyPath path: String?) {
        self.init()
        state.keyPath = path
    }

    /// A new animation of the key path.
    @objc(animationWithKeyPath:)
    class func animation(withKeyPath path: String?) -> Self {
        let animation = unsafeDowncast((self as NSObject.Type).init(), to: self)
        animation.state.keyPath = path
        return animation
    }

    /// The property the animation changes.
    @objc var keyPath: String? {
        get { state.keyPath }
        set { state.keyPath = newValue }
    }

    /// Whether its values are added to the property's own.
    @objc(additive) var isAdditive: Bool {
        @objc(isAdditive) get { state.additive }
        @objc(setAdditive:) set { state.additive = newValue }
    }

    /// Whether each repeat adds to where the one before it ended.
    @objc(cumulative) var isCumulative: Bool {
        @objc(isCumulative) get { state.cumulative }
        @objc(setCumulative:) set { state.cumulative = newValue }
    }

    /// The function that turns the animated numbers into a transform.
    @objc var valueFunction: CAValueFunction? {
        get { state.valueFunction as? CAValueFunction }
        set {
            state.valueFunction = newValue
            state.valueTransform = newValue.map { function in { function._compatTransformEntries(forValues: $0.map { NSNumber(value: $0) }).map { $0.doubleValue } } }
        }
    }

    /// The value at a time, given the model's current value.
    @objc(_compatValueAtTime:modelValue:)
    func _compatValue(atTime time: CFTimeInterval, modelValue: Any?) -> Any? {
        var models: [String: Any] = [:]
        if let key = state.keyPath, let modelValue { models[key] = modelValue }
        var result: [String: Any] = [:]
        AnimationEvaluator.collect(state, at: time, models: models, into: &result)
        guard let key = state.keyPath else { return nil }
        return result[key]
    }
}
