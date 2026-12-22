import Foundation
import SpriteCore
import SpriteGraph
import SpriteKitPrivate
import SpritePhysics

/// The engine scene behind an SKScene. It passes the engine's per-frame and
/// view callbacks to the SKScene, and to its delegate when it has one.
final class SKHostedScene: SpriteGraph.Scene {
    /// The SKPhysicsWorld that wraps this scene's engine world, made when first asked for.
    var physicsWrapper: SKPhysicsWorld?

    override init(size: Vector2) {
        super.init(size: size)
        // SpriteKit's world: gravity of 9.8 meters a second squared at 150 points to the meter, and
        // bodies pushed only by what their own collision masks name.
        physicsWorld.gravity = PhysicsUnits.engineGravity(Vector2(0, -9.8))
        physicsWorld.collisionRule = .oneSided
        audioOutput = SKAudioEngineOutput(scene: self)
        videoOutput = SKAVVideoOutput()
    }

    private var host: SKScene? { owner as? SKScene }
    private var clock: TimeInterval { ProcessInfo.processInfo.systemUptime }

    override func update(_ deltaTime: Duration) {
        guard let scene = host else { return }
        if let delegate = scene.delegate, delegate.responds(to: #selector(SKSceneDelegate.update(_:for:))) {
            delegate.update?(clock, for: scene)
        } else {
            scene.update(clock)
        }
    }

    override func didEvaluateActions() {
        guard let scene = host else { return }
        if let delegate = scene.delegate, delegate.responds(to: #selector(SKSceneDelegate.didEvaluateActions(for:))) {
            delegate.didEvaluateActions?(for: scene)
        } else {
            scene.didEvaluateActions()
        }
    }

    override func didSimulatePhysics() {
        guard let scene = host else { return }
        if let delegate = scene.delegate, delegate.responds(to: #selector(SKSceneDelegate.didSimulatePhysics(for:))) {
            delegate.didSimulatePhysics?(for: scene)
        } else {
            scene.didSimulatePhysics()
        }
    }

    override func didApplyConstraints() {
        guard let scene = host else { return }
        if let delegate = scene.delegate, delegate.responds(to: #selector(SKSceneDelegate.didApplyConstraints(for:))) {
            delegate.didApplyConstraints?(for: scene)
        } else {
            scene.didApplyConstraints()
        }
    }

    override func didFinishUpdate() {
        guard let scene = host else { return }
        if let delegate = scene.delegate, delegate.responds(to: #selector(SKSceneDelegate.didFinishUpdate(for:))) {
            delegate.didFinishUpdate?(for: scene)
        } else {
            scene.didFinishUpdate()
        }
    }

    override func didChangeSize(_ oldSize: Vector2) {
        host?.didChangeSize(CGSize(oldSize))
    }

    override func didMove(toViewOfSize size: Vector2) {
        (audioOutput as? SKAudioEngineOutput)?.attachSources()
        host?.startAudio()
        if let scene = host, let view = scene.view { scene.didMove(to: view) }
    }

    override func willMoveFromView() {
        host?.stopAudio()
        if let scene = host, let view = scene.view { scene.willMove(from: view) }
    }
}
