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
        return true
    }
}
