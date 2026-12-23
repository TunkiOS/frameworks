import MediaCore
import MediaFiles
import MediaPlayback
import PixelBuffers

/// The kinds of files that can be written, by their type identifiers.
public enum FileKind {
    /// What the muxer calls the container.
    public static func container(_ type: String) -> String? { containers[type] }
    private static let containers = [
        "com.apple.quicktime-movie": "mov", "com.apple.quicktime-audio": "mov", "public.mpeg-4": "mp4", "com.apple.m4v-video": "ipod",
        "com.apple.m4a-audio": "ipod", "public.3gpp": "3gp", "public.3gpp2": "3g2", "com.microsoft.waveform-audio": "wav",
        "public.aiff-audio": "aiff", "public.aifc-audio": "aiff", "com.apple.coreaudio-format": "caf", "org.3gpp.adaptive-multi-rate-audio": "amr",
    ]
    public static let all = containers.keys.sorted()
    /// Whether only sound goes into it.
    public static func isSound(_ type: String) -> Bool {
        ["com.microsoft.waveform-audio", "public.aiff-audio", "public.aifc-audio", "com.apple.coreaudio-format", "org.3gpp.adaptive-multi-rate-audio"].contains(type)
    }

    /// Whether files of a type can be played, as servers name the types, with the codecs after them: `video/mp4; codecs="avc1.42E01E"`.
    public static func canPlay(_ mime: String) -> Bool {
        let parts = mime.split(separator: ";").map { $0.drop { $0 == " " } }
        guard let type = parts.first?.lowercased().filter({ $0 != " " }), playable.contains(type) else { return false }
        for part in parts.dropFirst() where part.lowercased().hasPrefix("codecs") {
            guard let equals = part.firstIndex(of: "=") else { return false }
            let codecs = part[part.index(after: equals)...].filter { !"\"' ".contains($0) }.split(separator: ",")
            guard codecs.allSatisfy({ codec in codings.contains { codec.lowercased().hasPrefix($0) } }) else { return false }
        }
        return true
    }
    private static let codings = ["avc1", "avc3", "hvc1", "hev1", "mp4a", "mp4v", "ac-3", "ec-3", "alac", "flac", "opus", "ap4", "apc", "jpeg", "mp3", "s263", "samr"]
    /// The types that can be played, as servers name them.
    public static let playable: [String] = [
        "application/mp4", "application/vnd.apple.mpegurl", "application/x-mpegurl", "audio/3gpp", "audio/3gpp2", "audio/aac", "audio/aacp",
        "audio/ac3", "audio/aiff", "audio/amr", "audio/basic", "audio/eac3", "audio/flac", "audio/m4a", "audio/mp3", "audio/mp4", "audio/mpeg",
        "audio/mpeg3", "audio/mpegurl", "audio/mpg", "audio/vnd.wave", "audio/wav", "audio/wave", "audio/x-aac", "audio/x-aiff", "audio/x-caf",
        "audio/x-flac", "audio/x-m4a", "audio/x-mp3", "audio/x-mpeg", "audio/x-mpegurl", "audio/x-mpg", "audio/x-wav", "video/3gp",
        "video/3gpp", "video/3gpp2", "video/avi", "video/mp2t", "video/mp4", "video/mpeg", "video/mpeg2", "video/quicktime", "video/x-m4v",
        "video/x-mp4", "video/x-mpeg", "video/x-mpg",
    ]
    /// The types of files that can be opened, by their identifiers.
    public static let readable: [String] = [
        "com.apple.quicktime-movie", "com.apple.quicktime-audio", "public.mpeg-4", "com.apple.m4v-video", "com.apple.m4a-audio", "public.mpeg-4-audio",
        "public.3gpp", "public.3gpp2", "public.mpeg", "public.mpeg-2-video", "public.mpeg-2-transport-stream", "public.avi", "public.mp3",
        "public.aac-audio", "public.ac3-audio", "public.enhanced-ac3-audio", "org.xiph.flac", "com.microsoft.waveform-audio", "public.aiff-audio",
        "public.aifc-audio", "com.apple.coreaudio-format", "public.au-audio", "org.3gpp.adaptive-multi-rate-audio", "public.m3u-playlist",
    ]
}

