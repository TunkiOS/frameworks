/// Reads the bits of a coded video's header, as ITU-T H.264 and H.265 write them. Past the end there are only zeros.
struct BitReader {
    private let bytes: [UInt8]
    private var position = 0
    private(set) var isPastEnd = false

    /// Leaves out the bytes that keep a start code from appearing in the data.
    init(unit: some Collection<UInt8>) {
        var bytes: [UInt8] = [], zeros = 0
        for byte in unit {
            if zeros >= 2, byte == 3 { zeros = 0; continue }
            zeros = byte == 0 ? zeros + 1 : 0
            bytes.append(byte)
        }
        self.bytes = bytes
    }

    mutating func bit() -> Bool {
        guard position < bytes.count * 8 else { isPastEnd = true; return false }
        defer { position += 1 }
        return bytes[position / 8] & (0x80 >> UInt8(position % 8)) != 0
    }

    mutating func bits(_ count: Int) -> UInt32 { (0..<count).reduce(0) { value, _ in value << 1 | (bit() ? 1 : 0) } }
    mutating func skip(_ count: Int) { for _ in 0..<count { _ = bit() } }

    /// A number whose length is told by the zeros before it.
    mutating func number() -> Int {
        var zeros = 0
        while !bit() {
            zeros += 1
            if zeros > 32 || isPastEnd { isPastEnd = true; return 0 }
        }
        return (1 << zeros) - 1 + (0..<zeros).reduce(0) { value, _ in value << 1 | (bit() ? 1 : 0) }
    }

    /// The same for numbers that can be below 0.
    mutating func signedNumber() -> Int {
        let number = number()
        return number.isMultiple(of: 2) ? -(number / 2) : (number + 1) / 2
    }

    mutating func skipNumbers(_ count: Int) { for _ in 0..<count { _ = number() } }
}

/// What the header of a coded video tells of its pictures.
public struct CodedPictureFormat: Equatable, Sendable {
    public var width = 0
    public var height = 0
    /// 0 for gray, 1 for 4:2:0, 2 for 4:2:2 and 3 for 4:4:4.
    public var chroma = 1
    public var lumaBits = 8
    public var chromaBits = 8
    public var isInterlaced = false
    public var pixelAspect: (horizontal: Int, vertical: Int)?
    public var isFullRange = false
    /// The numbers of ITU-T H.273 for primaries, transfer function and matrix.
    public var colors: (primaries: Int, transfer: Int, matrix: Int)?
    /// Where the chroma samples are, in the top and the bottom field.
    public var chromaLocation = (top: 0, bottom: 0)

    public static func == (first: Self, second: Self) -> Bool { "\(first)" == "\(second)" }

    private static let aspects = [(1, 1), (12, 11), (10, 11), (16, 11), (40, 33), (24, 11), (20, 11), (32, 11), (80, 33), (18, 11), (15, 11), (64, 33),
                                  (160, 99), (4, 3), (3, 2), (2, 1)]

    /// The part about how to show pictures, which begins alike in both standards.
    mutating func readUsability(_ reader: inout BitReader) {
        if reader.bit() {
            let number = Int(reader.bits(8))
            if number == 255 {
                pixelAspect = (Int(reader.bits(16)), Int(reader.bits(16)))
            } else if (1...Self.aspects.count).contains(number) {
                pixelAspect = Self.aspects[number - 1]
            }
        }
        if reader.bit() { reader.skip(1) }
        if reader.bit() {
            reader.skip(3)
            isFullRange = reader.bit()
            if reader.bit() { colors = (Int(reader.bits(8)), Int(reader.bits(8)), Int(reader.bits(8))) }
        }
        if reader.bit() { chromaLocation = (reader.number(), reader.number()) }
    }
}

/// The parameter sets of a coded video, and the record that a file keeps them in, as ISO/IEC 14496-15 defines it.
public struct VideoParameterSets: Equatable, Sendable {
    public enum Codec: Sendable { case h264, hevc }

