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
extension SKView {
    @nonobjc private var _isPaused: Bool = false
    @objc(paused) var isPaused: Bool { @objc(isPaused) get { _isPaused } @objc(setPaused:) set { _isPaused = newValue } }
    var showsFPS: Bool = false
    var showsDrawCount: Bool = false
    var showsNodeCount: Bool = false
    var showsQuadCount: Bool = false
    var showsPhysics: Bool = false
    var showsFields: Bool = false
    @nonobjc private var _isAsynchronous: Bool = false
    @objc(asynchronous) var isAsynchronous: Bool { @objc(isAsynchronous) get { _isAsynchronous } @objc(setAsynchronous:) set { _isAsynchronous = newValue } }
    var allowsTransparency: Bool = false
    var ignoresSiblingOrder: Bool = false
    var shouldCullNonVisibleNodes: Bool = false
    var preferredFramesPerSecond: Int = 0
    var disableDepthStencilBuffer: Bool = false
    weak var delegate: (any SKViewDelegate)?
    var frameInterval: Int = 0
    var preferredFrameRate: Float = 0
    @objc(presentScene:) func presentScene(_ scene: SKScene?) {}
    @objc(presentScene:transition:) func presentScene(_ scene: SKScene, transition: SKTransition) {}
    var scene: SKScene? { nil }
    @objc(textureFromNode:) func texture(from node: SKNode) -> SKTexture? { nil }
    @objc(textureFromNode:crop:) func texture(from node: SKNode, crop: CGRect) -> SKTexture? { nil }
    @objc(convertPoint:toScene:) func convert(_ point: CGPoint, to scene: SKScene) -> CGPoint { .zero }
    @objc(convertPoint:fromScene:) func convert(_ point: CGPoint, from scene: SKScene) -> CGPoint { .zero }
#if os(macOS) && !targetEnvironment(macCatalyst)
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
#endif
}
