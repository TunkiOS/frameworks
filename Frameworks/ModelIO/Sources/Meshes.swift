import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel
import simd

// MDLMesh: vertex buffers laid out by a vertex descriptor, a vertex count and submeshes, which a program reads and changes in
// place. The engine works on a view of the mesh's own buffers, and the mesh takes back what it leaves.

@objc @implementation extension MDLMesh {
    @nonobjc final var buffers: [any MDLMeshBuffer] = []
    @nonobjc final var count: UInt = 0
    @nonobjc final var descriptor = MDLVertexDescriptor(VertexDescriptor.empty)
    @nonobjc final var submeshList: NSMutableArray? = NSMutableArray()
    @nonobjc final var allocatorObject: any MDLMeshBufferAllocator = MDLMeshBufferDataAllocator()

    override init() { super.init() }

    init(bufferAllocator: (any MDLMeshBufferAllocator)?) {
        if let bufferAllocator { allocatorObject = bufferAllocator }
        super.init()
    }

    init(vertexBuffer: any MDLMeshBuffer, vertexCount: UInt, descriptor: MDLVertexDescriptor, submeshes: [MDLSubmesh]) {
        super.init()
        setUp([vertexBuffer], vertexCount, descriptor, submeshes)
    }

    init(vertexBuffers: [any MDLMeshBuffer], vertexCount: UInt, descriptor: MDLVertexDescriptor, submeshes: [MDLSubmesh]) {
        super.init()
        setUp(vertexBuffers, vertexCount, descriptor, submeshes)
    }

    var vertexDescriptor: MDLVertexDescriptor {
        get { descriptor }
        /// The attributes the new layout shares with the old one, by name, are converted to their new formats and places.
        set {
            let value = newValue.value
            apply { $0.vertexDescriptor = value }
        }
    }

    /// A new count changes nothing else: the buffers keep their size.
    var vertexCount: UInt { get { count } set { count = newValue } }
    var vertexBuffers: [any MDLMeshBuffer] { get { buffers } set { buffers = newValue } }
    var submeshes: NSMutableArray? {
        get { submeshList }
        set { submeshList = newValue.map { NSMutableArray(array: $0) } }
    }
    var allocator: any MDLMeshBufferAllocator { allocatorObject }
    var boundingBox: MDLAxisAlignedBoundingBox { MDLAxisAlignedBoundingBox(engineMesh().boundingBox) }

    func vertexAttributeData(forAttributeNamed name: String) -> MDLVertexAttributeData? {
        engineMesh().vertexAttributeData(named: name).map { MDLVertexAttributeData($0, allocator: PeerAllocator(allocatorObject)) }
    }

    /// The attribute converted to `format`, in a new buffer of the mesh's allocator.
    @objc(vertexAttributeDataForAttributeNamed:asFormat:) func vertexAttributeData(forAttributeNamed name: String, as format: MDLVertexFormat) -> MDLVertexAttributeData? {
        engineMesh().vertexAttributeData(named: name, as: VertexFormat(rawValue: format.rawValue))
            .map { MDLVertexAttributeData($0, allocator: PeerAllocator(allocatorObject)) }
    }
}

extension MDLMesh {
    private final func setUp(_ buffers: [any MDLMeshBuffer], _ count: UInt, _ descriptor: MDLVertexDescriptor, _ submeshes: [MDLSubmesh]) {
        self.buffers = buffers
        self.count = count
        self.descriptor = MDLVertexDescriptor(descriptor.value)
        submeshList = NSMutableArray(array: submeshes)
        if let allocator = buffers.first?.allocator { allocatorObject = allocator }
    }

    /// The mesh of an engine's, its buffers the engine mesh's allocator's.
    convenience init(adopting mesh: ModelMesh) {
        self.init()
        take(mesh)
    }

    /// Takes a new engine mesh: its name, buffers, descriptor and submeshes.
    final func take(_ mesh: ModelMesh) {
        name = mesh.name
        adopt(mesh)
    }

    final var submeshObjects: [MDLSubmesh] { submeshList?.compactMap { $0 as? MDLSubmesh } ?? [] }

