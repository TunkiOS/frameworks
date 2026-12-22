import AudioCodec
import Foundation
import MediaCore
import MediaFiles
import MediaPlayback
import VideoCodec

/// A type of file a movie can be written as, by QuickTime's four characters for it.
public struct MovieFileFormat: Sendable, Equatable {
    /// libavformat's name for the container.
    let container: String
    let hasMovieAtom: Bool
    let hasVideo: Bool
    /// What to encode to when the container can't hold a track as it is.
    fileprivate let videoCodec: CodecType?
    fileprivate let audioCodec: CodecType?
    /// Sound is always encoded, as the container holds one kind.
    fileprivate let encodes: Bool

    public static let quickTime = MovieFileFormat(container: "mov", video: .h264, audio: .aac)

    private init(container: String, hasMovieAtom: Bool = true, video: CodecType?, audio: CodecType?, encodes: Bool = false) {
        (self.container, self.hasMovieAtom, hasVideo) = (container, hasMovieAtom, video != nil)
        (videoCodec, audioCodec, self.encodes) = (video, audio, encodes)
    }

    /// Nil for a type the engine doesn't write.
    public init?(type: String) {
        switch type {
        case "MooV": self = .quickTime
        case "mpg4": self.init(container: "mp4", video: .h264, audio: .aac)
        case "M4V ", "M4VP", "M4VH": self.init(container: "ipod", video: .h264, audio: .aac)
        case "M4A ": self.init(container: "ipod", video: nil, audio: .aac)
        case "3gpp": self.init(container: "3gp", video: .h264, audio: .aac)
        case "3gp2": self.init(container: "3g2", video: .h264, audio: .aac)
        case "VfW ": self.init(container: "avi", hasMovieAtom: false, video: .mpeg4Video, audio: .linearPCM)
        case "WAVE": self.init(container: "wav", hasMovieAtom: false, video: nil, audio: .linearPCM, encodes: true)
        case "AIFC": self.init(container: "aiff", hasMovieAtom: false, video: nil, audio: .linearPCM, encodes: true)
        default: return nil
        }
    }

    /// The type to save a movie as over the file it is from.
    public init(savingOver path: String) {
        switch URL(fileURLWithPath: path).pathExtension.lowercased() {
        case "mp4": self.init(type: "mpg4")!
        case "m4v": self.init(type: "M4V ")!
        case "m4a", "m4b": self.init(type: "M4A ")!
        case "3gp", "3gpp": self.init(type: "3gpp")!
        case "3g2": self.init(type: "3gp2")!
        default: self = .quickTime
        }
    }
}

extension Movie {
    /// Writes the movie to a file, in place of any there. The movie goes on from the files it
    /// was opened from, even if this is one of them.
    ///
    /// What it is made of goes in the file, never as a reference to another. `progress` is
    /// told how much is written, from 0 to 1, and stops the writing by returning false.
    public func write(to path: String, as format: MovieFileFormat = .quickTime, progress: (Double) -> Bool = { _ in true }) throws {
        try place(path, isNew: false) { partial in
            if isBlank, format.hasMovieAtom {
                try Self.save(Data(MovieAtoms.emptyMovie(header(for: format).movie)), to: partial)
            } else {
                try write(partial, as: format, try attempts(format), progress: progress)
            }
        }
    }

    /// Makes a file under another name in the same folder, and gives it its own once it is
    /// whole. A new one takes the place of no other.
    func place(_ path: String, isNew: Bool, _ make: (String) throws -> Void) throws {
        let place = URL(fileURLWithPath: path)
        let partial = place.deletingLastPathComponent().appendingPathComponent(".\(place.lastPathComponent).\(UUID().uuidString)").path
        defer { unlink(partial) }
        try make(partial)
        // The permissions a new file gets, or those of the file it replaces.
        var status = stat()
        if lstat(path, &status) == 0 {
            guard !isNew else { throw MovieError.exists }
            if stat(path, &status) == 0 { chmod(partial, status.st_mode & 0o7777) }
        }
        guard rename(partial, path) == 0 else { throw MovieError.unwritable }
    }

