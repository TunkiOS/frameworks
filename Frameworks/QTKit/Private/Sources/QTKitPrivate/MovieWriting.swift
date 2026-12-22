import Foundation
import MediaCore
import MediaFiles
import MediaPlayback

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
        let place = URL(fileURLWithPath: path)
        let partial = place.deletingLastPathComponent().appendingPathComponent(".\(place.lastPathComponent).\(UUID().uuidString)").path
        defer { unlink(partial) }
        if isBlank, format.hasMovieAtom {
            try Self.save(Data(MovieAtoms.emptyMovie(header(for: format).movie)), to: partial)
        } else {
            let written = try write(format, progress: progress) { try MediaWriter(url: partial, container: format.container) }
            if format.hasMovieAtom { try Self.finish(partial, header(for: format, tracks: written.tracks)) }
        }
        // The permissions a new file gets, or those of the file it replaces.
        var status = stat()
        if stat(path, &status) == 0 { chmod(partial, status.st_mode & 0o7777) }
        guard rename(partial, path) == 0 else { throw MovieError.unwritable }
    }

    /// The bytes of a QuickTime file of the movie.
    public func fileContents(progress: (Double) -> Bool = { _ in true }) throws -> Data {
        let format = MovieFileFormat.quickTime
        if isBlank { return Data(MovieAtoms.emptyMovie(header(for: format).movie)) }
        let written = try write(format, progress: progress) { try MediaWriter(inMemory: format.container) }
        guard let block = written.writer.data else { throw MovieError.unwritable }
        var bytes = block.withUnsafeBytes { Data($0) }
        if let (offset, original) = MovieAtoms.movieAtom(of: HeldBytes(bytes)) {
            var atom = original
            header(for: format, tracks: written.tracks).write(into: &atom)
            bytes.replaceSubrange(Int(offset)..<Int(offset) + atom.count, with: atom)
        }
        return bytes
    }

    /// Whether there is nothing in it to write but what it says of itself.
    private var isBlank: Bool { tracks.allSatisfy(\.isEmpty) }

    /// Writes the tracks, with the container a closure makes: the engine's writer, and the
    /// movie's tracks in the order they are in the file.
    private func write(
        _ format: MovieFileFormat, progress: (Double) -> Bool, to container: () throws -> MediaWriter
    ) throws -> (writer: MediaWriter, tracks: [MovieTrack]) {
        var kept = MediaTimeline(), keys: [Int: MovieTrack] = [:]
        for track in tracks where !track.isEmpty && (format.hasMovieAtom || track.isEnabled) && (format.hasVideo || track.isAudible) {
            guard var entry = timeline[track: track.key] else { continue }
            // A movie atom has the volume and the place of each track, so neither is needed
            // from the engine.
            if format.hasMovieAtom { (entry.volume, entry.displayMatrix) = (1, nil) }
            keys[kept.addTrack(copying: entry)] = track
        }
        guard !keys.isEmpty else { throw MovieError.unsupportedType }
        // As the tracks are, where they and the container allow it, and otherwise encoded.
        // Not every build of the engine's libraries has an encoder for H.264.
        var attempts: [TimelineExporter.Options] = format.encodes ? [] : [.init()]
        attempts.append(.init(passthrough: .never, videoCodec: format.videoCodec, audioCodec: format.audioCodec))
        if format.videoCodec == .h264 { attempts.append(.init(passthrough: .never, videoCodec: .mpeg4Video, audioCodec: format.audioCodec)) }
        var failure: Error = MovieError.unwritable
        for options in attempts {
            do {
                let writer = try container()
                try writer.setTags(tags)
                if !artwork.isEmpty, format.container != "mov" { try? writer.setArtwork(artwork.filter { ["image/jpeg", "image/png"].contains($0.mimeType) }) }
                if format.hasMovieAtom { try writer.setChapters(chapterRanges) }
                if let creation { try writer.setCreationTime(MediaTime(value: Int64(creation.timeIntervalSince1970.rounded()), timescale: 1)) }
                let exporter = TimelineExporter(kept, options: options)
                let added = try exporter.addTracks(to: writer)
                guard !added.isEmpty else { throw MovieError.unsupportedType }
                var told = -1.0
                while try exporter.writeNext() {
                    // Told each hundredth, so that being told costs little.
                    guard exporter.progress >= told + 0.01 else { continue }
                    told = exporter.progress
                    guard progress(told) else { throw MovieError.cancelled }
                }
                try writer.finish()
                return (writer, added.sorted { $0.value < $1.value }.compactMap { keys[$0.key] })
            } catch MovieError.cancelled {
                throw MovieError.cancelled
            } catch {
                failure = error
            }
        }
        throw failure is MovieError ? failure : MovieError.unwritable
    }

    private var chapterRanges: [MediaChapter] {
        chapters.indices.map { index in
            let end = index + 1 < chapters.count ? chapters[index + 1].start : duration
            return MediaChapter(title: chapters[index].title, range: MediaTimeRange(start: chapters[index].start.mediaTime, end: end.mediaTime))
        }
    }

    /// What the engine leaves out of a movie atom, for the tracks in a file.
    private func header(for format: MovieFileFormat, tracks: [MovieTrack] = []) -> MovieAtoms {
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
        atoms.tracks = tracks.map { track in
            var header = MovieAtoms.Track()
            (header.isEnabled, header.usage, header.creation, header.modification) = (track.isEnabled, track.usage, track.creation, track.modification)
            (header.layer, header.alternateGroup, header.volume) = (track.layer, track.alternateGroup, track.isAudible ? track.volume : 0)
            (header.matrix, header.width, header.height) = (track.matrix, track.size.width, track.size.height)
            (header.mediaCreation, header.mediaModification, header.quality) = (track.mediaCreation, track.mediaModification, track.quality)
            return header
        }
        return atoms
    }

    /// Puts a header's fields in a file the engine has finished.
    private static func finish(_ path: String, _ header: MovieAtoms) throws {
        guard let file = OpenFile(path: path), let (offset, original) = MovieAtoms.movieAtom(of: file) else { throw MovieError.unwritable }
        var atom = original
        header.write(into: &atom)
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
