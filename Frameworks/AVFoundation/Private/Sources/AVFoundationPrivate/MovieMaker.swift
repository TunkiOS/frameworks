import AudioCodec
import MediaCore
import MediaFiles
import PixelBuffers
import VideoCodec

/// What goes into a track of a file that is being written.
public struct TrackPlan: Sendable {
    public enum Encoding: Sendable {
        /// The samples come as the file is to have them. What they are is known with the first one.
        case asGiven
        case pictures(codec: CodecType, width: Int, height: Int, bitRate: Int?, keyframeInterval: Int?, frameRate: Double?, profile: String?)
        case sound(codec: CodecType, rate: Double, channels: Int, bitRate: Int?, layout: PCMLayout)
    }
    public var encoding: Encoding
    public var language: String?
    public var matrix: DisplayMatrix?
    public var volume: Double?
    public var isEnabled = true
    /// Zero lets the first sample decide.
    public var timescale: Int32 = 0
    public var metadata: [MetadataEntry] = []
    public init(_ encoding: Encoding) { self.encoding = encoding }
}

/// Writes a file from samples that come in any order of tracks. The file is begun when every track has shown what it holds.
public final class MovieMaker {
    /// How many samples a track may be ahead of one that hasn't begun.
    private static let limit = 128

    private final class Track {
        let plan: TrackPlan
        var number: Int?, format: FormatDescription?, scale: Int32 = 0
        var pictures: VideoEncoder?, converter: PixelConverter?, sound: AudioEncoder?
        /// Samples that wait for the file to begin.
        var waiting: [SampleBuffer] = []
        var isFinished = false
        /// The frames of sound that were given, as sound without gaps is timed by its number.
        var origin: MediaTime?, frames: Int64 = 0
        init(_ plan: TrackPlan) { self.plan = plan }
    }
    private let writer: MediaWriter
    private var tracks: [Track] = []
    private var hasBegun = false
    private var start = MediaTime.zero, end = MediaTime.positiveInfinity
    /// Whether anything was written.
    public private(set) var isEmpty = true

    public init(path: String, container: String, metadata: [MetadataEntry]) throws {
        quietCodecs()
        writer = try MediaWriter(url: path, container: container)
        try writer.setTags(metadata.compactMap(\.tag).filter { if case .data = $0.value { false } else { true } })
        let pictures = metadata.filter { $0.name.common == "artwork" }.compactMap { entry -> MediaArtwork? in
            guard case .data(let bytes) = entry.value else { return nil }
            let kind = bytes.starts(with: [0xFF, 0xD8]) ? "image/jpeg" : bytes.starts(with: [0x89, 0x50]) ? "image/png" : nil
            return kind.map { MediaArtwork(data: BlockBuffer(bytes: bytes), mimeType: $0) }
        }
        if !pictures.isEmpty { try? writer.setArtwork(pictures) }
    }

    public func add(_ plan: TrackPlan) -> Int {
        tracks.append(Track(plan))
        return tracks.count - 1
    }
    /// The time of the samples that the file starts with. What is earlier is left out.
    public func begin(at time: MediaTime) { start = time }
    /// The time of the samples that the file ends at.
    public func end(at time: MediaTime) { end = time }

    /// Whether a track may be given more without the file having to keep much for a track that is behind.
    public func isReady(_ index: Int) -> Bool { !tracks[index].isFinished && tracks[index].waiting.count < MovieMaker.limit }

    /// Gives a picture to be encoded.
    public func append(picture: PixelBuffer, at time: MediaTime, to index: Int) throws {
        let track = tracks[index]
        guard case .pictures(let codec, let width, let height, let bitRate, let interval, let frameRate, let profile) = track.plan.encoding else {
            throw MediaFilesError.unsupportedFormat("pictures")
        }
        guard time >= start, time < end else { return }
        if track.pictures == nil {
            track.scale = track.plan.timescale > 0 ? track.plan.timescale : MovieMaker.scale(for: time.timescale)
            let pixels = VideoEncoder.pixelFormat(for: codec, nearest: picture.format) ?? .i420
            let encoder = try VideoEncoder(settings: .init(codec: codec, width: width, height: height, pixelFormat: pixels, timescale: track.scale,
                                                           bitRate: bitRate, keyframeInterval: interval, profile: profile, frameRate: frameRate ?? 30))
            track.converter = try PixelConverter(to: pixels, width: width, height: height)
            track.pictures = encoder
            track.format = .video(encoder.format)
        }
        guard let encoder = track.pictures, let converter = track.converter else { return }
        // Coded pictures don't use the ends of a number's range, whatever the picture they are made from did.
        var color = picture.color
        color.range = .video
        if color.matrix == .identity || color.matrix == .unspecified { color.matrix = .bt709 }
        let ready = try PixelBuffer(width: encoder.settings.width, height: encoder.settings.height, format: encoder.settings.pixelFormat, color: color)
        try converter.convert(picture, into: ready)
        let encoded = try encoder.encode(ready, presentationTime: (time - start).converted(to: track.scale))
        try give(encoded, to: track)
    }
    /// The scale of a track: 600 where that says the times exactly, as rates of pictures commonly do.
    static func scale(for scale: Int32) -> Int32 { scale > 0 && 600 % scale == 0 ? 600 : max(scale, 1) }

