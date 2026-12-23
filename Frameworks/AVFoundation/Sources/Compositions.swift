import AVFoundationPrivate
import Foundation
import MediaCore

@objc(AVFXEdits) final class TrackEdits: NSObject, NSCopying {
    private(set) var list = EditList()
    private var locations: [URL] = [], opened: [Int: OpenMovie] = [:], missing: Set<Int> = []

    func copy(with zone: NSZone? = nil) -> Any {
        let copy = TrackEdits()
        (copy.list, copy.locations, copy.opened) = (list, locations, opened)
        return copy
    }
    private func number(_ location: URL, _ movie: OpenMovie? = nil) -> Int {
        let number = locations.firstIndex(of: location) ?? locations.count
        if number == locations.count { locations.append(location) }
        if let movie { opened[number] = movie }
        return number
    }
    private func movie(_ number: Int) -> OpenMovie? {
        if let movie = opened[number] { return movie }
        guard !missing.contains(number) else { return nil }
        let location = locations[number]
        guard let movie = OpenMovie.open(location.isFileURL ? location.path : location.absoluteString, loader: nil, fault: nil) else {
            missing.insert(number)
            return nil
        }
        opened[number] = movie
        return movie
    }
    /// The movies that the segments are from, as far as they can be opened.
    var movies: [Int: MovieContents] {
        Set(list.segments.compactMap(\.media?.movie)).reduce(into: [:]) { $0[$1] = movie($1)?.contents }
    }

    @objc var count: Int { list.segments.count }
    @objc var duration: CMTime { list.duration.cm }
    @objc(segment:track:mapping:) func segment(_ index: Int, track: UnsafeMutablePointer<Int32>?, mapping: UnsafeMutablePointer<CMTimeMapping>?) -> URL? {
        let segment = list.segments[index]
        track?.pointee = Int32(segment.media?.track ?? 0)
        mapping?.pointee = CMTimeMapping(source: segment.source.cm, target: segment.target.cm)
        return segment.media.map { locations[$0.movie] }
    }
    @objc(indexAt:) func index(at time: CMTime) -> Int {
        list.segment(at: MediaTime(time)).flatMap { segment in list.segments.firstIndex { $0.target == segment.target } } ?? -1
    }
    @objc(append:track:mapping:) func append(_ location: URL?, track: Int32, mapping: CMTimeMapping) {
        let media = location.map { EditSegment.Media(movie: number($0), track: Int(track)) }
        list.segments.append(EditSegment(media: media, source: MediaTimeRange(mapping.source), target: MediaTimeRange(mapping.target)))
    }
    @objc var fault: Int {
        switch list.fault {
        case nil: 0
        case .notContiguous: 1
        case .duration: 2
        case .sourceStart: 3
        case .sourceDuration: 4
        }
    }
    @objc(insert:track:location:at:) func insert(_ range: CMTimeRange, track: OpenTrack, location: URL, at time: CMTime) {
        let range = MediaTimeRange(range), media = EditSegment.Media(movie: number(location, track.movie), track: track.value.id)
        let segment = EditSegment(media: media, source: range, target: MediaTimeRange(start: .zero, duration: range.duration))
        list.insert([segment], lasting: range.duration, at: MediaTime(time))
    }
    @objc(insert:edits:at:) func insert(_ range: CMTimeRange, edits: TrackEdits, at time: CMTime) {
        let range = MediaTimeRange(range)
        let segments = edits.list.part(range).map { segment in
            var segment = segment
            if let media = segment.media { segment.media = .init(movie: number(edits.locations[media.movie], edits.opened[media.movie]), track: media.track) }
            return segment
        }
        list.insert(segments, lasting: range.duration, at: MediaTime(time))
    }
    @objc(insertEmpty:) func insertEmpty(_ range: CMTimeRange) { list.insertEmpty(MediaTimeRange(range)) }
    @objc(remove:) func remove(_ range: CMTimeRange) { list.remove(MediaTimeRange(range)) }
    @objc(scale:to:) func scale(_ range: CMTimeRange, to duration: CMTime) { list.scale(MediaTimeRange(range), to: MediaTime(duration)) }