/// What a named way of exporting makes of a movie.
public struct ExportPlan: Equatable, Sendable {
    public enum Pictures: Equatable, Sendable { case none, asTheyAre, coded(CodecType, width: Int?, height: Int?, bitRate: Int?) }
    public enum Sound: Equatable, Sendable { case asItIs, coded(CodecType, bitRate: Int?) }
    public let pictures: Pictures
    public let sound: Sound
    /// The types of files it can be.
    public let types: [String]
    /// Whether it only works for pictures with alpha.
    public let needsAlpha: Bool

    private static let movies = ["com.apple.quicktime-movie", "public.mpeg-4", "com.apple.m4v-video"]
    private static let prefix = "AVAssetExportPreset"
    private static func size(_ name: Substring) -> (Int, Int)? {
        let sides = name.split(separator: "x").compactMap { Int($0) }
        return sides.count == 2 ? (sides[0], sides[1]) : nil
    }

    /// Nil for a name that isn't one.
    public init?(preset: String) {
        guard ExportPlan.names.contains(preset) else { return nil }
        var name = preset.dropFirst(ExportPlan.prefix.count)
        needsAlpha = name.hasSuffix("WithAlpha")
        if needsAlpha { name = name.dropLast(9) }
        sound = name == "Passthrough" ? .asItIs : name.hasSuffix("LPCM") ? .coded(.linearPCM, bitRate: nil) : .coded(.aac, bitRate: name == "LowQuality" ? 64_000 : nil)
        switch name {
        case "Passthrough":
            pictures = .asTheyAre
            types = FileKind.all.sorted { ExportPlan.order($0) < ExportPlan.order($1) }
            return
        case "AppleM4A":
            pictures = .none
            types = ["com.apple.m4a-audio", "com.apple.quicktime-audio"]
            return
        case "AppleProRes422LPCM": pictures = .coded(.proRes422, width: nil, height: nil, bitRate: nil)
        case "AppleProRes4444LPCM": pictures = .coded(.proRes4444, width: nil, height: nil, bitRate: nil)
        case "LowQuality": pictures = .coded(.h264, width: 224, height: 126, bitRate: 128_000)
        case "MediumQuality": pictures = .coded(.h264, width: 568, height: 320, bitRate: 700_000)
        case "HighestQuality": pictures = .coded(.h264, width: nil, height: nil, bitRate: nil)
        case "HEVCHighestQuality": pictures = .coded(.hevc, width: nil, height: nil, bitRate: nil)
        case "AppleM4VCellular": pictures = .coded(.h264, width: 176, height: 144, bitRate: 80_000)
        case "AppleM4ViPod", "AppleM4VWiFi", "AppleM4V480pSD": pictures = .coded(.h264, width: 640, height: 480, bitRate: 1_500_000)
        case "AppleM4VAppleTV": pictures = .coded(.h264, width: 960, height: 540, bitRate: 3_000_000)
        case "AppleM4V720pHD": pictures = .coded(.h264, width: 1280, height: 720, bitRate: 5_000_000)
        case "AppleM4V1080pHD": pictures = .coded(.h264, width: 1920, height: 1080, bitRate: 10_000_000)
        default:
            let isNewer = name.hasPrefix("HEVC")
            guard let size = ExportPlan.size(isNewer ? name.dropFirst(4) : name) else { return nil }
            pictures = .coded(isNewer ? .hevc : .h264, width: size.0, height: size.1, bitRate: nil)
        }
        types = name.hasPrefix("AppleProRes") ? [ExportPlan.movies[0]] : name.hasPrefix("AppleM4V") ? [ExportPlan.movies[2]] : ExportPlan.movies
    }
    private static func order(_ type: String) -> Int {
        ["com.apple.quicktime-movie", "com.apple.quicktime-audio", "com.apple.m4a-audio", "public.mpeg-4", "com.apple.m4v-video", "public.3gpp", "public.3gpp2",
         "org.3gpp.adaptive-multi-rate-audio", "com.microsoft.waveform-audio", "public.aiff-audio", "public.aifc-audio", "com.apple.coreaudio-format"].firstIndex(of: type) ?? 99
    }

