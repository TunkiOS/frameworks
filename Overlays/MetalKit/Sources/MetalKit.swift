import Metal
import ModelIO

// The throwing forms of the MetalKit calls whose Objective-C versions
// report failure through an NSError out parameter.

@available(macOS 10.11, iOS 9.0, tvOS 9.0, *)
extension MTKMesh {
    /// Builds Metal meshes for every mesh in a Model I/O asset.
    ///
    /// Returns the asset's Model I/O meshes together with the Metal meshes
    /// made from them, in the same order. Throws the underlying error if
    /// any mesh cannot be created.
    public class func newMeshes(asset: MDLAsset, device: MTLDevice) throws
        -> (modelIOMeshes: [MDLMesh], metalKitMeshes: [MTKMesh]) {
        var modelIO: NSArray?
        let built = try MTKMesh.__newMeshes(from: asset, device: device, sourceMeshes: &modelIO)
        let originals = (modelIO as? [MDLMesh]) ?? []
        return (originals, built)
    }
}

@available(swift 4)
@available(macOS 10.12, iOS 10.0, tvOS 10.0, *)
/// Converts a Metal vertex descriptor to its Model I/O equivalent.
///
/// Throws the underlying error if the descriptor cannot be represented.
public func MTKModelIOVertexDescriptorFromMetalWithError(_ metalDescriptor: MTLVertexDescriptor) throws -> MDLVertexDescriptor {
    var failure: NSError?
    let result = __MTKModelIOVertexDescriptorFromMetalWithError(metalDescriptor, &failure)
    if let failure { throw failure }
    return result
}

@available(swift 4)
@available(macOS 10.12, iOS 10.0, tvOS 10.0, *)
/// Converts a Model I/O vertex descriptor to its Metal equivalent.
///
/// Throws the underlying error if the descriptor cannot be represented;
/// returns nil when the conversion produces no descriptor.
public func MTKMetalVertexDescriptorFromModelIOWithError(_ modelIODescriptor: MDLVertexDescriptor) throws -> MTLVertexDescriptor? {
    var failure: NSError?
    let result = __MTKMetalVertexDescriptorFromModelIOWithError(modelIODescriptor, &failure)
    if let failure { throw failure }
    return result
}
