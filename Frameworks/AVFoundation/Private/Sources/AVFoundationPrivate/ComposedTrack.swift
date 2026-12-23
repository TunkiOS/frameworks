import MediaCore
import MediaFiles
import MediaPlayback

/// A track of a composition, with the movies its segments are from.
public struct ComposedTrack: Sendable {
    public var id: Int
    /// Four characters: `vide`, `soun`.
    public var type: String
    public var segments: [EditSegment]
    public var movies: [Int: MovieContents]
    public var isEnabled = true, volume = 1.0
    public var language: String?, matrix: DisplayMatrix?
    public init(id: Int, type: String, segments: [EditSegment], movies: [Int: MovieContents]) {
        (self.id, self.type, self.segments, self.movies) = (id, type, segments, movies)
    }

    /// The tracks as something to play or to read, and the numbers they have in it. Media that can't be opened is left empty.
    public static func timeline(_ tracks: [ComposedTrack]) -> (timeline: MediaTimeline, tracks: [Int: Int]) {
        var timeline = MediaTimeline(), numbers: [Int: Int] = [:]
        for track in tracks {
            let kind: MediaType = switch track.type {
            case "vide": .video
            case "soun": .audio
            case "meta": .metadata
            default: .text
            }
            var made = MediaTimeline.Track(mediaType: kind)
            (made.isEnabled, made.volume, made.language, made.displayMatrix) = (track.isEnabled, track.volume, track.language, track.matrix)
            for segment in track.segments {
                if let media = segment.media, let movie = track.movies[media.movie], let source = movie.track(media.track) {
                    made.append(movie.source, track: source.stream, range: segment.source, duration: segment.target.duration)
                } else {
                    made.insertEmpty(at: segment.target.start, duration: segment.target.duration)
                }
            }
            numbers[track.id] = timeline.addTrack(copying: made)
        }
        return (timeline, numbers)
    }
    /// The coded samples of the track.
    public func samples(in range: MediaTimeRange) -> ComposedSamples {
        ComposedSamples(segments.compactMap { segment in
            segment.media.flatMap { movies[$0.movie] }.map { ($0, segment) }
        }, range: range)
    }
}
