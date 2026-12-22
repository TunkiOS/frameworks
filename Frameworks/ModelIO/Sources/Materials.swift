import CoreGraphics
import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel
import simd

// Materials: properties, scattering functions, texture samplers and filters, materials, and graphs of properties. Each object
// holds the engine's, which keeps the values and the rules; a registry gives each engine object one object here, so a program
// gets the same one back.

/// A registry whose table takes its own lock.
typealias Peers<Peer: AnyObject> = PeerRegistry<Peer>

@objc @implementation extension MDLMaterialProperty {
    @nonobjc final var engine: ModelMaterialProperty
    /// The sampler and color last set or read, handed back while the engine's value is still the one they stand for.
    @nonobjc final var samplerObject: MDLTextureSampler?
    @nonobjc final var colorObject: CGColor?

    init(name: String, semantic: MDLMaterialSemantic) {
        engine = ModelMaterialProperty(name: name, semantic: MaterialSemantic(rawValue: semantic.rawValue))
        super.init()
        propertyPeers.register(self, for: engine)
    }

    override init() {
        engine = ModelMaterialProperty(name: "", semantic: .baseColor)
        super.init()
        propertyPeers.register(self, for: engine)
    }

    convenience init(name: String, semantic: MDLMaterialSemantic, float value: Float) {
        self.init(name: name, semantic: semantic)
        floatValue = value
    }

    convenience init(name: String, semantic: MDLMaterialSemantic, float2 value: vector_float2) {
        self.init(name: name, semantic: semantic)
        float2Value = value
    }

    convenience init(name: String, semantic: MDLMaterialSemantic, float3 value: vector_float3) {
        self.init(name: name, semantic: semantic)
        float3Value = value
    }

    convenience init(name: String, semantic: MDLMaterialSemantic, float4 value: vector_float4) {
        self.init(name: name, semantic: semantic)
        float4Value = value
    }

    convenience init(name: String, semantic: MDLMaterialSemantic, matrix4x4 value: matrix_float4x4) {
        self.init(name: name, semantic: semantic)
        matrix4x4 = value
    }

    @objc(initWithName:semantic:URL:) convenience init(name: String, semantic: MDLMaterialSemantic, url URL: URL?) {
        self.init(name: name, semantic: semantic)
        urlValue = URL
    }

    convenience init(name: String, semantic: MDLMaterialSemantic, string: String?) {
        self.init(name: name, semantic: semantic)
        stringValue = string
    }

    convenience init(name: String, semantic: MDLMaterialSemantic, textureSampler: MDLTextureSampler?) {
        self.init(name: name, semantic: semantic)
        textureSamplerValue = textureSampler ?? MDLTextureSampler()
    }

    convenience init(name: String, semantic: MDLMaterialSemantic, color: CGColor) {
        self.init(name: name, semantic: semantic)
        self.color = color
    }

    func setProperties(_ property: MDLMaterialProperty) {
        engine.setProperties(property.engine)
        samplerObject = property.samplerObject
        colorObject = property.colorObject
    }

    var name: String { get { engine.name } set { engine.name = newValue } }
    var semantic: MDLMaterialSemantic {
        get { MDLMaterialSemantic(rawValue: engine.semantic.rawValue) ?? .none }
        set { engine.semantic = MaterialSemantic(rawValue: newValue.rawValue) }
    }
    var type: MDLMaterialPropertyType {
        get { MDLMaterialPropertyType(rawValue: engine.type.rawValue) ?? .none }
        set { engine.type = MaterialPropertyType(rawValue: newValue.rawValue) ?? .none }
    }

    var stringValue: String? { get { engine.stringValue } set { engine.stringValue = newValue } }
    @objc(URLValue) var urlValue: URL? { get { engine.urlValue } set { engine.urlValue = newValue } }

    var textureSamplerValue: MDLTextureSampler? {
        get {
            guard let sampler = engine.textureSamplerValue else { return nil }
            if let samplerObject, samplerObject.engine === sampler { return samplerObject }
            samplerObject = MDLTextureSampler.peer(of: sampler)
            return samplerObject
        }
        set {
            samplerObject = newValue
            engine.textureSamplerValue = newValue?.engine
        }
    }

