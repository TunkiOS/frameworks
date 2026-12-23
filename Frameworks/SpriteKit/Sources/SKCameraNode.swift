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
extension SKCameraNode {
    @objc(containsNode:) func contains(_ node: SKNode) -> Bool { (engineNode as? SpriteGraph.Camera)?.contains(node.engineNode) ?? false }
    @objc(containedNodeSet) func containedNodeSet() -> Set<SKNode> { Set((engineNode as? SpriteGraph.Camera)?.containedNodes().compactMap { $0.owner as? SKNode } ?? []) }
    @objc(init) public required override init() {
        super.init()
        installEngineNode()
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKCameraNode {
    @objc(sk_installEngineNode) override func installEngineNode() {
        let camera = SpriteGraph.Camera()
        camera.retainedOwner = self
        engineNode = camera
    }
}