    /// The names, in the order they are listed.
    public static let names = [
        "640x480", "960x540", "1280x720", "1920x1080", "3840x2160", "AppleM4A", "AppleM4V480pSD", "AppleM4V720pHD", "AppleM4V1080pHD",
        "AppleM4VAppleTV", "AppleM4VCellular", "AppleM4VWiFi", "AppleM4ViPod", "AppleProRes422LPCM", "AppleProRes4444LPCM", "HEVC1920x1080",
        "HEVC1920x1080WithAlpha", "HEVC3840x2160", "HEVC3840x2160WithAlpha", "HEVC4320x2160", "HEVC7680x4320", "HEVCHighestQuality",
        "HEVCHighestQualityWithAlpha", "HighestQuality", "LowQuality", "MediumQuality", "Passthrough",
    ].map { prefix + $0 }

    /// The size pictures get: what fits into the plan's, never larger than they are, in even numbers, as the codecs want.
    public func size(width: Int, height: Int) -> (width: Int, height: Int) {
        guard case .coded(_, let most?, let least?, _) = pictures else { return (width & ~1, height & ~1) }
        // A picture that stands upright gets the plan's sides the other way round.
        let isUpright = height > width
        let size = limitedSize(width: width, height: height, maximum: (Double(isUpright ? least : most), Double(isUpright ? most : least)))
        return (max(2, size.width & ~1), max(2, size.height & ~1))
    }
}

/// Writes a movie or a composition into a file as a plan says.
public final class Export: @unchecked Sendable {
    private let lock = MovieLock()
    private var part = 0.0, isCancelled = false
    public init() {}
    /// How much is done, up to one.
    public var progress: Double { lock.hold { part } }
    public func cancel() { lock.hold { isCancelled = true } }

    /// False where it was cancelled. The volumes are for the tracks of the timeline by their numbers.
    public func run(_ timeline: MediaTimeline, range: MediaTimeRange, plan: ExportPlan, metadata: [MetadataEntry], volumes: [Int: VolumeRamps],
                    to path: String, container: String) throws -> Bool {
        quietCodecs()
        var timeline = timeline
        if range.end.isNumeric, range.end < timeline.duration { timeline.delete(MediaTimeRange(start: range.end, end: timeline.duration)) }
        if range.start.isNumeric, range.start > .zero { timeline.delete(MediaTimeRange(start: .zero, end: range.start)) }
        let isSoundOnly = ["wav", "aiff", "caf", "amr"].contains(container) || plan.pictures == .none
        for track in timeline.tracks where isSoundOnly && track.mediaType != .audio || plan.pictures != .asTheyAre && ![.audio, .video].contains(track.mediaType) {
            timeline.removeTrack(track.id)
        }
        guard !timeline.tracks.isEmpty else { throw MovieFault.damaged }
        let tags = metadata.compactMap(\.tag)
        guard volumes.values.allSatisfy({ $0.ramps.isEmpty }) else {
            return try mix(timeline, plan: plan, metadata: metadata, volumes: volumes, start: max(range.start, .zero), to: path, container: container)
        }
        var options = TimelineExporter.Options(passthrough: .whenPossible)
        if case .coded(let codec, _, _, let bitRate) = plan.pictures {
            options = .init(passthrough: .never, videoCodec: codec, videoBitRate: bitRate)
            if let size = timeline.pictureSize() {
                (options.width, options.height) = plan.size(width: size.width, height: size.height)
            }
        }
        if case .coded(let codec, let bitRate) = plan.sound { (options.audioCodec, options.audioBitRate) = (codec, bitRate) }
        if plan.pictures == .none { options.passthrough = .never }
        let writer = try MediaWriter(url: path, container: container), exporter = TimelineExporter(timeline, options: options)
        try writer.setTags(tags)
        try exporter.addTracks(to: writer)
        while try exporter.writeNext() {
            let goesOn = lock.hold {
                part = exporter.progress
                return !isCancelled
            }
            guard goesOn else { return false }
        }
        try writer.finish()
        lock.hold { part = 1 }
        return true
    }