    var color: CGColor? {
        get {
            guard let color = engine.color else { return nil }
            if colorObject?.engine != color { colorObject = CGColor.make(color) }
            return colorObject
        }
        set {
            engine.color = newValue?.engine
            colorObject = newValue
        }
    }

    var floatValue: Float { get { engine.floatValue } set { engine.floatValue = newValue } }
    var float2Value: vector_float2 { get { engine.float2Value } set { engine.float2Value = newValue } }
    var float3Value: vector_float3 { get { engine.float3Value } set { engine.float3Value = newValue } }
    var float4Value: vector_float4 { get { engine.float4Value } set { engine.float4Value = newValue } }
    var matrix4x4: matrix_float4x4 { get { engine.matrix4x4 } set { engine.matrix4x4 = newValue } }
    var luminance: Float { get { engine.luminance } set { engine.luminance = newValue } }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = MDLMaterialProperty.peer(of: engine.copy())
        copy.samplerObject = samplerObject
        copy.colorObject = colorObject
        return copy
    }
}

private let propertyPeers = Peers<MDLMaterialProperty>()

extension MDLMaterialProperty {
    static func peer(of engine: ModelMaterialProperty) -> MDLMaterialProperty {
        if let peer = propertyPeers.peer(of: engine, holds: { $0.engine === engine }) { return peer }
        let peer = MDLMaterialProperty()
        peer.engine = engine
        propertyPeers.register(peer, for: engine)
        return peer
    }
}

// MARK: - Samplers

@objc @implementation extension MDLTextureFilter {
    @nonobjc final var value = ModelTextureFilter() {
        didSet { for sampler in samplers.allObjects { sampler.engine.hardwareFilter = value } }
    }
    /// The samplers the filter is set on, which take its values when they change.
    @nonobjc final let samplers = NSHashTable<MDLTextureSampler>.weakObjects()

    var sWrapMode: MDLMaterialTextureWrapMode {
        get { MDLMaterialTextureWrapMode(rawValue: value.sWrapMode.rawValue) ?? .clamp }
        set { value.sWrapMode = ModelTextureWrapMode(rawValue: newValue.rawValue) ?? .clamp }
    }
    var tWrapMode: MDLMaterialTextureWrapMode {
        get { MDLMaterialTextureWrapMode(rawValue: value.tWrapMode.rawValue) ?? .clamp }
        set { value.tWrapMode = ModelTextureWrapMode(rawValue: newValue.rawValue) ?? .clamp }
    }
    var rWrapMode: MDLMaterialTextureWrapMode {
        get { MDLMaterialTextureWrapMode(rawValue: value.rWrapMode.rawValue) ?? .clamp }
        set { value.rWrapMode = ModelTextureWrapMode(rawValue: newValue.rawValue) ?? .clamp }
    }
    var minFilter: MDLMaterialTextureFilterMode {
        get { MDLMaterialTextureFilterMode(rawValue: value.minFilter.rawValue) ?? .linear }
        set { value.minFilter = ModelTextureFilterMode(rawValue: newValue.rawValue) ?? .linear }
    }
    var magFilter: MDLMaterialTextureFilterMode {
        get { MDLMaterialTextureFilterMode(rawValue: value.magFilter.rawValue) ?? .linear }
        set { value.magFilter = ModelTextureFilterMode(rawValue: newValue.rawValue) ?? .linear }
    }
    var mipFilter: MDLMaterialMipMapFilterMode {
        get { MDLMaterialMipMapFilterMode(rawValue: value.mipFilter.rawValue) ?? .linear }
        set { value.mipFilter = ModelMipMapFilterMode(rawValue: newValue.rawValue) ?? .linear }
    }
}

@objc @implementation extension MDLTextureSampler {
    @nonobjc final var engine: ModelTextureSampler
    @nonobjc final var filterObject: MDLTextureFilter?
    @nonobjc final var transformObject: MDLTransform?

    override init() {
        engine = ModelTextureSampler()
        super.init()
        samplerPeers.register(self, for: engine)
    }