    /// The engine's view of the mesh: its buffers and its submeshes', read and written where they are.
    final func engineMesh() -> ModelMesh {
        let allocator = PeerAllocator(allocatorObject)
        let vertexBuffers = buffers.enumerated().map { index, buffer in PeerBuffer(buffer, allocator: index == 0 ? allocator : nil) }
        return ModelMesh(vertexBuffers: vertexBuffers, vertexCount: Int(count), descriptor: descriptor.value,
                         submeshes: submeshObjects.map { $0.engineSubmesh() }, name: name)
    }

    /// Runs an engine operation on the mesh and takes back what it changed.
    final func apply(_ operation: (ModelMesh) -> Void) {
        let peers = submeshObjects
        let mesh = engineMesh()
        operation(mesh)
        adopt(mesh, submeshes: peers)
    }

    /// Takes the engine mesh's buffers, count, descriptor and submeshes. The submesh at a place keeps its object and material.
    final func adopt(_ mesh: ModelMesh, submeshes peers: [MDLSubmesh] = []) {
        if let allocator = mesh.allocator as? PeerAllocator { allocatorObject = allocator.object }
        let allocator = PeerAllocator(allocatorObject)
        buffers = mesh.vertexBuffers.map(allocator.object)
        count = UInt(mesh.vertexCount)
        if descriptor.value != mesh.vertexDescriptor { descriptor = MDLVertexDescriptor(mesh.vertexDescriptor) }
        let adopted = mesh.submeshes.enumerated().map { index, submesh -> MDLSubmesh in
            let peer = index < peers.count ? peers[index] : MDLSubmesh()
            peer.adopt(submesh, allocator: allocator)
            return peer
        }
        if submeshList == nil || !adopted.elementsEqual(peers, by: { $0 === $1 }) { submeshList = NSMutableArray(array: adopted) }
    }
}

// MARK: - Modifiers

@objc(Modifiers) @implementation extension MDLMesh {
    func addAttribute(withName name: String, format: MDLVertexFormat) {
        apply { $0.addAttribute(named: name, format: VertexFormat(rawValue: format.rawValue)) }
    }

    func addAttribute(withName name: String, format: MDLVertexFormat, type: String, data: Data, stride: Int) {
        addAttribute(withName: name, format: format, type: type, data: data, stride: stride, time: 0)
    }

    func addAttribute(withName name: String, format: MDLVertexFormat, type: String, data: Data, stride: Int, time: TimeInterval) {
        apply {
            $0.addAttribute(named: name, format: VertexFormat(rawValue: format.rawValue), type: type, data: [UInt8](data),
                            stride: stride, time: time)
        }
    }

    func addNormals(withAttributeNamed attributeName: String?, creaseThreshold: Float) {
        guard let attributeName else {
            NSException(name: NSExceptionName("ModelIOException"), reason: "Normals need the name of an attribute.").raise()
            return
        }
        apply { $0.addNormals(named: attributeName, creaseThreshold: creaseThreshold) }
    }

    func addTangentBasis(forTextureCoordinateAttributeNamed textureCoordinateAttributeName: String,
                         tangentAttributeNamed tangentAttributeName: String, bitangentAttributeNamed bitangentAttributeName: String?) {
        guard let bitangentAttributeName else {
            NSException(name: NSExceptionName("ModelIOException"), reason: "A tangent basis needs the name of a bitangent attribute.").raise()
            return
        }
        apply {
            $0.addTangentBasis(textureCoordinateNamed: textureCoordinateAttributeName, tangentNamed: tangentAttributeName,
                               bitangentNamed: bitangentAttributeName)
        }
    }

    func addTangentBasis(forTextureCoordinateAttributeNamed textureCoordinateAttributeName: String,
                         normalAttributeNamed normalAttributeName: String, tangentAttributeNamed tangentAttributeName: String) {
        apply {
            $0.addTangentBasis(textureCoordinateNamed: textureCoordinateAttributeName, normalNamed: normalAttributeName,
                               tangentNamed: tangentAttributeName)
        }
    }

