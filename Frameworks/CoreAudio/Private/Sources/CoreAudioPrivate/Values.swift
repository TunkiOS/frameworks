/// Interleaved 32-bit floating point samples, the one kind of sound the devices take.
public struct SoundFormat: Equatable, Sendable {
    public var rate: Double
    public var channels: Int
    public init(rate: Double, channels: Int) { (self.rate, self.channels) = (rate, channels) }

    public var bytesPerFrame: Int { channels * 4 }
    /// The bytes of an AudioStreamBasicDescription.
    var description: [UInt8] {
        let frame = UInt32(bytesPerFrame)
        // Linear PCM; its flags say floating point (1) and packed (8).
        return bytes(of: rate) + words(["lpcm" as FourCharacterCode].map(\.rawValue) + [1 | 8, frame, 1, frame, UInt32(channels), 32, 0])
    }
    /// Reads an AudioStreamBasicDescription. Nil if it isn't the kind of sound the devices take.
    public init?(description: [UInt8]) {
        guard description.count == 40, let rate = number(description), let fields = numbers(Array(description[8...])) else { return nil }
        let channels = fields[5]
        guard fields[0] == ("lpcm" as FourCharacterCode).rawValue, fields[1] & 1 != 0, fields[1] & 0x22 == 0, fields[6] == 32, channels > 0, channels <= 64,
              fields[4] == channels * 4 else { return nil }
        self.init(rate: rate, channels: Int(channels))
    }
}

func bytes(of number: Double) -> [UInt8] { withUnsafeBytes(of: number) { Array($0) } }
func words(_ values: [UInt32]) -> [UInt8] { values.flatMap { value in withUnsafeBytes(of: value) { Array($0) } } }
/// The first number of eight bytes.
public func number(_ bytes: [UInt8]) -> Double? {
    bytes.count >= 8 ? bytes.withUnsafeBytes { $0.loadUnaligned(as: Double.self) } : nil
}
/// The whole numbers of four bytes there are.
public func numbers(_ bytes: [UInt8]) -> [UInt32]? {
    bytes.count % 4 == 0 ? bytes.withUnsafeBytes { all in (0..<all.count / 4).map { all.loadUnaligned(fromByteOffset: $0 * 4, as: UInt32.self) } } : nil
}

/// The value of a property.
public enum PropertyValue: Equatable, Sendable {
    case word(UInt32), fraction(Float), number(Double)
    /// A string object, which the caller releases.
    case text(String)
    /// Characters, with the zero that ends them.
    case characters(String)
    case pair(UInt32, UInt32)
    case range(ClosedRange<Double>)
    case format(SoundFormat)
    /// An AudioBufferList with a buffer for each stream of the device.
    case buffers([SoundFormat], frames: Int)
    /// An AudioChannelLayout that names the first two channels left and right.
    case layout(channels: Int)
    case pointer(UInt)
    /// An AudioValueTranslation, which says where the caller has a value and wants another.
    case translation
    case objects([UInt32]), ranges([Double]), formats([SoundFormat]), rangedFormats([SoundFormat])

    /// How many bytes an item of a list has. Nil for a single value.
    var itemSize: Int? {
        switch self {
        case .objects: return 4
        case .ranges: return 16
        case .formats: return 40
        case .rangedFormats: return 56
        default: return nil
        }
    }
    /// The value as it is in memory. The text of a string object isn't in there: its reference takes eight bytes.
    public var bytes: [UInt8] {
        switch self {
        case .word(let value): return words([value])
        case .fraction(let value): return words([value.bitPattern])
        case .number(let value): return CoreAudioPrivate.bytes(of: value)
        case .text: return [UInt8](repeating: 0, count: 8)
        case .characters(let text): return Array(text.utf8) + [0]
        case .pair(let first, let second): return words([first, second])
        case .range(let range): return CoreAudioPrivate.bytes(of: range.lowerBound) + CoreAudioPrivate.bytes(of: range.upperBound)
        case .format(let format): return format.description
        case .buffers(let streams, let frames):
            // The count is followed by a gap, for the pointers in the buffers. No memory comes with them.
            return words([UInt32(streams.count), 0]) + streams.flatMap { words([UInt32($0.channels), UInt32($0.bytesPerFrame * frames), 0, 0]) }
        case .layout(let channels):
            return words([0, 0, UInt32(channels)]) + (0..<channels).flatMap { words([$0 < 2 ? UInt32($0) + 1 : .max, 0, 0, 0, 0]) }
        case .pointer(let value): return withUnsafeBytes(of: UInt64(value)) { Array($0) }
        case .translation: return [UInt8](repeating: 0, count: 32)
        case .objects(let objects): return words(objects)
        case .ranges(let rates): return rates.flatMap { CoreAudioPrivate.bytes(of: $0) + CoreAudioPrivate.bytes(of: $0) }
        case .formats(let formats): return formats.flatMap(\.description)
        case .rangedFormats(let formats):
            return formats.flatMap { $0.description + CoreAudioPrivate.bytes(of: $0.rate) + CoreAudioPrivate.bytes(of: $0.rate) }
        }
    }

    /// How many bytes to hand to a caller with room for some.
    ///
    /// QUIRK: a list is cut to the items that fit, and it is no error if none do. A single value needs its room, and one of the system object
    /// needs exactly its size. Seen with the system's library on macOS 27.0, by asking with rooms of 0 to 64 bytes. `Tests/main.m` asks the same.
    public func fitting(_ room: Int, exactly: Bool) throws -> Int {
        let size = bytes.count
        if let itemSize { return min(size, room / itemSize * itemSize) }
        guard exactly ? room == size : room >= size else { throw HardwareError.badSize }
        return size
    }
}