    public static let badFormat = MediaError(-12710), badArgument = MediaError(-12712)

    public var codec: Codec
    public var sets: [[UInt8]]
    /// How many bytes tell the length of each unit of the video.
    public var lengthSize: Int
    /// Where each set is in the record that was read. There are none for sets that a program gave.
    public private(set) var offsets: [Int] = []

    public static func == (first: Self, second: Self) -> Bool {
        first.codec == second.codec && first.sets == second.sets && first.lengthSize == second.lengthSize
    }

    private static func kind(of unit: [UInt8], _ codec: Codec) -> UInt8 {
        guard let first = unit.first else { return 0 }
        return codec == .h264 ? first & 0x1f : first >> 1 & 0x3f
    }

    /// The sets of a kind, in their order.
    private func sets(of kind: UInt8) -> [[UInt8]] { sets.filter { Self.kind(of: $0, codec) == kind } }

    /// The kinds a record holds, in its order.
    private static func kinds(_ codec: Codec) -> [UInt8] { codec == .h264 ? [7, 8] : [32, 33, 34] }

    public init(codec: Codec, sets: [[UInt8]], lengthSize: Int) throws(MediaError) {
        guard sets.count >= 2, [1, 2, 4].contains(lengthSize) else { throw Self.badArgument }
        (self.codec, self.lengthSize) = (codec, lengthSize)
        self.sets = Self.kinds(codec).flatMap { kind in sets.filter { Self.kind(of: $0, codec) == kind } }
        guard self.sets.count == sets.count, let main = self.sets(of: codec == .h264 ? 7 : 33).first, main.count > (codec == .h264 ? 4 : 15),
              codec == .hevc || !self.sets(of: 8).isEmpty else { throw Self.badFormat }
    }

    /// What the first set of the sequence tells.
    public func format() throws(MediaError) -> CodedPictureFormat {
        let format = codec == .h264 ? Self.readH264(sets(of: 7)[0]) : Self.readHEVC(sets(of: 33)[0])
        guard let format, format.width > 0, format.height > 0 else { throw Self.badFormat }
        return format
    }

    // MARK: Sequence parameter sets

    /// Clause 7.3.2.1 of ITU-T H.264.
    private static func readH264(_ unit: [UInt8]) -> CodedPictureFormat? {
        var reader = BitReader(unit: unit.dropFirst()), format = CodedPictureFormat()
        let profile = reader.bits(8)
        reader.skip(16)
        _ = reader.number()
        if [100, 110, 122, 244, 44, 83, 86, 118, 128, 138, 139, 134, 135].contains(profile) {
            format.chroma = reader.number()
            if format.chroma == 3 { reader.skip(1) }
            format.lumaBits = 8 + reader.number()
            format.chromaBits = 8 + reader.number()
            reader.skip(1)
            if reader.bit() {
                for index in 0..<(format.chroma == 3 ? 12 : 8) where reader.bit() {
                    var last = 8, next = 8
                    for _ in 0..<(index < 6 ? 16 : 64) {
                        if next != 0 { next = (last + reader.signedNumber() + 256) % 256 }
                        if next != 0 { last = next }
                    }
                }
            }
        }
        _ = reader.number()
        switch reader.number() {
        case 0: _ = reader.number()
        case 1:
            reader.skip(1)
            reader.skipNumbers(2)
            reader.skipNumbers(min(reader.number(), 255))
        default: break
        }
        _ = reader.number()
        reader.skip(1)
        let columns = reader.number() + 1, rows = reader.number() + 1
        format.isInterlaced = !reader.bit()
        if format.isInterlaced { reader.skip(1) }
        reader.skip(1)
        let fields = format.isInterlaced ? 2 : 1
        (format.width, format.height) = (columns * 16, rows * 16 * fields)
        crop(&format, &reader, rowUnit: fields)
        if reader.bit() { format.readUsability(&reader) }
        return reader.isPastEnd ? nil : format
    }