    func addOrthTanBasis(forTextureCoordinateAttributeNamed textureCoordinateAttributeName: String,
                         normalAttributeNamed normalAttributeName: String, tangentAttributeNamed tangentAttributeName: String) {
        apply {
            $0.addOrthogonalTangentBasis(textureCoordinateNamed: textureCoordinateAttributeName, normalNamed: normalAttributeName,
                                         tangentNamed: tangentAttributeName)
        }
    }

    func addUnwrappedTextureCoordinates(forAttributeNamed textureCoordinateAttributeName: String) {
        apply { $0.addUnwrappedTextureCoordinates(named: textureCoordinateAttributeName) }
    }

    func flipTextureCoordinates(inAttributeNamed textureCoordinateAttributeName: String) {
        apply { $0.flipTextureCoordinates(named: textureCoordinateAttributeName) }
    }

    func makeVerticesUnique() { apply { $0.makeVerticesUnique() } }
    @objc(makeVerticesUniqueAndReturnError:) func makeVerticesUniqueAndReturnError() throws { apply { $0.makeVerticesUnique() } }
    func removeAttributeNamed(_ name: String) { apply { $0.removeAttribute(named: name) } }

    @objc(replaceAttributeNamed:withData:) func replaceAttributeNamed(_ name: String, with newData: MDLVertexAttributeData) {
        guard let data = newData.engine else { return }
        apply { $0.replaceAttribute(named: name, with: data) }
    }

    @objc(updateAttributeNamed:withData:) func updateAttributeNamed(_ name: String, with newData: MDLVertexAttributeData) {
        guard let data = newData.engine else { return }
        apply { $0.updateAttribute(named: name, with: data) }
    }
}

// MARK: - Generators

extension GeometryType {
    init(_ type: MDLGeometryType) { self = GeometryType(rawValue: type.rawValue) ?? .triangles }
}

@objc(Generators) @implementation extension MDLMesh {
    @objc(initBoxWithExtent:segments:inwardNormals:geometryType:allocator:) convenience init(boxWithExtent extent: vector_float3, segments: vector_uint3, inwardNormals: Bool, geometryType: MDLGeometryType,
                     allocator: (any MDLMeshBufferAllocator)?) {
        self.init(adopting: ModelMesh.box(extent: extent, segments: segments, inwardNormals: inwardNormals,
                                          geometryType: GeometryType(geometryType), allocator: PeerAllocator(allocator)))
    }

    @objc(initSphereWithExtent:segments:inwardNormals:geometryType:allocator:) convenience init(sphereWithExtent extent: vector_float3, segments: vector_uint2, inwardNormals: Bool, geometryType: MDLGeometryType,
                     allocator: (any MDLMeshBufferAllocator)?) {
        self.init(adopting: ModelMesh.sphere(extent: extent, segments: segments, inwardNormals: inwardNormals,
                                             geometryType: GeometryType(geometryType), allocator: PeerAllocator(allocator)))
    }

    @objc(initHemisphereWithExtent:segments:inwardNormals:cap:geometryType:allocator:) convenience init(hemisphereWithExtent extent: vector_float3, segments: vector_uint2, inwardNormals: Bool, cap: Bool,
                     geometryType: MDLGeometryType, allocator: (any MDLMeshBufferAllocator)?) {
        self.init(adopting: ModelMesh.hemisphere(extent: extent, segments: segments, inwardNormals: inwardNormals, cap: cap,
                                                 geometryType: GeometryType(geometryType), allocator: PeerAllocator(allocator)))
    }

    @objc(initCylinderWithExtent:segments:inwardNormals:topCap:bottomCap:geometryType:allocator:) convenience init(cylinderWithExtent extent: vector_float3, segments: vector_uint2, inwardNormals: Bool, topCap: Bool, bottomCap: Bool,
                     geometryType: MDLGeometryType, allocator: (any MDLMeshBufferAllocator)?) {
        self.init(adopting: ModelMesh.cylinder(extent: extent, segments: segments, inwardNormals: inwardNormals, topCap: topCap,
                                               bottomCap: bottomCap, geometryType: GeometryType(geometryType),
                                               allocator: PeerAllocator(allocator)))
    }

