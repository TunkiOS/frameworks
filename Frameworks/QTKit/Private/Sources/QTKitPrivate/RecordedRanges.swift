import MediaCore

/// The stretches of time a file has, end to end.
///
/// Starting, pausing, going on and stopping are all the start or the end of one. Where one is
/// falls out of a sample's time, so it doesn't matter in which order streams bring theirs.
struct RecordedRanges {
    private enum Last {
        /// The next sample starts one.
        case next
        case open(MediaTime)
        case none
    }

    private var closed: [(start: MediaTime, end: MediaTime)] = []
    private var last: Last

    /// Starts at a time, or with the next sample.
    init(from start: MediaTime?) { last = start.map(Last.open) ?? .next }

    var isOpen: Bool { if case .none = last { false } else { true } }

    /// Whether it has begun.
    var hasStarted: Bool { if case .next = last { !closed.isEmpty } else { !closed.isEmpty || isOpen } }

    /// When the last stretch ended. Nil while one is open.
    var end: MediaTime? { isOpen ? nil : closed.last?.end }

    /// Starts the stretch that waits for a sample.
    mutating func begin(at time: MediaTime) { if case .next = last { last = .open(max(time, closed.last?.end ?? time)) } }

    mutating func pause(at time: MediaTime) {
        if case .open(let start) = last { closed.append((start, max(start, time))) }
        last = .none
    }

    /// Starts another, at a time or with the next sample.
    mutating func resume(at time: MediaTime?) {
        guard !isOpen else { return }
        last = time.map { .open(max($0, closed.last?.end ?? $0)) } ?? .next
    }

    private var all: [(start: MediaTime, end: MediaTime?)] {
        let ended = closed.map { (start: $0.start, end: Optional($0.end)) }
        if case .open(let start) = last { return ended + [(start, nil)] }
        return ended
    }

    /// The parts of a time range that are in the file, and where they are there.
    func parts(from start: MediaTime, to end: MediaTime) -> [(start: MediaTime, end: MediaTime, place: MediaTime)] {
        var parts: [(start: MediaTime, end: MediaTime, place: MediaTime)] = [], before = MediaTime.zero
        for range in all {
            let first = max(start, range.start), last = range.end.map { min(end, $0) } ?? end
            if first < last { parts.append((first, last, before + (first - range.start))) }
            if let end = range.end { before = before + (end - range.start) }
        }
        return parts
    }

    /// Where a picture goes, which isn't cut in two: in the stretch its middle is in.
    func place(ofPictureFrom start: MediaTime, to end: MediaTime) -> MediaTime? {
        let middle = start + MediaTime(seconds: (end - start).seconds / 2, timescale: 1_000_000_000)
        var before = MediaTime.zero
        for range in all {
            if middle >= range.start, range.end.map({ middle < $0 }) ?? true { return before + (max(start, range.start) - range.start) }
            if let end = range.end { before = before + (end - range.start) }
        }
        return nil
    }

    /// How much of the file there is once a time has come.
    func length(at time: MediaTime) -> MediaTime {
        all.reduce(MediaTime.zero) { length, range in
            let end = range.end.map { min($0, time) } ?? time
            return end > range.start ? length + (end - range.start) : length
        }
    }

    /// The time at which the open stretch makes the file so long.
    func time(ofLength length: MediaTime) -> MediaTime? {
        guard case .open(let start) = last else { return nil }
        return start + (length - closed.reduce(MediaTime.zero) { $0 + ($1.end - $1.start) })
    }
}