    /// Takes off the edges that aren't shown.
    private static func crop(_ format: inout CodedPictureFormat, _ reader: inout BitReader, rowUnit: Int) {
        guard reader.bit() else { return }
        let across = format.chroma == 1 || format.chroma == 2 ? 2 : 1, down = (format.chroma == 1 ? 2 : 1) * rowUnit
        format.width -= (reader.number() + reader.number()) * across
        format.height -= (reader.number() + reader.number()) * down
    }

    /// Clause 7.3.2.2 of ITU-T H.265.
    private static func readHEVC(_ unit: [UInt8]) -> CodedPictureFormat? {
        var reader = BitReader(unit: unit.dropFirst(2)), format = CodedPictureFormat()
        reader.skip(4)
        let layers = Int(reader.bits(3))
        reader.skip(1 + 96)
        let details = (0..<layers).map { _ in (reader.bit(), reader.bit()) }
        if layers > 0 { reader.skip(2 * (8 - layers)) }
        for (hasProfile, hasLevel) in details { reader.skip((hasProfile ? 88 : 0) + (hasLevel ? 8 : 0)) }
        _ = reader.number()
        format.chroma = reader.number()
        if format.chroma == 3 { reader.skip(1) }
        (format.width, format.height) = (reader.number(), reader.number())
        crop(&format, &reader, rowUnit: 1)
        format.lumaBits = 8 + reader.number()
        format.chromaBits = 8 + reader.number()
        let orderBits = reader.number() + 4
        reader.skipNumbers(3 * (reader.bit() ? layers + 1 : 1) + 6)
        if reader.bit(), reader.bit() { skipScalingLists(&reader) }
        reader.skip(2)
        if reader.bit() {
            reader.skip(8)
            reader.skipNumbers(2)
            reader.skip(1)
        }
        guard skipReferenceSets(&reader) else { return nil }
        if reader.bit() { reader.skip(min(reader.number(), 32) * (orderBits + 1)) }
        reader.skip(2)
        if reader.bit() { format.readUsability(&reader) }
        return reader.isPastEnd ? nil : format
    }

    private static func skipScalingLists(_ reader: inout BitReader) {
        for size in 0..<4 {
            for _ in stride(from: 0, to: 6, by: size == 3 ? 3 : 1) {
                reader.skipNumbers(reader.bit() ? min(64, 16 << (2 * size)) + (size > 1 ? 1 : 0) : 1)
            }
        }
    }

    /// Goes past the short-term sets, each of which may be told as a change of the one before.
    private static func skipReferenceSets(_ reader: inout BitReader) -> Bool {
        let count = reader.number()
        guard count <= 64 else { return false }
        var last: [Int] = []
        for index in 0..<count {
            var next: [Int] = []
            if index > 0, reader.bit() {
                let isBelow = reader.bit(), distance = (reader.number() + 1) * (isBelow ? -1 : 1)
                for old in last + [0] {
                    let isKept = reader.bit() || reader.bit()
                    if isKept, old + distance != 0 { next.append(old + distance) }
                }
            } else {
                let before = reader.number(), after = reader.number()
                guard before <= 16, after <= 16 else { return false }
                for (count, sign) in [(before, -1), (after, 1)] {
                    var delta = 0
                    for _ in 0..<count {
                        delta += (reader.number() + 1) * sign
                        reader.skip(1)
                        next.append(delta)
                    }
                }
            }
            // Those before come first, and in both parts the nearest.
            last = next.filter { $0 < 0 }.sorted(by: >) + next.filter { $0 > 0 }.sorted()
        }
        return true
    }

    // MARK: The record

