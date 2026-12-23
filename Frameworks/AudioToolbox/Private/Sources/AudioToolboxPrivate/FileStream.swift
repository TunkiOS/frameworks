/// The bytes of a stream that are there so far, from some place on.
private final class StreamStore: ByteStore {
    /// What a stream says when it has to have more bytes to go on.
    struct More: Error {}

    var start: Int64 = 0, bytes: [UInt8] = []
    // How long it will be isn't known. The number leaves room to add to it.
    let size: Int64 = 1 << 60, isWritable = false
    var end: Int64 { start + Int64(bytes.count) }

    func read(_ offset: Int64, _ count: Int) throws -> [UInt8] {
        guard offset >= start, offset + Int64(count) <= end else { throw More() }
        return Array(bytes[Int(offset - start)..<Int(offset - start) + count])
    }
    func write(_ offset: Int64, _ bytes: [UInt8]) throws { throw AudioError("prm?") }
    func resize(_ size: Int64) throws { throw AudioError("prm?") }
    /// Forgets what is before a place.
    func drop(before place: Int64) {
        let place = min(place, end)
        guard place > start else { return }
        bytes.removeFirst(Int(place - start))
        start = place
    }
}

/// Finds the format and the packets in an audio file that comes piece by piece.
public final class FileStream: PacketPlaces {
    private let store = StreamStore()
    private var contents: FileContents?, place: Int64 = 0, isLost = false, isSought = false, lastTried = 0
    /// The packets whose heads were read so far, and their bytes: all there is to tell where others could be.
    private var seen: (count: Int64, bytes: Int64, largest: UInt32) = (0, 0, 0)
    public private(set) var kind: UInt32?
    public init() {}

    public var isReady: Bool { contents != nil }
    /// Each packet has a head of its own, so that one can start in the middle.
    private var hasHeads: Bool { contents.map { !$0.isConstant && ["adts", "MPG1", "MPG2", "MPG3"].contains(text(of: $0.kind)) } ?? false }

    public var format: StreamFormat { contents?.format ?? StreamFormat(0, 0, channels: 0) }
    public var cookie: [UInt8] { contents?.cookie ?? [] }
    public var layout: ChannelLayout? { contents.flatMap { $0.layout ?? (hasHeads ? ChannelLayout.usual(channels: Int($0.format.channels)) : nil) } }
    public var info: [String: String] { contents?.info ?? [:] }
    public var dataOffset: Int64 { contents?.dataOffset ?? 0 }
    /// How much audio there will be. Nil if the start of the file doesn't tell.
    public var dataSize: Int64? { contents.flatMap { hasHeads || $0.dataSize > 1 << 59 ? nil : $0.dataSize } }
    public var knownPacketCount: Int64? { dataSize == nil ? nil : contents?.packetCount }
    public var packetCount: Int64 { knownPacketCount ?? .max }
    public var largestPacket: UInt32 { contents.map { $0.isConstant ? $0.format.bytesPerPacket : $0.packets.map(\.size).max() ?? seen.largest } ?? 0 }
    public var packetTable: (valid: Int64, priming: Int32, remainder: Int32)? {
        contents.flatMap { $0.hasPacketTable ? ($0.validFrames, Int32($0.primingFrames), Int32($0.remainderFrames)) : nil }
    }
    public var averagePacketSize: Double {
        guard let contents else { return 0 }
        if contents.isConstant { return Double(contents.format.bytesPerPacket) }
        return hasHeads ? Double(seen.bytes) / Double(max(1, seen.count)) : Double(contents.dataSize) / Double(max(1, contents.packetCount))
    }

    public func packet(ofFrame frame: Int64) -> (packet: Int64, offset: UInt32)? { contents?.packet(ofFrame: frame) }
    public func frame(ofPacket packet: Int64) -> Int64? { contents?.frame(ofPacket: packet) }
    public func byte(ofPacket packet: Int64) -> Int64? { hasHeads ? Int64(Double(packet) * averagePacketSize) : contents?.byte(ofPacket: packet) }
    public func packet(ofByte byte: Int64) -> (packet: Int64, offset: UInt32)? {
        hasHeads ? (averagePacketSize > 0 ? (Int64(Double(byte) / averagePacketSize), 0) : nil) : contents?.packet(ofByte: byte)
    }

