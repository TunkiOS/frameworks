import Foundation
import ObjectiveC
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
import SpriteScene

/// Reads `.sks` scene files and builds SpriteKit nodes from them.
///
/// The engine builds the node tree from an archive; this wraps every engine node in the SpriteKit
/// class that stands for it and hands the tree to the caller.
@MainActor enum SKSceneArchiveLoader {
    /// Finds the `.sks` file for a name in the app's bundles, with or without the extension.
    static func url(forFileNamed name: String) -> URL? {
        if name.hasPrefix("/") { return FileManager.default.fileExists(atPath: name) ? URL(fileURLWithPath: name) : nil }
        let base = (name as NSString).deletingPathExtension
        return SKMediaSources.find(base, extension: "sks")
    }

    /// Builds the nodes stored in the file. `cls` is the class asked to load it; when the file's
    /// root is of a kind that class descends from, the root is made from `cls`.
    static func load(contentsOf fileURL: URL, as cls: AnyClass?) throws -> SKNode {
        let archive = try SceneFileReader.scene(from: Data(contentsOf: fileURL))
        let root = try archive.makeNode(
            textureResolver: resolveTexture,
            fontResolver: { _ in placeholderFont },
            tileSetResolver: tileSetArchive(named:),
            referenceResolver: { name in
                guard let url = url(forFileNamed: name) else { return nil }
                return try SceneFileReader.scene(from: Data(contentsOf: url))
            },
            soundResolver: { name in { _ in SKAVAudioOutput.playOnce(name) } },
            shaderResolver: { name in
                guard let url = SKMediaSources.locate(name) else { return nil }
                return try String(contentsOf: url, encoding: .utf8)
            })
        tileTextures = [:]
        let node = wrap(root, root: cls)
        tileTextures = [:]
        if let scene = node as? SKScene { scene.sceneDidLoad() }
        return node
    }

    // MARK: Resolvers

    private static let placeholderFont: BitmapFont = {
        let texture = TextureStore.shared.register(PixelBuffer(width: 1, height: 1))
        return BitmapFont(texture: texture, glyphs: [:], lineHeight: 1, baseline: 1)
    }()

    private static func resolveTexture(_ reference: SpriteKitSceneArchive.TextureReference) throws -> Texture? {
        SKTexture.archived(reference).engineTexture
    }

    private static func tileSetArchive(named name: String) throws -> SpriteKitTileSetArchive? {
        SKTileSet.archive(named: name, includingArrays: true)
    }

    // MARK: Wrapping

    /// A new node of the class that stands for an engine node, or of `root` when it descends from that class.
    private static func make(_ natural: SKNode.Type, root: AnyClass?) -> SKNode {
        if let root = root as? SKNode.Type, root.isSubclass(of: natural) { return root.init() }
        return natural.init()
    }

    /// Wraps an engine tree. Only the root can be an instance of `root`.
    /// Textures made for archived tile definitions during one load, so equal references share one.
    private static var tileTextures: [SpriteKitSceneArchive.TextureReference: SKTexture] = [:]

    static func wrap(_ engine: SpriteGraph.Node, root: AnyClass?) -> SKNode {
        if let loaded = engine as? SpriteGraph.Scene, !(engine is SKHostedScene) { return wrapScene(loaded, root: root) }
        let wrapper: SKNode
        switch engine {
        case is SpriteGraph.VideoNode: wrapper = make(SKVideoNode.self, root: root)
        case is SpriteGraph.Sprite: wrapper = make(SKSpriteNode.self, root: root)
        case is SpriteGraph.Label: wrapper = make(SKLabelNode.self, root: root)
        case is SpriteGraph.ShapeNode: wrapper = make(SKShapeNode.self, root: root)
        case is SpriteGraph.ParticleEmitter: wrapper = make(SKEmitterNode.self, root: root)
        case is SpriteGraph.Camera: wrapper = make(SKCameraNode.self, root: root)
        case is SpriteGraph.LightNode: wrapper = make(SKLightNode.self, root: root)
        case is SpriteGraph.CropNode: wrapper = make(SKCropNode.self, root: root)
        case is SpriteGraph.EffectNode: wrapper = make(SKEffectNode.self, root: root)
        case let field as SpriteGraph.FieldNode: wrapper = make(SKFieldNode.nodeClass(for: field.kind), root: root)
        case is SpriteGraph.AudioNode: wrapper = make(SKAudioNode.self, root: root)
        case is SpriteGraph.TileMap: wrapper = make(SKTileMapNode.self, root: root)
        default: wrapper = make(SKNode.self, root: root)
        }
        wrapper.engineNode.retainedOwner = nil
        engine.retainedOwner = wrapper
        wrapper.engineNode = engine
        if let sprite = engine as? SpriteGraph.Sprite, !(engine is SpriteGraph.VideoNode), let skSprite = wrapper as? SKSpriteNode {
            if let texture = sprite.texture, texture != .none { skSprite.texture = SKTexture.wrapping(texture) }
            if let normal = sprite.normalTexture, normal != .none { skSprite.normalTexture = SKTexture.wrapping(normal) }
        }
        if let map = engine as? SpriteGraph.TileMap, let skMap = wrapper as? SKTileMapNode { skMap.adopt(map) { archived in
            let whole = tileTextures[archived.reference] ?? SKTexture.archived(archived.reference)
            tileTextures[archived.reference] = whole
            return SKTexture.cut(whole, to: archived)
        } }
        for child in engine.children { _ = wrap(child, root: nil) }
        return wrapper
    }

