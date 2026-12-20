import CoreGraphics
import Foundation

// Animations on a layer, and the presentation values they make. Nothing
// here runs by itself: an animation is read at a time of the caller's
// choosing, on the layer's own clock.

/// Where "now" comes from. It is the system's uptime clock unless a test
/// supplies its own.
enum LayerClock {
    nonisolated(unsafe) static var source: (() -> CFTimeInterval)?

    static func now() -> CFTimeInterval { source?() ?? ProcessInfo.processInfo.systemUptime }
}

// MARK: - Key paths that reach into a transform

/// A part of a transform an animation can drive by key path: translation,
/// scale or rotation, along one axis.
private struct TransformPart {
    enum Kind { case translation, scale, rotation }
    var kind: Kind
    /// 0, 1 or 2 for x, y, z; nil for a scale that applies to all three.
    var axis: Int?

    init?(_ keyPath: String) {
        let names = keyPath.split(separator: ".").map(String.init)
        guard names.count >= 2, names[0] == "transform" else { return nil }
        switch names[1] {
        case "translation": kind = .translation
        case "scale": kind = .scale
        case "rotation": kind = .rotation
        default: return nil
        }
        if names.count == 2 {
            // A bare "rotation" turns about z, a bare "scale" scales every axis; a bare translation has no single number.
            guard kind != .translation else { return nil }
            axis = kind == .rotation ? 2 : nil
        } else if names.count == 3, let index = ["x", "y", "z"].firstIndex(of: names[2]) {
            axis = index
        } else {
            return nil
        }
    }

    /// The part's current value in a transform.
    func read(_ t: CATransform3D) -> Double {
        let rows = [[t.m11, t.m12, t.m13], [t.m21, t.m22, t.m23], [t.m31, t.m32, t.m33]]
        switch kind {
        case .translation: return [t.m41, t.m42, t.m43][axis ?? 0]
        case .scale:
            let row = rows[axis ?? 0]
            return (row[0] * row[0] + row[1] * row[1] + row[2] * row[2]).squareRoot()
        case .rotation:
            switch axis ?? 2 {
            case 0: return atan2(t.m23, t.m22)
            case 1: return atan2(t.m31, t.m33)
            default: return atan2(t.m12, t.m11)
            }
        }
    }

    /// The transform with this part set to a value and the rest kept.
    func write(_ value: Double, into t: CATransform3D) -> CATransform3D {
        var result = t
        switch kind {
        case .translation:
            switch axis ?? 0 {
            case 0: result.m41 = value
            case 1: result.m42 = value
            default: result.m43 = value
            }
        case .scale:
            for row in (axis.map { [$0] } ?? [0, 1, 2]) {
                let current = TransformPart(kind: .scale, axis: row).read(result)
                let factor = current == 0 ? 1 : value / current
                switch row {
                case 0:
                    if current == 0 { result.m11 = value } else { result.m11 *= factor; result.m12 *= factor; result.m13 *= factor }
                case 1:
                    if current == 0 { result.m22 = value } else { result.m21 *= factor; result.m22 *= factor; result.m23 *= factor }
                default:
                    if current == 0 { result.m33 = value } else { result.m31 *= factor; result.m32 *= factor; result.m33 *= factor }
                }
            }
        case .rotation:
            // Turn the linear part by the difference, and leave the translation where it was.
            let turned = CATransform3DConcat(t, CATransform3DMakeRotation(
                CGFloat(value - read(t)), axis == 0 ? 1 : 0, axis == 1 ? 1 : 0, (axis ?? 2) == 2 ? 1 : 0))
            result = turned
            (result.m41, result.m42, result.m43) = (t.m41, t.m42, t.m43)
        }
        return result
    }

    private init(kind: Kind, axis: Int?) {
        self.kind = kind
        self.axis = axis
    }
}

// MARK: - Presentation

extension CALayer {
    /// A copy of the layer with its animations applied at a time on the
    /// clock `LayerClock` reads. The time is turned into the layer's own
    /// time through its ancestors' begin times, speeds and offsets.
    final func presentation(atMediaTime time: CFTimeInterval) -> Self? {
        guard let shown = makePresentationCopy() else { return nil }
        let entries = state.animations
        guard !entries.isEmpty else { return shown }
        let local = convertTime(time, from: nil)
        // The copy is changed without asking for actions, which belong to the model.
        CATransaction.begin()
        CATransaction.disableActions = true
        defer { CATransaction.commit() }
        for entry in entries { shown.apply(entry.animation, atLocalTime: local) }
        return shown
    }

