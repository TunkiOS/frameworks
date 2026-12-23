// Coded audio, over the codec library. Its types stay inside this module, so what uses it needs none of the library's.
#if canImport(AudioCodec) && (os(macOS) || os(Linux))
internal import AudioCodec
internal import MediaCore
internal import MediaLog

/// Keeps the codec library from writing to the standard error of the program, once: what goes wrong is told as errors. The level is the
/// whole program's, so one that it has chosen itself stays.
private let quiet: Void = {
    if MediaLog.level == .info { MediaLog.level = .fatal }
}()

/// Audio in the packets of a codec, from samples or to them.
public final class PacketCoder {
    public static let isAvailable = true
    static let decodable = ["aac ", "aach", "alac", ".mp1", ".mp2", ".mp3", "flac", "opus", "ac-3", "ec-3"]
    private static func codec(_ id: UInt32) -> CodecType? {
        switch text(of: id) {
        case "aac ", "aach": .aac
        case "alac": .alac
        case ".mp3": .mp3
        case ".mp1", ".mp2": .mp2
        case "flac": .flac
        case "opus": .opus
        case "ac-3": .ac3
        case "ec-3": .eac3
        default: nil
        }
    }

    private var encoder: AudioEncoder?, decoder: AudioDecoder?
    private let pcm: AudioFormat, framesPerPacket: Int
    private var time: Int64 = 0
    /// The settings that a decoder of the packets needs, and the silent frames before the first sample.
    public let cookie: [UInt8], primingFrames: Int

    /// Packs samples. Nil if nothing here makes such packets.
    public init?(encoding format: StreamFormat, bitRate: Int) {
        _ = quiet
        let id = text(of: format.formatID)
        guard id == "aac " || id == "alac", format.channels > 0, format.sampleRate > 0, let codec = Self.codec(format.formatID) else { return nil }
        let channels = MediaCore.ChannelLayout.standard(channelCount: Int(format.channels))
        guard let encoder = try? AudioEncoder(settings: .init(codec: codec, sampleRate: format.sampleRate, channelLayout: channels, bitRate: id == "aac " ? bitRate : nil)) else { return nil }
        pcm = .linearPCM(sampleRate: format.sampleRate, channelLayout: channels, layout: .float32)
        self.encoder = encoder
        framesPerPacket = encoder.format.framesPerPacket
        cookie = CodecSettings.fromLibrary(encoder.format.magicCookie, format, bitRate: bitRate)
        primingFrames = encoder.primingFrames
    }
    /// Unpacks packets. Nil if nothing here knows them.
    public init?(decoding format: StreamFormat, cookie: [UInt8]) {
        _ = quiet
        guard format.channels > 0, format.sampleRate > 0, let codec = Self.codec(format.formatID) else { return nil }
        let channels = MediaCore.ChannelLayout.standard(channelCount: Int(format.channels))
        framesPerPacket = format.framesPerPacket > 0 ? Int(format.framesPerPacket) : 1024
        let coded = AudioFormat(codec: codec, sampleRate: format.sampleRate, channelLayout: channels, framesPerPacket: framesPerPacket, magicCookie: CodecSettings.forLibrary(cookie, format))
        guard let decoder = try? AudioDecoder(format: coded) else { return nil }
        self.decoder = decoder
        pcm = .linearPCM(sampleRate: format.sampleRate, channelLayout: channels, layout: .float32)
        (self.cookie, primingFrames) = (cookie, 0)
    }

    private var layout: SampleLayout? { SampleLayout(StreamFormat(pcm: 32, isFloat: true, sampleRate: pcm.sampleRate, channels: UInt32(pcm.channelCount))) }

    /// The packets that some samples made. With none, the samples that were still held are packed.
    public func encode(_ samples: [[Double]]?) -> [[UInt8]] {
        guard let encoder else { return [] }
        guard let samples, let count = samples.first?.count else { return ((try? encoder.finish()) ?? []).compactMap { $0.data?.bytes } }
        guard count > 0, let bytes = layout?.bytes(samples) else { return [] }
        let timing = SampleTiming(presentationTime: MediaTime(value: time, timescale: Int32(pcm.sampleRate)))
        time += Int64(count)
        return ((try? encoder.encode(SampleBuffer(data: BlockBuffer(bytes: bytes), format: .audio(pcm), timing: timing, flags: .sync))) ?? []).compactMap { $0.data?.bytes }
    }
    /// The samples of a packet, or with none those that were still held. A damaged packet has none.
    public func decode(_ packet: [UInt8]?) -> [[Double]] {
        var out = silence(pcm.channelCount, 0)
        guard let decoder else { return out }
        let made: [SampleBuffer]
        if let packet {
            let timing = SampleTiming(presentationTime: MediaTime(value: time, timescale: Int32(pcm.sampleRate)))
            time += Int64(framesPerPacket)
            made = (try? decoder.decode(SampleBuffer(data: BlockBuffer(bytes: packet), format: .audio(decoder.format), timing: timing, flags: .sync))) ?? []
        } else {
            made = (try? decoder.finish()) ?? []
        }
        for buffer in made {
            for (channel, samples) in (layout?.read(buffer.data?.bytes ?? []) ?? []).enumerated() where channel < out.count { out[channel] += samples }
        }
        return out
    }
}
#else
/// Without a codec library there is nothing to pack or unpack.
public final class PacketCoder {
    public static let isAvailable = false
    static let decodable: [String] = []
    public let cookie: [UInt8] = [], primingFrames = 0
    public init?(encoding format: StreamFormat, bitRate: Int) { return nil }
    public init?(decoding format: StreamFormat, cookie: [UInt8]) { return nil }
    public func encode(_ samples: [[Double]]?) -> [[UInt8]] { [] }
    public func decode(_ packet: [UInt8]?) -> [[Double]] { [] }
}
#endif
