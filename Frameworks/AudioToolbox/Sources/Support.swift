import AudioToolboxPrivate
import Foundation

typealias Size = UnsafeMutablePointer<UInt32>
typealias Descriptions = UnsafeMutablePointer<AudioStreamPacketDescription>

/// Runs what a C function does, and gives back how it went.
func status(_ body: () throws -> Void) -> OSStatus {
    do {
        try body()
        return noErr
    } catch { return statusCode(error) }
}
func statusCode(_ error: any Error) -> OSStatus { (error as? AudioError ?? .parameter).status }
func check(_ status: OSStatus) throws { if status != noErr { throw AudioError(status) } }

func bytes(_ data: UnsafeRawPointer?, _ size: UInt32) -> [UInt8] { data.map { Array(UnsafeRawBufferPointer(start: $0, count: Int(size))) } ?? [] }
/// The bytes of a plain value.
func raw<Value: BitwiseCopyable>(_ value: Value) -> [UInt8] { withUnsafeBytes(of: value) { Array($0) } }
/// A plain value from bytes. There have to be as many as it has, or more.
func plain<Value: BitwiseCopyable>(_ bytes: [UInt8], or error: AudioError = .badSize) throws -> Value {
    guard bytes.count >= MemoryLayout<Value>.size else { throw error }
    return bytes.withUnsafeBytes { $0.loadUnaligned(as: Value.self) }
}

/// The value of a property: bytes, or an object that the caller has to release.
enum PropertyValue {
    case bytes([UInt8]), object(CFTypeRef)
    static func word(_ value: UInt32) -> PropertyValue { .bytes(raw(value)) }
    static func words(_ values: [UInt32]) -> PropertyValue { .bytes(values.flatMap { raw($0) }) }
    static func ranges(_ values: [Double]) -> PropertyValue {
        // No values at all means that anything will do, which is a range of nothing.
        .bytes((values.isEmpty ? [0] : values).flatMap { raw(AudioValueRange(mMinimum: $0, mMaximum: $0)) })
    }

    var size: Int { if case .bytes(let bytes) = self { bytes.count } else { 8 } }
    /// Puts the value where the caller wants it, and says how large it is.
    func give(_ size: Size?, _ data: UnsafeMutableRawPointer?, isExact: Bool = false, error: AudioError = .badSize) throws {
        guard let size, let data else { throw AudioError.parameter }
        guard isExact ? Int(size.pointee) == self.size : Int(size.pointee) >= self.size else { throw error }
        switch self {
        case .bytes(let bytes): bytes.withUnsafeBytes { if !$0.isEmpty { data.copyMemory(from: $0.baseAddress!, byteCount: $0.count) } }
        case .object(let object): data.storeBytes(of: Unmanaged.passRetained(object).toOpaque(), as: UnsafeMutableRawPointer.self)
        }
        size.pointee = UInt32(self.size)
    }
}

extension StreamFormat {
    init(_ description: AudioStreamBasicDescription) {
        self.init(description.mSampleRate, description.mFormatID, flags: description.mFormatFlags, bytesPerPacket: description.mBytesPerPacket,
                  framesPerPacket: description.mFramesPerPacket, bytesPerFrame: description.mBytesPerFrame, channels: description.mChannelsPerFrame, bits: description.mBitsPerChannel)
    }
    init(_ description: UnsafePointer<AudioStreamBasicDescription>?) throws {
        guard let description else { throw AudioError.parameter }
        self.init(description.pointee)
    }
    /// The format in the bytes of a description, or of only its identifier.
    init(_ bytes: [UInt8], or error: AudioError = AudioError("!spc")) throws {
        if bytes.count == 4 {
            self.init(0, try plain(bytes), channels: 0)
        } else {
            self.init(try plain(bytes, or: error) as AudioStreamBasicDescription)
        }
    }
    var description: AudioStreamBasicDescription {
        AudioStreamBasicDescription(mSampleRate: sampleRate, mFormatID: formatID, mFormatFlags: flags, mBytesPerPacket: bytesPerPacket, mFramesPerPacket: framesPerPacket,
                                    mBytesPerFrame: bytesPerFrame, mChannelsPerFrame: channels, mBitsPerChannel: bits, mReserved: 0)
    }
}

extension ChannelLayout {
    private static let head = 12, entry = 20
    init(_ bytes: [UInt8], or error: AudioError = AudioError("!spc")) throws {
        let head: (UInt32, UInt32, UInt32) = try plain(bytes, or: error)
        let count = head.0 == Self.usesDescriptions ? Int(head.2) : 0
        guard bytes.count >= Self.head + count * Self.entry else { throw error }
        self.init(tag: head.0, bitmap: head.1, labels: try (0..<count).map { try plain(Array(bytes[(Self.head + $0 * Self.entry)...])) })
    }
    init(_ layout: UnsafePointer<AudioChannelLayout>) {
        let count = layout.pointee.mNumberChannelDescriptions
        self = (try? ChannelLayout(AudioToolbox.bytes(layout, UInt32(Self.head) + count * UInt32(Self.entry)))) ?? ChannelLayout(tag: layout.pointee.mChannelLayoutTag)
    }
    /// As C has it. A layout without descriptions has the room for one all the same, unless it's to be as short as it can be.
    func bytes(isShort: Bool = false) -> [UInt8] {
        var out = raw(tag) + raw(bitmap) + raw(UInt32(labels.count))
        for label in labels { out += raw(label) + [UInt8](repeating: 0, count: Self.entry - 4) }
        return labels.isEmpty && !isShort ? out + [UInt8](repeating: 0, count: Self.entry) : out
    }
}

