import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteGraph
import SpriteScene
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKTileSet {
    /// Makes a grid tile set from the groups.
    @objc(initWithTileGroups:) init(tileGroups: [SKTileGroup]) {
        super.init()
        self.tileGroups = tileGroups
    }
    /// Makes a tile set of the given layout from the groups.
    @objc(initWithTileGroups:tileSetType:) init(tileGroups: [SKTileGroup], tileSetType: SKTileSetType) {
        super.init()
        self.tileGroups = tileGroups
        type = tileSetType
    }
    /// Loads the tile set of this name from the app's resources; only its name and layout are restored.
    @objc(tileSetNamed:) convenience init?(named name: String) {
        self.init()
        guard configure(name: name) else { return nil }
    }
    /// Loads a tile set from a file; only its name and layout are restored.
    @objc(tileSetFromURL:) convenience init?(from url: URL) {
        self.init()
        guard configure(url: url, named: nil) else { return nil }
    }
    var tileGroups: [SKTileGroup] = []
    var name: String? = nil
    var type: SKTileSetType = SKTileSetType(rawValue: 0)!
    var defaultTileGroup: SKTileGroup? = nil
    var defaultTileSize: CGSize = .zero
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    /// Returns a tile set with the same groups and settings.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = SKTileSet(tileGroups: tileGroups, tileSetType: type)
        copy.name = name
        copy.defaultTileGroup = defaultTileGroup
        copy.defaultTileSize = defaultTileSize
        return copy
    }
}

extension SKTileSet {
    /// Reads the tile set with this name from the app's bundles. Only its name and layout type are
    /// restored: the engine's reader keeps the tile definitions to itself, so the groups stay empty.
    @objc(sk_configureWithName:) final func configure(name: String) -> Bool {
        for resource in [name, "TileSets"] {
            if let url = SKMediaSources.find(resource, extension: "sks"), configure(url: url, named: name) { return true }
        }
        return false
    }
    /// Reads the tile set stored at the URL, the one called `name` if the file holds several.
    @objc(sk_configureWithURL:named:) final func configure(url: URL, named name: String?) -> Bool {
        guard let data = try? Data(contentsOf: url), let sets = try? SceneFileReader.tileSets(from: data), !sets.isEmpty else { return false }
        let chosen = name.flatMap { wanted in sets.first { $0.name == wanted } } ?? (name == nil ? sets[0] : nil)
        guard let archive = chosen else { return false }
        self.name = archive.name ?? name
        switch archive.layout {
        case .grid: type = SKTileSetType(rawValue: 0)!
        case .isometric: type = SKTileSetType(rawValue: 1)!
        case .hexagonalFlat: type = SKTileSetType(rawValue: 2)!
        case .hexagonalPointy: type = SKTileSetType(rawValue: 3)!
        }
        tileGroups = SKTileSet.groups(of: archive)
        return true
    }
}

extension SKTileSet {
    /// The tile groups a tile set archive describes, one tile definition per archived definition.
    @nonobjc final fileprivate class func groups(of archive: SpriteKitTileSetArchive) -> [SKTileGroup] {
        let definitions = archive.definitions.map { definition -> SKTileDefinition in
            let textures = definition.textures.map { archived -> SKTexture in
                let whole = SKTexture()
                if let pixels = archived.reference.image {
                    whole.engineTexture = TextureStore.shared.register(pixels)
                } else {
                    whole.configure(imageNamed: archived.reference.imageName)
                }
                let rect = archived.rect
                // The archive's rectangle starts at the top left; SpriteKit's starts at the bottom left.
                return SKTexture(rect: CGRect(x: CGFloat(rect.origin.x), y: CGFloat(1 - rect.origin.y - rect.size.y), width: CGFloat(rect.size.x), height: CGFloat(rect.size.y)), in: whole)
            }
            let made = SKTileDefinition(textures: textures, size: CGSize(definition.size), timePerFrame: CGFloat(definition.timePerFrame))
            made.flipHorizontally = definition.flipHorizontally
            made.flipVertically = definition.flipVertically
            return made
        }
        return archive.groups.map { members in
            SKTileGroup(tileDefinition: definitions[members.min() ?? 0])
        }.enumerated().map { index, group in
            let members = archive.groups[index].sorted().compactMap { $0 < definitions.count ? definitions[$0] : nil }
            if members.count > 1 { return SKTileGroup(rules: [SKTileGroupRule(adjacency: SKTileAdjacencyMask(rawValue: 0xFF), tileDefinitions: members)]) }
            return group
        }
    }
}
