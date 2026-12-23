import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel
import simd

// Skeletons and joint animation. Each object holds the engine's, and its arrays read and write that object's values, so a
// change through them is the skeleton's or the animation's.

private let skeletonPeers = Peers<MDLSkeleton>()
private let animationPeers = Peers<MDLPackedJointAnimation>()
private let bindPeers = Peers<MDLAnimationBindComponent>()

@objc @implementation extension MDLSkeleton {
    @nonobjc final var skeleton: ModelSkeleton
    @nonobjc final var bindArray: MDLMatrix4x4Array?
    @nonobjc final var restArray: MDLMatrix4x4Array?

    init(name: String, jointPaths: [String]) {
        skeleton = ModelSkeleton(name: name, jointPaths: jointPaths)
        super.init()
        self.name = name
        skeletonPeers.register(self, for: skeleton)
    }

    override init() {
        skeleton = ModelSkeleton(name: "", jointPaths: [])
        super.init()
        skeletonPeers.register(self, for: skeleton)
    }

    var jointPaths: [String] { skeleton.jointPaths }

    var jointBindTransforms: MDLMatrix4x4Array {
        if let bindArray { return bindArray }
        let skeleton = skeleton
        let array = MDLMatrix4x4Array(get: { skeleton.jointBindTransforms }, set: { skeleton.jointBindTransforms = $0 })
        bindArray = array
        return array
    }

    var jointRestTransforms: MDLMatrix4x4Array {
        if let restArray { return restArray }
        let skeleton = skeleton
        let array = MDLMatrix4x4Array(get: { skeleton.jointRestTransforms }, set: { skeleton.jointRestTransforms = $0 })
        restArray = array
        return array
    }

    // QUIRK: a copy has the name and joints, and transforms that are not set. Seen on macOS 27.0; pinned by testSkeletons in
    // Tests/main.swift.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { MDLSkeleton(name: name, jointPaths: jointPaths) }
}

extension MDLSkeleton {
    static func peer(of engine: ModelSkeleton) -> MDLSkeleton {
        if let peer = skeletonPeers.peer(of: engine, holds: { $0.skeleton === engine }) { return peer }
        let peer = MDLSkeleton()
        peer.skeleton = engine
        peer.name = engine.name
        skeletonPeers.register(peer, for: engine)
        return peer
    }
}

@objc @implementation extension MDLPackedJointAnimation {
    @nonobjc final var animation: ModelPackedJointAnimation
    @nonobjc final var translationArray: MDLAnimatedVector3Array?
    @nonobjc final var rotationArray: MDLAnimatedQuaternionArray?
    @nonobjc final var scaleArray: MDLAnimatedVector3Array?

    init(name: String, jointPaths: [String]) {
        animation = ModelPackedJointAnimation(name: name, jointPaths: jointPaths)
        super.init()
        self.name = name
        animationPeers.register(self, for: animation)
    }

    override init() {
        animation = ModelPackedJointAnimation(name: "", jointPaths: [])
        super.init()
        animationPeers.register(self, for: animation)
    }

    var jointPaths: [String] { animation.jointPaths }

    var translations: MDLAnimatedVector3Array {
        if let translationArray { return translationArray }
        let array = MDLAnimatedVector3Array(elementCount: 0)
        array.keys = animation.sharedKeys(\.translations)
        translationArray = array
        return array
    }

    var rotations: MDLAnimatedQuaternionArray {
        if let rotationArray { return rotationArray }
        let array = MDLAnimatedQuaternionArray(elementCount: 0)
        array.keys = animation.sharedRotationKeys()
        rotationArray = array
        return array
    }

    var scales: MDLAnimatedVector3Array {
        if let scaleArray { return scaleArray }
        let array = MDLAnimatedVector3Array(elementCount: 0)
        array.keys = animation.sharedKeys(\.scales)
        scaleArray = array
        return array
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = MDLPackedJointAnimation(name: name, jointPaths: jointPaths)
        copy.animation.translations = animation.translations
        copy.animation.rotations = animation.rotations
        copy.animation.scales = animation.scales
        return copy
    }
}

extension MDLPackedJointAnimation {
    static func peer(of engine: ModelPackedJointAnimation) -> MDLPackedJointAnimation {
        if let peer = animationPeers.peer(of: engine, holds: { $0.animation === engine }) { return peer }
        let peer = MDLPackedJointAnimation()
        peer.animation = engine
        peer.name = engine.name
        animationPeers.register(peer, for: engine)
        return peer
    }
}

/// Binds an object to a skeleton and its animation. The engine's component holds the bind in single precision; the object keeps
/// the transform a program set, and its own joint animation object.
@objc @implementation extension MDLAnimationBindComponent {
    @nonobjc final var engine: ModelAnimationBindComponent
    @nonobjc final var bindTransform: matrix_double4x4?
    @nonobjc final var skeletonObject: MDLSkeleton?
    @nonobjc final var animationObject: (any MDLJointAnimation)?

    override init() {
        engine = ModelAnimationBindComponent()
        super.init()
        bindPeers.register(self, for: engine)
    }

    var skeleton: MDLSkeleton? {
        get { engine.skeleton.map(MDLSkeleton.peer) }
        set {
            skeletonObject = newValue
            engine.skeleton = newValue?.skeleton
        }
    }

    var jointAnimation: (any MDLJointAnimation)? {
        get { (engine.jointAnimation as? ModelPackedJointAnimation).map(MDLPackedJointAnimation.peer) ?? animationObject }
        set {
            animationObject = newValue
            engine.jointAnimation = (newValue as? MDLPackedJointAnimation)?.animation
        }
    }

    var jointPaths: [String]? { get { engine.jointPaths } set { engine.jointPaths = newValue } }

    var geometryBindTransform: matrix_double4x4 {
        get { bindTransform ?? matrix_double4x4(doubles: engine.geometryBindTransform.doubles) }
        set {
            bindTransform = newValue
            engine.geometryBindTransform = Matrix4x4(doubles: newValue.doubles[...])
        }
    }

    // QUIRK: a copy has the skeleton, animation and transform, not the joint paths. Seen on macOS 27.0; pinned by testSkeletons
    // in Tests/main.swift.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = MDLAnimationBindComponent()
        copy.engine.skeleton = engine.skeleton
        copy.engine.jointAnimation = engine.jointAnimation
        copy.engine.geometryBindTransform = engine.geometryBindTransform
        copy.bindTransform = bindTransform
        copy.skeletonObject = skeletonObject
        copy.animationObject = animationObject
        return copy
    }
}

extension MDLAnimationBindComponent {
    static func peer(of engine: ModelAnimationBindComponent) -> MDLAnimationBindComponent {
        if let peer = bindPeers.peer(of: engine, holds: { $0.engine === engine }) { return peer }
        let peer = MDLAnimationBindComponent()
        peer.engine = engine
        bindPeers.register(peer, for: engine)
        return peer
    }
}