/// The buffers of a list, whose number is known only when the program runs.
struct Buffers {
    let list: UnsafeMutablePointer<AudioBufferList>
    init(_ list: UnsafeMutablePointer<AudioBufferList>) { self.list = list }
    init(_ list: UnsafePointer<AudioBufferList>) { self.list = UnsafeMutablePointer(mutating: list) }

    var count: Int { Int(list.pointee.mNumberBuffers) }
    subscript(_ index: Int) -> AudioBuffer {
        get { first[index] }
        nonmutating set { first[index] = newValue }
    }
    private var first: UnsafeMutablePointer<AudioBuffer> {
        (UnsafeMutableRawPointer(list) + MemoryLayout<AudioBufferList>.offset(of: \.mBuffers)!).assumingMemoryBound(to: AudioBuffer.self)
    }
    /// A list with room for so many buffers, which the caller frees.
    static func allocate(_ count: Int) -> Buffers {
        let size = MemoryLayout<AudioBufferList>.size + max(0, count - 1) * MemoryLayout<AudioBuffer>.stride
        let memory = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: 16)
        memory.initializeMemory(as: UInt8.self, repeating: 0, count: size)
        let list = memory.assumingMemoryBound(to: AudioBufferList.self)
        list.pointee.mNumberBuffers = UInt32(count)
        return Buffers(list)
    }
    func free() { UnsafeMutableRawPointer(list).deallocate() }

    /// The frames that every buffer has room for.
    func frames(of format: StreamFormat) -> Int {
        guard count >= format.blocks, format.bytesPerFrame > 0 else { return 0 }
        return (0..<format.blocks).map { Int(self[$0].mDataByteSize) / Int(format.bytesPerFrame) }.min() ?? 0
    }
    func blocks(of format: StreamFormat) -> [UnsafeMutableRawPointer]? {
        guard count >= format.blocks else { return nil }
        let blocks = (0..<format.blocks).compactMap { self[$0].mData }
        return blocks.count == format.blocks ? blocks : nil
    }
    func setSize(_ size: Int) { for index in 0..<count { self[index].mDataByteSize = UInt32(size) } }

    /// The first frames as samples. Nothing if the buffers aren't what the format needs.
    func samples(_ format: StreamFormat, frames: Int) -> [[Double]]? {
        guard let layout = SampleLayout(format) else { return nil }
        let frames = min(frames, self.frames(of: format))
        guard frames > 0 else { return silence(Int(format.channels), 0) }
        return blocks(of: format).map { layout.read($0, frames: frames) }
    }
    /// Writes samples from the start, and makes the buffers as long as they are.
    func write(_ samples: [[Double]], _ format: StreamFormat) {
        if let blocks = blocks(of: format), samples.first?.isEmpty == false { SampleLayout(format)?.write(samples, to: blocks) }
        setSize((samples.first?.count ?? 0) * Int(format.bytesPerFrame))
    }
    /// Writes packets one after the other, and says where each is.
    func write(_ packets: [[UInt8]], _ descriptions: Descriptions?) {
        var at = 0
        for (index, packet) in packets.enumerated() {
            if let data = self[0].mData { packet.withUnsafeBytes { if !$0.isEmpty { (data + at).copyMemory(from: $0.baseAddress!, byteCount: $0.count) } } }
            descriptions?[index] = AudioStreamPacketDescription(mStartOffset: Int64(at), mVariableFramesInPacket: 0, mDataByteSize: UInt32(packet.count))
            at += packet.count
        }
        self[0].mDataByteSize = UInt32(at)
    }
}

/// The packets in some memory: where descriptions say, or one after the other if all have the same size.
func packets(_ data: UnsafeRawPointer?, bytes: Int, count: Int, _ format: StreamFormat, _ descriptions: UnsafePointer<AudioStreamPacketDescription>?) throws -> [[UInt8]] {
    guard count > 0 else { return [] }
    guard let data else { throw AudioError.parameter }
    let size = Int(format.bytesPerPacket)
    guard descriptions != nil || size > 0 else { throw AudioError("!pkd") }
    return try (0..<count).map { index in
        let start = descriptions.map { Int($0[index].mStartOffset) } ?? index * size, length = descriptions.map { Int($0[index].mDataByteSize) } ?? size
        guard start >= 0, start + length <= bytes else { throw AudioError("insz") }
        return Array(UnsafeRawBufferPointer(start: data + start, count: length))
    }
}

/// The object that a reference of C stands for.
func object<Object: AnyObject>(_ reference: OpaquePointer?, _: Object.Type = Object.self) throws -> Object {
    guard let reference else { throw AudioError.parameter }
    return Unmanaged<Object>.fromOpaque(UnsafeRawPointer(reference)).takeUnretainedValue()
}
func reference(_ object: AnyObject) -> OpaquePointer { OpaquePointer(Unmanaged.passRetained(object).toOpaque()) }
func dispose<Object: AnyObject>(_ reference: OpaquePointer?, _: Object.Type) throws {
    guard let reference else { throw AudioError.parameter }
    Unmanaged<Object>.fromOpaque(UnsafeRawPointer(reference)).release()
}
