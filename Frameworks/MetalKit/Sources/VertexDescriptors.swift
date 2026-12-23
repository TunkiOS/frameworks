import Foundation
import Metal
import MetalKitPrivate
import ModelIO

// Vertex formats and descriptors, from Metal to Model I/O and back.

/// An error of the domain that meshes and vertex descriptors have.
func modelError(_ message: String) -> NSError {
    NSError(domain: MTKModelError.domain.rawValue, code: 0, userInfo: [MTKModelError.key.rawValue: message])
}

@c(MTKModelIOVertexFormatFromMetal) @implementation
public func MTKModelIOVertexFormatFromMetal(_ vertexFormat: MTLVertexFormat) -> MDLVertexFormat {
    MDLVertexFormat(rawValue: VertexFormats.modelIO(metal: vertexFormat.rawValue)) ?? .invalid
}

@c(MTKMetalVertexFormatFromModelIO) @implementation
public func MTKMetalVertexFormatFromModelIO(_ vertexFormat: MDLVertexFormat) -> MTLVertexFormat {
    MTLVertexFormat(rawValue: VertexFormats.metal(modelIO: vertexFormat.rawValue)) ?? .invalid
}

/// How many attributes, and how many layouts, Metal's descriptors have.
private let slots = 31

/// The Metal descriptor, or an error when an attribute has a format that Metal doesn't.
func metalDescriptor(_ source: MDLVertexDescriptor) throws -> MTLVertexDescriptor {
    let made = MTLVertexDescriptor()
    for case let (index, attribute as MDLVertexAttribute) in source.attributes.enumerated().prefix(slots) where attribute.format != .invalid {
        let format = MTKMetalVertexFormatFromModelIO(attribute.format)
        guard format != .invalid else { throw modelError("Metal has no vertex format like Model I/O's \(attribute.format.rawValue)") }
        made.attributes[index].format = format
        made.attributes[index].offset = attribute.offset
        made.attributes[index].bufferIndex = attribute.bufferIndex
    }
    for case let (index, layout as MDLVertexBufferLayout) in source.layouts.enumerated().prefix(slots) {
        made.layouts[index].stride = layout.stride
    }
    return made
}

/// The Model I/O descriptor, whose attributes have no names, or an error when an attribute has a format that Model I/O doesn't.
private func modelIODescriptor(_ source: MTLVertexDescriptor) throws -> MDLVertexDescriptor {
    var attributes: [MDLVertexAttribute] = [], layouts: [MDLVertexBufferLayout] = []
    for index in 0..<slots {
        let attribute = MDLVertexAttribute()
        if let given = source.attributes[index], given.format != .invalid {
            let format = MTKModelIOVertexFormatFromMetal(given.format)
            guard format != .invalid else { throw modelError("Model I/O has no vertex format like Metal's \(given.format.rawValue)") }
            attribute.format = format
            attribute.offset = given.offset
            attribute.bufferIndex = given.bufferIndex
        }
        attributes.append(attribute)
        layouts.append(MDLVertexBufferLayout(stride: source.layouts[index]?.stride ?? 0))
    }
    let made = MDLVertexDescriptor()
    made.attributes = NSMutableArray(array: attributes)
    made.layouts = NSMutableArray(array: layouts)
    return made
}

@_cdecl("MTKMetalVertexDescriptorFromModelIO") @implementation
public func MTKMetalVertexDescriptorFromModelIO(_ modelIODescriptor: MDLVertexDescriptor) -> MTLVertexDescriptor? {
    try? metalDescriptor(modelIODescriptor)
}

@_cdecl("MTKMetalVertexDescriptorFromModelIOWithError") @implementation
public func __MTKMetalVertexDescriptorFromModelIOWithError(_ modelIODescriptor: MDLVertexDescriptor,
                                                         _ error: NSErrorPointer) -> MTLVertexDescriptor? {
    do { return try metalDescriptor(modelIODescriptor) } catch let failure {
        error?.pointee = failure as NSError
        return nil
    }
}

// QUIRK: these two never return nil. For a format Model I/O doesn't have the descriptor is an empty one, with no attributes and no
// layouts. Seen through the public functions on macOS 27.0; testVertexDescriptors pins it.

@_cdecl("MTKModelIOVertexDescriptorFromMetal") @implementation
public func MTKModelIOVertexDescriptorFromMetal(_ metalDescriptor: MTLVertexDescriptor) -> MDLVertexDescriptor {
    __MTKModelIOVertexDescriptorFromMetalWithError(metalDescriptor, nil)
}

@_cdecl("MTKModelIOVertexDescriptorFromMetalWithError") @implementation
public func __MTKModelIOVertexDescriptorFromMetalWithError(_ metalDescriptor: MTLVertexDescriptor,
                                                         _ error: NSErrorPointer) -> MDLVertexDescriptor {
    do { return try modelIODescriptor(metalDescriptor) } catch let failure {
        error?.pointee = failure as NSError
        let empty = MDLVertexDescriptor()
        empty.attributes = []
        empty.layouts = []
        return empty
    }
}
