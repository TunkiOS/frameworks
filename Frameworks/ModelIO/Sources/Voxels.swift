import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel
import simd

// MDLVoxelArray: the engine's voxel array voxelizes surfaces, answers for indices and places, combines arrays and makes meshes.
// Indices pass as data of MDLVoxelIndex values.

@objc @implementation extension MDLVoxelArray {
    @nonobjc final var voxels = VoxelArray(indices: [], boundingBox: BoundingBox(min: .zero, max: .one), voxelExtent: 1)

    init(asset: MDLAsset, divisions: Int32, patchRadius: Float) {
        super.init()
        voxels = VoxelArray(asset: asset.engineAsset().asset, divisions: divisions, patchRadius: patchRadius)
    }

    init(asset: MDLAsset, divisions: Int32, interiorShells: Int32, exteriorShells: Int32, patchRadius: Float) {
        super.init()
        voxels = VoxelArray(asset: asset.engineAsset().asset, divisions: divisions, interiorShells: interiorShells,
                            exteriorShells: exteriorShells, patchRadius: patchRadius)
    }

    init(asset: MDLAsset, divisions: Int32, interiorNBWidth: Float, exteriorNBWidth: Float, patchRadius: Float) {
        super.init()
        voxels = VoxelArray(asset: asset.engineAsset().asset, divisions: divisions, interiorNBWidth: interiorNBWidth,
                            exteriorNBWidth: exteriorNBWidth, patchRadius: patchRadius)
    }

    init(data voxelData: Data, boundingBox: MDLAxisAlignedBoundingBox, voxelExtent: Float) {
        super.init()
        let indices = voxelData.withUnsafeBytes { bytes in
            (0..<(bytes.count / 16)).map { bytes.loadUnaligned(fromByteOffset: $0 * 16, as: VoxelIndex.self) }
        }
        voxels = VoxelArray(indices: indices, boundingBox: boundingBox.engine, voxelExtent: voxelExtent)
    }

    override init() { super.init() }

    var count: UInt { UInt(voxels.count) }
    func voxelIndices() -> Data? { Self.data(voxels.voxelIndices()) }
    @objc(voxelsWithinExtent:) func voxels(within extent: MDLVoxelIndexExtent) -> Data? {
        Self.data(voxels.voxels(within: VoxelIndexExtent(minimumExtent: extent.minimumExtent, maximumExtent: extent.maximumExtent)))
    }

    func voxelExists(atIndex index: MDLVoxelIndex, allowAnyX: Bool, allowAnyY: Bool, allowAnyZ: Bool, allowAnyShell: Bool) -> Bool {
        voxels.voxelExists(atIndex: index, allowAnyX: allowAnyX, allowAnyY: allowAnyY, allowAnyZ: allowAnyZ, allowAnyShell: allowAnyShell)
    }

    func setVoxelAtIndex(_ index: MDLVoxelIndex) { voxels.setVoxel(atIndex: index) }

    @objc(setVoxelsForMesh:divisions:patchRadius:) func setVoxelsFor(_ mesh: MDLMesh, divisions: Int32, patchRadius: Float) {
        voxels.setVoxels(for: mesh.engineMesh(), divisions: divisions, patchRadius: patchRadius)
    }

    @objc(setVoxelsForMesh:divisions:interiorShells:exteriorShells:patchRadius:) func setVoxelsFor(_ mesh: MDLMesh, divisions: Int32, interiorShells: Int32, exteriorShells: Int32, patchRadius: Float) {
        voxels.setVoxels(for: mesh.engineMesh(), divisions: divisions, interiorShells: interiorShells, exteriorShells: exteriorShells,
                         patchRadius: patchRadius)
    }

    @objc(setVoxelsForMesh:divisions:interiorNBWidth:exteriorNBWidth:patchRadius:) func setVoxelsFor(_ mesh: MDLMesh, divisions: Int32, interiorNBWidth: Float, exteriorNBWidth: Float, patchRadius: Float) {
        voxels.setVoxels(for: mesh.engineMesh(), divisions: divisions, interiorNBWidth: interiorNBWidth, exteriorNBWidth: exteriorNBWidth,
                         patchRadius: patchRadius)
    }

    @objc(unionWithVoxels:) func union(with voxels: MDLVoxelArray) { self.voxels.union(with: voxels.voxels) }
    @objc(intersectWithVoxels:) func intersect(with voxels: MDLVoxelArray) { self.voxels.intersect(with: voxels.voxels) }
    @objc(differenceWithVoxels:) func difference(with voxels: MDLVoxelArray) { self.voxels.difference(with: voxels.voxels) }

    var voxelIndexExtent: MDLVoxelIndexExtent {
        let extent = voxels.voxelIndexExtent
        return MDLVoxelIndexExtent(minimumExtent: extent.minimumExtent, maximumExtent: extent.maximumExtent)
    }

    var boundingBox: MDLAxisAlignedBoundingBox { MDLAxisAlignedBoundingBox(voxels.voxelBoundingBox) }
    func index(ofSpatialLocation location: vector_float3) -> MDLVoxelIndex { voxels.index(ofSpatialLocation: location) }
    func spatialLocation(ofIndex index: MDLVoxelIndex) -> vector_float3 { voxels.spatialLocation(ofIndex: index) }
    func voxelBoundingBox(atIndex index: MDLVoxelIndex) -> MDLAxisAlignedBoundingBox {
        MDLAxisAlignedBoundingBox(voxels.voxelBoundingBox(atIndex: index))
    }

    func convertToSignedShellField() { voxels.convertToSignedShellField() }
    var isValidSignedShellField: Bool { voxels.isValidSignedShellField }
    var shellFieldInteriorThickness: Float {
        get { voxels.shellFieldInteriorThickness }
        set { voxels.shellFieldInteriorThickness = newValue }
    }
    var shellFieldExteriorThickness: Float {
        get { voxels.shellFieldExteriorThickness }
        set { voxels.shellFieldExteriorThickness = newValue }
    }

    func coarseMesh() -> MDLMesh? { coarseMesh(using: nil) }
    @objc(coarseMeshUsingAllocator:) func coarseMesh(using allocator: (any MDLMeshBufferAllocator)?) -> MDLMesh? {
        voxels.coarseMesh(allocator: PeerAllocator(allocator)).map { MDLMesh(adopting: $0) }
    }
    @objc(meshUsingAllocator:) func mesh(using allocator: (any MDLMeshBufferAllocator)?) -> MDLMesh? {
        voxels.mesh(allocator: PeerAllocator(allocator)).map { MDLMesh(adopting: $0) }
    }
}

extension MDLVoxelArray {
    convenience init(engine: VoxelArray) {
        self.init()
        voxels = engine
    }

    private static func data(_ indices: [VoxelIndex]) -> Data { indices.withUnsafeBytes { Data($0) } }
}
