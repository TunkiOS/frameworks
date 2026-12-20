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
    /// Makes a rule that applies when the neighbours are as the mask says, placing one of the definitions.
    @objc(initWithAdjacency:tileDefinitions:) init(adjacency: SKTileAdjacencyMask, tileDefinitions: [SKTileDefinition]) {
        super.init()
        self.adjacency = adjacency
        self.tileDefinitions = tileDefinitions
    }
    var adjacency: SKTileAdjacencyMask = SKTileAdjacencyMask(rawValue: 0)
    var tileDefinitions: [SKTileDefinition] = []
    var name: String? = nil
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    /// Returns a rule with the same pattern and definitions.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = SKTileGroupRule(adjacency: adjacency, tileDefinitions: tileDefinitions)
        copy.name = name
        return copy
    }
}