    public func record() throws(MediaError) -> [UInt8] {
        let format = try format()
        var writer = BigEndianWriter()
        writer.write(UInt8(1))
        switch codec {
        case .h264:
            let main = sets(of: 7), pictures = sets(of: 8)
            writer.bytes += main[0][1...3]
            writer.write(UInt8(0xfc | (lengthSize - 1)))
            writer.write(UInt8(0xe0 | main.count))
            for set in main { writer.writeSized(set) }
            writer.write(UInt8(truncatingIfNeeded: pictures.count))
            for set in pictures { writer.writeSized(set) }
            if [100, 110, 122, 144].contains(main[0][1]) {
                writer.write(UInt8(0xfc | format.chroma & 3))
                writer.write(UInt8(0xf8 | (format.lumaBits - 8) & 7))
                writer.write(UInt8(0xf8 | (format.chromaBits - 8) & 7))
                writer.write(UInt8(0))
            }
        case .hevc:
            var reader = BitReader(unit: sets(of: 33)[0].dropFirst(2))
            reader.skip(4)
            let layers = UInt8(reader.bits(3)) + 1, isNested: UInt8 = reader.bit() ? 1 : 0
            for _ in 0..<12 { writer.write(UInt8(reader.bits(8))) }
            writer.write(UInt16(0xf000))
            writer.write(UInt8(0xfc))
            writer.write(UInt8(0xfc | format.chroma & 3))
            writer.write(UInt8(0xf8 | (format.lumaBits - 8) & 7))
            writer.write(UInt8(0xf8 | (format.chromaBits - 8) & 7))
            writer.write(UInt16(0))
            writer.write(layers << 3 | isNested << 2 | UInt8(lengthSize - 1))
            let groups = Self.kinds(.hevc).map { ($0, sets(of: $0)) }.filter { !$0.1.isEmpty }
            writer.write(UInt8(groups.count))
            for (kind, sets) in groups {
                writer.write(0x80 | kind)
                writer.write(UInt16(sets.count))
                for set in sets { writer.writeSized(set) }
            }
        }
        return writer.bytes
    }

    /// The sets of a record, or nil if it is broken.
    public init?(record: some Collection<UInt8>, codec: Codec) {
        var reader = BigEndianReader(record)
        let size = record.count
        (self.codec, sets) = (codec, [])
        switch codec {
        case .h264:
            guard reader.read(UInt32.self) != nil, let length = reader.read(UInt8.self), let count = reader.read(UInt8.self) else { return nil }
            lengthSize = Int(length & 3) + 1
            for _ in 0..<(count & 0x1f) {
                guard let set = reader.readSized() else { return nil }
                offsets.append(size - reader.bytes.count - set.count)
                sets.append(set)
            }
            guard let pictures = reader.read(UInt8.self) else { return nil }
            for _ in 0..<pictures {
                guard let set = reader.readSized() else { return nil }
                offsets.append(size - reader.bytes.count - set.count)
                sets.append(set)
            }
        case .hevc:
            for _ in 0..<21 { guard reader.read(UInt8.self) != nil else { return nil } }
            guard let length = reader.read(UInt8.self), let groups = reader.read(UInt8.self) else { return nil }
            lengthSize = Int(length & 3) + 1
            for _ in 0..<groups {
                guard reader.read(UInt8.self) != nil, let count = reader.read(UInt16.self) else { return nil }
                for _ in 0..<count {
                    guard let set = reader.readSized() else { return nil }
                    offsets.append(size - reader.bytes.count - set.count)
                sets.append(set)
                }
            }
        }
    }
}

extension BigEndianWriter {
    /// Bytes after their number.
    mutating func writeSized(_ data: [UInt8]) {
        write(UInt16(truncatingIfNeeded: data.count))
        bytes += data
    }
}

extension BigEndianReader {
    mutating func readSized() -> [UInt8]? {
        guard let count = read(UInt16.self), bytes.count >= Int(count) else { return nil }
        defer { bytes = bytes.dropFirst(Int(count)) }
        return Array(bytes.prefix(Int(count)))
    }
}
