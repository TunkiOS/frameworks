// H.264 and HEVC in media files: parameter sets in a configuration record, and samples whose NAL
// units each follow their length in four bytes (ISO/IEC 14496-15). Encoders give a byte stream
// instead, where each unit follows a start code.

/// The NAL units of a byte stream, without their start codes.
func nalUnits(inByteStream bytes: [UInt8]) -> [ArraySlice<UInt8>] {
    var units: [ArraySlice<UInt8>] = []
    var start: Int?
    func endUnit(at index: Int) {
        guard let start else { return }
        // The zeros before a start code belong to no unit.
        var end = index
        while end > start, bytes[end - 1] == 0 { end -= 1 }
        if end > start { units.append(bytes[start..<end]) }
    }
    var index = 0
    while index + 2 < bytes.count {
        if bytes[index + 2] > 1 {
            index += 3
        } else if bytes[index] == 0, bytes[index + 1] == 0, bytes[index + 2] == 1 {
            endUnit(at: index)
            index += 3
            start = index
        } else {
            index += 1
        }
    }
    endUnit(at: bytes.count)
    return units
}

/// How a codec's NAL units say what they are.
enum NALSyntax {
    case h264
    case hevc

    func type(_ unit: ArraySlice<UInt8>) -> UInt8 {
        guard let first = unit.first else { return 0 }
        return self == .h264 ? first & 0x1F : first >> 1 & 0x3F
    }

    /// Whether a sample leaves the unit out: a configuration record holds parameter sets, and
    /// samples need no delimiters.
    private func isLeftOut(_ type: UInt8) -> Bool {
        self == .h264 ? (7...9).contains(type) : (32...35).contains(type)
    }

    private func isSlice(_ type: UInt8) -> Bool {
        self == .h264 ? type == 1 || type == 5 : type < 32
    }

    /// A byte stream's units, each after its length.
    func lengthPrefixed(byteStream bytes: [UInt8]) -> [UInt8] {
        var sample: [UInt8] = []
        sample.reserveCapacity(bytes.count + 16)
        for unit in nalUnits(inByteStream: bytes) where !isLeftOut(type(unit)) {
            sample += withUnsafeBytes(of: UInt32(unit.count).bigEndian, Array.init)
            sample += unit
        }
        return sample
    }

    /// The type of a sample's first slice, and whether no other picture is predicted from it.
    func slice(ofByteStream bytes: [UInt8]) -> (type: UInt8, isDisposable: Bool)? {
        let slices = nalUnits(inByteStream: bytes).filter { isSlice(type($0)) }
        guard let first = slices.first else { return nil }
        let isDisposable = slices.allSatisfy { unit in
            // HEVC gives the pictures nothing refers to the even types below 16.
            self == .h264 ? unit.first! >> 5 & 3 == 0 : type(unit) < 16 && type(unit) % 2 == 0
        }
        return (type(first), isDisposable)
    }

    /// The configuration record for a byte stream of parameter sets; nil if one is missing.
    func configurationRecord(byteStream bytes: [UInt8]) -> [UInt8]? {
        self == .h264 ? avcRecord(bytes) : hevcRecord(bytes)
    }

    private func avcRecord(_ bytes: [UInt8]) -> [UInt8]? {
        let units = nalUnits(inByteStream: bytes)
        let sequences = units.filter { type($0) == 7 }, pictures = units.filter { type($0) == 8 }
        guard let sequence = sequences.first.map(Array.init), sequence.count >= 4, !pictures.isEmpty else { return nil }
        var record: [UInt8] = [1, sequence[1], sequence[2], sequence[3], 0xFF, 0xE0 | UInt8(sequences.count & 0x1F)]
        appendUnits(sequences, to: &record)
        record.append(UInt8(pictures.count & 0xFF))
        appendUnits(pictures, to: &record)
        if [100, 110, 122, 144].contains(sequence[1]) {
            var reader = BitReader(unescaped(sequence.dropFirst(4)))
            _ = reader.exponentialGolomb() // the set's number
            guard let chroma = reader.exponentialGolomb() else { return nil }
            if chroma == 3 { reader.skip(1) }
            guard let luma = reader.exponentialGolomb(), let chromaDepth = reader.exponentialGolomb() else { return nil }
            record += [0xFC | UInt8(chroma & 3), 0xF8 | UInt8(luma & 7), 0xF8 | UInt8(chromaDepth & 7), 0]
        }
        return record
    }

