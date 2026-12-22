// Coded audio, over the codec library. Its types stay inside this module, so what uses it needs none of the library's.
#if canImport(MediaFiles) && (os(macOS) || os(Linux))
internal import AudioCodec
internal import MediaCore
internal import MediaFiles
internal import MediaLog

private let formatIDs: [(CodecType, UInt32)] = [
    (.aac, fourCharacters("aac ")), (.alac, fourCharacters("alac")), (.mp3, fourCharacters(".mp3")), (.mp2, fourCharacters(".mp2")),
    (.flac, fourCharacters("flac")), (.opus, fourCharacters("opus")), (.ac3, fourCharacters("ac-3")), (.eac3, fourCharacters("ec-3")),
    (.linearPCM, StreamFormat.linearPCM),
]

/// Keeps the codec library from writing to the standard error of the program, once: what goes wrong is told as errors. The level is the
/// whole program's, so one that it has chosen itself stays.
private let quiet: Void = {
    if MediaLog.level == .info { MediaLog.level = .fatal }
}()

func openCoded(_ path: String) -> (any CodedReader)? {
    _ = quiet
    return try? CodedFile(path)
}

func createCoded(_ path: String, kind: SoundFileKind, format: StreamFormat, bitRate: Int?) -> (any CodedWriter)? {
    guard kind == .mpeg4 || kind == .caf else { return nil }
    _ = quiet
    return try? NewCodedFile(path, kind: kind, format: format, bitRate: bitRate)
}

private final class CodedFile: CodedReader {
    let format: StreamFormat, cookie: [UInt8], frames: Int
    private let reader: MediaReader, decoder: AudioDecoder, track: Int
    /// Where the next samples are to start, until some of them came.
    private var target: Int? = 0
    private var isEnded = false

    init(_ path: String) throws {
        reader = try MediaReader(url: path)
        guard let found = reader.tracks.first(where: { if case .audio = $0.format { true } else { false } }), case .audio(let audio) = found.format, audio.channelCount > 0 else {
            throw SoundFileError.unknownKind
        }
        track = found.id
        try reader.select(tracks: [track])
        decoder = try AudioDecoder(format: audio)
        cookie = audio.magicCookie
        let length = found.duration.isNumeric ? found.duration : reader.duration
        frames = length.isNumeric ? Int((length.seconds * audio.sampleRate).rounded()) : 0
        if let pcm = audio.pcm {
            format = StreamFormat(pcm: UInt32(pcm.bitsPerSample), isFloat: pcm.sampleType == .float, isBigEndian: pcm.isBigEndian, isInterleaved: true, sampleRate: audio.sampleRate, channels: UInt32(audio.channelCount))
        } else {
            format = StreamFormat(
                sampleRate: audio.sampleRate, formatID: formatIDs.first { $0.0 == audio.codec }?.1 ?? audio.codec.rawValue.rawValue, flags: 0,
                bytesPerPacket: 0, framesPerPacket: UInt32(clamping: audio.framesPerPacket), bytesPerFrame: 0, channels: UInt32(audio.channelCount), bits: 0)
        }
    }

    func seek(_ frame: Int) throws {
        // Coded audio builds on what came before it, so the reading starts a little earlier.
        try reader.seek(to: MediaTime(seconds: max(0, Double(frame) / format.sampleRate - 0.1), timescale: 90_000))
        decoder.reset()
        (target, isEnded) = (frame, false)
    }

