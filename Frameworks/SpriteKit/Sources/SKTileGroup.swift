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
    @objc(emptyTileGroup) class func empty() -> Self { self.init() }
    @objc(initWithTileDefinition:) init(tileDefinition: SKTileDefinition) { super.init() }
    @objc(initWithRules:) init(rules: [SKTileGroupRule]) { super.init() }
    var rules: [SKTileGroupRule] = []
    var name: String? = nil
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
