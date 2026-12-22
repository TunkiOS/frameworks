import Foundation
import SceneCore
import SceneSCN

/// A geometry of the engine's in plain numbers, for a program's own to be made of.
public struct ReadGeometry {

    /// One value for each vertex, under the name SceneKit has for what it is.
    public struct Source: Equatable {
        public var semantic: String
        public var components: Int
        public var values: [Float]
    }
    /// Primitives that share a material.
    public struct Element: Equatable {
        /// SceneKit's number for the kind of primitives.
        public var primitive: Int
        public var primitiveCount: Int
        public var indices: [UInt32]
        /// Which of the geometry's materials they have.
        public var material: Int
    }
    public var sources: [Source] = []
    public var elements: [Element] = []

    public init(_ geometry: EngineGeometry) {
        self.init(mesh: geometry.sceneGraphGeometry.mesh)
    }

    init(mesh: MeshBuffer) {
        for stream in mesh.streams {
            let name: String? = switch stream.semantic {
            case .position: "kGeometrySourceSemanticVertex"
            case .normal: "kGeometrySourceSemanticNormal"
            case .tangent: "kGeometrySourceSemanticTangent"
            case .color: "kGeometrySourceSemanticColor"
            case .textureCoordinate: "kGeometrySourceSemanticTexcoord"
            default: nil
            }
            if let name { sources.append(Source(semantic: name, components: stream.componentCount, values: stream.data)) }
        }
        for part in mesh.submeshes {
            var indices = part.range.map { UInt32(mesh.vertex(at: $0)) }
            let kind: (number: Int, count: Int)
            switch part.primitive {
            case .triangles: kind = (0, indices.count / 3)
            case .triangleStrip: kind = (1, max(indices.count - 2, 0))
            case .lines: kind = (2, indices.count / 2)
            case .lineStrip:
                // SceneKit has no strips of lines.
                indices = zip(indices, indices.dropFirst()).flatMap { [$0, $1] }
                kind = (2, indices.count / 2)
            case .points: kind = (3, indices.count)
            }
            elements.append(Element(primitive: kind.number, primitiveCount: kind.count, indices: indices, material: part.materialIndex))
        }
    }
}

/// A color's sRGB parts from the light it is, which is how the engine keeps what it reads.
public func encodedColor(_ linear: SIMD4<Float>) -> SIMD4<Float> {
    func encode(_ value: Float) -> Float {
        Float(value <= 0.0031308 ? Double(value) * 12.92 : 1.055 * pow(Double(value), 1 / 2.4) - 0.055)
    }
    return SIMD4(encode(linear.x), encode(linear.y), encode(linear.z), linear.w)
}
