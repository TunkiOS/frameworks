import Foundation
import MediaCore
import MediaFiles

/// Where a movie is opened from.
public enum MovieLocation: Sendable {
    /// A file, from an offset on.
    case file(String, offset: Int64)
    case url(URL)
    /// Bytes in memory, and the name of the file they are from, which hints at what they are.
    case data(Data, name: String)

    /// A URL's file, or the URL itself.
    public init(_ url: URL, offset: Int64 = 0) {
        self = url.isFileURL ? .file(url.path, offset: offset) : .url(url)
    }

    /// Whether reading it may take long, as over a network.
    public var isRemote: Bool { if case .url = self { true } else { false } }
}

/// What was read of a movie, on any thread, for a movie to take over.
public final class OpenedMovie: @unchecked Sendable {
    fileprivate let source: MediaSource
    fileprivate let atoms: MovieAtoms?
    fileprivate let reader: MediaReader?
    fileprivate let size: Int64

    /// How long a still image shows, as nothing says how long that is to be.
    static let stillDuration = MediaTime(value: 600, timescale: 600)

    /// Opens a movie, or anything else the engine reads that has pictures or sound.
    public init(_ location: MovieLocation) throws {
        EngineLog.quiet()
        let bytes: (any ByteSource)?, source: MediaSource
        switch location {
        case .file(let path, let offset):
            guard let file = OpenFile(path: path, offset: offset) else { throw MovieError.unreadable }
            (bytes, source) = (file, MediaSource(file, name: path))
        case .data(let data, let name):
            guard !data.isEmpty else { throw MovieError.notAMovie }
            let held = HeldBytes(data)
            (bytes, source) = (held, MediaSource(held, name: name))
        case .url(let url):
            (bytes, source) = (nil, .url(url.absoluteString))
        }
        self.source = source.showing(for: Self.stillDuration)
        size = bytes?.count ?? 0
        atoms = bytes.flatMap(MovieAtoms.init)
        if let atoms, atoms.tracks.isEmpty {
            // A movie with nothing in it yet, which there is nothing to read of.
            reader = nil
            return
        }
        guard let reader = try? MediaReader(source: self.source) else { throw bytes == nil ? MovieError.unreadable : .notAMovie }
        guard reader.tracks.contains(where: { !$0.disposition.contains(.attachedPicture) }) else { throw MovieError.notAMovie }
        // A file with something the engine can read, but none of it that lasts.
        guard bytes == nil || atoms != nil || reader.tracks.contains(where: {
            // Some containers, as Matroska, only say how long all of it is.
            let length = $0.duration.isNumeric ? $0.duration : reader.duration
            return length.isNumeric && length > .zero
        }) else { throw MovieError.notAMovie }
        self.reader = reader
    }

    /// Whether the engine can open what is there.
    public static func canOpen(_ location: MovieLocation) -> Bool { (try? OpenedMovie(location)) != nil }
}

extension Movie {
    /// Opens a movie. It can't be edited until it is made editable.
    public convenience init(opening location: MovieLocation) throws {
        self.init()
        take(try OpenedMovie(location))
        isEditable = false
    }

    /// A movie whose tracks aren't there yet, but come with `finishLoading`.
    public static func loading() -> Movie {
        let movie = Movie()
        movie.loadState = .loading
        movie.isEditable = false
        return movie
    }

    /// Ends loading, with what was read or why nothing was.
    public func finishLoading(_ result: Result<OpenedMovie, MovieError>) {
        guard loadState == .loading else { return }
        let size = naturalSize
        switch result {
        case .success(let opened):
            take(opened)
            chooseAlternates()
            loadState = .complete
        case .failure(let error):
            loadState = .failed
            loadError = error
        }
        post(.loadStateChanged)
        if naturalSize != size { sizeChanged() }
        if !chapters.isEmpty { post(.chapterListChanged) }
        post(.pictureChanged)
    }

    private func take(_ opened: OpenedMovie) {
        dataSize = opened.size
        hasMovieAtom = opened.atoms != nil
        if let header = opened.atoms?.movie { take(header) }
        guard let reader = opened.reader else { return }
        if creation == nil || opened.atoms == nil { creation = Self.date(reader.creationTime) }
        if opened.atoms == nil { modification = creation }
        (tags, artwork) = (reader.tags, reader.artwork)
        // A file's tracks are in the order of its movie atom's.
        let headers = opened.atoms?.tracks.count == reader.tracks.count ? opened.atoms!.tracks : []
        for (index, track) in reader.tracks.enumerated() where !track.disposition.contains(.attachedPicture) {
            take(track, headers.isEmpty ? nil : headers[index], of: reader, source: opened.source)
        }
        chapters = reader.chapters.map { Chapter(title: $0.title, start: MovieTime($0.range.start).scaled(to: timeScale)) }
        currentChapter = chapterIndex(at: storedTime)
        if storedSelection.end > duration { storedSelection = storedSelection.clamped(to: duration, scale: timeScale) }
        storedTime = storedTime.clamped(from: .zero, to: duration).scaled(to: timeScale)
        posterTime = posterTime.clamped(from: .zero, to: duration).scaled(to: timeScale)
    }

