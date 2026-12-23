import MediaCore

/// How loud a sound is as time goes on: settings that hold, and ramps between two volumes.
public struct VolumeRamps: Equatable, Sendable {
    public struct Ramp: Equatable, Sendable {
        public var from, to: Float
        /// A setting that holds has no end of its own: it lasts until the next ramp.
        public var range: MediaTimeRange
        var holds: Bool { !range.duration.isNumeric }
    }
    /// In order of time.
    public private(set) var ramps: [Ramp] = []
    public init() {}

    /// Holds a volume from a time on. False where a ramp is going on.
    public mutating func set(_ volume: Float, at time: MediaTime) -> Bool {
        insert(Ramp(from: volume, to: volume, range: MediaTimeRange(start: time, duration: .positiveInfinity)))
    }
    /// Goes from a volume to another. False where it would overlap another ramp.
    public mutating func ramp(from: Float, to: Float, over range: MediaTimeRange) -> Bool {
        insert(Ramp(from: from, to: to, range: range))
    }

    private mutating func insert(_ ramp: Ramp) -> Bool {
        let start = ramp.range.start, end = ramp.holds ? start : ramp.range.end
        for other in ramps where other.range.start != start || !other.holds {
            let otherEnd = other.holds ? other.range.start : other.range.end
            if other.range.start < end && start < otherEnd || other.range.start <= start && start < otherEnd { return false }
        }
        ramps.removeAll { $0.holds && $0.range.start == start }
        ramps.insert(ramp, at: ramps.firstIndex { $0.range.start > start } ?? ramps.count)
        return true
    }

    /// The ramp at a time, or the first after it. A setting that holds is given up to the ramp after it.
    public func ramp(at time: MediaTime) -> Ramp? {
        for (index, ramp) in ramps.enumerated() {
            var found = ramp
            if ramp.holds, index + 1 < ramps.count { found.range = MediaTimeRange(start: ramp.range.start, end: ramps[index + 1].range.start) }
            if !found.range.duration.isNumeric || time < found.range.end { return found }
        }
        return nil
    }

    /// How loud it is at a time: as it came before the first ramp, and as the last one left it after that one.
    public func volume(at time: MediaTime) -> Float {
        guard let ramp = ramps.last(where: { $0.range.start <= time }) else { return 1 }
        guard !ramp.holds, ramp.range.duration > .zero, time < ramp.range.end else { return ramp.to }
        let part = (time - ramp.range.start).seconds / ramp.range.duration.seconds
        return ramp.from + (ramp.to - ramp.from) * Float(part)
    }

    mutating func shift(by time: MediaTime) {
        for index in ramps.indices { ramps[index].range.start = ramps[index].range.start + time }
    }
}
