/// What an audio file has in it, whatever kind of file it is.
struct FileContents {
    struct Packet { var offset: Int64, size: UInt32, frames: UInt32 = 0 }
    struct Chunk { var id: UInt32, bytes: [UInt8] }

    var kind: UInt32, format: StreamFormat
    var cookie: [UInt8] = [], layout: ChannelLayout?
    /// Where the audio starts and how much there is.
    var dataOffset: Int64 = 0, dataSize: Int64 = 0
    /// Each packet from the start of the audio, unless they all have the same size.
    var packets: [Packet] = []
    /// What is silent before the audio and after it.
    var primingFrames = 0, remainderFrames = 0, hasPacketTable = false
    /// What the file says of itself, by the names that Core Audio has for it.
    var info: [String: String] = [:]
    /// The other parts of the file, which mean nothing here.
    var chunks: [Chunk] = [], chunkIDs: [UInt32] = []
    var isOptimized = true, bitDepth: UInt32 = 0

    init(_ kind: UInt32, _ format: StreamFormat) { (self.kind, self.format) = (kind, format) }

    var isConstant: Bool { format.bytesPerPacket > 0 }
    var packetCount: Int64 { isConstant ? dataSize / Int64(format.bytesPerPacket) : Int64(packets.count) }
    var frameCount: Int64 {
        format.framesPerPacket > 0 ? packetCount * Int64(format.framesPerPacket) : packets.reduce(0) { $0 + Int64($1.frames) }
    }
    var validFrames: Int64 { max(0, frameCount - Int64(primingFrames + remainderFrames)) }
    var duration: Double { format.sampleRate > 0 ? Double(validFrames) / format.sampleRate : 0 }

    func packet(ofFrame frame: Int64) -> (packet: Int64, offset: UInt32)? {
        guard frame >= 0 else { return nil }
        let size = Int64(format.framesPerPacket)
        if size > 0 { return (frame / size, UInt32(frame % size)) }
        var left = frame
        for (index, packet) in packets.enumerated() {
            if left < Int64(packet.frames) { return (Int64(index), UInt32(left)) }
            left -= Int64(packet.frames)
        }
        return nil
    }
    func frame(ofPacket packet: Int64) -> Int64? {
        guard packet >= 0 else { return nil }
        if format.framesPerPacket > 0 { return packet * Int64(format.framesPerPacket) }
        return packet <= packets.count ? packets.prefix(Int(packet)).reduce(0) { $0 + Int64($1.frames) } : nil
    }
    func byte(ofPacket packet: Int64) -> Int64? {
        guard packet >= 0 else { return nil }
        if isConstant { return packet * Int64(format.bytesPerPacket) }
        return packet < packets.count ? packets[Int(packet)].offset : packet == packets.count ? dataSize : nil
    }
    func packet(ofByte byte: Int64) -> (packet: Int64, offset: UInt32)? {
        guard byte >= 0 else { return nil }
        let size = Int64(format.bytesPerPacket)
        if size > 0 { return (byte / size, UInt32(byte % size)) }
        guard let index = packets.lastIndex(where: { $0.offset <= byte }) else { return nil }
        return (Int64(index), UInt32(byte - packets[index].offset))
    }
}

/// Audio in packets, of which it is known where each one is.
public protocol PacketPlaces {
    var format: StreamFormat { get }
    var packetCount: Int64 { get }
    var largestPacket: UInt32 { get }
    func packet(ofFrame frame: Int64) -> (packet: Int64, offset: UInt32)?
    func frame(ofPacket packet: Int64) -> Int64?
    func byte(ofPacket packet: Int64) -> Int64?
    func packet(ofByte byte: Int64) -> (packet: Int64, offset: UInt32)?
}

/// An audio file that is open. It's for one caller at a time.
public final class SoundFile: PacketPlaces {
    private let store: any ByteStore
    private var contents: FileContents, isChanged = false, isClosed = false
    /// Whether the size in the file is only brought up to date at the end.
    public var defersSizes = false
    private let isAligned: Bool

    /// Opens a file. A hint says which kind it could be when its first bytes don't.
    public init(opening store: any ByteStore, hint: UInt32 = 0) throws {
        self.store = store
        isAligned = true
        contents = try FileParser(store).parse(hint: hint)
    }
    /// Starts a file, whatever was there before.
    public init(creating store: any ByteStore, kind: UInt32, format: StreamFormat, isAligned: Bool = true) throws {
        guard let type = FileKind.named(kind) else { throw AudioError("typ?") }
        var format = format
        if !format.isPCM { format = (try? FormatCatalog.completed(format)) ?? format }
        guard type.takes(format) else { throw AudioError.format }
        self.store = store
        self.isAligned = isAligned
        contents = FileContents(kind, format)
        if !contents.isConstant { contents.hasPacketTable = kind == code("caff") || FileWriter.isMPEG4(kind) }
        try store.resize(0)
        isChanged = true
        try FileWriter.start(&contents, store, isAligned: isAligned)
    }
    deinit { try? close() }

