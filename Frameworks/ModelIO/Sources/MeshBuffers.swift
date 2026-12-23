import Foundation
import ModelIOPrivate
import SceneModel

// Mesh buffers in memory: MDLMeshBufferData, whose bytes are an NSMutableData, its allocator, zone and map. A mesh takes any
// buffer that adopts MDLMeshBuffer (MetalKit's, over Metal buffers), through the adapters at the end.

@objc @implementation extension MDLMeshBufferMap {
    @nonobjc final var pointer: UnsafeMutableRawPointer
    @nonobjc final var deallocator: (() -> Void)?
    /// What the bytes belong to, kept as long as the map.
    @nonobjc final var owner: AnyObject?

    init(bytes: UnsafeMutableRawPointer, deallocator: (() -> Void)? = nil) {
        pointer = bytes
        self.deallocator = deallocator
        super.init()
    }

    deinit { deallocator?() }

    var bytes: UnsafeMutableRawPointer { pointer }
}

@objc @implementation extension MDLMeshBufferData {
    @nonobjc final var storage: NSMutableData
    @nonobjc final var kind: MDLMeshBufferType
    @nonobjc final var ownAllocator: (any MDLMeshBufferAllocator)?
    @nonobjc final var ownZone: (any MDLMeshBufferZone)?

    init(type: MDLMeshBufferType, length: UInt) {
        storage = NSMutableData(length: Int(length)) ?? NSMutableData()
        kind = type
        super.init()
    }

    init(type: MDLMeshBufferType, data: Data?) {
        storage = NSMutableData(data: data ?? Data())
        kind = type
        super.init()
    }

    override init() {
        storage = NSMutableData()
        kind = .vertex
        super.init()
    }

    var data: Data { storage as Data }
    var length: UInt { UInt(storage.length) }
    var type: MDLMeshBufferType { kind }

    var allocator: any MDLMeshBufferAllocator {
        if let ownAllocator { return ownAllocator }
        let made = MDLMeshBufferDataAllocator()
        ownAllocator = made
        return made
    }

    @objc(fillData:offset:) func fill(_ data: Data, offset: UInt) {
        guard offset < length else { return }
        let count = min(data.count, storage.length - Int(offset))
        data.withUnsafeBytes { bytes in
            guard let source = bytes.baseAddress, count > 0 else { return }
            storage.replaceBytes(in: NSRange(location: Int(offset), length: count), withBytes: source)
        }
    }

    func map() -> MDLMeshBufferMap {
        let map = MDLMeshBufferMap(bytes: storage.mutableBytes, deallocator: nil)
        map.owner = self
        return map
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = MDLMeshBufferData(type: kind, data: data)
        copy.ownAllocator = ownAllocator
        copy.ownZone = ownZone
        return copy
    }
}

@objc @implementation extension MDLMeshBufferZoneDefault {
    @nonobjc final var room: UInt = 0
    @nonobjc final var ownAllocator: (any MDLMeshBufferAllocator)?

    var capacity: UInt { room }
    var allocator: any MDLMeshBufferAllocator { ownAllocator ?? MDLMeshBufferDataAllocator() }
}

extension MDLMeshBufferZoneDefault {
    convenience init(capacity: UInt, allocator: any MDLMeshBufferAllocator) {
        self.init()
        room = capacity
        ownAllocator = allocator
    }
}

@objc @implementation extension MDLMeshBufferDataAllocator {
    func newZone(_ capacity: UInt) -> any MDLMeshBufferZone { MDLMeshBufferZoneDefault(capacity: capacity, allocator: self) }

    func newZoneForBuffers(withSize sizes: [NSNumber], andType types: [NSNumber]) -> any MDLMeshBufferZone {
        newZone(sizes.reduce(0) { $0 + $1.uintValue })
    }

    func newBuffer(_ length: UInt, type: MDLMeshBufferType) -> any MDLMeshBuffer {
        owned(MDLMeshBufferData(type: type, length: length))
    }

    @objc(newBufferWithData:type:) func newBuffer(with data: Data, type: MDLMeshBufferType) -> any MDLMeshBuffer {
        owned(MDLMeshBufferData(type: type, data: data))
    }

    @objc(newBufferFromZone:length:type:) func newBuffer(from zone: (any MDLMeshBufferZone)?, length: UInt, type: MDLMeshBufferType) -> (any MDLMeshBuffer)? {
        owned(MDLMeshBufferData(type: type, length: length), zone: zone)
    }

    @objc(newBufferFromZone:data:type:) func newBuffer(from zone: (any MDLMeshBufferZone)?, data: Data, type: MDLMeshBufferType) -> (any MDLMeshBuffer)? {
        owned(MDLMeshBufferData(type: type, data: data), zone: zone)
    }
}

extension MDLMeshBufferDataAllocator {
    fileprivate final func owned(_ buffer: MDLMeshBufferData, zone: (any MDLMeshBufferZone)? = nil) -> MDLMeshBufferData {
        buffer.ownAllocator = self
        buffer.ownZone = zone
        return buffer
    }
}

