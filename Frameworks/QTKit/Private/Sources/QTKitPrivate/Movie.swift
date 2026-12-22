import Foundation
import MediaCore
import MediaFiles
import MediaPlayback

/// A movie: tracks laid out in time, what it says of itself, and its playback.
///
/// A movie, its tracks and what it plays are for one thread at a time. Playback goes on
/// when `task` is called, which should be often while `isTasking` is true.
public final class Movie {
    /// Something that happened, for who shows the movie.
    public enum Event: Equatable, Sendable {
        case rateChanged
        /// The time became other than what playing would have made it.
        case timeChanged
        /// Playback reached its end, and stopped.
        case ended
        case edited
        case selectionChanged
        case volumeChanged
        case loopModeChanged
        case loadStateChanged
        case editabilityChanged
        case chapterChanged
        case chapterListChanged
        case apertureModeChanged
        case naturalSizeChanged
        case sizeChanged
        /// There may be another picture to show: it played on, moved or was edited.
        case pictureChanged
        /// It plays, and got to a link that opens by itself.
        case reachedLink(MovieLink)
    }

    /// How far a movie has been read, by QuickTime's numbers.
    public enum LoadState: Int, Sendable {
        case failed = -1
        case loading = 1000
        case loaded = 2000
        case playable = 10000
        case playthroughOK = 20000
        case complete = 100_000
    }

    var timeline = MediaTimeline()
    public internal(set) var tracks: [MovieTrack] = []

    /// Units a second of the movie's times. New movies have 600.
    public internal(set) var timeScale: Int64 = 600

    public internal(set) var loadState = LoadState.complete
    public internal(set) var loadError: MovieError?

    // What the movie says of itself.
    public var creation: Date?
    public var modification: Date?
    var tags: [MediaTag] = []
    var artwork: [MediaArtwork] = []
    public internal(set) var chapters: [Chapter] = []
    /// The size of the movie's data where it was opened from.
    public internal(set) var dataSize: Int64 = 0
    /// Whether its file was a QuickTime movie, or another that has a movie atom, rather than
    /// a format that was imported.
    public internal(set) var hasMovieAtom = false
    /// Whether its file asks not to be saved over.
    public internal(set) var forbidsSaving = false

    // How it likes to be played.
    public var preferredRate = 1.0
    public var preferredVolume = 1.0
    public var preferredMuted = false
    public var posterTime = MovieTime(value: 0, scale: 600)
    public var previewRange = MovieTimeRange(start: MovieTime(value: 0, scale: 600), duration: MovieTime(value: 0, scale: 600))

    var storedSelection = MovieTimeRange(start: MovieTime(value: 0, scale: 600), duration: MovieTime(value: 0, scale: 600))
    var storedSize: MovieSize?
    var storedMode = MovieApertureMode.classic

    // Playback. See `MoviePlayback.swift`.
    var player: Player?
    var pictures: (reader: TimelineReader, keys: [Int: Int])?
    var storedTime = MovieTime(value: 0, scale: 600)
    var storedRate = 0.0
    var storedVolume = 1.0
    var storedMuted = false
    var loopMode = LoopMode.none
    var storedPlaysSelection = false
    var storedPreviewMode = false
    var plays = false
    var currentChapter: Int?
    var storedActive = true
    var storedPlaysEveryPicture = false
    /// What the player waits with for every picture, while it has to show them all.
    var everyPicture: EveryPictureClock?
    var storedChoosesAlternates = true
    var storedPreservesPitch = false
    /// The links of its HREF track, once they were asked for, and which was last got to.
    var storedLinks: [(start: MovieTime, link: MovieLink?)]?
    var currentLink: Int?
    var makeOutput: () -> (any AudioOutput)? = { SoundQueue.makeOutput() }
    var clock: any HostClock = SystemClock()

    // Who is told of changes.
    private var observers: [(token: Int, handler: (Event) -> Void)] = []
    private var nextObserver = 1

    /// An empty movie.
    public init() {
        EngineLog.quiet()
        creation = Date()
        modification = creation
    }

    // MARK: Changes

    /// Calls `handler` for each change, until `removeObserver` with the number returned.
    @discardableResult
    public func addObserver(_ handler: @escaping (Event) -> Void) -> Int {
        defer { nextObserver += 1 }
        observers.append((nextObserver, handler))
        return nextObserver
    }

    public func removeObserver(_ token: Int) { observers.removeAll { $0.token == token } }

    func post(_ event: Event) { for observer in observers { observer.handler(event) } }

    /// Changes how the timeline plays, but not what is in it: playback goes on from where
    /// it is.
    func changeTimeline(_ body: (inout MediaTimeline) -> Void) {
        let size = naturalSize
        let resume = suspend()
        body(&timeline)
        modification = Date()
        resume()
        if naturalSize != size { sizeChanged() }
        post(.pictureChanged)
    }