    @objc(initCapsuleWithExtent:cylinderSegments:hemisphereSegments:inwardNormals:geometryType:allocator:) convenience init(capsuleWithExtent extent: vector_float3, cylinderSegments segments: vector_uint2, hemisphereSegments: Int32,
                     inwardNormals: Bool, geometryType: MDLGeometryType, allocator: (any MDLMeshBufferAllocator)?) {
        self.init(adopting: ModelMesh.capsule(extent: extent, cylinderSegments: segments, hemisphereSegments: hemisphereSegments,
                                              inwardNormals: inwardNormals, geometryType: GeometryType(geometryType),
                                              allocator: PeerAllocator(allocator)))
    }

    @objc(initConeWithExtent:segments:inwardNormals:cap:geometryType:allocator:) convenience init(coneWithExtent extent: vector_float3, segments: vector_uint2, inwardNormals: Bool, cap: Bool,
                     geometryType: MDLGeometryType, allocator: (any MDLMeshBufferAllocator)?) {
        self.init(adopting: ModelMesh.cone(extent: extent, segments: segments, inwardNormals: inwardNormals, cap: cap,
                                           geometryType: GeometryType(geometryType), allocator: PeerAllocator(allocator)))
    }

    @objc(initPlaneWithExtent:segments:geometryType:allocator:) convenience init(planeWithExtent extent: vector_float3, segments: vector_uint2, geometryType: MDLGeometryType,
                     allocator: (any MDLMeshBufferAllocator)?) {
        self.init(adopting: ModelMesh.plane(extent: extent, segments: segments, geometryType: GeometryType(geometryType),
                                            allocator: PeerAllocator(allocator)))
    }

    @objc(initIcosahedronWithExtent:inwardNormals:geometryType:allocator:) convenience init(icosahedronWithExtent extent: vector_float3, inwardNormals: Bool, geometryType: MDLGeometryType,
                     allocator: (any MDLMeshBufferAllocator)?) {
        self.init(adopting: ModelMesh.icosahedron(extent: extent, inwardNormals: inwardNormals, geometryType: GeometryType(geometryType),
                                                  allocator: PeerAllocator(allocator)))
    }

    /// Catmull–Clark subdivision of one submesh. A mesh that can't be subdivided makes an empty one.
    @objc(initMeshBySubdividingMesh:submeshIndex:subdivisionLevels:allocator:) convenience init(meshBySubdividingMesh mesh: MDLMesh, submeshIndex: Int32, subdivisionLevels: UInt32,
                     allocator: (any MDLMeshBufferAllocator)?) {
        self.init()
        if let made = ModelMesh.subdividing(mesh.engineMesh(), submeshIndex: Int(submeshIndex), levels: Int(subdivisionLevels),
                                            allocator: PeerAllocator(allocator ?? mesh.allocatorObject)) { take(made) }
    }

    class func newSubdividedMesh(_ mesh: MDLMesh, submeshIndex: UInt, subdivisionLevels: UInt) -> Self? {
        ModelMesh.subdividing(mesh.engineMesh(), submeshIndex: Int(submeshIndex), levels: Int(subdivisionLevels),
                              allocator: PeerAllocator(mesh.allocatorObject)).map(made)
    }

    class func newBox(withDimensions dimensions: vector_float3, segments: vector_uint3, geometryType: MDLGeometryType, inwardNormals: Bool,
                      allocator: (any MDLMeshBufferAllocator)?) -> Self {
        made(ModelMesh.newBox(dimensions: dimensions, segments: segments, geometryType: GeometryType(geometryType),
                              inwardNormals: inwardNormals, allocator: PeerAllocator(allocator)))
    }

    class func newPlane(withDimensions dimensions: vector_float2, segments: vector_uint2, geometryType: MDLGeometryType,
                        allocator: (any MDLMeshBufferAllocator)?) -> Self {
        made(ModelMesh.newPlane(dimensions: dimensions, segments: segments, geometryType: GeometryType(geometryType),
                                allocator: PeerAllocator(allocator)))
    }

