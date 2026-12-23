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
extension SKCropNode {
    @nonobjc final fileprivate var maskReference: SKNode?
    var maskNode: SKNode? {
        get { maskReference }
        set { maskReference = newValue; (engineNode as? SpriteGraph.CropNode)?.maskNode = newValue?.engineNode }
    }
    @objc(init) public required override init() {
        super.init()
        install()
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKCropNode {
    /// Replaces the engine node with a crop node.
    @nonobjc final fileprivate func install() {
        let node = SpriteGraph.CropNode()
        node.retainedOwner = self
        engineNode = node
    }
}

extension SKCropNode {
    @objc(sk_installEngineNode) override func installEngineNode() { install() }
}
