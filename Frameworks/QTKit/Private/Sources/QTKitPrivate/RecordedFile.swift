import AudioCodec
import Foundation
import MediaCore
import MediaFiles
import PixelBuffers
import VideoCodec

/// How a stream is recorded: as it is, or compressed, and how large its pictures may be.
public struct RecordingOptions: Sendable, Equatable {
    public var preset: MovieCompressionPreset?
    /// The largest picture, or zero for any size.
    public var maximumSize = MovieSize.zero

    public init(preset: MovieCompressionPreset? = nil, maximumSize: MovieSize = .zero) {
        (self.preset, self.maximumSize) = (preset, maximumSize)
    }

    /// The size pictures are recorded at: theirs, or the largest in their shape that is
    /// allowed. Both sides are even, as codecs need.
    func size(for width: Int, _ height: Int) -> (width: Int, height: Int) {
        var scale = 1.0
        if maximumSize.width > 0 { scale = min(scale, maximumSize.width / Double(width)) }
        if maximumSize.height > 0 { scale = min(scale, maximumSize.height / Double(height)) }
        if let preset, let most = preset.width, let tall = preset.height {
            scale = min(scale, Double(most) / Double(width), Double(tall) / Double(height))
        }
        func even(_ length: Int) -> Int { max(Int((Double(length) * scale / 2).rounded(.down)) * 2, 2) }
        return (even(width), even(height))
    }
}

/// A QuickTime file that is written while it is captured.
///
/// The engine's encoders and writer do it, as for exports. AV Foundation's movie output records
/// only from its own devices, so nothing could be tested without a camera, and its asset writer
/// would need pausing, cutting and switching written around it just the same.
final class RecordedFile {
    private let writer: MediaWriter
    private var pictures: [ObjectIdentifier: RecordedPictures] = [:]
    private var sounds: [ObjectIdentifier: RecordedSound] = [:]
    /// The bytes of media in it so far.
    private(set) var size: UInt64 = 0

    /// Makes the file, in place of any there, with a track for each stream.
    init(_ url: URL, streams: [(key: ObjectIdentifier, format: CaptureFormat, color: ColorInfo, options: RecordingOptions)]) throws {
        // Whoever has the old one open keeps it.
        unlink(url.path)
        // The writer makes it only with the first packet, which is late to find that it can't.
        let made = open(url.path, O_WRONLY | O_CREAT, 0o666)
        guard made >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        close(made)
        writer = try MediaWriter(url: url.path, container: "mov")
        try writer.setCreationTime(MediaTime(value: Int64(Date().timeIntervalSince1970), timescale: 1))
        for (key, format, color, options) in streams {
            switch format {
            case .pictures(let width, let height, _): pictures[key] = try RecordedPictures(writer, width: width, height: height, color, options)
            case .sound(let rate, let channels): sounds[key] = try RecordedSound(writer, rate: rate, channels: channels, options.preset)
            }
        }
    }

    func add(_ picture: CapturePicture, from key: ObjectIdentifier, at time: MediaTime) throws {
        size += UInt64(try pictures[key]?.add(picture, at: time) ?? 0)
    }

    func add(_ sound: CaptureSound, from key: ObjectIdentifier, at time: MediaTime) throws {
        size += UInt64(try sounds[key]?.add(sound, at: time) ?? 0)
    }

    /// Ends every track at a time, and completes the file.
    func finish(at end: MediaTime) throws {
        for track in pictures.values { size += UInt64(try track.finish(at: end)) }
        for track in sounds.values { size += UInt64(try track.finish(at: end)) }
        try writer.finish()
    }
}

/// A track of pictures, each of which lasts until the next.
private final class RecordedPictures {
    /// Whole for the usual rates of pictures.
    private static let scale: Int32 = 90000

