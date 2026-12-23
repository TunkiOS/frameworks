import Foundation

/// What a timer is doing.
public enum TimerPhase: UInt, Codable, Sendable {
    case unknown, stopped, paused, running

    public var isActive: Bool { self == .paused || self == .running }
}

/// How far a timer is. A running one knows when it will be over, so nothing has to count.
public struct TimerCourse: Codable, Equatable, Sendable {
    private enum Rest: Codable, Equatable, Sendable {
        case seconds(Double)
        case until(Date)
    }
    public private(set) var phase: TimerPhase
    public private(set) var duration: Double
    private var rest: Rest

    public init(phase: TimerPhase, duration: Double, now: Date) {
        (self.phase, self.duration) = (phase, duration)
        rest = switch phase {
        case .unknown: .seconds(0)
        case .stopped, .paused: .seconds(duration)
        case .running: .until(now + duration)
        }
    }

    /// The seconds that are left.
    public func left(at now: Date) -> Double {
        switch rest {
        case .seconds(let seconds): max(0, seconds)
        case .until(let end): max(0, end.timeIntervalSince(now))
        }
    }
    /// When a running one is over.
    public var end: Date? { if case .until(let end) = rest { end } else { nil } }

    /// Starts, pauses, goes on or stops. Stopping brings back all of its time.
    public mutating func move(to next: TimerPhase, now: Date) {
        guard next != phase else { return }
        let left = left(at: now)
        self = Self(phase: next, duration: duration, now: now)
        switch next {
        case .paused: rest = .seconds(left)
        case .running: rest = .until(now + left)
        case .unknown, .stopped: break
        }
    }
    /// Runs from the beginning.
    public mutating func restart(now: Date) { self = Self(phase: .running, duration: duration, now: now) }
    /// Changes how long it takes, which only a stopped one allows.
    public mutating func setDuration(_ duration: Double, now: Date) {
        if phase == .stopped { self = Self(phase: .stopped, duration: duration, now: now) }
    }
}
