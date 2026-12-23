/// Turns a stream of audio into another: its channels, its rate, its samples, and the packets of a codec on either side.
public final class Converter {
    /// What came in for one request: samples or packets, or neither at the end.
    public enum Input {
        case samples([[Double]]), packets([[UInt8]]), end
    }
    public enum Output: Equatable {
        case samples([[Double]]), packets([[UInt8]])
        public var count: Int {
            switch self {
            case .samples(let samples): samples.first?.count ?? 0
            case .packets(let packets): packets.count
            }
        }
    }

    public let input: StreamFormat, output: StreamFormat
    /// Which channel that comes in each one that goes out has; below zero it is silent.
    public var channelMap: [Int32]
    public private(set) var cookie: [UInt8], bitRate: Int
    /// The settings that change nothing here but are kept: which ones there are depends on what is converted.
    public private(set) var settings: [UInt32: UInt32] = [:]
    private var decoder: PacketCoder?, encoder: PacketCoder?, resampler: Resampler
    private var states: [IMA4.State] = [], waiting: [[Double]], packets: [[UInt8]] = [], isEnded = false

    public init(from input: StreamFormat, to output: StreamFormat, cookie: [UInt8] = [], bitRate: Int? = nil) throws {
        for side in [input, output] {
            guard side.channels > 0, side.channels <= 64, side.sampleRate >= 0, side.sampleRate.isFinite, FormatCatalog.isKnown(side.formatID) else { throw AudioError.format }
            guard !side.hasPlainSamples || SampleLayout(side) != nil else { throw AudioError.format }
        }
        (self.input, self.output, self.cookie) = (input, output, cookie)
        self.bitRate = bitRate ?? 64000 * Int(output.channels)
        let (from, to) = (Int32(input.channels), Int32(output.channels))
        // One channel goes to every one there is; otherwise each goes to its own place, and what is left over is lost.
        channelMap = (0..<to).map { from == 1 ? 0 : $0 < from ? $0 : -1 }
        resampler = Resampler(channels: Int(to), step: 1)
        waiting = silence(Int(to), 0)
        try restart()
        if isResampling { settings = [code("srca"): code("norm"), code("srcq"): 64, code("prmm"): 1] }
        if isEncoding, output.formatID != code("ima4") { settings[code("cdqu")] = 64 }
        settings[code("dith")] = 0
    }

    /// Whether the end came, and nothing is left.
    public var isDone: Bool { isEnded && packets.isEmpty }
    public var isResampling: Bool { input.sampleRate != output.sampleRate && input.sampleRate > 0 && output.sampleRate > 0 }
    public var isDecoding: Bool { !input.hasPlainSamples }
    public var isEncoding: Bool { !output.hasPlainSamples }
    private static func isLibraryCoded(_ format: StreamFormat) -> Bool { !format.hasPlainSamples && format.formatID != code("ima4") }

    private func restart() throws {
        resampler = Resampler(channels: Int(output.channels), step: isResampling ? input.sampleRate / output.sampleRate : 1)
        (waiting, packets, isEnded) = (silence(Int(output.channels), 0), [], false)
        states = Array(repeating: IMA4.State(), count: isEncoding ? Int(output.channels) : 0)
        (decoder, encoder) = (nil, nil)
        if Self.isLibraryCoded(input) {
            guard let coder = PacketCoder(decoding: input, cookie: cookie) else { throw AudioError.format }
            decoder = coder
        }
        if Self.isLibraryCoded(output) {
            guard let coder = PacketCoder(encoding: output, bitRate: bitRate) else { throw AudioError.format }
            encoder = coder
        }
    }
    /// Forgets what is under way.
    public func reset() throws { try restart() }

    public func set(_ setting: UInt32, _ value: UInt32) throws {
        guard settings[setting] != nil else { throw AudioError("prop") }
        settings[setting] = value
    }
    /// Tells the decoder what it needs to know. Packets that came before are forgotten.
    public func setCookie(_ bytes: [UInt8]) throws {
        guard isDecoding else { throw AudioError("prop") }
        let old = cookie
        cookie = bytes
        do { try restart() } catch {
            cookie = old
            try? restart()
            throw error
        }
    }
    public func setBitRate(_ rate: Int) throws {
        guard encoder != nil, output.formatID == code("aac ") else { throw AudioError("prop") }
        guard rate > 0 else { throw AudioError("!dat") }
        // The nearest of the rates there are.
        bitRate = Int((try FormatCatalog.bitRates(output.formatID)).min { abs($0 - Double(rate)) < abs($1 - Double(rate)) } ?? Double(rate))
        try restart()
    }

