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
extension SKTileSet {
    @objc(initWithTileGroups:) init(tileGroups: [SKTileGroup]) { super.init() }
    @objc(initWithTileGroups:tileSetType:) init(tileGroups: [SKTileGroup], tileSetType: SKTileSetType) { super.init() }
    @objc(tileSetNamed:) convenience init?(named name: String) { self.init() }
    @objc(tileSetFromURL:) convenience init?(from url: URL) { self.init() }
    var tileGroups: [SKTileGroup] = []
    var name: String? = nil
    var type: SKTileSetType = SKTileSetType(rawValue: 0)!
    var defaultTileGroup: SKTileGroup? = nil
    var defaultTileSize: CGSize = .zero
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
