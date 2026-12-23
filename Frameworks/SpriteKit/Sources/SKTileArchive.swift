import Foundation
import CoreGraphics
import SpriteKitPrivate
import SpriteCore
import SpriteGraph

// Tile sets and shader inputs in archives.
//
// QUIRK: the keys and types are those SpriteKit writes, observed on macOS 27.0 by archiving a map of every layout and
// uniforms of every type; pinned by the tile and shader archive checks in Tests/ArchiveTests.swift. SpriteKit leaves out the
// kind of an attribute's value, so it reads back with its numbers and no kind; here the kind is kept beside them.

extension SKTileDefinition {
    /// The turn is the low two bits, the vertical flip the next and the horizontal one the last.
    @nonobjc final func writeArchive(_ coder: NSCoder) {
        coder.encode(textures as NSArray, forKey: "_textures")
        coder.encode(normalTextures as NSArray, forKey: "_normals")
        coder.encode(name, forKey: "_name")
        coder.encode(userData, forKey: "_userData")
        coder.encode(nil as Any?, forKey: "_uid")
        coder.encode(Double(size.width), forKey: "_width")
        coder.encode(Double(size.height), forKey: "_height")
        coder.encode(Double(timePerFrame), forKey: "_timePerFrame")
        coder.encode(Int(clamping: placementWeight), forKey: "_placementWeight")
        coder.encode(Int(rotation.rawValue) + (flipVertically ? 4 : 0) + (flipHorizontally ? 8 : 0), forKey: "_orientation")
    }

    @nonobjc final func readArchive(_ coder: NSCoder) {
        textures = coder.objects(of: SKTexture.self, forKey: "_textures")
        normalTextures = coder.objects(of: SKTexture.self, forKey: "_normals")
        name = coder.string("_name")
        if let data = coder.decodeObject(of: SKNode.userDataClasses, forKey: "_userData") as? NSDictionary {
            userData = data as? NSMutableDictionary ?? NSMutableDictionary(dictionary: data)
        }
        size = CGSize(width: coder.number("_width"), height: coder.number("_height"))
        timePerFrame = coder.number("_timePerFrame")
        placementWeight = UInt(max(coder.integer("_placementWeight", 1), 0))
        let orientation = coder.integer("_orientation")
        rotation = SKTileDefinitionRotation(rawValue: UInt(orientation & 3)) ?? rotation
        flipVertically = orientation & 4 != 0
        flipHorizontally = orientation & 8 != 0
    }
}

extension SKTileGroupRule {
    @nonobjc final func writeArchive(_ coder: NSCoder) {
        coder.encode(Int(adjacency.rawValue), forKey: "_adjacency")
        coder.encode(tileDefinitions as NSArray, forKey: "_tileDefinitions")
        coder.encode(name, forKey: "_name")
    }

    @nonobjc final func readArchive(_ coder: NSCoder) {
        adjacency = SKTileAdjacencyMask(rawValue: UInt(max(coder.integer("_adjacency"), 0)))
        tileDefinitions = coder.objects(of: SKTileDefinition.self, forKey: "_tileDefinitions")
        name = coder.string("_name")
    }
}

extension SKTileGroup {
    @nonobjc final func writeArchive(_ coder: NSCoder) {
        coder.encode(rules as NSArray, forKey: "_rules")
        coder.encode(name, forKey: "_name")
        coder.encode(0, forKey: "_type")
    }

    @nonobjc final func readArchive(_ coder: NSCoder) {
        rules = coder.objects(of: SKTileGroupRule.self, forKey: "_rules")
        name = coder.string("_name")
    }
}

extension SKTileSet {
    @nonobjc final func writeArchive(_ coder: NSCoder) {
        coder.encode(tileGroups as NSArray, forKey: "_groups")
        coder.encode(NSArray(), forKey: "_stamps")
        coder.encode(name, forKey: "_name")
        coder.encode(Int(type.rawValue), forKey: "_type")
        coder.encode(defaultTileGroup, forKey: "_defaultTileGroup")
        coder.encode(Float(defaultTileSize.width), forKey: "_defaultTileSize.width")
        coder.encode(Float(defaultTileSize.height), forKey: "_defaultTileSize.height")
    }

    @nonobjc final func readArchive(_ coder: NSCoder) {
        tileGroups = coder.objects(of: SKTileGroup.self, forKey: "_groups")
        name = coder.string("_name")
        type = SKTileSetType(rawValue: UInt(max(coder.integer("_type"), 0))) ?? type
        defaultTileGroup = coder.decodeObject(of: SKTileGroup.self, forKey: "_defaultTileGroup")
        defaultTileSize = CGSize(width: coder.number("_defaultTileSize.width"), height: coder.number("_defaultTileSize.height"))
    }

    /// The definitions of every group, each once, in the order a map's cells number them.
    @nonobjc final var numberedDefinitions: [SKTileDefinition] {
        var known = Set<ObjectIdentifier>()
        return tileGroups.flatMap(\.rules).flatMap(\.tileDefinitions).filter { known.insert(ObjectIdentifier($0)).inserted }
    }
}

extension SKTextureAtlas {
    @nonobjc final func writeArchive(_ coder: NSCoder) {
        coder.encode(atlasName, forKey: "_atlasName")
        // A named atlas is read again by its name.
        coder.encode(NSMutableDictionary(dictionary: atlasName == nil ? textures : [:]), forKey: "_textureDict")
    }

    @nonobjc final func readArchive(_ coder: NSCoder) {
        if let name = coder.string("_atlasName") {
            configure(name: name)
        }
        let archived = coder.decodeObject(of: [NSDictionary.self, NSString.self, SKTexture.self], forKey: "_textureDict") as? NSDictionary
        if let archived = archived as? [String: SKTexture] { textures = archived }
    }
}