    public var kind: UInt32 { contents.kind }
    public var format: StreamFormat { contents.format }
    public var isWritable: Bool { store.isWritable }
    public var isOptimized: Bool { contents.isOptimized }
    public var cookie: [UInt8] { contents.cookie }
    public var layout: ChannelLayout? { contents.layout }
    public var dataOffset: Int64 { contents.dataOffset }
    public var dataSize: Int64 { contents.dataSize }
    public var packetCount: Int64 { contents.packetCount }
    /// The frames there are to hear.
    public var frameCount: Int64 { contents.validFrames }
    public var info: [String: String] { contents.info }
    public var duration: Double { contents.duration }
    public var bitDepth: UInt32 { contents.bitDepth }
    /// The frames there are to hear, and the silent ones before and after. Nil for kinds of file that don't say.
    public var packetTable: (valid: Int64, priming: Int32, remainder: Int32)? {
        contents.hasPacketTable || contents.kind == code("caff") ? (contents.validFrames, Int32(contents.primingFrames), Int32(contents.remainderFrames)) : nil
    }
    public var bitRate: Double {
        let frames = contents.frameCount
        return frames > 0 ? Double(contents.dataSize) * 8 * contents.format.sampleRate / Double(frames) : 0
    }
    public var largestPacket: UInt32 { contents.isConstant ? contents.format.bytesPerPacket : contents.packets.map(\.size).max() ?? 0 }

    // MARK: Packets

    public struct Reading {
        public var bytes: [UInt8] = [], packets: [(offset: Int64, size: UInt32, frames: UInt32)] = [], count = 0
    }
    /// The packets from one on: as many as there are and as fit into some bytes.
    public func read(from start: Int64, count: Int, capacity: Int = .max) throws -> Reading {
        guard start >= 0 else { throw AudioError(-40) }
        let count = Int(min(Int64(count), max(0, contents.packetCount - start)))
        var out = Reading()
        guard count > 0 else { return out }
        if contents.isConstant {
            let size = Int(contents.format.bytesPerPacket)
            out.bytes = try store.read(contents.dataOffset + start * Int64(size), min(count, capacity / size) * size)
            out.count = out.bytes.count / size
            out.bytes.removeLast(out.bytes.count - out.count * size)
            return out
        }
        for packet in contents.packets[Int(start)..<Int(start) + count] {
            guard out.bytes.count + Int(packet.size) <= capacity else { break }
            let bytes = try store.read(contents.dataOffset + packet.offset, Int(packet.size))
            guard bytes.count == Int(packet.size) else { break }
            out.packets.append((Int64(out.bytes.count), packet.size, contents.format.framesPerPacket > 0 ? 0 : packet.frames))
            out.bytes += bytes
        }
        out.count = out.packets.count
        return out
    }
    public func readBytes(from start: Int64, count: Int) throws -> [UInt8] {
        guard start >= 0 else { throw AudioError(-40) }
        guard start < contents.dataSize else { throw AudioError(-39) }
        return try store.read(contents.dataOffset + start, Int(min(Int64(count), contents.dataSize - start)))
    }

    private func check() throws { guard store.isWritable, !isClosed else { throw AudioError("prm?") } }
    /// Whether what comes after the audio had to be put elsewhere: it is written again when the file is closed.
    private func grow(to size: Int64) throws {
        isChanged = true
        contents.dataSize = max(contents.dataSize, size)
        if !defersSizes { try FileWriter.updateSizes(contents, store) }
    }
    public func writeBytes(_ bytes: [UInt8], at start: Int64) throws {
        try check()
        guard contents.isConstant else { throw AudioError("op??") }
        guard start >= 0, start <= contents.dataSize else { throw AudioError(-40) }
        try store.write(contents.dataOffset + start, bytes)
        try grow(to: start + Int64(bytes.count))
    }
    /// Writes packets from a place on. Only ones that all have the same size can be replaced later.
    public func write(_ packets: [[UInt8]], frames: [UInt32] = [], from start: Int64) throws {
        try check()
        guard start >= 0, start <= contents.packetCount, contents.isConstant || start == contents.packetCount else { throw AudioError("pck?") }
        guard !contents.isConstant else {
            guard packets.allSatisfy({ $0.count == Int(contents.format.bytesPerPacket) }) else { throw AudioError("insz") }
            return try writeBytes(Array(packets.joined()), at: start * Int64(contents.format.bytesPerPacket))
        }
        var all: [UInt8] = [], end = contents.dataSize
        for (index, packet) in packets.enumerated() {
            let head = contents.kind == code("adts") ? FileWriter.transportHead(contents.format, size: packet.count) : []
            all += head + packet
            contents.packets.append(.init(offset: end + Int64(head.count), size: UInt32(packet.count), frames: index < frames.count ? frames[index] : 0))
            end += Int64(head.count + packet.count)
        }
        try store.write(contents.dataOffset + contents.dataSize, all)
        try grow(to: end)
    }