    func next() throws -> [[Double]] {
        while !isEnded {
            var made: [SampleBuffer] = []
            if let (_, sample) = try reader.nextSample() {
                // One damaged packet is left out; the rest go on.
                made = (try? decoder.decode(sample)) ?? []
            } else {
                isEnded = true
                made = (try? decoder.finish()) ?? []
            }
            var out = [[Double]](repeating: [], count: Int(format.channels))
            for buffer in made {
                guard let data = buffer.data else { continue }
                let channels = out.count, count = data.count / 4 / channels
                var skipped = 0
                if let target {
                    let time = buffer.presentationTime
                    skipped = max(0, time.isNumeric ? target - Int((time.seconds * format.sampleRate).rounded()) : 0)
                    if skipped >= count { continue }
                    self.target = nil
                }
                data.withUnsafeBytes { bytes in
                    for channel in 0..<channels {
                        out[channel] += (skipped..<count).map { Double(bytes.loadUnaligned(fromByteOffset: ($0 * channels + channel) * 4, as: Float.self)) }
                    }
                }
            }
            if !out[0].isEmpty { return out }
        }
        return [[Double]](repeating: [], count: Int(format.channels))
    }
}

private final class NewCodedFile: CodedWriter {
    private let writer: MediaWriter, encoder: AudioEncoder?, track: Int, pcm: AudioFormat
    private var frames: Int64 = 0
    let cookie: [UInt8]

    init(_ path: String, kind: SoundFileKind, format: StreamFormat, bitRate: Int?) throws {
        guard let codec = formatIDs.first(where: { $0.1 == format.formatID })?.0, [.aac, .alac, .linearPCM].contains(codec) else { throw SoundFileError.unsupportedFormat }
        let channels = ChannelLayout.standard(channelCount: Int(format.channels)), rate = Int32(format.sampleRate)
        writer = try MediaWriter(url: path, container: kind == .caf ? "caf" : codec == .linearPCM ? "mov" : "ipod")
        if codec == .linearPCM {
            let isFloat = format.flags & StreamFormat.isFloat != 0
            pcm = .linearPCM(sampleRate: format.sampleRate, channelLayout: channels, layout: PCMLayout(sampleType: isFloat ? .float : .signedInteger, bitsPerSample: Int(format.bits)))
            (encoder, cookie) = (nil, [])
            track = try writer.addTrack(.audio(pcm), timescale: rate, isDefault: true)
        } else {
            pcm = .linearPCM(sampleRate: format.sampleRate, channelLayout: channels, layout: .float32)
            let encoder = try AudioEncoder(settings: .init(codec: codec, sampleRate: format.sampleRate, channelLayout: channels, bitRate: bitRate))
            (self.encoder, cookie) = (encoder, encoder.format.magicCookie)
            track = try writer.addTrack(.audio(encoder.format), timescale: rate, isDefault: true)
        }
    }

    func write(_ samples: Planes) throws {
        guard let layout = pcm.pcm else { return }
        let format = StreamFormat(
            pcm: UInt32(layout.bitsPerSample), isFloat: layout.sampleType == .float, isSigned: true, isInterleaved: true, sampleRate: pcm.sampleRate, channels: UInt32(samples.count))
        guard let bytes = SampleLayout(format)?.bytes(samples.precise) else { throw SoundFileError.unsupportedFormat }
        let count = samples[0].count, scale = Int32(pcm.sampleRate)
        let timing = SampleTiming(presentationTime: MediaTime(value: frames, timescale: scale), duration: MediaTime(value: Int64(count), timescale: scale))
        frames += Int64(count)
        let buffer = SampleBuffer(data: BlockBuffer(bytes: bytes), format: .audio(pcm), timing: timing, flags: .sync)
        for packet in try encoder?.encode(buffer) ?? [buffer] { try writer.write(packet, to: track) }
    }
    func finish() throws {
        for packet in try encoder?.finish() ?? [] { try writer.write(packet, to: track) }
        try writer.finish()
    }
}

/// Audio in the packets of a codec, from linear PCM or to it.
public final class PacketCoder {
    private var encoder: AudioEncoder?, decoder: AudioDecoder?
    private let pcm: AudioFormat
    private var time: Int64 = 0
    public let cookie: [UInt8], primingFrames: Int, framesPerPacket: Int