    /// Whether a scene is being made for a file, which tells it that it loaded once its nodes are in place.
    static var isMakingScene = false

    /// Builds the SKScene for a scene the engine loaded: the engine's scene is replaced by the hosted one that calls back into SKScene.
    private static func wrapScene(_ loaded: SpriteGraph.Scene, root: AnyClass?) -> SKNode {
        let scene: SKScene
        isMakingScene = true
        if let cls = root as? SKScene.Type { scene = cls.init() } else { scene = SKScene() }
        isMakingScene = false
        let hosted = scene.engineNode as! SpriteGraph.Scene
        hosted.size = loaded.size
        hosted.scaleMode = loaded.scaleMode
        hosted.anchorPoint = loaded.anchorPoint
        hosted.backgroundColor = loaded.backgroundColor
        hosted.shader = loaded.shader
        hosted.attributeValues = loaded.attributeValues
        hosted.shouldEnableEffects = loaded.shouldEnableEffects
        hosted.ignoresSiblingOrder = loaded.ignoresSiblingOrder
        hosted.physicsWorld.gravity = loaded.physicsWorld.gravity
        hosted.physicsWorld.speed = loaded.physicsWorld.speed
        hosted.name = loaded.name
        hosted.position = loaded.position
        hosted.zPosition = loaded.zPosition
        hosted.speed = loaded.speed
        hosted.alpha = loaded.alpha
        hosted.isPaused = loaded.isPaused
        hosted.userData = loaded.userData
        hosted.constraints = loaded.constraints
        for child in loaded.children {
            child.removeFromParent()
            hosted.addChild(child)
        }
        hosted.camera = loaded.camera
        for child in hosted.children { _ = wrap(child, root: nil) }
        SKPhysicsJoint.adoptJoints(of: loaded.physicsWorld, into: scene.physicsWorld)
        return scene
    }
}

extension SKNode {
    /// Loads the node tree of a scene file for `+nodeWithFileNamed:` and its secure variant.
    @objc(sk_loadNodeNamed:class:error:) static func loadNode(named name: String, class cls: AnyClass) throws -> SKNode {
        guard let url = SKSceneArchiveLoader.url(forFileNamed: name) else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoSuchFileError, userInfo: [NSLocalizedDescriptionKey: "The scene file \(name) was not found."])
        }
        do {
            return try SKSceneArchiveLoader.load(contentsOf: url, as: cls)
        } catch {
            throw NSError(domain: NSCocoaErrorDomain, code: NSFileReadCorruptFileError, userInfo: [NSLocalizedDescriptionKey: "The scene file \(name) could not be read: \(error)."])
        }
    }
    /// Loads the node tree of the scene file at a URL.
    @objc(sk_loadNodeFromURL:class:error:) static func loadNode(from url: URL, class cls: AnyClass) throws -> SKNode {
        do {
            return try SKSceneArchiveLoader.load(contentsOf: url, as: cls)
        } catch {
            throw NSError(domain: NSCocoaErrorDomain, code: NSFileReadCorruptFileError, userInfo: [NSLocalizedDescriptionKey: "The scene file \(url.lastPathComponent) could not be read: \(error)."])
        }
    }
}

extension SKTexture {
    /// The texture an archive names: its own pixels, an atlas entry, or a named image; the placeholder
    /// image when none is found.
    @nonobjc static func archived(_ reference: SpriteKitSceneArchive.TextureReference) -> SKTexture {
        let texture: SKTexture
        if let image = reference.image {
            texture = wrapping(TextureStore.shared.register(image))
        } else if let atlasName = reference.atlasName, let subtexture = reference.subtextureName {
            texture = SKTextureAtlas.shared(named: atlasName).textureNamed(subtexture)
        } else {
            texture = SKTexture(imageNamed: reference.imageName)
        }
        return texture
    }

    /// The texture of an archived tile frame: the part of the named texture its rectangle gives.
    @nonobjc static func archived(_ archived: ArchiveTexture) -> SKTexture {
        cut(SKTexture.archived(archived.reference), to: archived)
    }

    /// The part of a texture an archived tile frame's rectangle gives.
    @nonobjc static func cut(_ whole: SKTexture, to archived: ArchiveTexture) -> SKTexture {
        let rect = archived.rect
        guard rect != .unit else { return whole }
        // The archive's rectangle starts at the top left; SpriteKit's starts at the bottom left.
        return SKTexture(rect: CGRect(x: CGFloat(rect.origin.x), y: CGFloat(1 - rect.origin.y - rect.size.y),
                                      width: CGFloat(rect.size.x), height: CGFloat(rect.size.y)), in: whole)
    }

    /// A texture object for an engine texture.
    @nonobjc static func wrapping(_ engine: SpriteCore.Texture) -> SKTexture {
        let texture = SKTexture()
        texture.engineTexture = engine
        return texture
    }
}
