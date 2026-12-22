import Foundation
import MediaCore
import MediaFiles
import MediaPlayback
import PixelBuffers

/// Exports a movie with a preset, on a thread of its own.
///
/// A movie is for one thread at a time, and the program may go on playing and editing this
/// one. So what is exported is a copy, made here on the movie's thread: it has a timeline
/// and tracks of its own, and shares only the files, which are read at places given with
/// each read and stay open for as long as either needs them.
public final class MovieExportSession: Sendable {
    public let preset: MovieExportPreset
    public let task: MovieTask
    /// What the file has, for people to read.
    public let summary: String

    /// Throws when there is nothing to export, or the file can't go where it is to.
    public init(_ movie: Movie, _ preset: MovieExportPreset, to destination: URL) throws {
        guard movie.loadState == .complete else { throw MovieError.invalid }
        guard preset.fits(movie) else { throw MovieError.unsupportedType }
        let path = try Self.path(for: destination)
        let copy = movie.copy(), plan = MovieExportPlan(preset, for: copy)
        self.preset = preset
        summary = plan.summary
        task = MovieTask { task in
            guard task.begin() else { return .cancelled }
            try copy.export(plan, preset, to: path, progress: task.proceed)
            return .succeeded
        }
    }

    /// The path of a file that can be made: in a folder there is, and not there yet.
    static func path(for url: URL) throws -> String {
        guard url.isFileURL, !url.path.isEmpty else { throw MovieError.unwritable }
        var status = stat()
        if lstat(url.path, &status) == 0 { throw MovieError.exists }
        guard access(url.deletingLastPathComponent().path, W_OK) == 0 else { throw MovieError.unwritable }
        return url.path
    }
}

extension Movie {
    /// Writes a new file with one track of the movie's picture, as it is shown, and one of
    /// its sound, mixed. Its titles, artwork and chapters go with them; its text doesn't.
    func export(_ plan: MovieExportPlan, _ preset: MovieExportPreset, to path: String, progress: @escaping (Double) -> Bool) throws {
        try place(path, isNew: true) { partial in
            try write(partial, as: preset.format, [{ writer in try self.parts(plan, preset, writer) }], step: 0, progress: progress)
        }
    }

    private func parts(_ plan: MovieExportPlan, _ preset: MovieExportPreset, _ writer: MediaWriter) throws -> ([any MovieWriterPart], [MovieAtoms.Track]) {
        var parts: [any MovieWriterPart] = [], headers: [MovieAtoms.Track] = []
        var header = MovieAtoms.Track()
        let now = Date()
        (header.creation, header.modification, header.mediaCreation, header.mediaModification) = (now, now, now, now)
        if let picture = plan.picture, let reader = pictureReader()?.reader {
            let size = MovieSize(width: Double(picture.width), height: Double(picture.height))
            parts.append(try PictureEncoding(
                writer, .init(codec: .h264, width: picture.width, height: picture.height, color: .encodedRGB, bitRate: picture.bitRate,
                              profile: preset.video?.profile, maximumRate: preset.video?.maximumRate),
                until: reader.timeline.duration,
                picture: { time in
                    do { return try self.picture(at: MovieTime(time), size: size).buffer } catch MovieError.noPicture { return nil }
                },
                change: { try reader.pictureTime(after: $0) }
            ))
            (header.width, header.height, header.volume) = (size.width, size.height, 0)
            headers.append(header)
        }
        if let sound = plan.sound {
            var heard = MediaTimeline()
            for track in tracks where track.isEnabled && track.isAudible && !track.isEmpty {
                if let entry = timeline[track: track.key] { _ = heard.addTrack(copying: entry) }
            }
            parts.append(try SoundEncoding(writer, heard, sampleRate: sound.sampleRate, channels: sound.channels, bitRate: sound.bitRate))
            (header.width, header.height, header.volume) = (0, 0, 1)
            headers.append(header)
        }
        return (parts, headers)
    }
}
