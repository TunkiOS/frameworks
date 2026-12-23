/// Samples by channel, the largest being 1.
public typealias Planes = [[Float]]

public func silence(_ channels: Int, _ frames: Int) -> [[Double]] { Array(repeating: [Double](repeating: 0, count: frames), count: channels) }

/// Reads and writes samples that have bytes of their own.
public struct SampleLayout: Sendable {
    private enum Kind { case float32, float64, signed, unsigned, muLaw, aLaw }
    private let kind: Kind, isSwapped: Bool, bytes: Int, step: Int
    /// What a whole number is divided by, and the largest there can be.
    private let scale: Double, limit: Double
    public let channels: Int, isInterleaved: Bool

    /// Nil for what is coded, or has samples of a size that nothing here reads.
    public init?(_ format: StreamFormat) {
        guard format.hasPlainSamples, format.channels > 0 else { return nil }
        (bytes, channels, isInterleaved) = (format.sampleBytes, Int(format.channels), format.isInterleaved)
        guard bytes > 0 else { return nil }
        step = Int(format.bytesPerFrame)
        isSwapped = format.isPCM && format.flags & StreamFormat.isBigEndian != 0
        let container = Double(sign: .plus, exponent: 8 * bytes - 1, significand: 1)
        guard format.isPCM else {
            guard bytes == 1 else { return nil }
            (kind, scale, limit) = (format.formatID == code("ulaw") ? .muLaw : .aLaw, 32768, 32768)
            return
        }
        if format.flags & StreamFormat.isFloat != 0 {
            guard format.bits == 32 && bytes == 4 || format.bits == 64 && bytes == 8 else { return nil }
            (kind, scale, limit) = (bytes == 4 ? .float32 : .float64, 1, 1)
            return
        }
        guard (8...32).contains(format.bits), bytes <= 4, Int(format.bits + 7) / 8 <= bytes else { return nil }
        let fraction = Int(format.flags >> 7 & 63), fills = Int(format.bits) == bytes * 8 || format.flags & StreamFormat.isAlignedHigh != 0
        kind = format.flags & StreamFormat.isSigned != 0 ? .signed : .unsigned
        limit = fills || fraction > 0 ? container : Double(sign: .plus, exponent: Int(format.bits) - 1, significand: 1)
        scale = fraction > 0 ? Double(sign: .plus, exponent: fraction, significand: 1) : limit
    }

    private func place(_ channel: Int, _ blocks: [UnsafeMutableRawPointer]) -> UnsafeMutableRawPointer {
        isInterleaved ? blocks[0] + channel * bytes : blocks[channel]
    }

