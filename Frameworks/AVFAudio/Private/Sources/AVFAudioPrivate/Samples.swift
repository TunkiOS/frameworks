/// Samples by channel.
public typealias Planes = [[Float]]

public func silence(_ channels: Int, _ frames: Int) -> Planes { Planes(repeating: [Float](repeating: 0, count: frames), count: channels) }

/// Reads and writes the samples of linear PCM. A whole number stands for a part of the largest one of its size.
public struct SampleLayout: Sendable {
    enum Kind { case float32, float64, unsigned8, signed8, int16, int24, int32 }
    let kind: Kind, isSwapped: Bool, bytes: Int, step: Int, channels: Int, isInterleaved: Bool

    /// Nil for what isn't linear PCM, or has samples of a size that nothing here reads.
    public init?(_ format: StreamFormat) {
        guard format.isPCM, format.channels > 0 else { return nil }
        let isFloat = format.flags & StreamFormat.isFloat != 0, isSigned = format.flags & StreamFormat.isSigned != 0
        switch (isFloat, format.bits, format.sampleBytes) {
        case (true, 32, 4): kind = .float32
        case (true, 64, 8): kind = .float64
        case (false, 8, 1): kind = isSigned ? .signed8 : .unsigned8
        case (false, 16, 2): kind = .int16
        case (false, 24, 3): kind = .int24
        case (false, 32, 4): kind = .int32
        default: return nil
        }
        isSwapped = format.flags & StreamFormat.isBigEndian != 0
        (bytes, channels, isInterleaved) = (format.sampleBytes, Int(format.channels), format.isInterleaved)
        step = isInterleaved ? bytes * channels : bytes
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
        for channel in 0..<min(channels, samples.count) {
            let base = place(channel, blocks) + start * step
            for (frame, sample) in samples[channel].enumerated() { store(sample, base + frame * step) }
        }
    }

    private func load(_ from: UnsafeMutableRawPointer) -> Double {
        switch kind {
        case .float32:
            let bits = from.loadUnaligned(as: UInt32.self)
            return Double(Float(bitPattern: isSwapped ? bits.byteSwapped : bits))
        case .float64:
            let bits = from.loadUnaligned(as: UInt64.self)
            return Double(bitPattern: isSwapped ? bits.byteSwapped : bits)
        case .unsigned8: return (Double(from.load(as: UInt8.self)) - 128) / 128
        case .signed8: return Double(from.load(as: Int8.self)) / 128
        case .int16:
            let value = from.loadUnaligned(as: Int16.self)
            return Double(isSwapped ? value.byteSwapped : value) / 32768
        case .int24:
            let (a, b, c) = (from.load(as: UInt8.self), (from + 1).load(as: UInt8.self), (from + 2).load(as: UInt8.self))
            let (low, high) = isSwapped ? (c, a) : (a, c)
            return Double(Int32(bitPattern: UInt32(high) << 24 | UInt32(b) << 16 | UInt32(low) << 8) >> 8) / 8_388_608
        case .int32:
            let value = from.loadUnaligned(as: Int32.self)
            return Double(isSwapped ? value.byteSwapped : value) / 2_147_483_648
        }
    }

    /// The nearest whole number, halves going away from zero, held to what fits.
    private func whole(_ sample: Double, _ scale: Double) -> Int32 {
        guard !sample.isNaN else { return 0 }
        return Int32(max(-scale, min(scale - 1, (sample * scale).rounded(.toNearestOrAwayFromZero))))
    }
    private func store(_ sample: Double, _ to: UnsafeMutableRawPointer) {
        switch kind {
        case .float32:
            let bits = Float(sample).bitPattern
            to.storeBytes(of: isSwapped ? bits.byteSwapped : bits, as: UInt32.self)
        case .float64: to.storeBytes(of: isSwapped ? sample.bitPattern.byteSwapped : sample.bitPattern, as: UInt64.self)
        case .unsigned8: to.storeBytes(of: UInt8(whole(sample, 128) + 128), as: UInt8.self)
        case .signed8: to.storeBytes(of: Int8(whole(sample, 128)), as: Int8.self)
        case .int16:
            let value = Int16(whole(sample, 32768))
            to.storeBytes(of: isSwapped ? value.byteSwapped : value, as: Int16.self)
        case .int24:
            let value = whole(sample, 8_388_608)
            let (low, middle, high) = (UInt8(truncatingIfNeeded: value), UInt8(truncatingIfNeeded: value >> 8), UInt8(truncatingIfNeeded: value >> 16))
            to.storeBytes(of: isSwapped ? high : low, as: UInt8.self)
            (to + 1).storeBytes(of: middle, as: UInt8.self)
            (to + 2).storeBytes(of: isSwapped ? low : high, as: UInt8.self)
        case .int32:
            let value = whole(sample, 2_147_483_648)
            to.storeBytes(of: isSwapped ? value.byteSwapped : value, as: Int32.self)
        }
    }

    /// The samples in bytes that are one block, as a file has them.
    public func read(_ bytes: [UInt8]) -> [[Double]] {
        guard isInterleaved, step > 0 else { return [] }
        var bytes = bytes
        let frames = bytes.count / step
        return bytes.withUnsafeMutableBytes { $0.baseAddress.map { read([$0], frames: frames) } ?? [[Double]](repeating: [], count: channels) }
    }
    public func bytes(_ samples: [[Double]]) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: (samples.first?.count ?? 0) * step)
        bytes.withUnsafeMutableBytes { if let base = $0.baseAddress { write(samples, to: [base]) } }
        return bytes
    }
}

extension [[Double]] {
    public var planes: Planes { map { $0.map { Float($0) } } }
}
extension Planes {
    public var precise: [[Double]] { map { $0.map { Double($0) } } }
}
