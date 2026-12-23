import Foundation
import Metal
import ModelIO

// Model I/O's meshes, as what Metal needs to draw them.

/// What Metal draws of a submesh, with the indices as they are when it can use them.
final class DrawnSubmesh: NSObject {
    let primitive: MTLPrimitiveType
    let indexType: MTLIndexType
    let indexBuffer: MTKMeshBuffer
    let indexCount: Int
    let name: String

    init(_ source: MDLSubmesh) throws {
        let kinds: [MDLGeometryType: (primitive: MTLPrimitiveType, drawn: MDLGeometryType)] = [
            .points: (.point, .points), .lines: (.line, .lines), .triangles: (.triangle, .triangles),
            .triangleStrips: (.triangleStrip, .triangleStrips), .quads: (.triangle, .triangles)]
        guard let kind = kinds[source.geometryType] else {
            throw modelError("Metal can't draw a submesh of geometry type \(source.geometryType.rawValue)")
        }
        let isLong = source.indexType == .uInt32
        let isUsable = source.geometryType == kind.drawn && (isLong || source.indexType == .uInt16)
        let converted = isUsable ? source : MDLSubmesh(mdlSubmesh: source, indexType: isLong ? .uInt32 : .uInt16, geometryType: kind.drawn)
        guard let converted else { throw modelError("The indices of the submesh \(source.name) can't be converted") }
        guard let buffer = converted.indexBuffer as? MTKMeshBuffer else {
            throw modelError("The index buffer of the submesh \(source.name) isn't from an MTKMeshBufferAllocator")
        }
        primitive = kind.primitive
        indexType = isLong ? .uint32 : .uint16
        indexBuffer = buffer
        indexCount = converted.indexCount
        name = source.name
    }
}

@objc @implementation extension MTKSubmesh {
    @nonobjc final let drawn: DrawnSubmesh
    @nonobjc final weak var owner: MTKMesh?
    var name: String

    /// Not in the header: only a mesh makes submeshes.
    @objc(initWithDrawnSubmesh:) fileprivate init(_ drawn: DrawnSubmesh) {
        self.drawn = drawn
        name = drawn.name
        super.init()
    }

    var primitiveType: MTLPrimitiveType { drawn.primitive }
    var indexType: MTLIndexType { drawn.indexType }
    var indexBuffer: MTKMeshBuffer { drawn.indexBuffer }
    var indexCount: UInt { UInt(drawn.indexCount) }
    weak var mesh: MTKMesh? { owner }
}

/// What Metal draws of a mesh.
final class DrawnMesh: NSObject {
    let buffers: [MTKMeshBuffer]
    let submeshes: [MTKSubmesh]
    let descriptor: MDLVertexDescriptor
    let vertexCount: Int

    init(_ source: MDLMesh) throws {
        buffers = try source.vertexBuffers.map {
            guard let buffer = $0 as? MTKMeshBuffer else {
                throw modelError("A vertex buffer of the mesh \(source.name) isn't from an MTKMeshBufferAllocator")
            }
            return buffer
        }
        submeshes = try (source.submeshes ?? []).compactMap { $0 as? MDLSubmesh }.map { MTKSubmesh(try DrawnSubmesh($0)) }
        descriptor = MDLVertexDescriptor(vertexDescriptor: source.vertexDescriptor)
        vertexCount = source.vertexCount
    }
}

@objc @implementation extension MTKMesh {
    @nonobjc final let drawn: DrawnMesh
    var name: String

    @objc(initWithMesh:device:error:) init(mesh: MDLMesh, device: any MTLDevice) throws {
        drawn = try DrawnMesh(mesh)
        name = mesh.name
        super.init()
        for submesh in drawn.submeshes { submesh.owner = self }
    }

    @objc(newMeshesFromAsset:device:sourceMeshes:error:)
    class func __newMeshes(from asset: MDLAsset, device: any MTLDevice, sourceMeshes: AutoreleasingUnsafeMutablePointer<NSArray?>?) throws -> [MTKMesh] {
        let sources = asset.childObjects(of: MDLMesh.self).compactMap { $0 as? MDLMesh }
        let meshes = try sources.map { try MTKMesh(mesh: $0, device: device) }
        sourceMeshes?.pointee = sources as NSArray
        return meshes
    }

    var vertexBuffers: [MTKMeshBuffer] { drawn.buffers }
    var vertexDescriptor: MDLVertexDescriptor { drawn.descriptor }
    var submeshes: [MTKSubmesh] { drawn.submeshes }
    var vertexCount: UInt { UInt(drawn.vertexCount) }
}