    /// The samples of some frames, from the memory of a buffer.
    public func read(_ blocks: [UnsafeMutableRawPointer], from start: Int = 0, frames: Int) -> [[Double]] {
        (0..<channels).map { channel in
            let base = place(channel, blocks) + start * step
            return [Double](unsafeUninitializedCapacity: frames) { out, count in
                for frame in 0..<frames { out.initializeElement(at: frame, to: load(base + frame * step)) }
                count = frames
            }
        }
    }
    public func write(_ samples: [[Double]], to blocks: [UnsafeMutableRawPointer], at start: Int = 0) {
        for channel in 0..<min(channels, samples.count, isInterleaved ? .max : blocks.count) {
            let base = place(channel, blocks) + start * step
            for (frame, sample) in samples[channel].enumerated() { store(sample, base + frame * step) }
        }
    }
    /// The samples in bytes that are one block, as a file has them.
    public func read(_ bytes: [UInt8]) -> [[Double]] {
        guard isInterleaved, !bytes.isEmpty else { return silence(channels, 0) }
        var bytes = bytes
        let frames = bytes.count / step
        return bytes.withUnsafeMutableBytes { read([$0.baseAddress!], frames: frames) }
    }
    public func bytes(_ samples: [[Double]]) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: (samples.first?.count ?? 0) * step)
        bytes.withUnsafeMutableBytes { if let base = $0.baseAddress { write(samples, to: [base]) } }
        return bytes
    }

    private func bits(_ from: UnsafeMutableRawPointer) -> UInt32 {
        let memory = from.assumingMemoryBound(to: UInt8.self)
        var value: UInt32 = 0
        for index in 0..<bytes { value |= UInt32(memory[isSwapped ? bytes - 1 - index : index]) << (8 * UInt32(index)) }
        return value
    }
    private func put(_ value: UInt32, _ to: UnsafeMutableRawPointer) {
        let memory = to.assumingMemoryBound(to: UInt8.self)
        for index in 0..<bytes { memory[isSwapped ? bytes - 1 - index : index] = UInt8(truncatingIfNeeded: value >> (8 * UInt32(index))) }
    }
    private func load(_ from: UnsafeMutableRawPointer) -> Double {
        switch kind {
        case .float32: return Double(Float(bitPattern: bits(from)))
        case .float64:
            let bits = from.loadUnaligned(as: UInt64.self)
            return Double(bitPattern: isSwapped ? bits.byteSwapped : bits)
        case .signed:
            let spare = UInt32(32 - 8 * bytes)
            return Double(Int32(bitPattern: bits(from) << spare) >> Int32(spare)) / scale
        case .unsigned: return (Double(bits(from)) - limit) / scale
        case .muLaw: return Double(Companding.muLaw(from.load(as: UInt8.self))) / scale
        case .aLaw: return Double(Companding.aLaw(from.load(as: UInt8.self))) / scale
        }
    }
    /// The nearest whole number, halves going away from zero, held to what fits.
    private func whole(_ sample: Double) -> Int64 {
        sample.isNaN ? 0 : Int64(max(-limit, min(limit - 1, (sample * scale).rounded(.toNearestOrAwayFromZero))))
    }
    private func store(_ sample: Double, _ to: UnsafeMutableRawPointer) {
        switch kind {
        case .float32: put(Float(sample).bitPattern, to)
        case .float64: to.storeBytes(of: isSwapped ? sample.bitPattern.byteSwapped : sample.bitPattern, as: UInt64.self)
        case .signed: put(UInt32(truncatingIfNeeded: whole(sample)), to)
        case .unsigned: put(UInt32(truncatingIfNeeded: whole(sample) + Int64(limit)), to)
        case .muLaw: to.storeBytes(of: Companding.muLaw(Int(whole(sample))), as: UInt8.self)
        case .aLaw: to.storeBytes(of: Companding.aLaw(Int(whole(sample))), as: UInt8.self)
        }
    }
}

/// The two ways that ITU-T G.711 has of putting a sample into eight bits.
enum Companding {
    static func muLaw(_ byte: UInt8) -> Int {
        let bits = ~byte, value = (Int(bits & 15) << 3 + 0x84) << Int(bits >> 4 & 7) - 0x84
        return bits & 0x80 != 0 ? -value : value
    }
    static func muLaw(_ sample: Int) -> UInt8 {
        let size = min(abs(sample), 32635) + 0x84, exponent = max(0, Int.bitWidth - size.leadingZeroBitCount - 8)
        return ~((sample < 0 ? 0x80 : 0) | UInt8(exponent << 4) | UInt8(size >> (exponent + 3) & 15))
    }
    static func aLaw(_ byte: UInt8) -> Int {
        let bits = byte ^ 0x55, exponent = Int(bits >> 4 & 7), part = Int(bits & 15) << 4 + 8
        let value = exponent == 0 ? part : (part + 0x100) << (exponent - 1)
        return bits & 0x80 != 0 ? value : -value
    }
    static func aLaw(_ sample: Int) -> UInt8 {
        let size = min(sample < 0 ? -sample - 1 : sample, 32767), exponent = max(0, Int.bitWidth - size.leadingZeroBitCount - 8)
        let part = exponent == 0 ? size >> 4 : size >> (exponent + 3)
        return ((sample < 0 ? 0 : 0x80) | UInt8(exponent << 4) | UInt8(part & 15)) ^ 0x55
    }
}