    private func hevcRecord(_ bytes: [UInt8]) -> [UInt8]? {
        let units = nalUnits(inByteStream: bytes)
        let sets = [32, 33, 34].map { kind in units.filter { type($0) == kind } }
        guard sets.allSatisfy({ !$0.isEmpty }) else { return nil }
        let sequence = unescaped(sets[1][0].dropFirst(2))
        guard sequence.count > 13 else { return nil }
        let subLayers = Int(sequence[0] >> 1 & 7)
        // The general profile, compatibility and constraint flags, and level.
        let profile = sequence[1..<13]
        var reader = BitReader(sequence)
        reader.skip(13 * 8)
        if subLayers > 0 {
            var present: [(profile: Bool, level: Bool)] = []
            for _ in 0..<subLayers { present.append((reader.bit() == 1, reader.bit() == 1)) }
            reader.skip(2 * (8 - subLayers))
            for layer in present { reader.skip((layer.profile ? 88 : 0) + (layer.level ? 8 : 0)) }
        }
        _ = reader.exponentialGolomb() // the set's number
        guard let chroma = reader.exponentialGolomb() else { return nil }
        if chroma == 3 { reader.skip(1) }
        _ = reader.exponentialGolomb() // width
        _ = reader.exponentialGolomb() // height
        if reader.bit() == 1 {
            for _ in 0..<4 { _ = reader.exponentialGolomb() } // the edges shown
        }
        guard let luma = reader.exponentialGolomb(), let chromaDepth = reader.exponentialGolomb() else { return nil }
        var record: [UInt8] = [1] + profile
        // No minimum segmentation, no stated parallelism, chroma and depths, no stated frame rate.
        record += [0xF0, 0, 0xFC, 0xFC | UInt8(chroma & 3), 0xF8 | UInt8(luma & 7), 0xF8 | UInt8(chromaDepth & 7), 0, 0]
        // The sub-layers, whether they nest, and lengths of four bytes.
        record.append(UInt8(subLayers + 1) << 3 | (sequence[0] & 1) << 2 | 3)
        record.append(3)
        for (kind, units) in zip([32, 33, 34] as [UInt8], sets) {
            record += [0x80 | kind, UInt8(units.count >> 8), UInt8(units.count & 0xFF)]
            appendUnits(units, to: &record)
        }
        return record
    }
}

/// Adds units to a configuration record, each after its length in two bytes.
private func appendUnits(_ units: [ArraySlice<UInt8>], to record: inout [UInt8]) {
    for unit in units { record += [UInt8(unit.count >> 8 & 0xFF), UInt8(unit.count & 0xFF)] + unit }
}

/// A unit's payload, without the bytes that keep it from holding a start code.
private func unescaped(_ bytes: ArraySlice<UInt8>) -> [UInt8] {
    var payload: [UInt8] = []
    var zeros = 0
    for byte in bytes {
        if zeros >= 2, byte == 3 {
            zeros = 0
        } else {
            zeros = byte == 0 ? zeros + 1 : 0
            payload.append(byte)
        }
    }
    return payload
}

/// Reads bits from the most significant of each byte.
private struct BitReader {
    private let bytes: [UInt8]
    private var position = 0

    init(_ bytes: [UInt8]) { self.bytes = bytes }

    mutating func skip(_ count: Int) { position += count }

    mutating func bit() -> Int? {
        guard position < bytes.count * 8 else { return nil }
        defer { position += 1 }
        return Int(bytes[position / 8] >> (7 - position % 8) & 1)
    }

    /// A number coded as its length in zeros, then its bits.
    mutating func exponentialGolomb() -> Int? {
        var length = 0
        while let bit = bit(), bit == 0 { length += 1 }
        guard length < 32 else { return nil }
        var value = 1
        for _ in 0..<length {
            guard let bit = bit() else { return nil }
            value = value << 1 | bit
        }
        return position <= bytes.count * 8 ? value - 1 : nil
    }
}