    // MARK: What the file says

    public func set(cookie: [UInt8]) throws {
        try check()
        guard !contents.format.hasPlainSamples else { throw AudioError("pty?") }
        contents.cookie = cookie
        isChanged = true
    }
    public func set(layout: ChannelLayout) throws {
        try check()
        guard layout.channels == Int(contents.format.channels) else { throw AudioError("wht?") }
        contents.layout = layout
        isChanged = true
    }
    public func set(info: [String: String]) throws {
        try check()
        contents.info = info
        isChanged = true
    }
    public func set(primingFrames: Int, remainderFrames: Int) throws {
        try check()
        guard packetTable != nil else { throw AudioError("pty?") }
        guard primingFrames >= 0, remainderFrames >= 0 else { throw AudioError.parameter }
        (contents.primingFrames, contents.remainderFrames, contents.hasPacketTable) = (primingFrames, remainderFrames, true)
        isChanged = true
    }
    /// Changes the format, as long as there is no audio.
    public func set(format: StreamFormat) throws {
        try check()
        guard contents.dataSize == 0 else { throw AudioError("op??") }
        guard FileKind.named(contents.kind)?.takes(format) == true else { throw AudioError.format }
        contents.format = format
        isChanged = true
        try FileWriter.start(&contents, store, isAligned: isAligned)
    }

    /// The parts that the kinds of file with such parts have, in the file's order.
    public var chunkIDs: [UInt32]? {
        guard FileWriter.hasChunks(contents.kind) else { return nil }
        return contents.chunkIDs.isEmpty ? FileWriter.chunkIDs(contents) : contents.chunkIDs
    }
    public func userData(_ id: UInt32) throws -> [[UInt8]] {
        guard FileWriter.hasChunks(contents.kind) else { throw AudioError("op??") }
        return contents.chunks.filter { $0.id == id }.map(\.bytes)
    }
    /// Replaces a part of the program's own, or adds one if there are only as many as its number.
    public func setUserData(_ id: UInt32, _ index: Int, _ bytes: [UInt8]) throws {
        try check()
        guard FileWriter.hasChunks(contents.kind) else { throw AudioError("op??") }
        let places = contents.chunks.indices.filter { contents.chunks[$0].id == id }
        guard index >= 0, index <= places.count else { throw AudioError("chk?") }
        if index < places.count { contents.chunks[places[index]].bytes = bytes } else { contents.chunks.append(.init(id: id, bytes: bytes)) }
        contents.chunkIDs = []
        isChanged = true
    }
    public func removeUserData(_ id: UInt32, _ index: Int) throws {
        try check()
        let places = contents.chunks.indices.filter { contents.chunks[$0].id == id }
        guard places.indices.contains(index) else { throw AudioError("chk?") }
        contents.chunks.remove(at: places[index])
        contents.chunkIDs = []
        isChanged = true
    }

    // MARK: Places

    public func packet(ofFrame frame: Int64) -> (packet: Int64, offset: UInt32)? { contents.packet(ofFrame: frame) }
    public func frame(ofPacket packet: Int64) -> Int64? { contents.frame(ofPacket: packet) }
    public func byte(ofPacket packet: Int64) -> Int64? { contents.byte(ofPacket: packet) }
    public func packet(ofByte byte: Int64) -> (packet: Int64, offset: UInt32)? { contents.packet(ofByte: byte) }

    /// Brings the file up to date with what was changed.
    public func finish() throws {
        guard isChanged, store.isWritable, !isClosed else { return }
        try FileWriter.finish(&contents, store, isAligned: isAligned)
        isChanged = false
    }
    public func close() throws {
        guard !isClosed else { return }
        defer { isClosed = true }
        try finish()
    }
}