    /// Changes the sizes and places of tracks.
    func changeSizes(_ body: () -> Void) {
        let size = naturalSize
        body()
        if naturalSize != size { sizeChanged() }
        post(.pictureChanged)
    }

    func sizeChanged() {
        post(.naturalSizeChanged)
        if storedSize == nil { post(.sizeChanged) }
    }

    // MARK: Attributes

    /// How long the longest track is.
    public var duration: MovieTime { MovieTime(timeline.duration).scaled(to: timeScale) }

    /// The box around all enabled tracks that can be seen.
    public var naturalSize: MovieSize {
        get {
            naturalBounds?.size ?? .zero
        }
        set {
            guard let old = naturalBounds, old.width > 0, old.height > 0, !newValue.isEmpty, newValue != old.size else { return }
            let (sx, sy) = (newValue.width / old.width, newValue.height / old.height)
            changeSizes { for track in tracks where track.isVisual { track.matrix = track.matrix.scaled(sx, sy) } }
        }
    }

    var naturalBounds: MovieRect? {
        tracks.filter { $0.isVisual && $0.isEnabled && !$0.dimensions.isEmpty }.map(\.bounds).reduce(nil) { $0?.union($1) ?? $1 }
    }

    /// The size the movie is shown at: its natural size until another is set.
    public var currentSize: MovieSize {
        get { storedSize ?? naturalSize }
        set {
            guard newValue != currentSize else { return }
            storedSize = newValue
            post(.sizeChanged)
        }
    }

    public var apertureMode: MovieApertureMode {
        get { storedMode }
        set {
            guard newValue != storedMode else { return }
            let size = naturalSize
            storedMode = newValue
            post(.apertureModeChanged)
            if naturalSize != size { sizeChanged() }
            post(.pictureChanged)
        }
    }

    public var hasVideo: Bool { tracks.contains { $0.isVideo } }
    public var hasAudio: Bool { tracks.contains(where: \.isAudible) }
    public var hasApertureDimensions: Bool { tracks.contains(where: \.hasApertureDimensions) }

    /// Whether changes to what is in the movie are allowed.
    public var isEditable = true {
        didSet { if isEditable != oldValue { post(.editabilityChanged) } }
    }

    /// Changes the time scale. QuickTime's documentation asks for a larger one only, so a
    /// smaller one, which would round the movie's times, isn't taken.
    public func setTimeScale(_ scale: Int64) {
        guard scale > timeScale, scale <= Int64(Int32.max) else { return }
        timeScale = scale
        posterTime = posterTime.scaled(to: scale)
        storedTime = storedTime.scaled(to: scale)
        previewRange = MovieTimeRange(start: previewRange.start.scaled(to: scale), duration: previewRange.duration)
        storedSelection = MovieTimeRange(start: storedSelection.start.scaled(to: scale), duration: storedSelection.duration)
        for index in chapters.indices { chapters[index].start = chapters[index].start.scaled(to: scale) }
    }

    /// The selection. One outside the movie is cut to it.
    public var selection: MovieTimeRange {
        get { storedSelection }
        set {
            let range = newValue.clamped(to: duration, scale: timeScale)
            guard range != storedSelection else { return }
            storedSelection = range
            post(.selectionChanged)
            if storedPlaysSelection { limitsChanged() }
        }
    }

    // MARK: Tracks

    /// The smallest number no track has.
    func unusedID() -> Int { (tracks.map(\.id).max() ?? 0) + 1 }

    func adopt(_ track: MovieTrack) {
        track.movie = self
        tracks.append(track)
    }

    /// A new track like one of another movie's, or of this one, with nothing in it.
    func addTrack(like track: MovieTrack) -> MovieTrack {
        var blank = MediaTimeline.Track(mediaType: track.format?.mediaType ?? .text)
        if let entry = track.movie?.timeline[track: track.key] {
            (blank.isEnabled, blank.volume, blank.language, blank.displayMatrix) = (entry.isEnabled, entry.volume, entry.language, entry.displayMatrix)
        }
        let id = tracks.contains { $0.id == track.id } ? unusedID() : track.id
        let added = track.copy(key: timeline.addTrack(copying: blank), id: id)
        adopt(added)
        return added
    }

    /// Lets go of what the movie reads and plays. It has no tracks after.
    public func invalidate() {
        stop()
        (player, pictures, everyPicture, storedLinks) = (nil, nil, nil, nil)
        for track in tracks { track.movie = nil }
        (tracks, timeline, chapters, observers) = ([], MediaTimeline(), [], [])
        loadState = .failed
        loadError = .invalid
    }
}
