import Foundation
import MediaCore
import MediaFiles
import MediaPlayback
import PixelBuffers

/// Makes a QuickTime movie of a file whose format or codecs AV Foundation doesn't play.
///
/// The manual page of `qtmodernizer`, Apple's tool for the same, says what is done: a file
/// that plays is left alone, only the tracks that don't are converted, tracks that are
/// neither sound nor pictures are kept, and no file is written over.
public final class MovieModernizer: Sendable {
    public enum Format: String, Sendable {
        /// With AAC sound.
        case h264 = "OutputFormat_H264"
        /// With uncompressed sound.
        case proRes422 = "OutputFormat_AppleProRes422", proRes4444 = "OutputFormat_AppleProRes4444"
    }

    /// `format` is asked for once the work starts. Nil is one that isn't known.
    public static func task(from source: URL, to destination: URL, format: @escaping () -> Format?) -> MovieTask {
        MovieTask { task in
            let movie = try Movie(opening: MovieLocation(source))
            guard needs(movie, container: Container(source)) else { return .notRequired }
            guard let format = format() else { throw MovieError.unsupportedType }
            let path = try MovieExportSession.path(for: destination)
            guard task.begin() else { return .cancelled }
            try movie.modernize(as: format, to: path, progress: task.proceed)
            return .succeeded
        }
    }

    /// Whether a file has to be converted for AV Foundation to play it.
    public static func isNeeded(for source: URL) throws -> Bool {
        needs(try Movie(opening: MovieLocation(source)), container: Container(source))
    }

    static func needs(_ movie: Movie, container: Container) -> Bool {
        switch container {
        case .unreadable: true
        case .avi: movie.tracks.contains { $0.isVideo && $0.codec != "jpeg" || $0.isAudible && !$0.plays }
        case .other: movie.tracks.contains { ($0.isVideo || $0.isAudible) && !$0.plays }
        }
    }

    /// What a file's first bytes say it is, as far as it matters here.
    enum Container: Equatable {
        /// Matroska, WebM, Flash, Ogg and Windows Media, which AV Foundation doesn't open.
        case unreadable
        /// It opens these, and plays Motion JPEG in them but not H.264 or MPEG-4.
        case avi
        case other

        init(_ url: URL) {
            self.init(url.isFileURL ? OpenFile(path: url.path)?.bytes(at: 0, count: 12) ?? [] : [])
        }

        init(_ bytes: [UInt8]) {
            let signatures: [[UInt8]] = [[0x1A, 0x45, 0xDF, 0xA3], Array("FLV".utf8), Array("OggS".utf8), [0x30, 0x26, 0xB2, 0x75, 0x8E, 0x66, 0xCF, 0x11]]
            if signatures.contains(where: { bytes.starts(with: $0) }) {
                self = .unreadable
            } else if bytes.starts(with: Array("RIFF".utf8)), bytes.count >= 12, bytes[8..<12].elementsEqual("AVI ".utf8) {
                self = .avi
            } else {
                self = .other
            }
        }
    }
}

extension MovieTrack {
    /// The codecs AV Foundation's `AVAssetTrack.isPlayable` says yes to on macOS 27, for
    /// files made with each. It says no to Animation, Cinepak, Graphics, JPEG 2000, MPEG-1,
    /// PNG, Sorenson, Video (`rpza`) and VP9.
    private static let playable: Set<String> = [
        "avc1", "hvc1", "av01", "mp4v", "mp2v", "h263", "jpeg", "apco", "apcs", "apcn", "apch", "ap4h", "ap4x",
        "dvc ", "dvcp", "2vuy", "v210", "raw ",
        "mp4a", "alac", ".mp3", ".mp2", "ac-3", "ec-3", "Opus", "fLaC", "ulaw", "alaw", "ima4", "lpcm", "fl32", "fl64", "in24", "in32", "sowt", "twos",
    ]

    /// Whether AV Foundation plays its codec. One without a code isn't known to.
    var plays: Bool { Self.playable.contains(codec) || codec.hasPrefix("ms\0") }

    /// Whether a new file keeps it as it is: what a QuickTime file can't hold is converted.
    fileprivate var isKept: Bool { !(isVideo || isAudible) || plays && !["av01", "Opus", "fLaC"].contains(codec) }
}

extension Movie {
    /// Writes a new QuickTime file with the tracks that don't play converted.
    func modernize(as format: MovieModernizer.Format, to path: String, progress: @escaping (Double) -> Bool) throws {
        // The engine has no encoder for it, and nothing else is written in its place.
        guard format != .proRes4444 || !tracks.contains(where: { $0.isVideo && !$0.isKept }) else { throw MovieError.noCodec }
        let (kept, keys) = kept(for: .quickTime)
        // First only those that have to be. If the file can't hold the others after all, or
        // their edits need them encoded, then all.
        let attempts: [Attempt] = [false, true].map { convertsAll in
            { writer in
                var parts: [any MovieWriterPart] = [], headers: [MovieAtoms.Track] = []
                for entry in kept.tracks {
                    guard let track = keys[entry.id] else { continue }
                    var header = track.header
                    let converts = !track.isKept || convertsAll && (track.isVideo || track.isAudible)
                    if converts, track.isVideo, format != .h264 {
                        parts.append(try Self.proRes(entry, writer))
                        header.proRes = "apcn"
                    } else {
                        var alone = MediaTimeline()
                        _ = alone.addTrack(copying: entry)
                        // Text and the like is always kept, or left out where the engine can't
                        // write it, as time codes.
                        let isPlain = !track.isVideo && !track.isAudible
                        let exporter = TimelineExporter(alone, options: .init(
                            passthrough: converts ? .never : isPlain ? .whenPossible : .required, videoCodec: .h264, audioCodec: format == .h264 ? .aac : .linearPCM
                        ))
                        guard try !exporter.addTracks(to: writer).isEmpty else { continue }
                        parts.append(exporter)
                    }
                    headers.append(header)
                }
                return (parts, headers)
            }
        }
        try place(path, isNew: true) { partial in
            try write(partial, as: .quickTime, attempts, step: 0, progress: progress)
        }
    }

    /// A track's pictures as ProRes 422, at their own size and in their own colors.
    private static func proRes(_ entry: MediaTimeline.Track, _ writer: MediaWriter) throws -> PictureEncoding {
        var alone = MediaTimeline()
        let key = alone.addTrack(copying: entry), reader = try TimelineReader(alone)
        guard let source = entry.segments.lazy.compactMap({ segment -> VideoFormat? in
            guard case .media(let source, let id) = segment.content, case .video(let video)? = try? MediaReader(source: source).track(id)?.format else { return nil }
            return video
        }).first, let format = PixelFormat(ffmpegName: "yuv422p10le") else { throw MovieError.unsupportedType }
        var color = source.color
        // As the engine takes colors that don't say which matrix they have.
        if [.unspecified, .identity].contains(color.matrix) { color.matrix = source.height >= 720 && color.matrix == .unspecified ? .bt709 : .smpte170M }
        color.range = .video
        return try PictureEncoding(
            writer, .init(codec: .proRes422, width: max(source.width & ~1, 2), height: max(source.height & ~1, 2), pixelFormat: format, color: color,
                          pixelAspect: source.pixelAspectRatio),
            language: entry.language, until: alone.duration,
            picture: { try reader.picture(at: $0, track: key)?.image as? PixelBuffer },
            change: { try reader.pictureTime(after: $0, track: key) }
        )
    }
}
