import MediaCore
import MediaFiles
import MediaLog
import MediaPlayback
import VideoCodec

/// Why a movie can't be used.
public enum MovieFault: Error, Equatable, Sendable {
    /// Nothing is there, or it can't be read.
    case missing
    /// What is there isn't a movie.
    case damaged
}

/// Keeps the codecs from writing to the terminal, unless the program asked for more or less.
func quietCodecs() {
    if MediaLog.level == .info { MediaLog.level = .fatal }
}

/// A track of a movie's file.
public struct MovieTrack: Sendable {
    /// Its number, from one on.
    public let id: Int
    /// What the reader calls it.
    public let stream: Int
    public let info: MediaReader.Track
    /// How long it lasts.
    public let duration: MediaTime
    /// The kinds of tracks that belong to it, with their numbers.
    public internal(set) var chapterTrack: Int?
    public let metadata: [MetadataEntry]

    /// Four characters: `vide`, `soun`, `text`, `sbtl`, `meta`…
    public var type: String {
        switch info.format {
        case .video: "vide"
        case .audio: "soun"
        case .other(.text, let codec): info.isChapterTrack || codec == "text" ? "text" : codec == "c608" || codec == "c708" ? "clcp" : "sbtl"
        case .other(.metadata, _): "meta"
        case .other(.other(let code), _): code.description
        case .other(_, let codec): codec == "tmcd" ? "tmcd" : "text"
        }
    }
    /// The time from one picture to the next, where they come evenly.
    public var pictureDuration: MediaTime {
        guard case .video = info.format, info.frameRate > 0, info.timescale > 0 else { return .invalid }
        return MediaTime(value: Int64((Double(info.timescale) / info.frameRate).rounded()), timescale: info.timescale)
    }
    /// How many bytes its samples have, as far as the file tells.
    public var byteCount: Int64 { Int64(Double(info.bitRate ?? 0) * duration.seconds / 8) }
    /// The size its pictures are shown at before they are turned.
    public var size: (width: Int, height: Int) {
        guard case .video(let format) = info.format else { return (0, 0) }
        return format.displaySize
    }
}

/// What a movie's file holds: read once, and shared by everything that uses the movie.
public final class MovieContents: @unchecked Sendable {
    public let source: MediaSource
    public private(set) var tracks: [MovieTrack] = []
    public let duration: MediaTime
    public let metadata: [MetadataEntry]
    public let artwork: [MediaArtwork]
    public let chapters: [MediaChapter]
    /// Since 1970.
    public let creationTime: MediaTime?

    public init(_ source: MediaSource) throws {
        quietCodecs()
        let reader: MediaReader
        do { reader = try MediaReader(source: source) } catch MediaFilesError.cannotOpen(_, let message) {
            throw ["No such file", "Permission denied", "HTTP error", "refused", "resolve", "Input/output"].contains(where: message.hasPrefix)
                ? MovieFault.missing : MovieFault.damaged
        } catch { throw MovieFault.damaged }
        self.source = source
        artwork = reader.artwork
        chapters = reader.chapters
        creationTime = reader.creationTime
        metadata = reader.tags.map(MetadataEntry.init)
        let used = reader.tracks.filter { !$0.disposition.contains(.attachedPicture) }
        guard !used.isEmpty else { throw MovieFault.damaged }
        for info in used {
            let length = info.duration.isNumeric ? info.duration : reader.duration.isNumeric ? reader.duration : .zero
            tracks.append(MovieTrack(id: info.id + 1, stream: info.id, info: info, duration: length, metadata: info.tags.map(MetadataEntry.init)))
        }
        if let chapters = tracks.first(where: \.info.isChapterTrack) {
            for index in tracks.indices where !tracks[index].info.isChapterTrack { tracks[index].chapterTrack = chapters.id }
        }
        // The longest track says it to the sample, and the file only to its own scale.
        let longest = tracks.filter { !$0.info.isChapterTrack }.map(\.duration).max() ?? .zero
        duration = longest > .zero ? longest : reader.duration.isNumeric ? reader.duration : .indefinite
    }

    public func track(_ id: Int) -> MovieTrack? { tracks.first { $0.id == id } }

    /// The tracks to play or to read, by their numbers here. A timeline's track has the same place in the list as its number.
    public func timeline(tracks ids: [Int]) -> (timeline: MediaTimeline, tracks: [Int: Int]) {
        var timeline = MediaTimeline(), numbers: [Int: Int] = [:]
        for id in ids {
            guard let track = track(id), track.duration > .zero else { continue }
            var made = MediaTimeline.Track(mediaType: track.info.format.mediaType)
            made.isEnabled = track.info.isEnabled
            made.volume = track.info.volume ?? 1
            made.language = track.info.language
            made.displayMatrix = track.info.displayMatrix
            made.append(source, track: track.stream, range: MediaTimeRange(start: .zero, duration: track.duration))
            numbers[id] = timeline.addTrack(copying: made)
        }
        return (timeline, numbers)
    }

    /// When the sample that is showing or sounding at a time starts.
    public func sampleTime(track id: Int, at time: MediaTime) -> MediaTime {
        guard let track = track(id), time.isNumeric else { return .invalid }
        switch track.info.format {
        case .video:
            lock.lock()
            defer { lock.unlock() }
            if pictures[id] == nil { pictures[id] = try? PictureReader(source: source, track: track.stream) }
            guard let reader = pictures[id] else { return .invalid }
            // The one before the first picture after the time.
            let next = (try? reader.pictureTime(after: time)) ?? track.duration
            return (try? reader.pictureTime(before: next)) ?? .zero
        case .audio(let format) where format.framesPerPacket > 0 && format.sampleRate > 0:
            let packet = (time.seconds * format.sampleRate / Double(format.framesPerPacket)).rounded(.down)
            return MediaTime(value: Int64(packet) * Int64(format.framesPerPacket), timescale: Int32(format.sampleRate))
        default: return time
        }
    }
    private let lock = MovieLock()
    private var pictures: [Int: PictureReader] = [:]
}