    private func take(_ header: MovieAtoms.Movie) {
        func time(_ value: Int64) -> MovieTime { MovieTime(value: value, scale: header.timeScale) }
        (timeScale, creation, modification) = (header.timeScale, header.creation, header.modification)
        (preferredRate, preferredVolume, forbidsSaving) = (header.preferredRate, min(max(header.preferredVolume, 0), 1), header.forbidsSaving)
        posterTime = time(header.poster)
        previewRange = MovieTimeRange(start: time(header.previewStart), duration: time(header.previewDuration))
        storedSelection = MovieTimeRange(start: time(header.selectionStart), duration: time(header.selectionDuration))
        storedTime = time(header.current)
        storedVolume = preferredVolume
    }

    private func take(_ track: MediaReader.Track, _ header: MovieAtoms.Track?, of reader: MediaReader, source: MediaSource) {
        var entry = MediaTimeline.Track(mediaType: track.format.mediaType)
        let length = track.duration.isNumeric ? track.duration : reader.duration
        (entry.isEnabled, entry.volume, entry.language, entry.displayMatrix) = (track.isEnabled, track.volume ?? 1, track.language, track.displayMatrix)
        if track.isChapterTrack {
            entry.isEnabled = false
        } else if length.isNumeric, length > .zero {
            entry.append(source, track: track.id, range: MediaTimeRange(start: .zero, duration: length))
        }
        if let header { (entry.isEnabled, entry.volume) = (header.isEnabled, max(header.volume, 0)) }
        let id = header?.id ?? 0
        let made = MovieTrack(
            key: timeline.addTrack(copying: entry), id: id > 0 && !tracks.contains { $0.id == id } ? id : unusedID(),
            mediaType: Self.type(track.format, header), mediaScale: header.map(\.mediaScale).flatMap { $0 > 0 ? $0 : nil } ?? Int64(track.timescale),
            isChapterTrack: track.isChapterTrack
        )
        // A sound track's volume in a file from elsewhere than QuickTime's may be zero.
        (made.format, made.tags, made.sampleCountInSource, made.frameRate) = (track.format, track.tags, track.sampleCount, track.frameRate)
        made.displayName = MovieMetadata.text(made.metadata, "title") ?? made.tags.first { $0.key == "name" }?.text
        if case .video(let video) = track.format, video.pixelAspectRatio.vertical > 0, video.pixelAspectRatio.horizontal > 0 {
            made.pixelAspect = Double(video.pixelAspectRatio.horizontal) / Double(video.pixelAspectRatio.vertical)
        }
        if let header {
            (made.creation, made.modification) = (header.creation, header.modification)
            (made.mediaCreation, made.mediaModification) = (header.mediaCreation, header.mediaModification)
            (made.usage, made.storedLayer, made.alternateGroup, made.quality) = (header.usage, header.layer, header.alternateGroup, header.quality)
            (made.matrix, made.apertures, made.clean) = (header.matrix, header.apertures, header.clean)
            made.size = MovieSize(width: header.width, height: header.height)
            if let aspect = header.pixelAspect { made.pixelAspect = aspect }
        } else {
            made.creation = Self.date(track.creationTime) ?? creation
            (made.modification, made.mediaCreation, made.mediaModification) = (made.creation, made.creation, made.creation)
            if let matrix = track.displayMatrix { made.matrix = MovieMatrix(a: matrix.a, b: matrix.b, c: matrix.c, d: matrix.d, x: matrix.x, y: matrix.y) }
        }
        if made.isVideo, made.size.isEmpty {
            made.size = MovieSize(width: (made.codedSize.width * made.pixelAspect).rounded(), height: made.codedSize.height)
        }
        adopt(made)
    }

    private static func type(_ format: FormatDescription, _ header: MovieAtoms.Track?) -> String {
        if let handler = header?.handler, handler.count == 4, handler != "\0\0\0\0" { return handler }
        return switch format.mediaType {
        case .video: "vide"
        case .audio: "soun"
        case .text: "text"
        case .metadata: "meta"
        case .other(let code): code.description
        }
    }

    /// The engine's times of day count from 1970.
    private static func date(_ time: MediaTime?) -> Date? {
        guard let time, time.isNumeric else { return nil }
        return Date(timeIntervalSince1970: time.seconds)
    }
}
