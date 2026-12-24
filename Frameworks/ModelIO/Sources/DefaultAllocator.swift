import Foundation

/// An allocator of mesh buffers kept in memory, under a second name.
///
/// No header declares this class. The system's library exports it, and on macOS 27.0 the Objective-C runtime shows it
/// as a subclass of NSObject that is a mesh buffer allocator with the six methods of one. Called through the public
/// protocol, it makes `MDLMeshBufferData` buffers that name it as their allocator and no zone, and
/// `MDLMeshBufferZoneDefault` zones of the capacity asked for. `testDefaultAllocator` in Tests/main.swift pins this.
@objc(MDLMeshBufferAllocatorDefault)
public class MDLMeshBufferAllocatorDefault: NSObject, MDLMeshBufferAllocator {
    /// A zone that can hold `capacity` bytes of buffers.
    public func newZone(_ capacity: UInt) -> any MDLMeshBufferZone {
        MDLMeshBufferZoneDefault(capacity: capacity, allocator: self)
    }

    /// A zone large enough for buffers of these sizes together.
    public func newZoneForBuffers(withSize sizes: [NSNumber], andType types: [NSNumber]) -> any MDLMeshBufferZone {
        newZone(sizes.reduce(0) { $0 + $1.uintValue })
    }

    /// A buffer of `length` zero bytes.
    public func newBuffer(_ length: UInt, type: MDLMeshBufferType) -> any MDLMeshBuffer {
        owned(MDLMeshBufferData(type: type, length: length), zone: nil)
    }

    /// A buffer holding a copy of `data`.
    public func newBuffer(with data: Data, type: MDLMeshBufferType) -> any MDLMeshBuffer {
        owned(MDLMeshBufferData(type: type, data: data), zone: nil)
    }

    /// A buffer of `length` zero bytes that belongs to a zone.
    public func newBuffer(from zone: (any MDLMeshBufferZone)?, length: UInt, type: MDLMeshBufferType) -> (any MDLMeshBuffer)? {
        owned(MDLMeshBufferData(type: type, length: length), zone: zone)
    }

    /// A buffer holding a copy of `data` that belongs to a zone.
    public func newBuffer(from zone: (any MDLMeshBufferZone)?, data: Data, type: MDLMeshBufferType) -> (any MDLMeshBuffer)? {
        owned(MDLMeshBufferData(type: type, data: data), zone: zone)
    }

    private func owned(_ buffer: MDLMeshBufferData, zone: (any MDLMeshBufferZone)?) -> MDLMeshBufferData {
        buffer.ownAllocator = self
        buffer.ownZone = zone
        return buffer
    }
}
