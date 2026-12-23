import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKScene {
    @objc(initWithSize:) init(size: CGSize) {
        super.init()
        install(SKHostedScene(size: size.vector))
        if !SKSceneArchiveLoader.isMakingScene { sceneDidLoad() }
    }
    @objc(sceneDidLoad) func sceneDidLoad() {}
    @nonobjc final private var engineScene: SpriteGraph.Scene { engineNode as! SpriteGraph.Scene }
    var size: CGSize { get { CGSize(engineScene.size) } set { engineScene.size = newValue.vector } }
    var scaleMode: SKSceneScaleMode {
        get { SKSceneScaleMode(rawValue: SceneScaleModeCode(engineScene.scaleMode).rawValue)! }
        set { engineScene.scaleMode = SceneScaleModeCode(code: newValue.rawValue).engine }
    }
    weak var camera: SKCameraNode? {
        get { engineScene.camera?.owner as? SKCameraNode }
        set { engineScene.camera = newValue?.engineNode as? SpriteGraph.Camera }
    }
    weak var listener: SKNode? {
        get { engineScene.listener?.owner as? SKNode }
        set { engineScene.listener = newValue?.engineNode }
    }
    @nonobjc final fileprivate var engineForAudio: AVAudioEngine?
    @nonobjc final fileprivate var environmentForAudio: AVAudioEnvironmentNode?
    /// The audio engine the scene's audio nodes play through, made when first asked for. Its
    /// environment node places each audio node's sound and feeds the main mixer; the engine runs
    /// while the scene is presented.
    var audioEngine: AVAudioEngine {
        if let engineForAudio { return engineForAudio }
        let made = AVAudioEngine()
        let environment = AVAudioEnvironmentNode()
        made.attach(environment)
        made.connect(environment, to: made.mainMixerNode, format: nil)
        engineForAudio = made
        environmentForAudio = environment
        return made
    }
    /// The node of ``audioEngine`` that audio nodes connect to.
    @nonobjc final var audioEnvironment: AVAudioEnvironmentNode {
        _ = audioEngine
        return environmentForAudio!
    }
    /// Starts the audio engine, as presenting the scene does. A machine without audio output
    /// leaves it stopped, and the scene plays nothing.
    @nonobjc final func startAudio() {
        let engine = audioEngine
        if !engine.isRunning { try? engine.start() }
    }
    /// Stops the audio engine, as the scene leaving its view does.
    @nonobjc final func stopAudio() {
        engineForAudio?.stop()
    }
    var backgroundColor: SKColor { get { SKColor(engine: engineScene.backgroundColor) } set { engineScene.backgroundColor = newValue.engine } }
    weak var delegate: (any SKSceneDelegate)?
    var anchorPoint: CGPoint { get { CGPoint(engineScene.anchorPoint) } set { engineScene.anchorPoint = newValue.vector } }
    var physicsWorld: SKPhysicsWorld { SKPhysicsWorld.wrapper(for: engineScene) }
    weak var view: SKView?
    @objc(convertPointFromView:) func convertPoint(fromView point: CGPoint) -> CGPoint { CGPoint(engineScene.convertPoint(fromView: point.vector)) }
    @objc(convertPointToView:) func convertPoint(toView point: CGPoint) -> CGPoint { CGPoint(engineScene.convertPoint(toView: point.vector)) }
    @objc(update:) func update(_ currentTime: TimeInterval) {}
    @objc(didEvaluateActions) func didEvaluateActions() {}
    @objc(didSimulatePhysics) func didSimulatePhysics() {}
    @objc(didApplyConstraints) func didApplyConstraints() {}
    @objc(didFinishUpdate) func didFinishUpdate() {}
    @objc(didMoveToView:) func didMove(to view: SKView) {}
    @objc(willMoveFromView:) func willMove(from view: SKView) {}
    @objc(didChangeSize:) func didChangeSize(_ oldSize: CGSize) {}
    @objc(init) public required override init() {
        super.init()
        // QUIRK: a scene made without a size is one point wide and high, and every new scene is told that it loaded
        // before its initializer returns. Observed on macOS 27.0 with a subclass; pinned by the node archive checks
        // in Tests/ArchiveTests.swift.
        install(SKHostedScene(size: Vector2(1, 1)))
        if !SKSceneArchiveLoader.isMakingScene { sceneDidLoad() }
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKScene {
    @nonobjc final fileprivate func install(_ scene: SKHostedScene) {
        scene.retainedOwner = self
        scene.scaleMode = SceneScaleModeCode.initial.engine
        engineNode = scene
    }

    @objc(sk_installEngineNode) override func installEngineNode() { install(SKHostedScene(size: .zero)) }
}
