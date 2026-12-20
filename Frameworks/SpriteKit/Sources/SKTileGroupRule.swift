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
extension SKTileGroupRule {
    @objc(initWithAdjacency:tileDefinitions:) init(adjacency: SKTileAdjacencyMask, tileDefinitions: [SKTileDefinition]) { super.init() }
    var adjacency: SKTileAdjacencyMask = SKTileAdjacencyMask(rawValue: 0)
    var tileDefinitions: [SKTileDefinition] = []
    var name: String? = nil
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
