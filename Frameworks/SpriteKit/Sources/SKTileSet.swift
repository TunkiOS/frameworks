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
        defaultTileSize = SKTileSet.firstDefinitionSize(of: tileGroups)
    }
    /// Makes a tile set of the given layout from the groups.
    @objc(initWithTileGroups:tileSetType:) init(tileGroups: [SKTileGroup], tileSetType: SKTileSetType) {
        super.init()
        self.tileGroups = tileGroups
        type = tileSetType
        defaultTileSize = SKTileSet.firstDefinitionSize(of: tileGroups)
    }
    /// Loads the tile set of this name from the app's resources: the first `.sks` file whose root is a
    /// tile set of that name, with its groups, rules and definitions.
    @objc(tileSetNamed:) convenience init?(named name: String) {
        self.init()
        guard configure(name: name) else { return nil }
    }
    /// Loads the tile set a file holds as its root.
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
    /// Reads the set's groups, layout and default tile.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readArchive(coder)
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the set's groups, layout and default tile.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { writeArchive(coder) }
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
    /// The size of the first definition in the groups, which a new set suggests for its maps.
    ///
    /// QUIRK: a set made from groups suggests its first definition's size as `defaultTileSize`;
    /// observed on macOS 27, pinned by the tile set tests in Tests/main.swift.
    @nonobjc final class func firstDefinitionSize(of groups: [SKTileGroup]) -> CGSize {
        for group in groups {
            for rule in group.rules { if let first = rule.tileDefinitions.first { return first.size } }
        }
        return .zero
    }

    /// Reads the tile set with this name from the first `.sks` resource whose root is a tile set of
    /// that name.
    @objc(sk_configureWithName:) final func configure(name: String) -> Bool {
        guard let archive = SKTileSet.archive(named: name, includingArrays: false) else { return false }
        _ = install(archive, texture: SKTexture.archived)
        return true
    }
    /// Reads the tile set stored at the URL as its root.
    @objc(sk_configureWithURL:named:) final func configure(url: URL, named name: String?) -> Bool {
        guard let data = try? Data(contentsOf: url), let archive = SceneFileReader.standaloneTileSet(from: data) else { return false }
        _ = install(archive, texture: SKTexture.archived)
        return true
    }

    /// The tile set of a name in the app's `.sks` resources: a file whose root is that set, else, when
    /// `includingArrays`, one in a file of several sets.
    @nonobjc static func archive(named name: String, includingArrays: Bool) -> SpriteKitTileSetArchive? {
        let files = SKContentResources.finder.resources(withExtension: "sks")
        for url in files {
            guard let data = try? Data(contentsOf: url), let set = SceneFileReader.standaloneTileSet(from: data), set.name == name else { continue }
            return set
        }
        guard includingArrays else { return nil }
        for url in files {
            guard let data = try? Data(contentsOf: url), let sets = try? SceneFileReader.tileSets(from: data),
                  let set = sets.first(where: { $0.name == name }) else { continue }
            return set
        }
        return nil
    }

    /// Takes an archived set's name, layout, groups, rules and definitions; definitions shared by groups
    /// stay one object. Returns the definitions in the archive's order, which maps' cells number.
    @nonobjc final func install(_ archive: SpriteKitTileSetArchive, texture: (ArchiveTexture) -> SKTexture) -> [SKTileDefinition] {
        name = archive.name
        switch archive.layout {
        case .grid: type = SKTileSetType(rawValue: 0)!
        case .isometric: type = SKTileSetType(rawValue: 1)!
        case .hexagonalFlat: type = SKTileSetType(rawValue: 2)!
        case .hexagonalPointy: type = SKTileSetType(rawValue: 3)!
        }
        let definitions = archive.definitions.map { archived -> SKTileDefinition in
            let made = SKTileDefinition(textures: archived.textures.map(texture), size: CGSize(archived.size), timePerFrame: CGFloat(archived.timePerFrame))
            made.normalTextures = archived.normalTextures.map(texture)
            made.name = archived.name
            made.placementWeight = UInt(max(archived.placementWeight, 0))
            made.userData = archived.userData.map(SKUserDataBridge.dictionary(from:))
            made.rotation = SKTileDefinitionRotation(rawValue: UInt(archived.quarterTurns))!
            made.flipHorizontally = archived.flipHorizontally
            made.flipVertically = archived.flipVertically
            return made
        }
        tileGroups = archive.tileGroups.map { archived in
            let group = SKTileGroup(rules: archived.rules.map { rule in
                let made = SKTileGroupRule(adjacency: SKTileAdjacencyMask(rawValue: UInt(rule.adjacency)),
                                           tileDefinitions: rule.definitions.compactMap { definitions.indices.contains($0) ? definitions[$0] : nil })
                made.name = rule.name
                return made
            })
            group.name = archived.name
            return group
        }
        defaultTileSize = CGSize(archive.defaultTileSize)
        defaultTileGroup = archive.defaultGroup.flatMap { tileGroups.indices.contains($0) ? tileGroups[$0] : nil }
        return definitions
    }
}