    var texture: MDLTexture? {
        get { engine.texture.map(MDLTexture.peer) }
        set { engine.texture = newValue?.engine }
    }

    var hardwareFilter: MDLTextureFilter? {
        get {
            if filterObject == nil, let value = engine.hardwareFilter {
                let filter = MDLTextureFilter()
                filter.value = value
                filter.samplers.add(self)
                filterObject = filter
            }
            return filterObject
        }
        set {
            filterObject?.samplers.remove(self)
            filterObject = newValue
            newValue?.samplers.add(self)
            engine.hardwareFilter = newValue?.value
        }
    }

    var transform: MDLTransform? {
        get {
            if transformObject?.engine !== engine.transform { transformObject = engine.transform.map { MDLTransform(engine: $0) } }
            return transformObject
        }
        set {
            transformObject = newValue
            engine.transform = newValue?.engine
        }
    }
}

private let samplerPeers = Peers<MDLTextureSampler>()

extension MDLTextureSampler {
    static func peer(of engine: ModelTextureSampler) -> MDLTextureSampler {
        if let peer = samplerPeers.peer(of: engine, holds: { $0.engine === engine }) { return peer }
        let peer = MDLTextureSampler()
        peer.engine = engine
        samplerPeers.register(peer, for: engine)
        return peer
    }
}

// MARK: - Scattering functions

@objc @implementation extension MDLScatteringFunction {
    @nonobjc final var held: ScatteringFunction?

    override init() { super.init() }

    var name: String { get { engine.name } set { engine.name = newValue } }
    var baseColor: MDLMaterialProperty { property(engine.baseColor) }
    var emission: MDLMaterialProperty { property(engine.emission) }
    var specular: MDLMaterialProperty { property(engine.specular) }
    var materialIndexOfRefraction: MDLMaterialProperty { property(engine.materialIndexOfRefraction) }
    var interfaceIndexOfRefraction: MDLMaterialProperty { property(engine.interfaceIndexOfRefraction) }
    var normal: MDLMaterialProperty { property(engine.normal) }
    var ambientOcclusion: MDLMaterialProperty { property(engine.ambientOcclusion) }
    var ambientOcclusionScale: MDLMaterialProperty { property(engine.ambientOcclusionScale) }
}

extension MDLScatteringFunction {
    /// The engine's function, of the kind that matches the class.
    final var engine: ScatteringFunction {
        if let held { return held }
        let made = self is MDLPhysicallyPlausibleScatteringFunction ? PhysicallyPlausibleScatteringFunction() : ScatteringFunction()
        held = made
        return made
    }

    // QUIRK: a function has no object for the properties it leaves without a value: specular, normal and, in a physically
    // plausible one, anisotropicRotation. Seen on macOS 27.0; pinned by testMaterials in Tests/main.swift.
    fileprivate final func property(_ property: ModelMaterialProperty) -> MDLMaterialProperty {
        orNil(property.type == .none && property.name.isEmpty ? nil : MDLMaterialProperty.peer(of: property))
    }
}

@objc @implementation extension MDLPhysicallyPlausibleScatteringFunction {
    var version: Int { plausible.version }
    var subsurface: MDLMaterialProperty { property(plausible.subsurface) }
    var metallic: MDLMaterialProperty { property(plausible.metallic) }
    var specularAmount: MDLMaterialProperty { property(plausible.specularAmount) }
    var specularTint: MDLMaterialProperty { property(plausible.specularTint) }
    var roughness: MDLMaterialProperty { property(plausible.roughness) }
    var anisotropic: MDLMaterialProperty { property(plausible.anisotropic) }
    var anisotropicRotation: MDLMaterialProperty { property(plausible.anisotropicRotation) }
    var sheen: MDLMaterialProperty { property(plausible.sheen) }
    var sheenTint: MDLMaterialProperty { property(plausible.sheenTint) }
    var clearcoat: MDLMaterialProperty { property(plausible.clearcoat) }
    var clearcoatGloss: MDLMaterialProperty { property(plausible.clearcoatGloss) }
}