// MARK: - The engine's view

/// Any mesh buffer as the engine's: its bytes read and written where they are, through its map.
final class PeerBuffer: ModelMeshBuffer {
    let object: any MDLMeshBuffer
    private let meshAllocator: (any ModelMeshBufferAllocator)?

    /// `allocator`, when given, stands for the buffer's own: a mesh's first buffer carries the mesh's.
    init(_ object: any MDLMeshBuffer, allocator: (any ModelMeshBufferAllocator)? = nil) {
        self.object = object
        meshAllocator = allocator
    }

    var length: Int { Int(object.length) }
    var type: MeshBufferType { MeshBufferType(rawValue: object.type.rawValue) ?? .vertex }
    var allocator: any ModelMeshBufferAllocator { meshAllocator ?? PeerAllocator(object.allocator) }
    var zone: (any ModelMeshBufferZone)? { nil }

    func withUnsafeBytes<Result, Failure: Error>(
        _ body: (UnsafeRawBufferPointer) throws(Failure) -> Result
    ) throws(Failure) -> Result {
        let map = object.map()
        defer { withExtendedLifetime(map) {} }
        return try body(UnsafeRawBufferPointer(start: map.bytes, count: length))
    }

    func withUnsafeMutableBytes<Result, Failure: Error>(
        _ body: (UnsafeMutableRawBufferPointer) throws(Failure) -> Result
    ) throws(Failure) -> Result {
        let map = object.map()
        defer { withExtendedLifetime(map) {} }
        return try body(UnsafeMutableRawBufferPointer(start: map.bytes, count: length))
    }
}

/// Any buffer zone as the engine's.
final class PeerZone: ModelMeshBufferZone {
    let object: any MDLMeshBufferZone

    init(_ object: any MDLMeshBufferZone) { self.object = object }

    var capacity: Int { Int(object.capacity) }
    var allocator: any ModelMeshBufferAllocator { PeerAllocator(object.allocator) }
}

/// Any buffer allocator as the engine's, so the engine's new buffers are the allocator's.
final class PeerAllocator: ModelMeshBufferAllocator {
    let object: any MDLMeshBufferAllocator

    /// An allocator object, or one of memory buffers without one.
    init(_ object: (any MDLMeshBufferAllocator)?) { self.object = object ?? MDLMeshBufferDataAllocator() }

    func makeZone(capacity: Int) -> any ModelMeshBufferZone { PeerZone(object.newZone(UInt(capacity))) }

    func makeZone(sizes: [Int], types: [MeshBufferType]) -> any ModelMeshBufferZone {
        PeerZone(object.newZoneForBuffers(withSize: sizes.map { NSNumber(value: $0) }, andType: types.map { NSNumber(value: $0.rawValue) }))
    }

    func makeBuffer(length: Int, type: MeshBufferType) -> any ModelMeshBuffer {
        PeerBuffer(object.newBuffer(UInt(length), type: MDLMeshBufferType(type)))
    }

    func makeBuffer(bytes: UnsafeRawBufferPointer, type: MeshBufferType) -> any ModelMeshBuffer {
        PeerBuffer(object.newBuffer(with: Data(bytes), type: MDLMeshBufferType(type)))
    }

    func makeBuffer(zone: (any ModelMeshBufferZone)?, length: Int, type: MeshBufferType) -> (any ModelMeshBuffer)? {
        object.newBuffer(from: (zone as? PeerZone)?.object, length: UInt(length), type: MDLMeshBufferType(type)).map { PeerBuffer($0) }
    }

    func makeBuffer(zone: (any ModelMeshBufferZone)?, bytes: UnsafeRawBufferPointer, type: MeshBufferType) -> (any ModelMeshBuffer)? {
        object.newBuffer(from: (zone as? PeerZone)?.object, data: Data(bytes), type: MDLMeshBufferType(type)).map { PeerBuffer($0) }
    }

    /// The buffer object of an engine buffer: the one it stands for, or a new one with its bytes.
    func object(_ buffer: any ModelMeshBuffer) -> any MDLMeshBuffer {
        if let peer = buffer as? PeerBuffer { return peer.object }
        return object.newBuffer(with: buffer.withUnsafeBytes { Data($0) }, type: MDLMeshBufferType(buffer.type))
    }
}

extension MDLMeshBufferType {
    init(_ type: MeshBufferType) { self = MDLMeshBufferType(rawValue: type.rawValue) ?? .vertex }
}

extension MDLMeshBufferData {
    /// The buffer's zone. The name is also one of NSObject's old methods, so Swift doesn't see the header's property.
    @objc(zone) final func zoneObject() -> any MDLMeshBufferZone {
        if let ownZone { return ownZone }
        let made = MDLMeshBufferZoneDefault(capacity: 0, allocator: allocator)
        ownZone = made
        return made
    }
}
