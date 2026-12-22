import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel
import simd

// MDLAsset: top-level objects, loaded from and exported to files by the engine. A load takes the engine's objects, their buffers
// made by the asset's allocator; an export, a lookup or the bounds runs on an engine copy of the objects. The asset's resolver
// finds the files it names.

@objc @implementation extension MDLAsset {
    @nonobjc final var list = NSMutableArray()
    @nonobjc final var location: NSURL?
    @nonobjc final var allocatorObject: any MDLMeshBufferAllocator = MDLMeshBufferDataAllocator()
    @nonobjc final var resolverObject: (any MDLAssetResolver)?
    /// The engine's asset a load made, which keeps the packages its images come from.
    @nonobjc final var loaded: ModelAsset?

    var frameInterval: TimeInterval = 0
    var startTime: TimeInterval = 0
    var endTime: TimeInterval = 0
    var upAxis: vector_float3 = vector_float3(0, 1, 0)
    @nonobjc final var descriptor: MDLVertexDescriptor?
    var vertexDescriptor: MDLVertexDescriptor? { descriptor }
    var originals: any MDLObjectContainerComponent = MDLObjectContainer()
    var masters: any MDLObjectContainerComponent { get { originals } set { originals = newValue } }
    var animations: any MDLObjectContainerComponent = MDLObjectContainer()

    @objc(initWithURL:) init(url URL: URL) {
        super.init()
        try? load(URL, preserveTopology: false)
    }

    @objc(initWithURL:vertexDescriptor:bufferAllocator:) init(url URL: URL?, vertexDescriptor: MDLVertexDescriptor?, bufferAllocator: (any MDLMeshBufferAllocator)?) {
        super.init()
        setUp(vertexDescriptor, bufferAllocator)
        if let URL { try? load(URL, preserveTopology: false) }
    }

    @objc(initWithURL:vertexDescriptor:bufferAllocator:preserveTopology:error:) init(url URL: URL, vertexDescriptor: MDLVertexDescriptor?, bufferAllocator: (any MDLMeshBufferAllocator)?, preserveTopology: Bool,
         error: NSErrorPointer) {
        super.init()
        setUp(vertexDescriptor, bufferAllocator)
        do {
            try load(URL, preserveTopology: preserveTopology)
            error?.pointee = nil
        } catch let failure {
            error?.pointee = modelError("\(failure)", code: 1)
        }
    }

    init(bufferAllocator: (any MDLMeshBufferAllocator)?) {
        super.init()
        setUp(nil, bufferAllocator)
    }

    override init() { super.init() }

    @objc(URL) var url: URL? { location as URL? }
    var bufferAllocator: any MDLMeshBufferAllocator { allocatorObject }
    var resolver: (any MDLAssetResolver)? {
        get {
            if let resolverObject { return resolverObject }
            let made = MDLRelativeAssetResolver(asset: self)
            resolverObject = made
            return made
        }
        set { resolverObject = newValue }
    }

    @objc(exportAssetToURL:error:) func export(to URL: URL) throws {
        do {
            try engineAsset().asset.export(to: URL)
        } catch {
            throw modelError("\(error)", code: 1)
        }
    }

    class func canImportFileExtension(_ extension: String) -> Bool { ModelAsset.canImport(fileExtension: `extension`) }
    class func canExportFileExtension(_ extension: String) -> Bool { ModelAsset.canExport(fileExtension: `extension`) }

    func object(atPath path: String) -> MDLObject {
        let (asset, scene) = engineAsset()
        return orNil(asset.object(atPath: path).flatMap(scene.peer))
    }

    @objc(childObjectsOfClass:) func childObjects(of objectClass: AnyClass) -> [MDLObject] {
        var found: [MDLObject] = []
        func visit(_ object: MDLObject) {
            if object.isKind(of: objectClass) { found.append(object) }
            object.childObjects.forEach(visit)
        }
        objects.forEach(visit)
        return found
    }

    /// Loads the images the materials name, from the package the asset came from first, then through the resolver.
    func loadTextures() {
        let resolver = resolver.map { PeerResolver($0) }
        if let loaded {
            loaded.resolver = resolver
            loaded.loadTextures()
        }
        let asset = engineAsset().asset
        asset.resolver = resolver
        asset.loadTextures()
    }

    var boundingBox: MDLAxisAlignedBoundingBox { boundingBox(atTime: 0) }
    func boundingBox(atTime time: TimeInterval) -> MDLAxisAlignedBoundingBox {
        MDLAxisAlignedBoundingBox(engineAsset().asset.boundingBox(at: time))
    }

    @objc(addObject:) func add(_ object: MDLObject) { list.add(object) }
    @objc(removeObject:) func remove(_ object: MDLObject) { list.removeObject(identicalTo: object) }
    var count: UInt { UInt(list.count) }