extension MDLPhysicallyPlausibleScatteringFunction {
    private final var plausible: PhysicallyPlausibleScatteringFunction { engine as! PhysicallyPlausibleScatteringFunction }
}

// MARK: - Materials

@objc @implementation extension MDLMaterial {
    @nonobjc final var engine: ModelMaterial
    @nonobjc final var function: MDLScatteringFunction
    /// The properties as last enumerated.
    @nonobjc final var enumerated: NSArray = NSArray()

    init(name: String, scatteringFunction: MDLScatteringFunction) {
        function = scatteringFunction
        engine = ModelMaterial(name: name, scatteringFunction: scatteringFunction.engine)
        super.init()
        materialPeers.register(self, for: engine)
    }

    override init() {
        function = MDLScatteringFunction()
        engine = ModelMaterial(name: "", scatteringFunction: function.engine)
        super.init()
        materialPeers.register(self, for: engine)
    }

    var name: String { get { engine.name } set { engine.name = newValue } }
    var scatteringFunction: MDLScatteringFunction { function }
    @objc(baseMaterial) var base: MDLMaterial? {
        get { engine.baseMaterial.map(MDLMaterial.peer) }
        set {
            baseObject = newValue
            engine.baseMaterial = newValue?.engine
        }
    }
    /// The base material's object, kept as long as this one.
    @nonobjc final var baseObject: MDLMaterial?
    var materialFace: MDLMaterialFace {
        get { MDLMaterialFace(rawValue: engine.materialFace.rawValue) ?? .front }
        set { engine.materialFace = MaterialFace(rawValue: newValue.rawValue) ?? .front }
    }
    var count: UInt { UInt(engine.count) }

    func setProperty(_ property: MDLMaterialProperty) { engine.setProperty(property.engine) }
    @objc(removeProperty:) func remove(_ property: MDLMaterialProperty) { engine.removeProperty(property.engine) }
    func removeAllProperties() { engine.removeAllProperties() }

    func propertyNamed(_ name: String) -> MDLMaterialProperty? { engine.property(named: name).map(MDLMaterialProperty.peer) }
    @objc(propertyWithSemantic:) func property(with semantic: MDLMaterialSemantic) -> MDLMaterialProperty? {
        engine.property(with: MaterialSemantic(rawValue: semantic.rawValue)).map(MDLMaterialProperty.peer)
    }
    @objc(propertiesWithSemantic:) func properties(with semantic: MDLMaterialSemantic) -> [MDLMaterialProperty] {
        engine.properties.filter { $0.semantic.rawValue == semantic.rawValue }.map(MDLMaterialProperty.peer)
    }

    subscript(idx: UInt) -> MDLMaterialProperty? {
        @objc(objectAtIndexedSubscript:) get { Int(exactly: idx).flatMap { engine[$0] }.map(MDLMaterialProperty.peer) }
    }

    subscript(name: String) -> MDLMaterialProperty? {
        @objc(objectForKeyedSubscript:) get { propertyNamed(name) }
    }

    // QUIRK: each string property gets the URL the resolver gives its name, whether or not a file is there, and stays a string
    // property. Seen on macOS 27.0; pinned by testMaterials in Tests/main.swift.
    @objc(resolveTexturesWithResolver:) func resolveTextures(with resolver: any MDLAssetResolver) {
        for property in engine.properties where property.type == .string {
            guard let name = property.stringValue, let url = resolver.resolved(name) else { continue }
            property.urlValue = url
            property.type = .string
        }
    }

    /// Gives each property that names an image that can be read a sampler of it; the others stay as they are. A URL the property
    /// has already goes before the resolver.
    @objc(loadTexturesUsingResolver:) func loadTextures(using resolver: any MDLAssetResolver) {
        for property in engine.properties {
            guard property.type == .string || property.type == .url else { continue }
            let url = property.urlValue ?? property.stringValue.flatMap(resolver.resolved)
            guard let url, let texture = ModelTexture.image(contentsOf: url) else { continue }
            let sampler = property.textureSamplerValue ?? ModelTextureSampler()
            sampler.texture = texture
            property.textureSamplerValue = sampler
            property.urlValue = url
            property.type = .texture
        }
    }