    /// Takes the next bytes. What the file is and that it is ready is told once each, and after that the packets that are complete.
    public func parse(_ bytes: [UInt8], isDiscontinuous: Bool, found: (_ isReady: Bool) -> Void, packets: (SoundFile.Reading) -> Void) throws {
        guard isReady else {
            store.bytes += bytes
            if kind == nil, store.bytes.count >= 12, let known = FileParser.kind(store.bytes) {
                kind = known
                found(false)
            }
            // Until the start is complete it is read again, which is only worth it once there is a good deal more.
            guard store.bytes.count >= lastTried + lastTried / 8 || bytes.isEmpty else { return }
            lastTried = store.bytes.count
            do { contents = try FileParser(store, isStream: true).parse(hint: 0) } catch is StreamStore.More { return }
            place = contents!.dataOffset
            if kind == nil {
                kind = contents!.kind
                found(false)
            }
            found(true)
            return try deliver(packets)
        }
        if isDiscontinuous, !isSought {
            // Samples have nothing to tell where a frame starts.
            guard !format.isPCM else { throw AudioError("dsc!") }
            isLost = true
        }
        if isLost, !hasHeads { return }
        if isDiscontinuous || isSought { (store.start, store.bytes) = (place, []) }
        isSought = false
        store.bytes += bytes
        try deliver(packets)
    }

    private func deliver(_ give: (SoundFile.Reading) -> Void) throws {
        guard let contents else { return }
        store.drop(before: place)
        var out = SoundFile.Reading()
        if contents.isConstant {
            let size = Int64(contents.format.bytesPerPacket), left = contents.dataOffset + contents.dataSize - place
            out.count = Int(max(0, min(left, store.end - place) / size))
            out.bytes = try out.count > 0 ? store.read(place, out.count * Int(size)) : []
            place += Int64(out.bytes.count)
        } else if hasHeads {
            // The heads stay among the bytes, and the packets are said to start after them.
            var at = 0
            let isTransport = contents.kind == code("adts"), all = store.bytes
            while at + 7 <= all.count {
                guard let head = PacketHead(Array(all[at..<at + 7]), isTransport: isTransport), head.isLike(contents.format), !isLost || follows(head, at, all, isTransport) != false else {
                    at += 1
                    continue
                }
                if isLost, follows(head, at, all, isTransport) == nil { break }
                guard at + head.size <= all.count else { break }
                isLost = false
                if out.packets.isEmpty { place = store.start + Int64(at) }
                let start = Int(place - store.start), size = UInt32(head.size - head.skipped)
                out.packets.append((Int64(at - start + head.skipped), size, 0))
                out.bytes = Array(all[start..<at + head.size])
                (seen.count, seen.bytes, seen.largest) = (seen.count + 1, seen.bytes + Int64(head.size), max(seen.largest, size))
                at += head.size
            }
            out.count = out.packets.count
            place = store.start + Int64(at)
        } else {
            guard var index = contents.packet(ofByte: place - contents.dataOffset).map({ Int($0.packet) }) else { return }
            // Packets that aren't next to each other are given one group after the other.
            while index < contents.packets.count {
                let packet = contents.packets[index], start = contents.dataOffset + packet.offset, end = start + Int64(packet.size)
                if start < place {
                    index += 1
                    continue
                }
                guard end <= store.end else { break }
                if start > place, !out.packets.isEmpty { flush(&out, give) }
                out.packets.append((Int64(out.bytes.count), packet.size, contents.format.framesPerPacket > 0 ? 0 : packet.frames))
                out.bytes += try store.read(start, Int(packet.size))
                place = end
                index += 1
            }
            out.count = out.packets.count
        }
        store.drop(before: place)
        flush(&out, give)
    }
    private func flush(_ out: inout SoundFile.Reading, _ give: (SoundFile.Reading) -> Void) {
        out.count = max(out.count, out.packets.count)
        if out.count > 0 { give(out) }
        out = SoundFile.Reading()
    }
    /// Whether another head comes where one says the next is, or nil if that isn't there yet.
    private func follows(_ head: PacketHead, _ at: Int, _ all: [UInt8], _ isTransport: Bool) -> Bool? {
        let next = at + head.size
        guard next + 7 <= all.count else { return nil }
        return PacketHead(Array(all[next..<next + 7]), isTransport: isTransport)?.isLike(head.format) ?? false
    }

    /// Says where the bytes to give next are, from the start of the audio on, and whether that is only a guess.
    public func seek(to packet: Int64) throws -> (offset: Int64, isEstimated: Bool) {
        guard let contents else { throw AudioError("more") }
        guard packet >= 0 || contents.isConstant else { throw AudioError("pck?") }
        guard let offset = byte(ofPacket: packet), hasHeads || contents.isConstant || packet < contents.packetCount else { throw FileWriter.isMPEG4(contents.kind) ? AudioError("more") : AudioError(-39) }
        (place, isLost, isSought) = (contents.dataOffset + offset, hasHeads, true)
        return (offset, hasHeads)
    }
}
