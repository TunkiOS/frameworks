/// An audio file whose audio is had, or given, in the samples a program wants.
public final class ConvertedFile {
    public let file: SoundFile, isWriting: Bool
    public private(set) var client: StreamFormat?, converter: Converter?
    /// Where reading started, in the file's frames, and how many of the program's have gone by since then.
    private var start: Int64 = 0, passed: Int64 = 0, skipped = 0, nextPacket: Int64 = 0, written: Int64 = 0, hasRaw = false

    /// What a writer says when it has no more samples for now.
    private struct Pause: Error {}

    public init(_ file: SoundFile, isWriting: Bool) { (self.file, self.isWriting) = (file, isWriting) }

    private var step: Double {
        guard let client, client.sampleRate > 0, file.format.sampleRate > 0 else { return 1 }
        return file.format.sampleRate / client.sampleRate
    }
    private var unit: Int64 { Int64(max(1, file.format.framesPerPacket)) }

    /// Says what the program's samples are like. What was read or written before stays as it is.
    public func setClient(_ format: StreamFormat) throws {
        guard format.isPCM else { throw AudioError(-66563) }
        guard !hasRaw || !isWriting else { throw AudioError(-66565) }
        let here = position
        converter = try isWriting ? Converter(from: format, to: file.format) : Converter(from: file.format, to: format, cookie: file.cookie)
        client = format
        if !isWriting { try seek(to: here) }
    }

    /// The next frame, in the file's frames.
    public var position: Int64 { isWriting ? file.frame(ofPacket: file.packetCount) ?? 0 : start + Int64((Double(passed) * step).rounded()) }
    public func seek(to frame: Int64) throws {
        guard !isWriting, frame >= 0 else { throw AudioError(-66568) }
        (start, passed) = (frame, 0)
        try converter?.reset()
        let place = frame + Int64(file.packetTable?.priming ?? 0)
        nextPacket = file.packet(ofFrame: place)?.packet ?? file.packetCount
        guard converter != nil else { return }
        // Packets of a codec that overlap need some of those before them to come out right.
        if file.format.bytesPerPacket == 0, file.format.formatID != code("alac") { nextPacket = max(0, nextPacket - (file.format.formatID == code("aac ") ? 2 : 10)) }
        skipped = Int((Double(place - (file.frame(ofPacket: nextPacket) ?? place)) / step).rounded())
    }

    /// Reads up to so many of the program's frames. Without a format of the program's, it gives packets as they are in the file.
    public func read(_ frames: Int, bytes: Int) throws -> Converter.Output {
        guard !isWriting else { throw AudioError(-66565) }
        guard let converter else {
            let isPlain = file.format.hasPlainSamples, count = isPlain ? frames : file.format.bytesPerPacket > 0 ? (frames + Int(unit) - 1) / Int(unit) : min(1, frames)
            let reading = try file.read(from: nextPacket, count: count, capacity: bytes)
            nextPacket += Int64(reading.count)
            passed += Int64(reading.count) * unit
            guard isPlain, let samples = samples(reading) else { return .packets(split(reading)) }
            return .samples(samples)
        }
        let whole = Int64((Double(max(0, file.frameCount - start)) / step).rounded()), wanted = Int(min(Int64(frames), max(0, whole - passed)))
        guard wanted > 0 else { return .samples(silence(Int(converter.output.channels), 0)) }
        func next(_ units: Int) throws -> Converter.Input {
            let reading = try file.read(from: nextPacket, count: file.format.hasPlainSamples ? max(units, 1024) : max(units, 1))
            nextPacket += Int64(reading.count)
            guard reading.count > 0 else { return .end }
            return samples(reading).map { .samples($0) } ?? .packets(split(reading))
        }
        while skipped > 0 {
            let (made, failure) = converter.fill(min(skipped, 8192), supply: next)
            if let failure { throw failure }
            guard made.count > 0 else { break }
            skipped -= made.count
        }
        let (made, failure) = converter.fill(wanted, supply: next)
        if let failure, made.count == 0 { throw failure }
        passed += Int64(made.count)
        return made
    }
    private func split(_ reading: SoundFile.Reading) -> [[UInt8]] {
        guard reading.packets.isEmpty else { return reading.packets.map { Array(reading.bytes[Int($0.offset)..<Int($0.offset) + Int($0.size)]) } }
        let size = Int(file.format.bytesPerPacket)
        return (0..<reading.count).map { Array(reading.bytes[$0 * size..<($0 + 1) * size]) }
    }
    private func samples(_ reading: SoundFile.Reading) -> [[Double]]? {
        guard file.format.hasPlainSamples, let layout = SampleLayout(file.format) else { return nil }
        var bytes = reading.bytes
        return bytes.withUnsafeMutableBytes { layout.read([$0.baseAddress!], frames: reading.count) }
    }

    /// Writes packets, or samples that are as in the file.
    public func write(raw bytes: [UInt8]) throws {
        guard isWriting, converter == nil else { throw AudioError(-66565) }
        guard file.format.bytesPerPacket > 0 else { throw AudioError(-66567) }
        hasRaw = true
        try file.writeBytes(bytes, at: file.packetCount * Int64(file.format.bytesPerPacket))
    }
    public func write(_ samples: [[Double]]) throws {
        guard isWriting, let converter else { throw AudioError(-66565) }
        written += Int64(samples.first?.count ?? 0)
        var left: [[Double]]? = samples
        try store(converter.fill(1 << 24) { _ in
            defer { left = nil }
            guard let left else { throw Pause() }
            return .samples(left)
        })
    }
    private func store(_ made: (output: Converter.Output, failure: (any Error)?)) throws {
        switch made.output {
        case .samples(let samples):
            guard let layout = SampleLayout(file.format), let count = samples.first?.count, count > 0 else { break }
            var bytes = [UInt8](repeating: 0, count: count * Int(file.format.bytesPerFrame))
            bytes.withUnsafeMutableBytes { layout.write(samples, to: [$0.baseAddress!]) }
            try file.writeBytes(bytes, at: file.dataSize)
        case .packets(let packets): try file.write(packets, from: file.packetCount)
        }
        if let failure = made.failure, !(failure is Pause) { throw failure }
    }

    /// Writes what is still held back, and what a reader needs to know.
    public func finish() throws {
        guard isWriting, let converter else { return }
        try store(converter.fill(1 << 24) { _ in .end })
        guard converter.isEncoding else { return }
        if !converter.encoderCookie.isEmpty { try file.set(cookie: converter.encoderCookie) }
        guard file.packetTable != nil, let all = file.frame(ofPacket: file.packetCount) else { return }
        let heard = Int64((Double(written) * step).rounded())
        try file.set(primingFrames: converter.primingFrames, remainderFrames: Int(max(0, all - heard - Int64(converter.primingFrames))))
        self.converter = nil
    }
}