    subscript(index: UInt) -> MDLObject? {
        @objc(objectAtIndexedSubscript:) get { index < count ? list[Int(index)] as? MDLObject : nil }
    }

    @objc(objectAtIndex:) func object(at index: UInt) -> MDLObject { orNil(self[index]) }

    @objc(countByEnumeratingWithState:objects:count:)
    func countByEnumerating(with state: UnsafeMutablePointer<NSFastEnumerationState>,
                            objects buffer: AutoreleasingUnsafeMutablePointer<AnyObject?>, count len: UInt) -> UInt {
        UInt(list.countByEnumerating(with: state, objects: buffer, count: Int(len)))
    }

    // QUIRK: a copy has only what loading the asset's file again gives: nothing of an asset made in memory, not even its up
    // axis. Seen on macOS 27.0; pinned by testAssets in Tests/main.swift.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        MDLAsset(url: url, vertexDescriptor: vertexDescriptor, bufferAllocator: allocatorObject)
    }

    @nonobjc final func setUp(_ descriptor: MDLVertexDescriptor?, _ allocator: (any MDLMeshBufferAllocator)?) {
        self.descriptor = descriptor.map { MDLVertexDescriptor($0.value) }
        if let allocator { allocatorObject = allocator }
    }
}

extension MDLAsset {
    /// The older export, which Swift can't call by its header.
    @objc(exportAssetToURL:) final func exported(to URL: URL) -> Bool { (try? engineAsset().asset.export(to: URL)) != nil }

    /// Loads a file's objects through the engine.
    private final func load(_ url: URL, preserveTopology: Bool) throws {
        location = url as NSURL
        let asset = try ModelAsset(url: url, vertexDescriptor: vertexDescriptor?.value, bufferAllocator: PeerAllocator(allocatorObject),
                                   preserveTopology: preserveTopology, resolver: resolver.map { PeerResolver($0) })
        loaded = asset
        for object in asset.objects { list.add(MDLObject.adopting(object)) }
        for animation in asset.animations.objects { animations.add(MDLObject.adopting(animation)) }
        startTime = asset.startTime
        endTime = asset.endTime
        frameInterval = asset.frameInterval
        upAxis = asset.upAxis
    }

    final var objects: [MDLObject] { list.compactMap { $0 as? MDLObject } }

    /// The engine's copy of the asset, and the scene that maps its objects back.
    final func engineAsset() -> (asset: ModelAsset, scene: EngineScene) {
        let asset = ModelAsset(bufferAllocator: PeerAllocator(allocatorObject))
        let scene = EngineScene()
        for object in objects { asset.add(scene.object(for: object)) }
        for animation in animations.objects { asset.animations.add(scene.object(for: animation)) }
        asset.url = url
        asset.startTime = startTime
        asset.endTime = endTime
        asset.frameInterval = frameInterval
        asset.upAxis = upAxis
        return (asset, scene)
    }
}

@objc(MDLLightBaking) @implementation extension MDLAsset {
    @objc(placeLightProbesWithDensity:heuristic:usingIrradianceDataSource:) class func placeLightProbes(withDensity value: Float, heuristic type: MDLProbePlacement,
                                using dataSource: any MDLLightProbeIrradianceDataSource) -> [MDLLightProbe] {
        ModelAsset.placeLightProbes(density: value, heuristic: ProbePlacement(rawValue: type.rawValue) ?? .uniformGrid,
                                    dataSource: PeerIrradianceSource(dataSource)).compactMap { MDLObject.adopting($0) as? MDLLightProbe }
    }
}

// MARK: - Resolvers

extension MDLAssetResolver {
    /// The URL the resolver gives a name, or nil, which its method can answer though its header doesn't say so.
    func resolved(_ name: String) -> URL? {
        (self as? NSObject)?.perform(#selector(MDLAssetResolver.resolveAssetNamed(_:)), with: name)?.takeUnretainedValue() as? URL
    }
}

/// Any resolver object as the engine's.
final class PeerResolver: ModelAssetResolver {
    let object: any MDLAssetResolver

    init(_ object: any MDLAssetResolver) { self.object = object }

    func canResolve(name: String) -> Bool { object.canResolveAssetNamed(name) }
    func resolve(name: String) -> URL? { object.resolved(name) }
}

// MARK: - Conversion

@objc @implementation extension MDLUtility {
    /// Writes a USD file and the files it needs as one USDZ package; nothing if the file can't be read.
    @objc(convertToUSDZ:writeToURL:) class func convert(toUSDZ inputURL: URL, writeTo outputURL: URL) { try? ModelUtility.convertToUSDZ(inputURL, writeTo: outputURL) }
}
