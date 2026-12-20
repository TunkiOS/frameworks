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
        let scene = SKHostedScene(size: size.vector)
        scene.owner = self
        engineNode = scene
    }
    @objc(sceneDidLoad) func sceneDidLoad() {}
    @nonobjc final private var engineScene: SpriteGraph.Scene { engineNode as! SpriteGraph.Scene }
    var size: CGSize { get { CGSize(engineScene.size) } set { engineScene.size = newValue.vector } }
    var scaleMode: SKSceneScaleMode {
        get {
            switch engineScene.scaleMode {
            case .fill: return SKSceneScaleMode(rawValue: 0)!
            case .aspectFill: return SKSceneScaleMode(rawValue: 1)!
            case .aspectFit: return SKSceneScaleMode(rawValue: 2)!
            case .resizeFill: return SKSceneScaleMode(rawValue: 3)!
            }
        }
        set {
            switch newValue.rawValue {
            case 0: engineScene.scaleMode = .fill
            case 1: engineScene.scaleMode = .aspectFill
            case 2: engineScene.scaleMode = .aspectFit
            default: engineScene.scaleMode = .resizeFill
            }
        }
    }
    weak var camera: SKCameraNode? {
        get { engineScene.camera?.owner as? SKCameraNode }
        set { engineScene.camera = newValue?.engineNode as? SpriteGraph.Camera }
    }
    weak var listener: SKNode? {
        get { engineScene.listener?.owner as? SKNode }
        set { engineScene.listener = newValue?.engineNode }
    }
    var audioEngine: AVAudioEngine { AVAudioEngine() }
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
        let scene = SKHostedScene(size: .zero)
        scene.owner = self
        engineNode = scene
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