    /// Gives sound to be encoded: samples at the rate and with the channels of its format.
    public func append(sound samples: [Float], rate: Double, channels: Int, at time: MediaTime, to index: Int) throws {
        let track = tracks[index]
        guard case .sound(let codec, let wantedRate, let wantedChannels, let bitRate, let layout) = track.plan.encoding, channels > 0 else {
            throw MediaFilesError.unsupportedFormat("sound")
        }
        // Only what is in the session.
        let count = Int64(samples.count / channels)
        let first = min(count, max(0, Int64(((start - time).seconds * rate).rounded(.up))))
        let last = end.isNumeric ? min(count, max(first, Int64(((end - time).seconds * rate).rounded()))) : count
        guard first < last else { return }
        let kept = first == 0 && last == count ? samples : Array(samples[Int(first) * channels..<Int(last) * channels])
        let scale = Int32(rate.rounded())
        if track.origin == nil {
            track.origin = max(time - start, .zero).converted(to: scale)
            if codec == .linearPCM {
                track.scale = Int32(wantedRate)
                track.format = .audio(.linearPCM(sampleRate: wantedRate, channelLayout: .standard(channelCount: wantedChannels), layout: layout))
            } else {
                let encoder = try AudioEncoder(settings: .init(codec: codec, sampleRate: wantedRate, channelLayout: .standard(channelCount: wantedChannels), bitRate: bitRate))
                track.sound = encoder
                track.format = .audio(encoder.format)
                track.scale = Int32(wantedRate)
            }
        }
        let place = track.origin! + MediaTime(value: track.frames, timescale: scale)
        track.frames += last - first
        let given = AudioFormat.linearPCM(sampleRate: rate, channelLayout: .standard(channelCount: channels), layout: .float32)
        let timing = SampleTiming(presentationTime: place, duration: MediaTime(value: 1, timescale: scale))
        let sample = SampleBuffer(content: .data(BlockBuffer(bytes: kept.withUnsafeBytes { Array($0) })), format: .audio(given), timing: timing,
                                  sampleCount: Int(last - first), sampleSizes: [channels * 4], flags: .sync)
        if let encoder = track.sound { return try give(try encoder.encode(sample), to: track) }
        try give([try plain(sample, kept, channels: channels, rate: rate, track, wantedChannels, wantedRate, layout)], to: track)
    }
    /// Sound that is kept as numbers, in the kind of number asked for.
    private func plain(_ sample: SampleBuffer, _ samples: [Float], channels: Int, rate: Double, _ track: Track, _ wantedChannels: Int, _ wantedRate: Double, _ layout: PCMLayout) throws -> SampleBuffer {
        let frames = samples.count / channels, made = rate == wantedRate ? frames : Int((Double(frames) * wantedRate / rate).rounded())
        var mixed = [Float](repeating: 0, count: made * wantedChannels)
        for frame in 0..<made {
            let from = rate == wantedRate ? frame : min(frames - 1, Int(Double(frame) * rate / wantedRate))
            for channel in 0..<wantedChannels {
                if wantedChannels == 1 {
                    mixed[frame] = (0..<channels).reduce(0) { $0 + samples[from * channels + $1] } / Float(channels)
                } else {
                    mixed[frame * wantedChannels + channel] = samples[from * channels + min(channel, channels - 1)]
                }
            }
        }
        var sample = sample
        sample.content = .data(BlockBuffer(bytes: packed(mixed, channels: wantedChannels, as: layout)))
        sample.format = track.format
        sample.timing = SampleTiming(presentationTime: sample.presentationTime.converted(to: track.scale), duration: MediaTime(value: 1, timescale: track.scale))
        (sample.sampleCount, sample.sampleSizes) = (made, [layout.bytesPerSample * wantedChannels])
        return sample
    }

    /// Gives a sample as the file is to have it.
    public func append(coded sample: SampleBuffer, to index: Int) throws {
        let track = tracks[index]
        guard sample.sampleCount > 0, sample.presentationTime.isNumeric, sample.presentationTime < end else { return }
        if track.format == nil {
            guard let format = sample.format else { throw MediaFilesError.unsupportedFormat("samples without a format") }
            track.format = format
            track.scale = track.plan.timescale > 0 ? track.plan.timescale : max(sample.presentationTime.timescale, sample.duration.isNumeric ? sample.duration.timescale : 1)
        }
        var moved = sample
        moved.timing.presentationTime = sample.presentationTime - start
        if sample.timing.decodeTime.isNumeric { moved.timing.decodeTime = sample.timing.decodeTime - start }
        try give([moved], to: track)
    }

    private func give(_ samples: [SampleBuffer], to track: Track) throws {
        track.waiting += samples
        try beginIfReady()
        guard hasBegun, let number = track.number else { return }
        for sample in track.waiting { try writer.write(sample, to: number) }
        track.waiting = []
    }
    /// Begins the file once every track has something, or never will.
    private func beginIfReady() throws {
        guard !hasBegun, tracks.allSatisfy({ $0.format != nil || $0.isFinished }), tracks.contains(where: { $0.format != nil }) else { return }
        for track in tracks {
            guard let format = track.format else { continue }
            track.number = try writer.addTrack(format, timescale: track.scale, options: .init(
                language: track.plan.language, disposition: track.plan.isEnabled ? .default : [], tags: track.plan.metadata.compactMap(\.tag),
                displayMatrix: track.plan.matrix, volume: track.plan.volume))
        }
        (hasBegun, isEmpty) = (true, false)
        for track in tracks {
            guard let number = track.number else { continue }
            for sample in track.waiting { try writer.write(sample, to: number) }
            track.waiting = []
        }
    }

    /// Says that a track gets no more.
    public func finish(_ index: Int) throws {
        let track = tracks[index]
        guard !track.isFinished else { return }
        track.isFinished = true
        var last: [SampleBuffer] = []
        if let encoder = track.pictures { last = try encoder.finish() } else if let encoder = track.sound { last = try encoder.finish() }
        try give(last, to: track)
    }
    /// Completes the file. A file that nothing was given for isn't made.
    public func finish() throws {
        for index in tracks.indices { try finish(index) }
        if hasBegun { try writer.finish() }
    }
}
