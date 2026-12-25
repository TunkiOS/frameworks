/// A format of samples in a buffer.
public struct SoundFormat: Equatable, Sendable {
    public let channels: Int, bits: Int

    public init(channels: Int, bits: Int) { (self.channels, self.bits) = (channels, bits) }

    /// The format with a number of al.h's, or of the float extension's.
    public init?(number: Int32) {
        switch number {
        case 0x1100: self.init(channels: 1, bits: 8)
        case 0x1101: self.init(channels: 1, bits: 16)
        case 0x1102: self.init(channels: 2, bits: 8)
        case 0x1103: self.init(channels: 2, bits: 16)
        case 0x10010: self.init(channels: 1, bits: 32)
        case 0x10011: self.init(channels: 2, bits: 32)
        default: return nil
        }
    }

    var frameSize: Int { channels * bits / 8 }
}

/// Recorded sound.
public final class Sound {
    public let format: SoundFormat
    /// Frames a second.
    public let rate: Int32
    /// The size of the data as it was given, which may end in part of a frame.
    public let byteCount: Int
    /// The samples of all channels, frame after frame, from -1 to 1.
    let samples: [Float]

    var frameCount: Int { samples.count / format.channels }

    /// A buffer that was given no data.
    init() { (format, rate, byteCount, samples) = (SoundFormat(channels: 1, bits: 16), 0, 0, []) }

    public init(_ data: UnsafeRawBufferPointer, format: SoundFormat, rate: Int32) {
        (self.format, self.rate, byteCount) = (format, rate, data.count)
        let count = data.count / format.frameSize * format.channels
        samples = (0..<count).map { index in
            switch format.bits {
            case 8: (Float(data[index]) - 128) / 128
            case 16: Float(data.loadUnaligned(fromByteOffset: index * 2, as: Int16.self)) / 32768
            default: data.loadUnaligned(fromByteOffset: index * 4, as: Float.self)
            }
        }
    }
}