    class func newEllipsoid(withRadii radii: vector_float3, radialSegments: UInt, verticalSegments: UInt, geometryType: MDLGeometryType,
                            inwardNormals: Bool, hemisphere: Bool, allocator: (any MDLMeshBufferAllocator)?) -> Self {
        made(ModelMesh.newEllipsoid(radii: radii, radialSegments: Int(radialSegments), verticalSegments: Int(verticalSegments),
                                    geometryType: GeometryType(geometryType), inwardNormals: inwardNormals, hemisphere: hemisphere,
                                    allocator: PeerAllocator(allocator)))
    }

    class func newCylinder(withHeight height: Float, radii: vector_float2, radialSegments: UInt, verticalSegments: UInt,
                           geometryType: MDLGeometryType, inwardNormals: Bool, allocator: (any MDLMeshBufferAllocator)?) -> Self {
        made(ModelMesh.newCylinder(height: height, radii: radii, radialSegments: Int(radialSegments), verticalSegments: Int(verticalSegments),
                                   geometryType: GeometryType(geometryType), inwardNormals: inwardNormals,
                                   allocator: PeerAllocator(allocator)))
    }

    class func newCapsule(withHeight height: Float, radii: vector_float2, radialSegments: UInt, verticalSegments: UInt,
                          hemisphereSegments: UInt, geometryType: MDLGeometryType, inwardNormals: Bool,
                          allocator: (any MDLMeshBufferAllocator)?) -> Self {
        made(ModelMesh.newCapsule(height: height, radii: radii, radialSegments: Int(radialSegments), verticalSegments: Int(verticalSegments),
                                  hemisphereSegments: Int(hemisphereSegments), geometryType: GeometryType(geometryType),
                                  inwardNormals: inwardNormals, allocator: PeerAllocator(allocator)))
    }

    class func newEllipticalCone(withHeight height: Float, radii: vector_float2, radialSegments: UInt, verticalSegments: UInt,
                                 geometryType: MDLGeometryType, inwardNormals: Bool, allocator: (any MDLMeshBufferAllocator)?) -> Self {
        made(ModelMesh.newEllipticalCone(height: height, radii: radii, radialSegments: Int(radialSegments),
                                         verticalSegments: Int(verticalSegments), geometryType: GeometryType(geometryType),
                                         inwardNormals: inwardNormals, allocator: PeerAllocator(allocator)))
    }

    class func newIcosahedron(withRadius radius: Float, inwardNormals: Bool, geometryType: MDLGeometryType,
                              allocator: (any MDLMeshBufferAllocator)?) -> Self {
        made(ModelMesh.newIcosahedron(radius: radius, inwardNormals: inwardNormals, geometryType: GeometryType(geometryType),
                                      allocator: PeerAllocator(allocator)))
    }

    class func newIcosahedron(withRadius radius: Float, inwardNormals: Bool, allocator: (any MDLMeshBufferAllocator)?) -> Self {
        made(ModelMesh.newIcosahedron(radius: radius, inwardNormals: inwardNormals, allocator: PeerAllocator(allocator)))
    }
}

extension MDLMesh {
    /// A mesh object of the class a factory method was sent to. A subclass gets its own `init`.
    private static func made(_ mesh: ModelMesh) -> Self {
        let object = (self as NSObject.Type).init() as! Self
        object.take(mesh)
        return object
    }

    /// Runs an engine bake on the mesh, placed in its hierarchy, with the objects and lights to consider, and takes back what
    /// it changed.
    private final func bake(_ objects: [MDLObject], lights: [MDLLight] = [],
                            _ body: (ModelMesh, [ModelObject], [ModelLight]) -> Bool) -> Bool {
        let peers = submeshObjects
        let scene = EngineScene()
        _ = scene.object(for: root)
        guard let mesh = scene.object(for: self) as? ModelMesh else { return false }
        let done = body(mesh, objects.map(scene.object), lights.compactMap { scene.object(for: $0) as? ModelLight })
        adopt(mesh, submeshes: peers)
        return done
    }
}

