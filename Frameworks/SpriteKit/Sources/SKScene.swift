import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKScene {
    @objc(initWithSize:) init(size: CGSize) { super.init() }
    @objc(sceneDidLoad) func sceneDidLoad() {}
    var size: CGSize = .zero
    var scaleMode: SKSceneScaleMode = SKSceneScaleMode(rawValue: 0)!
    weak var camera: SKCameraNode?
    weak var listener: SKNode?
    var audioEngine: AVAudioEngine { AVAudioEngine() }
    var backgroundColor: SKColor = SKColor.clear
    weak var delegate: (any SKSceneDelegate)?
    var anchorPoint: CGPoint = .zero
    var physicsWorld: SKPhysicsWorld { SKPhysicsWorld() }
    weak var view: SKView?
    @objc(convertPointFromView:) func convertPoint(fromView point: CGPoint) -> CGPoint { .zero }
    @objc(convertPointToView:) func convertPoint(toView point: CGPoint) -> CGPoint { .zero }
    @objc(update:) func update(_ currentTime: TimeInterval) {}
    @objc(didEvaluateActions) func didEvaluateActions() {}
    @objc(didSimulatePhysics) func didSimulatePhysics() {}
    @objc(didApplyConstraints) func didApplyConstraints() {}
    @objc(didFinishUpdate) func didFinishUpdate() {}
    @objc(didMoveToView:) func didMove(to view: SKView) {}
    @objc(willMoveFromView:) func willMove(from view: SKView) {}
    @objc(didChangeSize:) func didChangeSize(_ oldSize: CGSize) {}
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
