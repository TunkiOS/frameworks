/// When a sample is shown, for how long, and when it is decoded.
public struct MediaSampleTiming: Sendable, Equatable {
    public var duration: MediaTime
    public var presentation: MediaTime
    public var decode: MediaTime

    public init(duration: MediaTime, presentation: MediaTime, decode: MediaTime) {
        (self.duration, self.presentation, self.decode) = (duration, presentation, decode)
    }

    public static let invalid = MediaSampleTiming(duration: .invalid, presentation: .invalid, decode: .invalid)
}

/// The times of the samples of a buffer: one for each, or one for the first when all others follow evenly.
public struct MediaSampleTimings: Sendable, Equatable {
    public static let missing = MediaError(-12736), outOfRange = MediaError(-12734), badCount = MediaError(-12738)

    public let count: Int
    public let entries: [MediaSampleTiming]

    public init(count: Int, entries: [MediaSampleTiming]) throws(MediaError) {
        try Self.checkCount(entries.count, of: count)
        (self.count, self.entries) = (count, entries)
    }

    /// Whether a number of entries is right for a number of samples: none, one or as many.
    public static func checkCount(_ entries: Int, of count: Int) throws(MediaError) {
        guard entries == 0 || (count > 0 && (entries == 1 || entries == count)) else { throw badCount }
    }

    public func timing(at index: Int) throws(MediaError) -> MediaSampleTiming {
        if entries.isEmpty { throw Self.missing }
        guard (0..<count).contains(index) else { throw Self.outOfRange }
        if entries.count > 1 || count == 1 { return entries[index] }
        let first = entries[0], delay = first.duration.multiplied(by: Int32(clamping: index))
        // One entry says nothing of the order in which more samples are decoded.
        return MediaSampleTiming(duration: first.duration, presentation: first.presentation + delay, decode: .invalid)
    }

    /// The sum of all durations.
    public var duration: MediaTime {
        guard let first = entries.first else { return .zero }
        return entries.count == 1 ? first.duration.multiplied(by: Int32(clamping: count)) : entries.dropFirst().reduce(first.duration) { $0 + $1.duration }
    }

    private static func least(_ times: [MediaTime]) -> MediaTime {
        times.filter(\.isValid).reduce(nil) { least, time in least.map { .minimum($0, time) } ?? time } ?? .invalid
    }

    /// The earliest time that a sample is shown.
    public var presentation: MediaTime { Self.least(entries.map(\.presentation)) }
    public var decode: MediaTime { Self.least(entries.map(\.decode)) }

    /// The times of some of the samples, which are even if these are.
    public func timings(from first: Int, count: Int) throws(MediaError) -> MediaSampleTimings {
        if entries.isEmpty || count == 0 { return try MediaSampleTimings(count: count, entries: []) }
        guard entries.count > 1 else { return try MediaSampleTimings(count: count, entries: [try timing(at: first)]) }
        return try MediaSampleTimings(count: count, entries: Array(entries[first..<first + count]))
    }
}

/// How the times of a buffer change on the way out: parts that aren't shown, a speed, and a new start.
public struct MediaSampleOutput: Sendable, Equatable {
    public var trimmedAtStart: MediaTime?
    public var trimmedAtEnd: MediaTime?
    public var speed: Double
    public var isReversed: Bool
    /// The time that is set for the first sample.
    public var presentation: MediaTime?

    public init(trimmedAtStart: MediaTime? = nil, trimmedAtEnd: MediaTime? = nil, speed: Double = 1, isReversed: Bool = false,
                presentation: MediaTime? = nil) {
        (self.trimmedAtStart, self.trimmedAtEnd, self.speed) = (trimmedAtStart, trimmedAtEnd, speed)
        (self.isReversed, self.presentation) = (isReversed, presentation)
    }

    private var isTrimmed: Bool { trimmedAtStart != nil || trimmedAtEnd != nil }
    private func atSpeed(_ time: MediaTime) -> MediaTime { speed == 1 || speed == 0 ? time : time.multiplied(by: 1 / speed) }

    public func duration(of timings: MediaSampleTimings) -> MediaTime {
        var duration = timings.duration
        if let trimmedAtStart { duration = duration - trimmedAtStart }
        if let trimmedAtEnd { duration = duration - trimmedAtEnd }
        return atSpeed(duration)
    }

    public func presentation(of timings: MediaSampleTimings) -> MediaTime {
        if let presentation { return presentation }
        // QUIRK: what is played backwards starts where it would have ended. Observed on macOS 27.0; outputBackwards pins it.
        if isReversed { return timings.presentation + timings.duration }
        return trimmedAtStart.map { timings.presentation + $0 } ?? timings.presentation
    }

    /// The times of every sample, or only of the first if the others follow evenly.
    public func entries(of timings: MediaSampleTimings) throws(MediaError) -> [MediaSampleTiming] {
        guard let first = timings.entries.first else { throw MediaSampleTimings.missing }
        if !isTrimmed, speed == 1, presentation == nil, !isReversed { return timings.entries }
        let count = isTrimmed ? timings.count : timings.entries.count
        let start = trimmedAtStart.map { timings.presentation + $0 }, end = trimmedAtEnd.map { timings.presentation + timings.duration - $0 }
        // The first sample stays where it is, or goes where the program said, and all others keep their distance to it.
        let origin = start.map { MediaTime.maximum(first.presentation, $0) } ?? first.presentation, target = presentation ?? origin
        var result: [MediaSampleTiming] = []
        for index in 0..<count {
            var timing = try timings.timing(at: index)
            let last = timing.presentation + timing.duration
            if let start { timing.presentation = .maximum(timing.presentation, start) }
            if isTrimmed {
                let visible = (end.map { MediaTime.minimum(last, $0) } ?? last) - timing.presentation
                timing.duration = visible.compare(.zero) < 0 ? .zero : visible
            }
            if isReversed { timing.presentation = timing.presentation + timing.duration }
            timing.duration = atSpeed(timing.duration)
            let distance = timing.presentation - origin
            if speed != 1 {
                timing.presentation = distance.compare(.zero) == 0 ? target : target + atSpeed(distance)
            } else if presentation != nil {
                timing.presentation = timing.presentation + (target - origin)
            }
            if presentation != nil, timing.decode.isValid { timing.decode = timing.decode + (target - origin) }
            result.append(timing)
        }
        return result
    }
}

/// The sizes of the samples of a buffer: one for each, or one for all.
public struct MediaSampleSizes: Sendable, Equatable {
    public static let missing = MediaError(-12735)

    public let count: Int
    public let entries: [Int]

    public init(count: Int, entries: [Int]) throws(MediaError) {
        try MediaSampleTimings.checkCount(entries.count, of: count)
        (self.count, self.entries) = (count, entries)
    }

    /// 0 for a sample that isn't there or has no size.
    public func size(at index: Int) -> Int {
        guard (0..<max(count, 0)).contains(index), let first = entries.first else { return 0 }
        return entries.count == 1 ? first : entries[index]
    }

    public var total: Int { entries.count == 1 ? entries[0] * count : entries.reduce(0, +) }

    /// Where the bytes of some samples are, and their sizes.
    public func part(from first: Int, count: Int) throws(MediaError) -> (offset: Int, sizes: MediaSampleSizes) {
        if count == 0 { return (0, try MediaSampleSizes(count: 0, entries: [])) }
        guard let size = entries.first else { throw Self.missing }
        if entries.count == 1 { return (size * first, try MediaSampleSizes(count: count, entries: entries)) }
        return (entries[..<first].reduce(0, +), try MediaSampleSizes(count: count, entries: Array(entries[first..<first + count])))
    }
}