// MARK: - Baking

@objc(MDLLightBaking) @implementation extension MDLMesh {
    func generateAmbientOcclusionTexture(withSize textureSize: vector_int2, raysPerSample: Int, attenuationFactor: Float,
                                         objectsToConsider: [MDLObject], vertexAttributeNamed vertexAttributeName: String,
                                         materialPropertyNamed materialPropertyName: String) -> Bool {
        bake(objectsToConsider) { mesh, objects, _ in
            mesh.generateAmbientOcclusionTexture(size: textureSize, raysPerSample: raysPerSample, attenuationFactor: attenuationFactor,
                                                 objectsToConsider: objects, vertexAttributeNamed: vertexAttributeName,
                                                 materialPropertyNamed: materialPropertyName)
        }
    }

    func generateAmbientOcclusionTexture(withQuality bakeQuality: Float, attenuationFactor: Float, objectsToConsider: [MDLObject],
                                         vertexAttributeNamed vertexAttributeName: String,
                                         materialPropertyNamed materialPropertyName: String) -> Bool {
        bake(objectsToConsider) { mesh, objects, _ in
            mesh.generateAmbientOcclusionTexture(quality: bakeQuality, attenuationFactor: attenuationFactor, objectsToConsider: objects,
                                                 vertexAttributeNamed: vertexAttributeName, materialPropertyNamed: materialPropertyName)
        }
    }

    func generateAmbientOcclusionVertexColors(withRaysPerSample raysPerSample: Int, attenuationFactor: Float,
                                              objectsToConsider: [MDLObject], vertexAttributeNamed vertexAttributeName: String) -> Bool {
        bake(objectsToConsider) { mesh, objects, _ in
            mesh.generateAmbientOcclusionVertexColors(raysPerSample: raysPerSample, attenuationFactor: attenuationFactor,
                                                      objectsToConsider: objects, vertexAttributeNamed: vertexAttributeName)
        }
    }

    func generateAmbientOcclusionVertexColors(withQuality bakeQuality: Float, attenuationFactor: Float, objectsToConsider: [MDLObject],
                                              vertexAttributeNamed vertexAttributeName: String) -> Bool {
        bake(objectsToConsider) { mesh, objects, _ in
            mesh.generateAmbientOcclusionVertexColors(quality: bakeQuality, attenuationFactor: attenuationFactor,
                                                      objectsToConsider: objects, vertexAttributeNamed: vertexAttributeName)
        }
    }

    func generateLightMapTexture(withTextureSize textureSize: vector_int2, lightsToConsider: [MDLLight], objectsToConsider: [MDLObject],
                                 vertexAttributeNamed vertexAttributeName: String,
                                 materialPropertyNamed materialPropertyName: String) -> Bool {
        bake(objectsToConsider, lights: lightsToConsider) {
            $0.generateLightMapTexture(size: textureSize, lightsToConsider: $2, objectsToConsider: $1,
                                       vertexAttributeNamed: vertexAttributeName, materialPropertyNamed: materialPropertyName)
        }
    }

    func generateLightMapTexture(withQuality bakeQuality: Float, lightsToConsider: [MDLLight], objectsToConsider: [MDLObject],
                                 vertexAttributeNamed vertexAttributeName: String,
                                 materialPropertyNamed materialPropertyName: String) -> Bool {
        bake(objectsToConsider, lights: lightsToConsider) {
            $0.generateLightMapTexture(quality: bakeQuality, lightsToConsider: $2, objectsToConsider: $1,
                                       vertexAttributeNamed: vertexAttributeName, materialPropertyNamed: materialPropertyName)
        }
    }

    func generateLightMapVertexColorsWithLights(toConsider lightsToConsider: [MDLLight], objectsToConsider: [MDLObject],
                                                vertexAttributeNamed vertexAttributeName: String) -> Bool {
        bake(objectsToConsider, lights: lightsToConsider) {
            $0.generateLightMapVertexColors(lightsToConsider: $2, objectsToConsider: $1, vertexAttributeNamed: vertexAttributeName)
        }
    }
}