    private let writer: MediaWriter
    private let track: Int
    private let encoder: VideoEncoder
    private let converter: PixelConverter
    private var plain: PixelConverter?
    private var last: (picture: CapturePicture, start: Int64)?
    /// When each picture given to the encoder shows, and for how long.
    private var shown: [(start: Int64, length: Int64)] = []

    init(_ writer: MediaWriter, width: Int, height: Int, _ color: ColorInfo, _ options: RecordingOptions) throws {
        self.writer = writer
        let size = options.size(for: width, height), rate = 30
        // The engine leaves the matrix of YUV as it is, and gives what was RGB that of BT.601.
        var kept = ColorInfo.encodedRGB
        if ![.identity, .unspecified].contains(color.matrix) { (kept, kept.range) = (color, .video) }
        // Devices give uncompressed pictures, which the engine doesn't write, so they are kept as
        // they are as nearly as it can: every picture whole, with ten bits and half the colors.
        var attempts: [(codec: CodecType, pixels: PixelFormat?, color: ColorInfo, bits: Int?)] = [(.proRes422, PixelFormat(ffmpegName: "yuv422p10le"), kept, nil)]
        let area = size.width * size.height
        switch options.preset?.codec {
        case "H.264": attempts = [(.h264, .i420, kept, max(area * 6, 64000)), (.mpeg4Video, .i420, kept, max(area * 9, 64000))]
        case "JPEG":
            attempts = [(.jpeg, .i420, ColorInfo(primaries: .bt709, transferFunction: .sRGB, matrix: .smpte170M, range: .full, chromaLocation: .center), area * rate * 2)]
            // JPEG has BT.601's matrix only, so others go through RGB.
            if kept.matrix != .smpte170M { plain = try PixelConverter(to: .bgra8) }
        case "Animation": attempts = [("rle ", PixelFormat(ffmpegName: "argb"), .sRGB, nil)]
        default: break
        }
        // Not every build of the engine's libraries has an encoder for H.264.
        var made: VideoEncoder?
        for (codec, pixels, color, bits) in attempts where made == nil {
            guard let pixels else { continue }
            made = try? VideoEncoder(settings: .init(
                codec: codec, width: size.width, height: size.height, pixelFormat: pixels, timescale: Int32(rate), color: color, bitRate: bits))
        }
        guard let made else { throw CaptureError(.unknown, cause: MovieError.noCodec) }
        encoder = made
        converter = try PixelConverter(to: made.settings.pixelFormat, width: size.width, height: size.height)
        track = try writer.addTrack(.video(made.format), timescale: Self.scale, options: .init(disposition: .default))
    }

    func add(_ picture: CapturePicture, at time: MediaTime) throws -> Int {
        // The first shows from the start, if sound came before it.
        let start = last == nil ? 0 : time.converted(to: Self.scale).value
        guard last.map({ start > $0.start }) ?? true else { return 0 }
        defer { last = (picture, start) }
        return try encode(until: start)
    }

    func finish(at end: MediaTime) throws -> Int {
        let size = try encode(until: end.converted(to: Self.scale).value)
        return size + (shown.isEmpty ? 0 : try write(encoder.finish()))
    }

    /// Encodes the last picture, now that it is known how long it shows.
    private func encode(until end: Int64) throws -> Int {
        guard let last, end > last.start else { return 0 }
        shown.append((last.start, end - last.start))
        let pixels = PixelBuffer(width: encoder.settings.width, height: encoder.settings.height, format: converter.format, color: encoder.settings.color)
        let picture = try last.picture.buffer()
        try converter.convert(plain?.convert(picture) ?? picture, into: pixels)
        return try write(encoder.encode(pixels, presentationTime: MediaTime(value: Int64(shown.count - 1), timescale: encoder.settings.timescale)))
    }