    /// The key paths an animation, or the animations of a group, change.
    private final func keyPaths(of animation: CAAnimation) -> [String] {
        if let property = animation as? CAPropertyAnimation { return property.keyPath.map { [$0] } ?? [] }
        if let group = animation as? CAAnimationGroup { return (group.animations ?? []).flatMap { keyPaths(of: $0) } }
        return []
    }

    /// Whether an animation that is removed on completion has finished by a time.
    final func hasFinished(_ animation: CAAnimation, atLocalTime time: CFTimeInterval) -> Bool {
        animation.isRemovedOnCompletion && animation._compatEndTime() <= time
    }

    /// Sets the values one animation gives at a time, as the values stand
    /// after the animations before it.
    private final func apply(_ animation: CAAnimation, atLocalTime time: CFTimeInterval) {
        guard !hasFinished(animation, atLocalTime: time) else { return }
        var models: [String: Any] = [:]
        for key in Set(keyPaths(of: animation)) {
            if let value = animatedValue(forKeyPath: key) { models[key] = value }
        }
        let values = animation._compatValues(atTime: time, modelValues: models)
        for key in values.keys.sorted() { setAnimatedValue(values[key], forKeyPath: key) }
    }

    /// The value a key path has now: numbers for the parts of a transform, the layer's own value otherwise.
    private final func animatedValue(forKeyPath key: String) -> Any? {
        if let part = TransformPart(key) { return NSNumber(value: part.read(state.transform)) }
        return value(forKeyPath: key)
    }

    private final func setAnimatedValue(_ value: Any?, forKeyPath key: String) {
        if let part = TransformPart(key) {
            guard let number = value as? NSNumber else { return }
            transform = part.write(number.doubleValue, into: state.transform)
        } else {
            setValue(value, forKeyPath: key)
        }
    }
}

// MARK: - The layer's animation methods

@objc(CALayerAnimations) @implementation
extension CALayer {
    /// Adds a copy of the animation; one under the same key is replaced. A zero begin time becomes the layer's time now.
    @objc(addAnimation:forKey:) func add(_ anim: CAAnimation, forKey key: String?) {
        guard let copy = anim.copy() as? CAAnimation else { return }
        if copy.beginTime == 0 { copy.beginTime = convertTime(LayerClock.now(), from: nil) }
        if let key, let old = state.animations.firstIndex(where: { $0.key == key }) {
            let replaced = state.animations.remove(at: old)
            replaced.animation.delegate?.animationDidStop?(replaced.animation, finished: false)
        }
        state.animations.append(AnimationEntry(key: key, animation: copy))
    }

    /// The animation under a key, if it is still there.
    @objc(animationForKey:) func animation(forKey key: String) -> CAAnimation? {
        dropFinishedAnimations()
        return state.animations.first { $0.key == key }?.animation
    }

    /// Removes the animation under a key; its delegate hears that it did not finish.
    @objc(removeAnimationForKey:) func removeAnimation(forKey key: String) {
        guard let index = state.animations.firstIndex(where: { $0.key == key }) else { return }
        let removed = state.animations.remove(at: index)
        removed.animation.delegate?.animationDidStop?(removed.animation, finished: false)
    }

    /// Removes every animation.
    @objc func removeAllAnimations() {
        let removed = state.animations
        state.animations = []
        for entry in removed { entry.animation.delegate?.animationDidStop?(entry.animation, finished: false) }
    }

    /// The keys of the animations still there, in the order they were added; nil if none has a key.
    @objc func animationKeys() -> [String]? {
        dropFinishedAnimations()
        let keys = state.animations.compactMap { $0.key }
        return keys.isEmpty ? nil : keys
    }

    /// Replaces the clock the layers read for the present time.
    @objc(_compatSetTimeSource:) class func _compatSetTimeSource(_ source: (() -> CFTimeInterval)?) {
        LayerClock.source = source
    }

    /// The time on the layers' clock.
    @objc class func _compatCurrentTime() -> CFTimeInterval { LayerClock.now() }

    /// The layer as presented at a time.
    @objc(_compatPresentationLayerAtTime:) func _compatPresentationLayer(atTime time: CFTimeInterval) -> Self? {
        presentation(atMediaTime: time)
    }

    /// Drops the animations that have ended and are set to go, telling their delegates they finished.
    @nonobjc private final func dropFinishedAnimations() {
        guard !state.animations.isEmpty else { return }
        let now = convertTime(LayerClock.now(), from: nil)
        let finished = state.animations.filter { hasFinished($0.animation, atLocalTime: now) }
        guard !finished.isEmpty else { return }
        state.animations.removeAll { entry in finished.contains { $0 === entry } }
        for entry in finished { entry.animation.delegate?.animationDidStop?(entry.animation, finished: true) }
    }
}