    public var encoderCookie: [UInt8] { encoder?.cookie ?? [] }
    public var primingFrames: Int { encoder?.primingFrames ?? 0 }
    private func framesPerPacket(_ format: StreamFormat) -> Int { max(1, Int((try? FormatCatalog.completed(format))?.framesPerPacket ?? 1)) }
    /// The most bytes a packet can have on either side.
    public func maximumPacketSize(_ format: StreamFormat) -> Int {
        if format.hasPlainSamples { return Int(format.bytesPerFrame) }
        if format.formatID == code("ima4") { return IMA4.bytes * Int(format.channels) }
        return format.formatID == code("alac") ? framesPerPacket(format) * Int(format.channels) * 4 + 64 : 768 * Int(format.channels)
    }

    /// The channels that go out, from those that came in.
    private func mapped(_ samples: [[Double]]) -> [[Double]] {
        let count = samples.first?.count ?? 0
        return channelMap.map { samples.indices.contains(Int($0)) ? samples[Int($0)] : [Double](repeating: 0, count: count) }
    }
    private func push(_ input: Input) {
        switch input {
        case .samples(let samples): resampler.push(mapped(samples))
        case .packets(let packets):
            for packet in packets {
                let samples = decoder?.decode(packet) ?? IMA4.decode(packet[...], channels: Int(self.input.channels))
                if samples.first?.isEmpty == false { resampler.push(mapped(samples)) }
            }
        case .end:
            guard !isEnded else { return }
            isEnded = true
            if let samples = decoder?.decode(nil), samples.first?.isEmpty == false { resampler.push(mapped(samples)) }
            resampler.end()
        }
        if isEncoding { pack() }
    }
    private func pack() {
        let samples = resampler.pull(.max / 2)
        if let encoder {
            if samples.first?.isEmpty == false { packets += encoder.encode(samples) }
            if isEnded { packets += encoder.encode(nil) }
            return
        }
        for channel in waiting.indices { waiting[channel] += samples[channel] }
        while let count = waiting.first?.count, count >= IMA4.frames || (isEnded && count > 0) {
            packets.append(IMA4.encode(waiting.map { Array($0.prefix(IMA4.frames)) }, &states))
            for channel in waiting.indices { waiting[channel].removeFirst(min(IMA4.frames, count)) }
        }
    }

    /// How many more frames or packets are to come in for so many to go out.
    private func shortage(_ units: Int) -> Int {
        let frames = isEncoding ? resampler.shortage(for: max(0, units - packets.count) * framesPerPacket(output)) : resampler.shortage(for: units)
        guard isDecoding, frames > 0 else { return isEncoding && packets.count < units ? max(1, frames) : frames }
        let unit = framesPerPacket(input)
        return (frames + unit - 1) / unit
    }

    /// Makes as many frames or packets as were asked for, and fit into some bytes. More is asked for as long as it's needed; an error there
    /// ends it, after what was made of the rest.
    public func fill(_ units: Int, bytes: Int = .max, supply: (Int) throws -> Input) -> (output: Output, failure: (any Error)?) {
        var made = silence(Int(output.channels), 0), taken: [[UInt8]] = [], room = bytes, failure: (any Error)?
        while true {
            if isEncoding {
                while taken.count < units, let packet = packets.first, packet.count <= room {
                    room -= packet.count
                    taken.append(packets.removeFirst())
                }
                if taken.count >= units || !packets.isEmpty { break }
            } else {
                let more = resampler.pull(units - (made.first?.count ?? 0))
                for channel in made.indices { made[channel] += more[channel] }
                if (made.first?.count ?? 0) >= units { break }
            }
            if isEnded || failure != nil { break }
            do { push(try supply(max(1, shortage(isEncoding ? units - taken.count + packets.count : units - (made.first?.count ?? 0))))) } catch { failure = error }
        }
        // Without anything held back, more can come after an end.
        if isEnded, !isResampling, !isEncoding, decoder == nil { try? restart() }
        return (isEncoding ? .packets(taken) : .samples(made), failure)
    }
}
