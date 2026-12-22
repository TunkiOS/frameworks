import Foundation
import SceneCore
import SceneFormats
import SceneGL
import SceneGraph
import SceneSCN
import SceneSCNPhysics

// The names the public module uses for the parts of the portable engine. The engine's own are SceneKit's, which the public
// module has to itself.

public typealias EngineNode = SceneSCN.SCNNode
public typealias EngineScene = SceneSCN.SCNScene
public typealias EngineGeometry = SceneSCN.SCNGeometry
public typealias EngineGeometrySource = SceneSCN.SCNGeometrySource
public typealias EngineGeometryElement = SceneSCN.SCNGeometryElement
public typealias EngineMaterial = SceneSCN.SCNMaterial
public typealias EngineMaterialProperty = SceneSCN.SCNMaterialProperty
public typealias EngineLight = SceneSCN.SCNLight
public typealias EngineCamera = SceneSCN.SCNCamera
public typealias EngineConstraint = SceneSCN.SCNConstraint
public typealias EngineLookAtConstraint = SceneSCN.SCNLookAtConstraint
public typealias EngineBillboardConstraint = SceneSCN.SCNBillboardConstraint
public typealias EngineDistanceConstraint = SceneSCN.SCNDistanceConstraint
public typealias EngineAccelerationConstraint = SceneSCN.SCNAccelerationConstraint
public typealias EngineTransformConstraint = SceneSCN.SCNTransformConstraint
public typealias EngineParticleSystem = SceneSCN.SCNParticleSystem
public typealias EngineParticlePropertyController = SceneSCN.SCNParticlePropertyController
public typealias EngineRenderer = SceneSCN.SCNRenderer
public typealias EngineVector3 = SceneSCN.SCNVector3
public typealias EngineVector4 = SceneSCN.SCNVector4
public typealias EngineMatrix4 = SceneSCN.SCNMatrix4
public typealias EngineHitTestResult = SceneSCN.SCNHitTestResult
public typealias EngineHitTestOption = SceneSCN.SCNHitTestOption
public typealias EngineBillboardAxis = SceneSCN.SCNBillboardAxis
public typealias EngineShaderModifierEntryPoint = SceneSCN.SCNShaderModifierEntryPoint
public typealias EngineParticleBlendMode = SceneSCN.SCNParticleBlendMode
public typealias EngineParticleBirthLocation = SceneSCN.SCNParticleBirthLocation
public typealias EngineParticleBirthDirection = SceneSCN.SCNParticleBirthDirection
public typealias EngineParticleOrientationMode = SceneSCN.SCNParticleOrientationMode
public typealias EngineParticleSortingMode = SceneSCN.SCNParticleSortingMode
public typealias EngineParticleInputMode = SceneSCN.SCNParticleInputMode
public typealias EngineWrapMode = SceneSCN.SCNWrapMode
public typealias EngineFilterMode = SceneSCN.SCNFilterMode
public typealias EngineBlendMode = SceneSCN.SCNBlendMode
public typealias EngineCullMode = SceneSCN.SCNCullMode
public typealias EngineTransparencyMode = SceneSCN.SCNTransparencyMode
public typealias EngineFillMode = SceneSCN.SCNFillMode
public typealias EngineCameraProjectionDirection = SceneSCN.SCNCameraProjectionDirection
public typealias EngineAntialiasingMode = SceneSCN.SCNAntialiasingMode
public typealias EnginePhysicsBody = SceneSCNPhysics.SCNPhysicsBody
public typealias EnginePhysicsBodyType = SceneSCNPhysics.SCNPhysicsBodyType
public typealias EnginePhysicsShape = SceneSCNPhysics.SCNPhysicsShape
public typealias EnginePhysicsWorld = SceneSCNPhysics.SCNPhysicsWorld
public typealias EnginePhysicsBehavior = SceneSCNPhysics.SCNPhysicsBehavior
public typealias EnginePhysicsHingeJoint = SceneSCNPhysics.SCNPhysicsHingeJoint
public typealias EnginePhysicsBallSocketJoint = SceneSCNPhysics.SCNPhysicsBallSocketJoint
public typealias EnginePhysicsSliderJoint = SceneSCNPhysics.SCNPhysicsSliderJoint
public typealias EnginePhysicsContact = SceneSCNPhysics.SCNPhysicsContact
public typealias EnginePhysicsContactDelegate = SceneSCNPhysics.SCNPhysicsContactDelegate
public typealias EngineBasicAnimation = SceneSCN.CABasicAnimation
public typealias EngineKeyframeAnimation = SceneSCN.CAKeyframeAnimation
public typealias EnginePropertyAnimation = SceneSCN.CAPropertyAnimation
public typealias EngineImage = SceneCore.ImageBuffer
public typealias EngineUniform = SceneCore.ShaderUniformValue

/// A scene read from a file's bytes, by what they are or by the file's name.
public func readEngineScene(_ bytes: [UInt8], url: URL?) throws -> EngineScene {
    let isPropertyList = bytes.starts(with: Array("bplist00".utf8))
    guard let url, !(isPropertyList && url.pathExtension.lowercased() != "scn") else {
        return EngineScene(wrapping: try SCNArchiveDecoder().decodeScene(bytes))
    }
    let file = SceneAssetFile(url: url)
    file.skipsMissingTextures = true
    return EngineScene(wrapping: try file.load())
}

/// The names of the files `readEngineScene` reads.
public let engineSceneExtensions = ["scn", "usdz", "usda", "usdc", "usd", "dae", "obj", "gltf", "glb", "stl", "ply", "abc"]

/// A property with a value that the engine changed as the frame moved on, for the public module to look at.
extension EngineNode {

    /// The body the engine moves the node with, and its simulation's own.
    public var enginePhysicsBody: EnginePhysicsBody? {
        get { physicsBody }
        set { physicsBody = newValue }
    }
}

extension EngineScene {

    public var enginePhysicsWorld: EnginePhysicsWorld { physicsWorld }

    /// Moves constraints, particles and bodies on. A step of no time still applies constraints.
    public func advance(by seconds: Double) {
        sceneGraphScene.update(by: .nanoseconds(max(Int64(seconds * 1e9), 1)))
    }
}

// Geometries the engine knows the solids of.
public typealias EngineSphere = SceneSCN.SCNSphere
public typealias EngineBox = SceneSCN.SCNBox
public typealias EngineCapsule = SceneSCN.SCNCapsule
public typealias EngineFloor = SceneSCN.SCNFloor
