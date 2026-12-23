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
import simd
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKLightNode {
    @nonobjc final fileprivate var light: SpriteGraph.LightNode { engineNode as! SpriteGraph.LightNode }
    @nonobjc final fileprivate var lightColorReference: SKColor = SKColor.white
    @nonobjc final fileprivate var ambientColorReference: SKColor = SKColor(red: 0, green: 0, blue: 0, alpha: 1)
    @nonobjc final fileprivate var shadowColorReference: SKColor = SKColor(red: 0, green: 0, blue: 0, alpha: 0.5)
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { light.isEnabled }
        @objc(setEnabled:) set { light.isEnabled = newValue }
    }
    var lightColor: SKColor { get { lightColorReference } set { lightColorReference = newValue; light.lightColor = newValue.engine } }
    var ambientColor: SKColor { get { ambientColorReference } set { ambientColorReference = newValue; light.ambientColor = newValue.engine } }
    var shadowColor: SKColor { get { shadowColorReference } set { shadowColorReference = newValue; light.shadowColor = newValue.engine } }
    var falloff: CGFloat { get { CGFloat(light.falloff) } set { light.falloff = Float(newValue) } }
    var categoryBitMask: UInt32 { get { light.categoryBitMask } set { light.categoryBitMask = newValue } }
    @objc(init) public required override init() {
        super.init()
        install()
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKLightNode {
    /// Replaces the engine node with a light node.
    @nonobjc final fileprivate func install() {
        let node = SpriteGraph.LightNode()
        node.retainedOwner = self
        engineNode = node
    }
}

extension SKLightNode {
    @objc(sk_installEngineNode) override func installEngineNode() { install() }
}
