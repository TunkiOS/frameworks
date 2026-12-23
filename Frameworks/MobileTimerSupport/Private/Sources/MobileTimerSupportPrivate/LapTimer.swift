import Foundation

/// A stopwatch with laps. It knows when it started, so nothing has to count.
public struct LapTimer: Equatable, Sendable {
    public enum Phase: Int, Sendable { case stopped, paused, running }

    public private(set) var phase = Phase.stopped
    /// When it last started to run.
    public private(set) var start: Date?
    /// The seconds of this lap before that.
    public private(set) var offset = 0.0
    /// The seconds of this lap when they were last shown.
    public private(set) var shown = 0.0
    /// The seconds of the laps before this one.
    public private(set) var previous = 0.0
    public private(set) var laps: [Double] = []

    public init() {}
    public init(phase: Phase, start: Date?, offset: Double, shown: Double, previous: Double, laps: [Double]) {
        (self.phase, self.start, self.offset, self.shown, self.previous, self.laps) = (phase, start, offset, shown, previous, laps)
    }

    /// The seconds of this lap.
    public func lap(at now: Date) -> Double { offset + (start.map { now.timeIntervalSince($0) } ?? 0) }
    public func total(at now: Date) -> Double { previous + lap(at: now) }
    /// The seconds of the laps before one.
    public func total(before lap: Int) -> Double { laps.prefix(max(0, lap)).reduce(0, +) }

    // Each of these says whether it did something.

    public mutating func begin(now: Date) -> Bool {
        guard phase == .stopped else { return false }
        (phase, start) = (.running, now)
        return true
    }
    public mutating func pause(now: Date) -> Bool {
        guard phase == .running else { return false }
        (offset, phase, start) = (lap(at: now), .paused, nil)
        return true
    }
    public mutating func resume(now: Date) -> Bool {
        guard phase == .paused else { return false }
        (phase, start) = (.running, now)
        return true
    }
    public mutating func nextLap(now: Date) -> Bool {
        guard phase == .running else { return false }
        add(lap(at: now))
        (start, offset) = (now, 0)
        return true
    }
    /// Goes back to zero, without laps.
    public mutating func reset() -> Bool {
        guard phase != .stopped else { return false }
        self = Self()
        return true
    }
    /// Adds a lap of some seconds. The one that runs isn't touched.
    public mutating func add(_ lap: Double) {
        laps.append(lap)
        previous += lap
    }
    public mutating func clearLaps() { (laps, previous) = ([], 0) }
    /// Remembers what is shown.
    public mutating func show(now: Date) { shown = lap(at: now) }
}
