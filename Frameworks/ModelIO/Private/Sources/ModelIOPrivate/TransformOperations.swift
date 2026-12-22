import SceneCore
import SceneModel

extension ModelTransformOp {
    /// The kind of value an operation animates.
    public enum ValueKind: Sendable {
        case scalar, vector, quaternion, matrix
    }

    /// The kind of the operation's values.
    public var valueKind: ValueKind {
        switch values {
        case .scalar: .scalar
        case .vector: .vector
        case .quaternion: .quaternion
        case .matrix: .matrix
        }
    }

    /// The operation's keys, read and written where the operation keeps them, so a change through them is the
    /// operation's.
    public func sharedKeys() -> any KeyStore {
        switch valueKind {
        case .scalar:
            ValueKeys<Float>(width: 1, get: { if case .scalar(let keys) = self.values { keys } else { AnimatedValue() } },
                             set: { self.values = .scalar($0) })
        case .vector:
            ValueKeys<SIMD3<Float>>(width: 3, get: { if case .vector(let keys) = self.values { keys } else { AnimatedValue() } },
                                    set: { self.values = .vector($0) })
        case .quaternion:
            ValueKeys<Quaternion>(width: 4, get: { if case .quaternion(let keys) = self.values { keys } else { AnimatedValue() } },
                                  set: { self.values = .quaternion($0) })
        case .matrix:
            ValueKeys<Matrix4x4>(width: 16, get: { if case .matrix(let keys) = self.values { keys } else { AnimatedValue() } },
                                 set: { self.values = .matrix($0) })
        }
    }
}

extension ModelTransformStack {
    /// A stack of copies of the operations, each with keys of its own.
    public func copy() -> ModelTransformStack {
        let copy = ModelTransformStack()
        for operation in operations {
            copy.add(ModelTransformOp(name: operation.name, kind: operation.kind, isInverse: operation.isInverse,
                                      values: operation.values))
        }
        copy.resetsTransform = resetsTransform
        return copy
    }
}

extension ModelTransform {
    /// A transform with the same keys.
    public func copy() -> ModelTransform {
        let copy = ModelTransform()
        func keys(_ channel: AnimatedValue<SIMD3<Float>>, _ set: (SIMD3<Float>, Double) -> Void) {
            for (time, value) in zip(channel.times, channel.values) { set(value, time) }
        }
        keys(translationValues, copy.setTranslation)
        keys(rotationValues, copy.setRotation)
        keys(shearValues, copy.setShear)
        keys(scaleValues, copy.setScale)
        copy.resetsTransform = resetsTransform
        return copy
    }
}

extension ModelPackedJointAnimation {
    /// The keys of the joints' translations or scales, read and written where the animation keeps them.
    public func sharedKeys(_ path: ReferenceWritableKeyPath<ModelPackedJointAnimation, AnimatedArray<SIMD3<Float>>>) -> any KeyStore {
        ArrayKeys(components: 3, get: { self[keyPath: path] }, set: { self[keyPath: path] = $0 })
    }

    /// The keys of the joints' rotations, read and written where the animation keeps them.
    public func sharedRotationKeys() -> any KeyStore {
        ArrayKeys(components: 4, get: { self.rotations }, set: { self.rotations = $0 })
    }
}