    @objc(countByEnumeratingWithState:objects:count:)
    func countByEnumerating(with state: UnsafeMutablePointer<NSFastEnumerationState>,
                            objects buffer: AutoreleasingUnsafeMutablePointer<AnyObject?>, count len: UInt) -> UInt {
        if state.pointee.state == 0 { enumerated = engine.properties.map(MDLMaterialProperty.peer) as NSArray }
        return UInt(enumerated.countByEnumerating(with: state, objects: buffer, count: Int(len)))
    }
}

private let materialPeers = Peers<MDLMaterial>()

extension MDLMaterial {
    static func peer(of engine: ModelMaterial) -> MDLMaterial {
        if let peer = materialPeers.peer(of: engine, holds: { $0.engine === engine }) { return peer }
        let function = engine.scatteringFunction is PhysicallyPlausibleScatteringFunction
            ? MDLPhysicallyPlausibleScatteringFunction() : MDLScatteringFunction()
        function.held = engine.scatteringFunction
        let peer = MDLMaterial()
        peer.engine = engine
        peer.function = function
        materialPeers.register(peer, for: engine)
        return peer
    }
}

// MARK: - Property graphs

@objc @implementation extension MDLMaterialPropertyConnection {
    var name: String = ""
    private(set) weak var output: MDLMaterialProperty?
    private(set) weak var input: MDLMaterialProperty?

    init(output: MDLMaterialProperty, input: MDLMaterialProperty) {
        self.output = output
        self.input = input
        super.init()
    }

    override init() { super.init() }
}

@objc @implementation extension MDLMaterialPropertyNode {
    var name: String = ""
    var evaluationFunction: (MDLMaterialPropertyNode) -> Void
    private(set) var inputs: [MDLMaterialProperty]
    private(set) var outputs: [MDLMaterialProperty]

    init(inputs: [MDLMaterialProperty], outputs: [MDLMaterialProperty],
         evaluationFunction function: @escaping (MDLMaterialPropertyNode) -> Void) {
        self.inputs = inputs
        self.outputs = outputs
        evaluationFunction = function
        super.init()
    }

    override init() {
        inputs = []
        outputs = []
        evaluationFunction = { _ in }
        super.init()
    }
}

@objc @implementation extension MDLMaterialPropertyGraph {
    private(set) var nodes: [MDLMaterialPropertyNode]
    private(set) var connections: [MDLMaterialPropertyConnection]

    /// A graph of the nodes. A property that belongs to two nodes, or connections that go around in a circle, are an exception.
    init(nodes: [MDLMaterialPropertyNode], connections: [MDLMaterialPropertyConnection]) {
        self.nodes = nodes
        self.connections = connections
        super.init(inputs: [], outputs: [], evaluationFunction: { _ in })
        do {
            _ = try engineGraph()
        } catch {
            NSException(name: NSExceptionName("ModelIOException"), reason: "\(error)").raise()
        }
    }

    override init() {
        nodes = []
        connections = []
        super.init()
    }

    /// Evaluates each node after the ones connected to its inputs, which take the values of the outputs, then the graph's own
    /// function.
    func evaluate() {
        (try? engineGraph())?.evaluate()
        evaluationFunction(self)
    }
}

extension MDLMaterialPropertyGraph {
    /// The engine's graph over the nodes' properties, which are the engine's own.
    private final func engineGraph() throws -> ModelMaterialPropertyGraph {
        try ModelMaterialPropertyGraph(
            nodes: nodes.map { node in
                ModelMaterialPropertyNode(inputs: node.inputs.map(\.engine), outputs: node.outputs.map(\.engine)) { _ in
                    if let graph = node as? MDLMaterialPropertyGraph { graph.evaluate() } else { node.evaluationFunction(node) }
                }
            },
            connections: connections.compactMap { connection in
                guard let output = connection.output, let input = connection.input else { return nil }
                return ModelMaterialPropertyConnection(output: output.engine, input: input.engine)
            })
    }
}
