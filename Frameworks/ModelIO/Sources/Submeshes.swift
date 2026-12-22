import Foundation
import ModelIOPrivate
import SceneModel

// Submeshes: an index buffer with its type, geometry and material, and the topology of its faces; and
// MDLVertexAttributeData, a view of one attribute's values in a vertex buffer.

@objc @implementation extension MDLSubmeshTopology {
    var faceTopology: (any MDLMeshBuffer)?
    var faceCount: UInt = 0
    var vertexCreaseIndices: (any MDLMeshBuffer)?
    var vertexCreases: (any MDLMeshBuffer)?
    var vertexCreaseCount: UInt = 0
    var edgeCreaseIndices: (any MDLMeshBuffer)?
    var edgeCreases: (any MDLMeshBuffer)?
    var edgeCreaseCount: UInt = 0
    var holes: (any MDLMeshBuffer)?
    var holeCount: UInt = 0

    init(submesh: MDLSubmesh) {
        let topology = ModelSubmeshTopology(submesh: submesh.engineSubmesh())
        faceCount = UInt(topology.faceCount)
        faceTopology = topology.faceTopology.map { PeerAllocator(nil).object($0) }
        super.init()
    }

    override init() { super.init() }
}

extension MDLSubmeshTopology {
    /// The engine's topology, over the same buffers.
    final var engine: ModelSubmeshTopology {
        let made = ModelSubmeshTopology()
        made.faceTopology = faceTopology.map { PeerBuffer($0) }
        made.faceCount = Int(faceCount)
        made.vertexCreaseIndices = vertexCreaseIndices.map { PeerBuffer($0) }
        made.vertexCreases = vertexCreases.map { PeerBuffer($0) }
        made.vertexCreaseCount = Int(vertexCreaseCount)
        made.edgeCreaseIndices = edgeCreaseIndices.map { PeerBuffer($0) }
        made.edgeCreases = edgeCreases.map { PeerBuffer($0) }
        made.edgeCreaseCount = Int(edgeCreaseCount)
        made.holes = holes.map { PeerBuffer($0) }
        made.holeCount = Int(holeCount)
        return made
    }

    /// A topology of an engine's, its buffers the allocator's.
    convenience init(_ engine: ModelSubmeshTopology, allocator: PeerAllocator) {
        self.init()
        faceTopology = engine.faceTopology.map(allocator.object)
        faceCount = UInt(engine.faceCount)
        vertexCreaseIndices = engine.vertexCreaseIndices.map(allocator.object)
        vertexCreases = engine.vertexCreases.map(allocator.object)
        vertexCreaseCount = UInt(engine.vertexCreaseCount)
        edgeCreaseIndices = engine.edgeCreaseIndices.map(allocator.object)
        edgeCreases = engine.edgeCreases.map(allocator.object)
        edgeCreaseCount = UInt(engine.edgeCreaseCount)
        holes = engine.holes.map(allocator.object)
        holeCount = UInt(engine.holeCount)
    }
}

@objc @implementation extension MDLSubmesh {
    var indexBuffer: any MDLMeshBuffer { indexBufferValue }
    var indexCount: UInt { indexCountValue }
    var indexType: MDLIndexBitDepth { indexTypeValue }
    var geometryType: MDLGeometryType { geometryTypeValue }
    var name: String = ""
    var material: MDLMaterial?
    var topology: MDLSubmeshTopology?
    @nonobjc final var indexBufferValue: any MDLMeshBuffer
    @nonobjc final var indexCountValue: UInt
    @nonobjc final var indexTypeValue: MDLIndexBitDepth
    @nonobjc final var geometryTypeValue: MDLGeometryType

    init(name: String, indexBuffer: any MDLMeshBuffer, indexCount: UInt, indexType: MDLIndexBitDepth, geometryType: MDLGeometryType,
         material: MDLMaterial?) {
        self.name = name
        indexBufferValue = indexBuffer
        indexCountValue = indexCount
        indexTypeValue = indexType
        geometryTypeValue = geometryType
        self.material = material
        super.init()
    }

    init(indexBuffer: any MDLMeshBuffer, indexCount: UInt, indexType: MDLIndexBitDepth, geometryType: MDLGeometryType,
         material: MDLMaterial?) {
        indexBufferValue = indexBuffer
        indexCountValue = indexCount
        indexTypeValue = indexType
        geometryTypeValue = geometryType
        self.material = material
        super.init()
    }

    init(name: String, indexBuffer: any MDLMeshBuffer, indexCount: UInt, indexType: MDLIndexBitDepth, geometryType: MDLGeometryType,
         material: MDLMaterial?, topology: MDLSubmeshTopology?) {
        self.name = name
        indexBufferValue = indexBuffer
        indexCountValue = indexCount
        indexTypeValue = indexType
        geometryTypeValue = geometryType
        self.material = material
        self.topology = topology
        super.init()
    }