    private func write(_ samples: [SampleBuffer]) throws -> Int {
        var size = 0
        for var sample in samples {
            // Not reordered, so each is decoded when it shows.
            let (start, length) = shown[Int(sample.presentationTime.value)]
            let time = MediaTime(value: start, timescale: Self.scale)
            sample.timing = SampleTiming(presentationTime: time, decodeTime: time, duration: MediaTime(value: length, timescale: Self.scale))
            try writer.write(sample, to: track)
            size += sample.data?.count ?? 0
        }
        return size
    }
}

/// A track of sound without gaps: where there was none, it is silent.
private final class RecordedSound {
    private let writer: MediaWriter
    private let track: Int
    private let format: AudioFormat
    /// Nil for sound that is written as it is.
    private let encoder: AudioEncoder?
    private let rate: Int, channels: Int
    /// How many frames there are so far.
    private var frames: Int64 = 0
    private var end = MediaTime.positiveInfinity

    init(_ writer: MediaWriter, rate: Int, channels: Int, _ preset: MovieCompressionPreset?) throws {
        (self.writer, self.rate, self.channels) = (writer, rate, channels)
        let layout = ChannelLayout.standard(channelCount: channels)
        format = .linearPCM(sampleRate: Double(rate), channelLayout: layout, layout: .float32)
        encoder = try preset.map { preset in
            let codec: CodecType = preset.bitRatePerChannel == nil ? .alac : .aac
            // AAC has no more than six bits a sample.
            let bits = preset.bitRatePerChannel.map { min($0, rate * 6) * channels }
            return try AudioEncoder(settings: .init(codec: codec, sampleRate: Double(rate), channelLayout: layout, bitRate: bits))
        }
        track = try writer.addTrack(.audio(encoder?.format ?? format), timescale: Int32(rate), options: .init(disposition: .default))
    }

    func add(_ sound: CaptureSound, at time: MediaTime) throws -> Int {
        guard sound.rate == rate, sound.channels == channels else { return 0 }
        let start = time.converted(to: Int32(rate)).value, gap = start - frames
        // Clocks aren't exact, so what is nearly in place just follows on.
        let slack = Int64(CaptureMixer.tolerance * Double(rate))
        if gap > slack || frames == 0 && gap > 0 {
            var size = 0
            for start in stride(from: 0, to: gap, by: 65536) { size += try write(silence: Int(min(gap - start, 65536))) }
            return size + (try write(sound))
        }
        if gap < -slack {
            guard Int64(sound.frames) > -gap else { return 0 }
            return try write(sound.part(Int(-gap)..<sound.frames))
        }
        return try write(sound)
    }

    private func write(silence count: Int) throws -> Int {
        try write(CaptureSound(rate: rate, channels: channels, samples: Array(repeating: 0, count: count * channels)))
    }

    private func write(_ sound: CaptureSound) throws -> Int {
        guard sound.frames > 0 else { return 0 }
        let bytes = BlockBuffer(count: sound.samples.count * 4) { target in sound.samples.withUnsafeBytes { target.copyMemory(from: $0) } }
        let timing = SampleTiming(presentationTime: MediaTime(value: frames, timescale: Int32(rate)), duration: sound.duration)
        frames += Int64(sound.frames)
        let sample = SampleBuffer(content: .data(bytes), format: .audio(format), timing: timing, sampleCount: sound.frames, flags: .sync)
        return try write(encoder?.encode(sample) ?? [sample])
    }

    func finish(at end: MediaTime) throws -> Int {
        self.end = end
        return frames == 0 ? 0 : try write(encoder?.finish() ?? [])
    }

    /// Packets, without the silence that fills the last after the sound's end.
    private func write(_ packets: [SampleBuffer]) throws -> Int {
        var size = 0
        let length = MediaTime(value: frames, timescale: Int32(rate))
        for var packet in packets where end.isInfinite || packet.presentationTime < length {
            if !end.isInfinite, packet.duration.isNumeric, packet.presentationTime + packet.duration > length {
                packet.timing.duration = length - packet.presentationTime
            }
            try writer.write(packet, to: track)
            size += packet.data?.count ?? 0
        }
        return size
    }
}
