import Foundation
import Metal
import MetalKitPrivate
import ModelIO

// Model I/O's mesh buffers in Metal buffers.

/// Several mesh buffers in one Metal buffer.
@objc(MTKMeshBufferZone) final class MeshBufferZone: NSObject, MDLMeshBufferZone {
    let owner: MTKMeshBufferAllocator
    let buffer: any MTLBuffer
    private var layout: ZoneLayout
    private let lock = NSLock()

    init(capacity: Int, buffer: any MTLBuffer, owner: MTKMeshBufferAllocator) {
        self.owner = owner
        self.buffer = buffer
        layout = ZoneLayout(capacity: capacity)
    }

    var capacity: Int { layout.capacity }
    var allocator: any MDLMeshBufferAllocator { owner }

    func take(_ length: Int, _ type: MDLMeshBufferType) -> Int? {
        lock.withLock { layout.take(length, isVertices: type != .index) }
    }

    func giveBack(_ offset: Int) { lock.withLock { layout.giveBack(offset) } }
}

@objc @implementation extension MTKMeshBufferAllocator {
    @nonobjc final let ownDevice: any MTLDevice

    init(device: any MTLDevice) {
        ownDevice = device
        super.init()
    }

    var device: any MTLDevice { ownDevice }

    @nonobjc final func zone(capacity: Int) -> MeshBufferZone {
        // Metal makes no empty buffers.
        guard let buffer = ownDevice.makeBuffer(length: max(capacity, 1)) else {
            fatalError("MTKMeshBufferAllocator: no memory for a zone of \(capacity) bytes")
        }
        return MeshBufferZone(capacity: capacity, buffer: buffer, owner: self)
    }

    /// A buffer of its own, or in a zone, or nil when it is empty or there is no room.
    @nonobjc final func buffer(_ length: Int, _ type: MDLMeshBufferType, in zone: (any MDLMeshBufferZone)? = nil,
                               bytes: UnsafeRawBufferPointer? = nil) -> MTKMeshBuffer? {
        guard length > 0 else { return nil }
        let made: MTKMeshBuffer
        if let zone {
            guard let zone = zone as? MeshBufferZone, let offset = zone.take(length, type) else { return nil }
            made = MTKMeshBuffer(MeshBufferPlace(buffer: zone.buffer, offset: offset, length: length, type: type, allocator: self, zone: zone))
        } else {
            guard let buffer = ownDevice.makeBuffer(length: length) else { return nil }
            made = MTKMeshBuffer(MeshBufferPlace(buffer: buffer, offset: 0, length: length, type: type, allocator: self, zone: nil))
        }
        if let bytes { made.contents.copyMemory(from: UnsafeRawBufferPointer(rebasing: bytes.prefix(length))) }
        return made
    }

    @objc(newZone:) func newZone(_ capacity: UInt) -> any MDLMeshBufferZone { zone(capacity: Int(capacity)) }

    @objc(newZoneForBuffersWithSize:andType:)
    func newZoneForBuffers(withSize sizes: [NSNumber], andType types: [NSNumber]) -> any MDLMeshBufferZone {
        zone(capacity: ZoneLayout.capacity(for: zip(sizes, types).map { ($0.intValue, $1.uintValue != MDLMeshBufferType.index.rawValue) }))
    }

    // Model I/O's protocol says a buffer is always made. Apple's returns nil when it is empty, which Swift can only say like this.

    @objc(newBuffer:type:) func newBuffer(_ length: UInt, type: MDLMeshBufferType) -> any MDLMeshBuffer {
        unsafeBitCast(buffer(Int(length), type) as AnyObject?, to: (any MDLMeshBuffer).self)
    }

    @objc(newBufferWithData:type:) func newBuffer(with data: Data, type: MDLMeshBufferType) -> any MDLMeshBuffer {
        unsafeBitCast(data.withUnsafeBytes { buffer(data.count, type, bytes: $0) } as AnyObject?, to: (any MDLMeshBuffer).self)
    }

    @objc(newBufferFromZone:length:type:)
    func newBuffer(from zone: (any MDLMeshBufferZone)?, length: UInt, type: MDLMeshBufferType) -> (any MDLMeshBuffer)? {
        buffer(Int(length), type, in: zone)
    }

    @objc(newBufferFromZone:data:type:)
    func newBuffer(from zone: (any MDLMeshBufferZone)?, data: Data, type: MDLMeshBufferType) -> (any MDLMeshBuffer)? {
        data.withUnsafeBytes { buffer(data.count, type, in: zone, bytes: $0) }
    }
}

/// Where a mesh buffer is.
final class MeshBufferPlace: NSObject {
    let buffer: any MTLBuffer
    let offset: Int
    let length: Int
    let type: MDLMeshBufferType
    let allocator: MTKMeshBufferAllocator
    let zone: MeshBufferZone?

    init(buffer: any MTLBuffer, offset: Int, length: Int, type: MDLMeshBufferType, allocator: MTKMeshBufferAllocator, zone: MeshBufferZone?) {
        self.buffer = buffer
        self.offset = offset
        self.length = length
        self.type = type
        self.allocator = allocator
        self.zone = zone
    }

    deinit { zone?.giveBack(offset) }
}

@objc @implementation extension MTKMeshBuffer {
    @nonobjc final let place: MeshBufferPlace
    @nonobjc final var ownName = ""

    /// Not in the header: only an allocator makes buffers.
    @objc(initWithPlace:) fileprivate init(_ place: MeshBufferPlace) {
        self.place = place
        super.init()
    }

    /// The buffer's own bytes in the Metal buffer.
    @nonobjc final var contents: UnsafeMutableRawBufferPointer {
        UnsafeMutableRawBufferPointer(start: place.buffer.contents() + place.offset, count: place.length)
    }

    var length: UInt { UInt(place.length) }
    var allocator: MTKMeshBufferAllocator { place.allocator }
    @objc(zone) func zone() -> (any MDLMeshBufferZone)? { place.zone }
    var buffer: any MTLBuffer { place.buffer }
    var offset: UInt { UInt(place.offset) }
    var type: MDLMeshBufferType { place.type }

    /// The name, which a Metal buffer that nothing else is in has as its label.
    var name: String {
        get { ownName }
        set {
            ownName = newValue
            if place.zone == nil { place.buffer.label = newValue }
        }
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        guard let copy = place.allocator.buffer(place.length, place.type, bytes: UnsafeRawBufferPointer(contents)) else {
            fatalError("MTKMeshBuffer: no memory for a copy of \(place.length) bytes")
        }
        return copy
    }

    @objc(fillData:offset:) func fill(_ data: Data, offset: UInt) {
        guard offset < length else { return }
        let count = min(data.count, place.length - Int(offset))
        data.withUnsafeBytes { bytes in
            UnsafeMutableRawBufferPointer(rebasing: contents[Int(offset)...]).copyMemory(from: UnsafeRawBufferPointer(rebasing: bytes.prefix(count)))
        }
    }

    /// The bytes, which stay as long as the map does.
    @objc(map) func map() -> MDLMeshBufferMap {
        MDLMeshBufferMap(bytes: contents.baseAddress!) { [self] in _ = self }
    }
}
