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
extension SKTileGroup {
    /// Returns a group with no rules, which leaves a cell empty.
    @objc(emptyTileGroup) class func empty() -> Self { self.init() }
    /// Makes a group that always places the one definition.
    @objc(initWithTileDefinition:) init(tileDefinition: SKTileDefinition) {
        super.init()
        // One rule that applies whatever the neighbours are.
        rules = [SKTileGroupRule(adjacency: SKTileAdjacencyMask(rawValue: 0xFF), tileDefinitions: [tileDefinition])]
    }
    /// Makes a group that chooses among the rules by the cell's neighbours.
    @objc(initWithRules:) init(rules: [SKTileGroupRule]) {
        super.init()
        self.rules = rules
    }
    var rules: [SKTileGroupRule] = []
    var name: String? = nil
    @objc(init) public required override init() { super.init() }
    /// Reads the group's name and rules.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readArchive(coder)
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the group's name and rules.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { writeArchive(coder) }
    /// Returns a group with the same rules.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = SKTileGroup(rules: rules)
        copy.name = name
        return copy
    }
}