    /// Another submesh's indices, converted to `indexType` and `geometryType`.
    @objc(initWithMDLSubmesh:indexType:geometryType:) init?(mdlSubmesh submesh: MDLSubmesh, indexType: MDLIndexBitDepth, geometryType: MDLGeometryType) {
        let made = ModelSubmesh(converting: submesh.engineSubmesh(), indexType: IndexBitDepth(rawValue: indexType.rawValue) ?? .uInt32,
                                geometryType: GeometryType(rawValue: geometryType.rawValue) ?? .triangles)
        name = made.name
        indexBufferValue = PeerAllocator(submesh.indexBuffer.allocator).object(made.indexBuffer)
        indexCountValue = UInt(made.indexCount)
        indexTypeValue = MDLIndexBitDepth(rawValue: made.indexType.rawValue) ?? .uInt32
        geometryTypeValue = MDLGeometryType(rawValue: made.geometryType.rawValue) ?? .triangles
        material = submesh.material
        topology = submesh.topology
        super.init()
    }

    override init() {
        indexBufferValue = MDLMeshBufferData(type: .index, length: 0)
        indexCountValue = 0
        indexTypeValue = .uInt16
        geometryTypeValue = .triangles
        super.init()
    }

    func indexBuffer(asIndexType indexType: MDLIndexBitDepth) -> any MDLMeshBuffer {
        guard let type = IndexBitDepth(rawValue: indexType.rawValue), indexType != self.indexType else { return indexBuffer }
        return PeerAllocator(indexBuffer.allocator).object(engineSubmesh().indexBuffer(as: type))
    }

    @nonobjc final func adopt(_ submesh: ModelSubmesh, allocator: PeerAllocator) {
        name = submesh.name
        indexBufferValue = allocator.object(submesh.indexBuffer)
        indexCountValue = UInt(submesh.indexCount)
        indexTypeValue = MDLIndexBitDepth(rawValue: submesh.indexType.rawValue) ?? .uInt32
        geometryTypeValue = MDLGeometryType(rawValue: submesh.geometryType.rawValue) ?? .triangles
        if let made = submesh.material { material = MDLMaterial.peer(of: made) }
        if topology == nil { topology = submesh.topology.map { MDLSubmeshTopology($0, allocator: allocator) } }
    }
}

extension MDLSubmesh {
    /// The engine's view of the submesh, its indices read where they are.
    final func engineSubmesh() -> ModelSubmesh {
        let made = ModelSubmesh(name: name, indexBuffer: PeerBuffer(indexBuffer), indexCount: Int(indexCount),
                                indexType: IndexBitDepth(rawValue: indexType.rawValue) ?? .uInt32,
                                geometryType: GeometryType(rawValue: geometryType.rawValue) ?? .triangles, material: material?.engine)
        made.topology = topology?.engine
        return made
    }
}

@objc @implementation extension MDLVertexAttributeData {
    @nonobjc final var ownMap: MDLMeshBufferMap?
    @nonobjc final var start: UnsafeMutableRawPointer?
    var stride: UInt = 0
    var format: MDLVertexFormat = .invalid
    var bufferSize: UInt = 0

    var map: MDLMeshBufferMap {
        get { ownMap ?? MDLMeshBufferMap(bytes: dataStart, deallocator: nil) }
        set { ownMap = newValue }
    }

    var dataStart: UnsafeMutableRawPointer {
        get { unsafeBitCast(start, to: UnsafeMutableRawPointer.self) }
        set { start = newValue }
    }
}

extension MDLVertexAttributeData {
    /// The engine's values as an object over its buffer's bytes.
    convenience init(_ data: VertexAttributeData, allocator: PeerAllocator) {
        self.init()
        let map = allocator.object(data.buffer).map()
        ownMap = map
        start = map.bytes + data.offset
        stride = UInt(data.stride)
        format = MDLVertexFormat(data.format)
        bufferSize = UInt(max(data.bufferSize - data.offset, 0))
    }

    /// The values as the engine's: a copy of the bytes, as the one attribute of a mesh of its own.
    final var engine: VertexAttributeData? {
        guard let start, stride > 0 else { return nil }
        let bytes = Array(UnsafeRawBufferPointer(start: start, count: Int(bufferSize)))
        var descriptor = VertexDescriptor()
        descriptor.attributes[0] = VertexAttribute(name: "data", format: VertexFormat(rawValue: format.rawValue), offset: 0, bufferIndex: 0)
        descriptor.layouts[0] = VertexBufferLayout(stride: Int(stride))
        let holder = ModelMesh(vertexBuffer: ModelDataBuffer(type: .vertex, bytes: bytes), vertexCount: bytes.count / Int(stride),
                               descriptor: descriptor, submeshes: [])
        return holder.vertexAttributeData(named: "data")
    }
}
