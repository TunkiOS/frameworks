import Foundation

/// Turns a stream of audio into another: its channels, its rate, its samples, and packets of a codec on one side.
public final class StreamConverter {
    public let input: StreamFormat, output: StreamFormat
    /// Which channel that comes in each one that goes out has; below zero it is silent.
    public var channelMap: [Int]
    /// Whether channels that there is no room for are mixed into the others.
    public var isDownmixing = false
    /// The bits in a second that packets are made for.
    public private(set) var bitRate: Int
    private var coder: PacketCoder?, resampler: Resampler, waiting: Planes, packets: [[UInt8]] = []
    private var isEnded = false, hasFlushed = false

    /// Nil if nothing here can do it.
    public init?(from input: StreamFormat, to output: StreamFormat, cookie: [UInt8] = [], bitRate: Int? = nil) {
        guard input.channels > 0, output.channels > 0, input.sampleRate > 0, output.sampleRate > 0, input.isPCM || output.isPCM else { return nil }
        for side in [input, output] where side.isPCM { guard SampleLayout(side) != nil else { return nil } }
        self.bitRate = bitRate ?? (output.isPCM ? 0 : 64_000 * Int(output.channels))
        if !input.isPCM || !output.isPCM {
            guard let coder = PacketCoder(from: input, to: output, cookie: cookie, bitRate: output.formatID == fourCharacters("aac ") ? self.bitRate : nil) else { return nil }
            self.coder = coder
        }
        (self.input, self.output) = (input, output)
        let (from, to) = (Int(input.channels), Int(output.channels))
        channelMap = (0..<to).map { from == 1 ? 0 : $0 < from ? $0 : -1 }
        resampler = Resampler(channels: to, step: input.sampleRate / output.sampleRate)
        waiting = silence(to, 0)
    }

    public var cookie: [UInt8] { coder?.cookie ?? [] }
    public var primingFrames: Int { output.isPCM ? 0 : coder?.primingFrames ?? 0 }
    public var framesPerPacket: Int { coder?.framesPerPacket ?? 1 }
    /// The most bytes a packet can have.
    public var maximumPacketSize: Int {
        guard !output.isPCM else { return Int(output.bytesPerPacket) }
        return output.formatID == fourCharacters("aac ") ? 768 * Int(output.channels) : framesPerPacket * Int(output.channels) * 4 + 64
    }

    /// Forgets what is under way.
    public func reset() {
        resampler = Resampler(channels: Int(output.channels), step: input.sampleRate / output.sampleRate)
        (waiting, packets, isEnded, hasFlushed) = (silence(Int(output.channels), 0), [], false, false)
        if coder != nil { coder = PacketCoder(from: input, to: output, cookie: input.isPCM ? [] : cookie, bitRate: output.formatID == fourCharacters("aac ") ? bitRate : nil) }
    }

    /// The channels that go out, from those that came in.
    public func mapped(_ samples: [[Double]]) -> [[Double]] {
        let count = samples.first?.count ?? 0
        if isDownmixing, samples.count > channelMap.count {
            // Every channel that goes out is the mean of the ones it stands for.
            return channelMap.indices.map { out in
                let parts = stride(from: out, to: samples.count, by: channelMap.count).map { samples[$0] }
                return (0..<count).map { frame in parts.reduce(0) { $0 + $1[frame] } / Double(parts.count) }
            }
        }
        return channelMap.map { samples.indices.contains($0) ? samples[$0] : [Double](repeating: 0, count: count) }
    }

    public func push(_ samples: [[Double]]) {
        resampler.push(mapped(samples))
        if !output.isPCM { encode() }
    }
    public func push(packet: [UInt8]) {
        // A damaged packet is left out.
        if let samples = try? coder?.decode(packet), samples.first?.isEmpty == false { resampler.push(mapped(samples.precise)) }
    }
    /// Says that nothing more will come.
    public func end() {
        guard !isEnded else { return }
        isEnded = true
        if !input.isPCM, let samples = try? coder?.decode(nil), samples.first?.isEmpty == false { resampler.push(mapped(samples.precise)) }
        resampler.end()
        if !output.isPCM { encode() }
    }
    private func encode() {
        let samples = resampler.pull(.max / 2).planes
        if samples.first?.isEmpty == false { packets += (try? coder?.encode(samples)) ?? [] }
        if isEnded, !hasFlushed {
            hasFlushed = true
            packets += (try? coder?.encode(nil)) ?? []
        }
    }

    /// How many more frames or packets are to come in for so many to go out.
    public func shortage(for units: Int) -> Int {
        guard !isEnded else { return 0 }
        guard output.isPCM else { return packets.count >= units ? 0 : max(1, Int((Double(framesPerPacket) * input.sampleRate / output.sampleRate).rounded(.up))) }
        let frames = resampler.shortage(for: units)
        return input.isPCM || frames == 0 ? frames : (frames + framesPerPacket - 1) / framesPerPacket
    }
    /// The next frames, as many as there are.
    public func pull(_ frames: Int) -> [[Double]] { resampler.pull(frames) }
    /// The next packets, no more than fit in some bytes.
    public func pull(packets count: Int, bytes: Int) -> [[UInt8]] {
        var room = bytes, taken: [[UInt8]] = []
        while taken.count < count, let packet = packets.first, packet.count <= room {
            room -= packet.count
            taken.append(packets.removeFirst())
        }
        return taken
    }
}

extension SampleSource {
    /// The same sound at another rate. It is read from start to end; going back starts it again.
    public func converted(from rate: Double, to wanted: Double, channels: Int) -> SampleSource {
        guard rate != wanted, rate > 0, wanted > 0 else { return self }
        let step = rate / wanted, total = Int((Double(frames) / step).rounded(.up))
        var resampler = Resampler(channels: channels, step: step), taken = 0, given = 0
        return SampleSource(frames: total) { start, count in
            if start != given {
                // From a little earlier, so that the filter knows what came before.
                resampler = Resampler(channels: channels, step: step)
                taken = 0
                given = 0
            }
            var out = silence(channels, 0)
            while out[0].count < start - given + count {
                let missing = min(max(1, resampler.shortage(for: start - given + count - out[0].count)), frames - taken)
                if missing > 0 { resampler.push(read(taken, missing).precise) } else { resampler.end() }
                taken += missing
                let more = resampler.pull(start - given + count - out[0].count).planes
                if missing == 0, more[0].isEmpty { out = out.map { $0 + [Float](repeating: 0, count: start - given + count - $0.count) } }
                for channel in out.indices { out[channel] += more[channel] }
            }
            out = out.map { Array($0.suffix(count)) }
            given = start + count
            return out
        }
    }
}