    /// Nil if neither the one nor the other is linear PCM, or nothing here knows the codec.
    public init?(from input: StreamFormat, to output: StreamFormat, cookie given: [UInt8] = [], bitRate: Int? = nil) {
        _ = quiet
        let coded = input.isPCM ? output : input
        guard input.isPCM != output.isPCM, coded.channels > 0, coded.sampleRate > 0, let codec = formatIDs.first(where: { $0.1 == coded.formatID })?.0 else { return nil }
        let channels = ChannelLayout.standard(channelCount: Int(coded.channels))
        pcm = .linearPCM(sampleRate: coded.sampleRate, channelLayout: channels, layout: .float32)
        if input.isPCM {
            guard codec == .aac || codec == .alac, let encoder = try? AudioEncoder(settings: .init(codec: codec, sampleRate: coded.sampleRate, channelLayout: channels, bitRate: bitRate)) else { return nil }
            self.encoder = encoder
            (cookie, primingFrames, framesPerPacket) = (encoder.format.magicCookie, encoder.primingFrames, encoder.format.framesPerPacket)
        } else {
            framesPerPacket = coded.framesPerPacket > 0 ? Int(coded.framesPerPacket) : 1024
            let format = AudioFormat(codec: codec, sampleRate: coded.sampleRate, channelLayout: channels, framesPerPacket: framesPerPacket, magicCookie: given)
            guard let decoder = try? AudioDecoder(format: format) else { return nil }
            self.decoder = decoder
            (cookie, primingFrames) = (given, 0)
        }
    }

    /// The packets that some samples made. With none, the samples that were still held are packed.
    public func encode(_ samples: Planes?) throws -> [[UInt8]] {
        guard let encoder else { return [] }
        guard let samples, let count = samples.first?.count else { return try encoder.finish().compactMap { $0.data?.bytes } }
        let layout = SampleLayout(StreamFormat(.float32, sampleRate: pcm.sampleRate, channels: UInt32(samples.count), isInterleaved: true))
        guard let bytes = layout?.bytes(samples.precise) else { return [] }
        let timing = SampleTiming(presentationTime: MediaTime(value: time, timescale: Int32(pcm.sampleRate)))
        time += Int64(count)
        return try encoder.encode(SampleBuffer(data: BlockBuffer(bytes: bytes), format: .audio(pcm), timing: timing, flags: .sync)).compactMap { $0.data?.bytes }
    }
    /// The samples of a packet, or with none those that were still held.
    public func decode(_ packet: [UInt8]?) throws -> Planes {
        guard let decoder else { return [] }
        let made: [SampleBuffer]
        if let packet {
            let timing = SampleTiming(presentationTime: MediaTime(value: time, timescale: Int32(pcm.sampleRate)))
            time += Int64(framesPerPacket)
            made = try decoder.decode(SampleBuffer(data: BlockBuffer(bytes: packet), format: .audio(decoder.format), timing: timing, flags: .sync))
        } else {
            made = try decoder.finish()
        }
        var out = Planes(repeating: [], count: pcm.channelCount)
        let layout = SampleLayout(StreamFormat(.float32, sampleRate: pcm.sampleRate, channels: UInt32(out.count), isInterleaved: true))
        for buffer in made {
            for (channel, samples) in (layout?.read(buffer.data?.bytes ?? []) ?? []).planes.enumerated() { out[channel] += samples }
        }
        return out
    }
}
#else
func openCoded(_ path: String) -> (any CodedReader)? { nil }
func createCoded(_ path: String, kind: SoundFileKind, format: StreamFormat, bitRate: Int?) -> (any CodedWriter)? { nil }

/// Without a codec library there is nothing to pack or unpack.
public final class PacketCoder {
    public let cookie: [UInt8] = [], primingFrames = 0, framesPerPacket = 0
    public init?(from input: StreamFormat, to output: StreamFormat, cookie: [UInt8] = [], bitRate: Int? = nil) { return nil }
    public func encode(_ samples: Planes?) throws -> [[UInt8]] { [] }
    public func decode(_ packet: [UInt8]?) throws -> Planes { [] }
}
#endif
