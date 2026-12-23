/// What is known of formats without any audio at hand.
public enum FormatCatalog {
    private struct Entry { let name: String, frames: UInt32, isVariable: Bool }
    private static let entries: [UInt32: Entry] = {
        func entry(_ name: String, _ frames: UInt32, _ isVariable: Bool = true) -> Entry { Entry(name: name, frames: frames, isVariable: isVariable) }
        let known: [String: Entry] = [
            "lpcm": entry("Linear PCM", 1, false), "ulaw": entry("μ-Law 2:1", 1, false), "alaw": entry("A-Law 2:1", 1, false), "ima4": entry("IMA 4:1", 64, false),
            "aac ": entry("MPEG-4 AAC", 1024), "aach": entry("MPEG-4 HE AAC", 2048), "alac": entry("Apple Lossless", 4096), "flac": entry("FLAC", 4608),
            "opus": entry("Opus", 0), ".mp1": entry("MPEG Layer 1", 384), ".mp2": entry("MPEG Layer 2", 1152), ".mp3": entry("MPEG Layer 3", 1152),
            "ac-3": entry("AC-3", 1536), "ec-3": entry("Enhanced AC-3", 1536),
        ]
        return Dictionary(uniqueKeysWithValues: known.map { (code($0.key), $0.value) })
    }()

    /// What can be made from linear PCM here, and what can be turned into it.
    public static let encodable: [UInt32] = (["alaw", "ima4", "lpcm", "ulaw"] + (PacketCoder.isAvailable ? ["aac ", "alac"] : [])).sorted().map(code)
    public static let decodable: [UInt32] = (["alaw", "ima4", "lpcm", "ulaw"] + (PacketCoder.isAvailable ? PacketCoder.decodable : [])).sorted().map(code)

    public static func isKnown(_ id: UInt32) -> Bool { entries[id] != nil }
    /// Whether packets differ in size. The size then has to be known from outside.
    public static func isVariable(_ format: StreamFormat) throws -> Bool {
        guard let entry = entries[format.formatID] else { throw AudioError.format }
        return entry.isVariable
    }

    /// Fills in what follows from what a description says already.
    public static func completed(_ format: StreamFormat) throws -> StreamFormat {
        guard let entry = entries[format.formatID] else { throw AudioError.format }
        var format = format
        switch text(of: format.formatID) {
        case "lpcm":
            format.framesPerPacket = 1
            if format.bytesPerFrame == 0, format.flags & StreamFormat.isPacked != 0 {
                format.bytesPerFrame = (format.bits + 7) / 8 * (format.isInterleaved ? format.channels : 1)
            }
            format.bytesPerPacket = format.bytesPerFrame
        case "ulaw", "alaw":
            (format.bits, format.framesPerPacket, format.bytesPerFrame, format.bytesPerPacket) = (8, 1, format.channels, format.channels)
        case "ima4":
            (format.framesPerPacket, format.bytesPerPacket) = (UInt32(IMA4.frames), UInt32(IMA4.bytes) * format.channels)
        case "opus" where format.framesPerPacket == 0: throw AudioError("!dat")
        default: if format.framesPerPacket == 0 { format.framesPerPacket = entry.frames }
        }
        return format
    }

    /// A line about a format for people.
    public static func name(_ format: StreamFormat) throws -> String {
        guard let entry = entries[format.formatID] else { throw AudioError.format }
        var parts = [entry.name]
        if format.isPCM, format.bits > 0 {
            let order = format.bits <= 8 ? "" : format.flags & StreamFormat.isBigEndian != 0 ? "big-endian " : "little-endian "
            let kind = format.flags & StreamFormat.isFloat != 0 ? "floating point" : format.flags & StreamFormat.isSigned != 0 ? "signed integer" : "unsigned integer"
            parts.append("\(format.bits) bit \(order)\(kind)")
        }
        parts.append("\(format.channels) channels")
        parts.append(format.sampleRate == format.sampleRate.rounded() && abs(format.sampleRate) < 1e15 ? "\(Int64(format.sampleRate)) Hz" : "\(format.sampleRate) Hz")
        return parts.joined(separator: ", ")
    }

    /// The bits in a second, and the rates, that packets of a format can be made for.
    public static func bitRates(_ id: UInt32) throws -> [Double] {
        guard encodable.contains(id) else { throw AudioError.format }
        guard id == code("aac ") else { throw AudioError("what") }
        return [8, 12, 16, 20, 24, 28, 32, 40, 48, 56, 64, 72, 80, 96, 112, 128, 144, 160, 192, 224, 256, 288, 320, 384, 448, 512, 576, 640, 768, 960, 1280].map { $0 * 1000 }
    }
    /// Empty if any rate will do.
    public static func sampleRates(_ id: UInt32) throws -> [Double] {
        guard encodable.contains(id) else { throw AudioError.format }
        return id == code("aac ") ? [8000, 11025, 12000, 16000, 22050, 24000, 32000, 44100, 48000] : []
    }
}