    /// Writes a file with what the first attempt that works puts in it. `progress` is told of
    /// each `step`, and of 1 once the file is whole.
    func write(_ path: String, as format: MovieFileFormat, _ attempts: [Attempt], step: Double = 0.01, progress: (Double) -> Bool) throws {
        let written = try write(format, attempts, step: step, progress: { progress(min($0, 0.99)) }) { try MediaWriter(url: path, container: format.container) }
        if format.hasMovieAtom { try Self.finish(path, header(for: format, tracks: written.tracks)) }
        guard progress(1) else { throw MovieError.cancelled }
    }

    /// The bytes of a QuickTime file of the movie.
    public func fileContents(progress: (Double) -> Bool = { _ in true }) throws -> Data {
        let format = MovieFileFormat.quickTime
        if isBlank { return Data(MovieAtoms.emptyMovie(header(for: format).movie)) }
        let written = try write(format, try attempts(format), progress: progress) { try MediaWriter(inMemory: format.container) }
        guard let block = written.writer.data else { throw MovieError.unwritable }
        var bytes = block.withUnsafeBytes { Data($0) }
        if let (offset, original) = MovieAtoms.movieAtom(of: HeldBytes(bytes)) {
            var atom = original
            let end = Int(offset) + atom.count, header = header(for: format, tracks: written.tracks)
            header.write(into: &atom)
            if end == bytes.count { header.writeNames(into: &atom) }
            bytes.replaceSubrange(Int(offset)..<end, with: atom)
        }
        return bytes
    }

    /// Whether there is nothing in it to write but what it says of itself.
    private var isBlank: Bool { tracks.allSatisfy(\.isEmpty) }

    /// A way to put tracks in a file: adds them to the engine's writer, and gives what writes
    /// them, and their headers in the order they are added.
    typealias Attempt = (MediaWriter) throws -> (parts: [any MovieWriterPart], headers: [MovieAtoms.Track])

    /// The movie's tracks as they are, where they and the container allow it, and otherwise
    /// encoded. Not every build of the engine's libraries has an encoder for H.264.
    private func attempts(_ format: MovieFileFormat) throws -> [Attempt] {
        let (kept, keys) = kept(for: format)
        guard !keys.isEmpty else { throw MovieError.unsupportedType }
        var options: [TimelineExporter.Options] = format.encodes ? [] : [.init()]
        options.append(.init(passthrough: .never, videoCodec: format.videoCodec, audioCodec: format.audioCodec))
        if format.videoCodec == .h264 { options.append(.init(passthrough: .never, videoCodec: .mpeg4Video, audioCodec: format.audioCodec)) }
        return options.map { options in
            { writer in
                let exporter = TimelineExporter(kept, options: options)
                let added = try exporter.addTracks(to: writer)
                return ([exporter], added.sorted { $0.value < $1.value }.compactMap { keys[$0.key]?.header })
            }
        }
    }

    /// The tracks a file of a type has, on a timeline of their own, by their keys there.
    func kept(for format: MovieFileFormat) -> (timeline: MediaTimeline, keys: [Int: MovieTrack]) {
        var kept = MediaTimeline(), keys: [Int: MovieTrack] = [:]
        for track in tracks where !track.isEmpty && (format.hasMovieAtom || track.isEnabled) && (format.hasVideo || track.isAudible) {
            guard var entry = timeline[track: track.key] else { continue }
            // A movie atom has the volume and the place of each track, so neither is needed
            // from the engine.
            if format.hasMovieAtom { (entry.volume, entry.displayMatrix) = (1, nil) }
            keys[kept.addTrack(copying: entry)] = track
        }
        return (kept, keys)
    }

    /// Writes the tracks, with the container a closure makes: the engine's writer, and the
    /// headers of the tracks in the order they are in the file.
    private func write(
        _ format: MovieFileFormat, _ attempts: [Attempt], step: Double = 0.01, progress: (Double) -> Bool, to container: () throws -> MediaWriter
    ) throws -> (writer: MediaWriter, tracks: [MovieAtoms.Track]) {
        var failure: Error = MovieError.unwritable, told = -1.0
        for attempt in attempts {
            do {
                let writer = try container()
                try writer.setTags(tags)
                if !artwork.isEmpty { try? writer.setArtwork(artwork.filter { ["image/jpeg", "image/png"].contains($0.mimeType) }) }
                if format.hasMovieAtom { try writer.setChapters(chapterRanges) }
                if let creation { try writer.setCreationTime(MediaTime(value: Int64(creation.timeIntervalSince1970.rounded()), timescale: 1)) }
                let (parts, headers) = try attempt(writer)
                guard !headers.isEmpty else { throw MovieError.unsupportedType }
                var remaining = parts, last = -1.0
                // The part that is furthest behind goes on.
                while let index = remaining.indices.min(by: { remaining[$0].progress < remaining[$1].progress }) {
                    if try !remaining[index].writeNext() { remaining.remove(at: index) }
                    // Told once in a while, so that being told costs little, and never less
                    // than before, when an attempt starts over.
                    let done = remaining.map(\.progress).min() ?? 1
                    guard done >= last + step else { continue }
                    last = done
                    told = max(told, done)
                    guard progress(told) else { throw MovieError.cancelled }
                }
                try writer.finish()
                return (writer, headers)
            } catch MovieError.cancelled {
                throw MovieError.cancelled
            } catch {
                failure = error
            }
        }
        throw MovieError(failure)
    }

