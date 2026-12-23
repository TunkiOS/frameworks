/// What a decoder has to be told before the first packet. Core Audio has it in the form that files have it in.
public enum CodecSettings {
    static let rates: [Double] = [96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350]

    /// The configuration of AAC (ISO/IEC 14496-3) for a rate and a number of channels.
    public static func aac(sampleRate: Double, channels: Int, object: Int = 2) -> [UInt8] {
        let count = channels == 8 ? 7 : (1...6).contains(channels) ? channels : 0
        if let index = rates.firstIndex(of: sampleRate) {
            let bits = object << 11 | index << 7 | count << 3
            return [UInt8(bits >> 8), UInt8(bits & 0xff)]
        }
        let bits = UInt64(object) << 35 | 15 << 31 | (UInt64(max(0, min(0xffffff, sampleRate)))) << 7 | UInt64(count) << 3
        return (0..<5).map { UInt8(truncatingIfNeeded: bits >> (32 - 8 * UInt64($0))) }
    }
    /// The object, the rate and the channels of a configuration of AAC.
    public static func aac(_ settings: [UInt8]) -> (object: Int, sampleRate: Double, channels: Int)? {
        guard settings.count >= 2 else { return nil }
        let bits = (0..<5).reduce(UInt64(0)) { $0 << 8 | UInt64($1 < settings.count ? settings[$1] : 0) }
        let object = Int(bits >> 35), index = Int(bits >> 31 & 15)
        let rate = index == 15 ? Double(bits >> 7 & 0xffffff) : index < rates.count ? rates[index] : 0
        let count = Int(index == 15 ? bits >> 3 & 15 : bits >> 27 & 15)
        return rate > 0 ? (object, rate, count == 7 ? 8 : count) : nil
    }

    /// The descriptor of a stream of AAC (ISO/IEC 14496-1) with its configuration in it.
    public static func descriptor(_ settings: [UInt8], bitRate: UInt32) -> [UInt8] {
        func part(_ tag: UInt8, _ body: [UInt8]) -> [UInt8] { [tag] + (0..<4).map { UInt8(body.count >> (21 - 7 * $0) & 0x7f) | ($0 < 3 ? 0x80 : 0) } + body }
        let rate = (0..<4).map { UInt8(truncatingIfNeeded: bitRate >> (24 - 8 * UInt32($0))) }
        return part(3, [0, 0, 0] + part(4, [0x40, 0x14, 0, 0x18, 0] + rate + rate + part(5, settings)) + part(6, [2]))
    }
    /// The configuration in a descriptor. Nil if the stream isn't AAC.
    public static func settings(inDescriptor bytes: [UInt8]) -> [UInt8]? {
        var at = 0
        func byte() -> Int? {
            guard at < bytes.count else { return nil }
            defer { at += 1 }
            return Int(bytes[at])
        }
        func start(_ tag: Int) -> Int? {
            guard byte() == tag else { return nil }
            var size = 0
            for _ in 0..<4 {
                guard let next = byte() else { return nil }
                size = size << 7 | next & 0x7f
                if next & 0x80 == 0 { break }
            }
            return size
        }
        guard start(3) != nil, byte() != nil, byte() != nil, let flags = byte() else { return nil }
        if flags & 0x80 != 0 { at += 2 }
        if flags & 0x40 != 0 { at += (byte() ?? 0) }
        if flags & 0x20 != 0 { at += 2 }
        guard start(4) != nil, let object = byte(), [0x40, 0x66, 0x67, 0x68].contains(object) else { return nil }
        at += 12
        guard let size = start(5), size >= 2, at + size <= bytes.count else { return nil }
        return Array(bytes[at..<at + size])
    }

    /// What the codec library takes, from what a program or a file has. Lossless audio is there in a box of its own.
    static func forLibrary(_ cookie: [UInt8], _ format: StreamFormat) -> [UInt8] {
        switch text(of: format.formatID) {
        case "aac ":
            if cookie.first == 3 { return settings(inDescriptor: cookie) ?? [] }
            return cookie.isEmpty ? aac(sampleRate: format.sampleRate, channels: Int(format.channels)) : cookie
        case "alac":
            var plain = cookie
            // Older files have two boxes around it.
            if let at = plain.indices.dropLast(3).last(where: { Array(plain[$0..<$0 + 4]) == Array("alac".utf8) }) { plain = Array(plain[(at + 8)...]) }
            if plain.count < 24 { plain = lossless(format) }
            return [0, 0, 0, 36] + Array("alac".utf8) + [0, 0, 0, 0] + plain.prefix(24)
        default: return cookie
        }
    }
    static func fromLibrary(_ settings: [UInt8], _ format: StreamFormat, bitRate: Int) -> [UInt8] {
        switch text(of: format.formatID) {
        // What the library adds about a higher rate that isn't there is left out: a rate by its index needs two bytes, one written out five.
        case "aac ": descriptor(Array(settings.prefix(settings.count > 1 && settings[0] & 7 == 7 && settings[1] & 0x80 != 0 ? 5 : 2)), bitRate: UInt32(clamping: bitRate))
        case "alac": Array(settings.suffix(24))
        default: settings
        }
    }
    /// The settings that lossless audio usually has, for when nobody said any.
    private static func lossless(_ format: StreamFormat) -> [UInt8] {
        let bits: UInt8 = format.flags == 2 ? 20 : format.flags == 3 ? 24 : format.flags == 4 ? 32 : 16
        let rate = format.wholeRate, frames = format.framesPerPacket > 0 ? format.framesPerPacket : 4096
        func big(_ value: UInt32) -> [UInt8] { (0..<4).map { UInt8(truncatingIfNeeded: value >> (24 - 8 * UInt32($0))) } }
        return big(frames) + [0, bits, 40, 10, 14, UInt8(format.channels), 0, 255] + big(0) + big(0) + big(rate)
    }
}