    private func source(_ media: EditSegment.Media?) -> OpenTrack? {
        media.flatMap { media in movie(media.movie)?.tracks.first { $0.value.id == media.track } }
    }
    @objc var sources: [OpenTrack] {
        var seen: [EditSegment.Media] = []
        for case let media? in list.segments.map(\.media) where !seen.contains(media) { seen.append(media) }
        return seen.compactMap(source)
    }
    @objc(meanOfRates:) func mean(ofRates isPictures: Bool) -> Double {
        var sum = 0.0, length = 0.0
        for segment in list.segments {
            guard let track = source(segment.media) else { continue }
            sum += (isPictures ? track.rate : track.bitRate) * segment.source.duration.seconds
            length += segment.target.duration.seconds
        }
        return length > 0 ? sum / length : 0
    }
    @objc(sampleTimeAt:) func sampleTime(at time: CMTime) -> CMTime {
        let time = MediaTime(time)
        guard let segment = list.segment(at: time), let track = source(segment.media) else { return CMTime() }
        let found = track.source.sampleTime(track: track.value.id, at: segment.sourceTime(at: time))
        guard found.isNumeric, segment.source.duration.seconds > 0 else { return CMTime() }
        guard segment.source.duration != segment.target.duration else { return (segment.target.start + (found - segment.source.start)).cm }
        let into = (found - segment.source.start).seconds * segment.target.duration.seconds / segment.source.duration.seconds
        return (segment.target.start + MediaTime(seconds: into, timescale: 1_000_000_000)).cm
    }
}

@objc(AVFXRamps) final class TrackRamps: NSObject, NSCopying {
    private(set) var ramps = VolumeRamps()
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = TrackRamps()
        copy.ramps = ramps
        return copy
    }
    @objc var isEmpty: Bool { ramps.ramps.isEmpty }
    @objc(from:to:over:) func add(from start: Float, to end: Float, over range: CMTimeRange) -> Bool { ramps.ramp(from: start, to: end, over: MediaTimeRange(range)) }
    @objc(set:at:) func set(_ volume: Float, at time: CMTime) { _ = ramps.set(volume, at: MediaTime(time)) }
    @objc(at:from:to:range:) func ramp(at time: CMTime, from start: UnsafeMutablePointer<Float>?, to end: UnsafeMutablePointer<Float>?, range: UnsafeMutablePointer<CMTimeRange>?) -> Bool {
        guard let ramp = ramps.ramp(at: MediaTime(time)) else { return false }
        start?.pointee = ramp.from
        end?.pointee = ramp.to
        range?.pointee = ramp.range.cm
        return true
    }
}

/// What Swift needs of the tracks that the Objective-C half makes. The names are theirs.
@objc protocol TrackParts {
    var core: OpenTrack? { get }
}
@objc protocol ComposedTrackParts {
    var edits: TrackEdits? { get }
}

@objc(AVFXFilm) final class Film: NSObject {
    let timeline: MediaTimeline
    /// The numbers of the tracks in the timeline, by their own.
    let numbers: [Int: Int]
    /// What the coded samples of the tracks come from.
    enum Origin { case movie(MovieContents), edits(ComposedTrack) }
    let origins: [Int: Origin]

    private init(_ made: (timeline: MediaTimeline, tracks: [Int: Int]), _ origins: [Int: Origin]) { (timeline, numbers, self.origins) = (made.timeline, made.tracks, origins) }

    @objc(filmOf:) static func film(of tracks: [AVAssetTrack]) -> Film? {
        var composed: [ComposedTrack] = [], opened: [Int] = [], movie: MovieContents?, origins: [Int: Origin] = [:]
        for track in tracks {
            let id = Int(track.trackID)
            if track is AVCompositionTrack {
                guard let edits = unsafeBitCast(track, to: ComposedTrackParts.self).edits else { continue }
                var made = ComposedTrack(id: id, type: track.mediaType.rawValue, segments: edits.list.segments, movies: edits.movies)
                (made.isEnabled, made.volume, made.language) = (track.isEnabled, Double(track.preferredVolume), track.languageCode)
                let turn = track.preferredTransform
                made.matrix = DisplayMatrix(a: turn.a, b: turn.b, c: turn.c, d: turn.d, x: turn.tx, y: turn.ty)
                composed.append(made)
                origins[id] = .edits(made)
            } else if let core = unsafeBitCast(track, to: TrackParts.self).core {
                movie = core.source
                opened.append(id)
                origins[id] = .movie(core.source)
            }
        }
        if let movie { return Film(movie.timeline(tracks: opened), origins) }
        return composed.isEmpty ? nil : Film(ComposedTrack.timeline(composed), origins)
    }
    @objc var duration: CMTime { timeline.duration.cm }
}