    private var chapterRanges: [MediaChapter] {
        chapters.indices.map { index in
            let end = index + 1 < chapters.count ? chapters[index + 1].start : duration
            return MediaChapter(title: chapters[index].title, range: MediaTimeRange(start: chapters[index].start.mediaTime, end: end.mediaTime))
        }
    }

    /// What the engine leaves out of a movie atom, for the tracks in a file.
    private func header(for format: MovieFileFormat, tracks: [MovieAtoms.Track] = []) -> MovieAtoms {
        var atoms = MovieAtoms()
        (atoms.movie.creation, atoms.movie.modification, atoms.movie.timeScale) = (creation, modification, timeScale)
        (atoms.movie.preferredRate, atoms.movie.preferredVolume) = (preferredRate, preferredVolume)
        if format == .quickTime {
            // The specification MP4 files follow has no such fields.
            func units(_ time: MovieTime) -> Int64 { time.isNumeric ? time.scaled(to: timeScale).value : 0 }
            (atoms.movie.previewStart, atoms.movie.previewDuration) = (units(previewRange.start), units(previewRange.duration))
            (atoms.movie.selectionStart, atoms.movie.selectionDuration) = (units(storedSelection.start), units(storedSelection.duration))
            (atoms.movie.poster, atoms.movie.current) = (units(posterTime), units(currentTime))
        }
        atoms.tracks = tracks
        return atoms
    }

    /// Puts a header's fields in a file the engine has finished.
    private static func finish(_ path: String, _ header: MovieAtoms) throws {
        guard let file = OpenFile(path: path), let (offset, original) = MovieAtoms.movieAtom(of: file) else { throw MovieError.unwritable }
        var atom = original
        header.write(into: &atom)
        if offset + Int64(original.count) == file.count { header.writeNames(into: &atom) }
        let descriptor = open(path, O_WRONLY | O_CLOEXEC)
        guard descriptor >= 0 else { throw MovieError.unwritable }
        defer { close(descriptor) }
        var written = 0
        while written < atom.count {
            let count = atom[written...].withUnsafeBytes { pwrite(descriptor, $0.baseAddress, $0.count, off_t(offset) + off_t(written)) }
            guard count > 0 else { throw MovieError.unwritable }
            written += count
        }
    }

    private static func save(_ data: Data, to path: String) throws {
        do { try data.write(to: URL(fileURLWithPath: path)) } catch { throw MovieError.unwritable }
    }
}

extension MovieTrack {
    /// What the engine leaves out of the track's part of a movie atom.
    var header: MovieAtoms.Track {
        var header = MovieAtoms.Track()
        (header.isEnabled, header.usage, header.creation, header.modification) = (isEnabled, usage, creation, modification)
        (header.layer, header.alternateGroup, header.volume) = (layer, alternateGroup, isAudible ? volume : 0)
        (header.matrix, header.width, header.height) = (matrix, size.width, size.height)
        (header.mediaCreation, header.mediaModification, header.quality) = (mediaCreation, mediaModification, quality)
        header.name = displayName
        return header
    }
}

extension MovieError {
    /// What went wrong while writing, by the engine's error.
    fileprivate init(_ error: Error) {
        switch error {
        case let error as MovieError: self = error
        case VideoCodecError.unsupportedCodec, AudioCodecError.unsupportedCodec, MediaFilesError.unsupportedFormat: self = .noCodec
        default: self = .unwritable
        }
    }
}