    /// The same where the sound of the tracks changes its volume: it becomes one track.
    private func mix(_ timeline: MediaTimeline, plan: ExportPlan, metadata: [MetadataEntry], volumes: [Int: VolumeRamps], start: MediaTime,
                     to path: String, container: String) throws -> Bool {
        let maker = try MovieMaker(path: path, container: container, metadata: metadata), everything = MediaTimeRange(start: .zero, duration: timeline.duration)
        let moved = volumes.mapValues { $0.moved(by: -start) }
        let sounds = try Sounds(timeline, tracks: timeline.tracks.filter { $0.mediaType == .audio && $0.isEnabled }.map { ($0.id, moved[$0.id] ?? VolumeRamps()) },
                                range: everything, rate: nil, channels: nil, layout: .float32)
        var codec = CodecType.aac, bitRate: Int?
        if case .coded(let wanted, let rate) = plan.sound { (codec, bitRate) = (wanted, rate) } else if ["wav", "aiff", "caf"].contains(container) { codec = .linearPCM }
        let soundTrack = maker.add(TrackPlan(.sound(codec: codec, rate: sounds.rate, channels: sounds.channels, bitRate: bitRate,
                                                    layout: PCMLayout(sampleType: .signedInteger, bitsPerSample: 16, isBigEndian: container == "aiff"))))
        var pictures: Pictures?, pictureTrack = 0
        if let size = timeline.pictureSize(), let track = timeline.tracks.first(where: { $0.mediaType == .video && $0.isEnabled }) {
            let made = plan.size(width: size.width, height: size.height)
            var kind = CodecType.h264, rate: Int?
            if case .coded(let wanted, _, _, let wantedRate) = plan.pictures { (kind, rate) = (wanted, wantedRate) }
            var wanted = TrackPlan(.pictures(codec: kind, width: made.width, height: made.height, bitRate: rate, keyframeInterval: nil, frameRate: nil, profile: nil))
            wanted.matrix = track.displayMatrix
            pictures = try Pictures(timeline, track: track.id, range: everything, format: nil, size: nil)
            pictureTrack = maker.add(wanted)
        }
        var soundTime = 0.0, pictureTime = pictures == nil ? Double.infinity : 0
        while soundTime.isFinite || pictureTime.isFinite {
            guard !lock.hold({ isCancelled }) else { return false }
            if soundTime <= pictureTime {
                if let (frame, samples) = try sounds.nextFloats() {
                    let time = MediaTime(value: frame, timescale: Int32(sounds.rate))
                    try maker.append(sound: samples, rate: sounds.rate, channels: sounds.channels, at: time, to: soundTrack)
                    soundTime = time.seconds + Double(samples.count / sounds.channels) / sounds.rate
                } else {
                    soundTime = .infinity
                    try maker.finish(soundTrack)
                }
            } else if let sample = try pictures?.next(), let picture = sample.image as? PixelBuffer {
                try maker.append(picture: picture, at: sample.presentationTime, to: pictureTrack)
                pictureTime = sample.presentationTime.seconds + max(sample.duration.seconds, 0.001)
            } else {
                pictureTime = .infinity
                try maker.finish(pictureTrack)
            }
            lock.hold { part = min(1, min(soundTime, pictureTime) / max(timeline.duration.seconds, 0.001)) }
        }
        try maker.finish()
        lock.hold { part = 1 }
        return true
    }
}
private extension MediaTimeline {
    /// The size of the first picture track's first movie.
    func pictureSize() -> (width: Int, height: Int)? {
        for track in tracks where track.mediaType == .video && track.isEnabled {
            for segment in track.segments {
                guard case .media(let source, let id) = segment.content else { continue }
                return (try? MediaReader(source: source))?.track(id)?.codedSize
            }
        }
        return nil
    }
}
extension VolumeRamps {
    /// The same for something that starts at another time.
    func moved(by time: MediaTime) -> VolumeRamps {
        var moved = self
        moved.shift(by: time)
        return moved
    }
}
