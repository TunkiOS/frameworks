import MediaCore

/// A part of a composition's track: some of a movie's track, or nothing.
public struct EditSegment: Equatable, Sendable {
    /// Where the media is from. Nil where the segment is empty.
    public struct Media: Equatable, Sendable {
        /// What the composition knows the movie by.
        public var movie: Int
        public var track: Int
        public init(movie: Int, track: Int) { (self.movie, self.track) = (movie, track) }
    }
    public var media: Media?
    public var source, target: MediaTimeRange
    public init(media: Media?, source: MediaTimeRange, target: MediaTimeRange) { (self.media, self.source, self.target) = (media, source, target) }

    static func empty(_ target: MediaTimeRange) -> EditSegment { EditSegment(media: nil, source: .invalid, target: target) }

    /// Where a time of the composition is in the media. It is kept to the billionth where the media doesn't run at its own rate.
    public func sourceTime(at time: MediaTime) -> MediaTime {
        guard media != nil else { return .invalid }
        let into = time - target.start
        guard source.duration != target.duration, target.duration > .zero else { return source.start + into }
        return source.start + MediaTime(seconds: into.seconds * source.duration.seconds / target.duration.seconds, timescale: 1_000_000_000)
    }
    /// The part of the segment in a range of the composition.
    func cut(to range: MediaTimeRange) -> EditSegment? {
        let start = max(target.start, range.start), end = min(target.end, range.end)
        guard start < end else { return nil }
        let common = MediaTimeRange(start: start, end: end)
        guard common != target else { return self }
        guard media != nil else { return .empty(common) }
        return EditSegment(media: media, source: MediaTimeRange(start: sourceTime(at: common.start), end: sourceTime(at: common.end)), target: common)
    }
    func moved(by time: MediaTime) -> EditSegment {
        var moved = self
        if time != .zero { moved.target.start = target.start + time }
        return moved
    }
}

/// The segments of a composition's track, which follow each other from zero on.
public struct EditList: Equatable, Sendable {
    public var segments: [EditSegment] = []
    public init(_ segments: [EditSegment] = []) { self.segments = segments }

    public var duration: MediaTime { segments.last?.target.end ?? .zero }

    /// What is in a range, and moved so that the range starts at zero.
    public func part(_ range: MediaTimeRange) -> [EditSegment] {
        segments.compactMap { $0.cut(to: range)?.moved(by: -range.start) }
    }

    /// Puts segments that start at zero at a time, or at the end for an invalid one. What was there comes after them. The place up to
    /// a time past the end is left empty.
    public mutating func insert(_ inserted: [EditSegment], lasting length: MediaTime, at time: MediaTime) {
        let end = duration, time = time.isNumeric ? time : end
        guard length > .zero else { return }
        if time > end {
            segments.append(.empty(MediaTimeRange(start: end, end: time)))
        }
        let before = segments.compactMap { $0.cut(to: MediaTimeRange(start: .zero, end: time)) }
        let after = segments.compactMap { $0.cut(to: MediaTimeRange(start: time, end: max(end, time))) }
        segments = before + inserted.map { $0.moved(by: time) } + after.map { $0.moved(by: length) }
        joinEmpty()
    }
    /// Makes one of empty segments that follow each other.
    private mutating func joinEmpty() {
        segments = segments.reduce(into: []) { joined, segment in
            if segment.media == nil, let last = joined.last, last.media == nil {
                joined[joined.count - 1].target = MediaTimeRange(start: last.target.start, end: segment.target.end)
            } else {
                joined.append(segment)
            }
        }
    }
    /// Leaves a range empty and moves what was there after it. Past the end it does nothing.
    public mutating func insertEmpty(_ range: MediaTimeRange) {
        guard range.start < duration, range.duration.isNumeric else { return }
        insert([.empty(MediaTimeRange(start: .zero, duration: range.duration))], lasting: range.duration, at: range.start)
    }
    /// Takes a range out, and moves what comes after it to its start.
    public mutating func remove(_ range: MediaTimeRange) {
        let end = duration
        guard range.duration > .zero, range.start < end else { return }
        let stop = min(range.end, end)
        let before = segments.compactMap { $0.cut(to: MediaTimeRange(start: .zero, end: range.start)) }
        let after = segments.compactMap { $0.cut(to: MediaTimeRange(start: stop, end: end)) }
        segments = before + after.map { $0.moved(by: range.start - stop) }
        joinEmpty()
    }
    /// Makes a range last longer or shorter.
    public mutating func scale(_ range: MediaTimeRange, to length: MediaTime) {
        let end = duration
        guard range.duration > .zero, length > .zero, range.start < end else { return }
        let range = MediaTimeRange(start: range.start, end: min(range.end, end))
        let rate = length.seconds / range.duration.seconds, scale = max(length.timescale, range.duration.timescale)
        func scaled(_ time: MediaTime) -> MediaTime {
            if time == range.end { return range.start + length }
            return time == range.start ? time : range.start + MediaTime(seconds: (time - range.start).seconds * rate, timescale: scale)
        }
        let before = segments.compactMap { $0.cut(to: MediaTimeRange(start: .zero, end: range.start)) }
        let middle = segments.compactMap { $0.cut(to: range) }.map { segment in
            var segment = segment
            segment.target = MediaTimeRange(start: scaled(segment.target.start), end: scaled(segment.target.end))
            return segment
        }
        let after = segments.compactMap { $0.cut(to: MediaTimeRange(start: range.end, end: end)) }
        segments = before + middle + after.map { $0.moved(by: length - range.duration) }
    }

    /// The segment at a time: the last one from its end on.
    public func segment(at time: MediaTime) -> EditSegment? {
        guard time.isNumeric else { return nil }
        return segments.last { $0.target.start <= time } ?? segments.first
    }

    /// What keeps segments from being a track.
    public enum Fault: Sendable { case notContiguous, duration, sourceStart, sourceDuration }
    /// The first thing wrong with the segments, if any.
    public var fault: Fault? {
        var end = MediaTime.zero
        for segment in segments {
            guard segment.target.start == end else { return .notContiguous }
            guard segment.target.duration.isNumeric, segment.target.duration > .zero else { return .duration }
            if segment.media != nil {
                guard segment.source.start.isNumeric, segment.source.start >= .zero else { return .sourceStart }
                guard segment.source.duration.isNumeric, segment.source.duration > .zero else { return .sourceDuration }
            }
            end = segment.target.end
        }
        return nil
    }
}
