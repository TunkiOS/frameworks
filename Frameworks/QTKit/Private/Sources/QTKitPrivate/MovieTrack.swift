import Foundation
import MediaCore
import MediaFiles

/// A track of a movie, and the media it is made from.
///
/// What plays when is in the movie's timeline, under `key`. Everything else is here.
public final class MovieTrack {
    /// When a track is used: in the movie, in its preview, in its poster.
    public struct Usage: OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let movie = Usage(rawValue: 1), preview = Usage(rawValue: 2), poster = Usage(rawValue: 4)
        public static let all: Usage = [.movie, .preview, .poster]
    }

    /// Nil once the track is taken out, or the movie has gone.
    public internal(set) weak var movie: Movie?

    /// The track's place in the timeline.
    let key: Int

    /// The number a program tells the track by.
    public internal(set) var id: Int

    /// The four characters of the media's type, such as `vide`.
    public let mediaType: String

    /// Whether it holds chapter names, for another track.
    public let isChapterTrack: Bool

    /// Its format, from the source it was made from; nil when it is empty and new.
    var format: FormatDescription?

    public var displayName: String?
    public var creation: Date?
    public var modification: Date?
    public var mediaCreation: Date?
    public var mediaModification: Date?
    /// Units a second of the media.
    public var mediaScale: Int64
    /// How well the media is suited to play, from 0.
    public var quality = 0
    public internal(set) var usage: Usage = .all
    var alternateGroup = 0
    var tags: [MediaTag] = []
    var sampleCountInSource: Int?
    var pixelAspect: Double = 1
    var clean: MovieSize?
    var apertures: [MovieApertureMode: MovieSize] = [:]
    var size = MovieSize.zero
    var matrix = MovieMatrix.identity
    var storedLayer = 0
    /// Decoded or not by the engine: a track of a kind it doesn't know has no picture.
    var frameRate = 0.0
    /// The four characters of its kind of ProRes. The engine has one name for them all.
    var proRes: String?

    init(key: Int, id: Int, mediaType: String, mediaScale: Int64, isChapterTrack: Bool = false) {
        self.key = key
        self.id = id
        self.mediaType = mediaType
        self.mediaScale = mediaScale
        self.isChapterTrack = isChapterTrack
    }

    /// A copy for another movie, with the same settings.
    func copy(key: Int, id: Int) -> MovieTrack {
        let copy = MovieTrack(key: key, id: id, mediaType: mediaType, mediaScale: mediaScale, isChapterTrack: isChapterTrack)
        (copy.format, copy.displayName, copy.creation, copy.modification) = (format, displayName, creation, modification)
        (copy.mediaCreation, copy.mediaModification, copy.quality, copy.usage) = (mediaCreation, mediaModification, quality, usage)
        (copy.alternateGroup, copy.tags, copy.sampleCountInSource) = (alternateGroup, tags, sampleCountInSource)
        (copy.pixelAspect, copy.clean, copy.apertures) = (pixelAspect, clean, apertures)
        (copy.size, copy.matrix, copy.storedLayer, copy.frameRate, copy.proRes) = (size, matrix, storedLayer, frameRate, proRes)
        return copy
    }

    // MARK: Kind

    public var isVisual: Bool { ["vide", "MPEG", "text", "sbtl", "clcp", "tmcd", "sprt", "qtz "].contains(mediaType) && !isChapterTrack }
    public var isAudible: Bool { ["soun", "MPEG", "musi"].contains(mediaType) }
    var isVideo: Bool { mediaType == "vide" }

    /// The four characters of the codec, or of the sound's format; empty when unknown.
    public var codec: String { proRes ?? format?.codec.rawValue.description ?? "" }

    /// The pixels of a picture as they are coded.
    public var codedSize: MovieSize {
        guard case .video(let video)? = format else { return .zero }
        return MovieSize(width: Double(video.width), height: Double(video.height))
    }

    /// Samples a second and channels, for sound.
    public var sound: (sampleRate: Double, channels: Int, bitsPerSample: Int)? {
        guard case .audio(let audio)? = format else { return nil }
        return (audio.sampleRate, audio.channelCount, audio.pcm?.bitsPerSample ?? 0)
    }

    /// Whether the media has one of QuickTime's characteristics, by its four characters.
    public func has(characteristic: String) -> Bool {
        switch characteristic {
        case "eyes", "vsnd": isVisual
        case "ears": isAudible
        case "step": isVideo
        case "vfrr": isVideo && frameRate > 0
        // The engine has no media that answers clicks or keys, or that has no duration.
        default: false
        }
    }

    // MARK: Time

    private var entry: MediaTimeline.Track? { movie?.timeline[track: key] }

    /// Where the track has something in its movie, in the movie's time scale.
    public var range: MovieTimeRange {
        guard let movie else { return MovieTimeRange(start: .zero, duration: .zero) }
        if isChapterTrack { return MovieTimeRange(start: MovieTime(value: 0, scale: movie.timeScale), duration: movie.duration) }
        guard let entry else { return MovieTimeRange(start: .zero, duration: .zero) }
        let first = entry.segments.first { $0.content != .empty }?.targetRange.start ?? .zero
        let start = MovieTime(first).scaled(to: movie.timeScale)
        return MovieTimeRange(start: start, duration: MovieTime(entry.duration).scaled(to: movie.timeScale) - start)
    }

    /// How long the media lasts, in its own scale: what its movie uses of it.
    public var mediaDuration: MovieTime {
        guard let entry else { return MovieTime(value: 0, scale: mediaScale) }
        let used = entry.segments.reduce(MediaTime.zero) { $1.content == .empty ? $0 : $0 + $1.sourceRange.duration }
        return MovieTime(used).scaled(to: mediaScale)
    }

    /// How many samples the media has: of the file it was opened from, or a still picture
    /// for each of its segments.
    public var sampleCount: Int {
        if isChapterTrack { return movie?.chapters.count ?? 0 }
        return sampleCountInSource ?? entry?.segments.count { $0.content != .empty } ?? 0
    }

    var isEmpty: Bool { !(entry?.segments.contains { $0.content != .empty } ?? false) }

    // MARK: Settings

    public var isEnabled: Bool {
        get { isChapterTrack ? false : entry?.isEnabled ?? false }
        set {
            guard let movie, !isChapterTrack, newValue != isEnabled else { return }
            movie.changeTimeline { $0[track: key]?.isEnabled = newValue }
        }
    }

    /// From 0 to 1; what is outside is brought inside.
    public var volume: Double {
        get { entry?.volume ?? 0 }
        set {
            guard let movie, newValue.isFinite, newValue != volume else { return }
            movie.changeTimeline { $0[track: key]?.volume = min(max(newValue, 0), 1) }
        }
    }

    /// Lower layers are in front.
    public var layer: Int {
        get { storedLayer }
        set {
            guard newValue != storedLayer else { return }
            storedLayer = newValue
            movie?.changeTimeline { _ in }
        }
    }

    public func setUsage(_ usage: Usage, _ isUsed: Bool) {
        guard self.usage.contains(usage) != isUsed else { return }
        if isUsed { self.usage.insert(usage) } else { self.usage.remove(usage) }
        movie?.changeTimeline { _ in }
    }

    // MARK: Dimensions

    /// The size the track has in its movie's aperture mode, before it is placed.
    public var dimensions: MovieSize {
        get { dimensions(for: movie?.apertureMode ?? .classic) }
        set {
            guard !newValue.isEmpty || newValue == .zero else { return }
            movie?.changeSizes {
                size = newValue
                movie?.apertureMode = .classic
            }
        }
    }

    /// The size for a mode. A track with none set for it has its own dimensions.
    public func dimensions(for mode: MovieApertureMode) -> MovieSize {
        mode == .classic ? size : apertures[mode] ?? size
    }

    public func setDimensions(_ dimensions: MovieSize, for mode: MovieApertureMode) {
        guard mode != .classic else { self.dimensions = dimensions; return }
        movie?.changeSizes { apertures[mode] = dimensions }
    }

    public var hasApertureDimensions: Bool { !apertures.isEmpty }

    /// Works out the size for each mode from the shape of the pixels and the clean part the
    /// samples' description gives. One that gives neither has square pixels, all clean.
    public func generateApertureDimensions() {
        guard isVideo, !codedSize.isEmpty else { return }
        let coded = codedSize, clean = clean ?? coded
        movie?.changeSizes {
            apertures = [
                .encodedPixels: coded,
                .production: MovieSize(width: (coded.width * pixelAspect).rounded(), height: coded.height),
                .clean: MovieSize(width: (clean.width * pixelAspect).rounded(), height: clean.height),
            ]
        }
    }

    public func removeApertureDimensions() {
        guard hasApertureDimensions else { return }
        movie?.changeSizes { apertures = [:] }
    }

    /// The upright box around the track in its movie.
    public var bounds: MovieRect {
        get { matrix.bounds(of: dimensions) }
        set {
            let old = bounds
            guard newValue != old, old.width > 0, old.height > 0, newValue.width > 0, newValue.height > 0 else { return }
            let (sx, sy) = (newValue.width / old.width, newValue.height / old.height)
            movie?.changeSizes { matrix = matrix.scaled(sx, sy, movedBy: newValue.x - old.x * sx, newValue.y - old.y * sy) }
        }
    }
}
