import Foundation

/// Something that knows a time: a clock, or a timebase that follows one.
public protocol MediaTimeSource: AnyObject, Sendable {
    var time: MediaTime { get }
    /// What the source follows, or nil for a clock.
    var mediaSource: (any MediaTimeSource)? { get }
}

/// A straight line from the time of one source to that of another.
public struct MediaTimeLine: Sendable, Equatable {
    public var rate: Double
    /// Two times that are the same moment.
    public var anchor: MediaTime
    public var sourceAnchor: MediaTime

    public init(rate: Double, anchor: MediaTime, sourceAnchor: MediaTime) { (self.rate, self.anchor, self.sourceAnchor) = (rate, anchor, sourceAnchor) }

    public func time(at source: MediaTime) -> MediaTime {
        guard source.isNumeric else { return .invalid }
        if rate == 0 { return anchor }
        return anchor + (source - sourceAnchor).multiplied(by: rate)
    }

    /// The other direction. There is none if the time stands still.
    public func sourceTime(at time: MediaTime) -> MediaTime {
        guard time.isNumeric, rate != 0 else { return .invalid }
        return sourceAnchor + (time - anchor).multiplied(by: 1 / rate)
    }
}

/// A time that a program starts, stops and moves, and that follows another in between.
public final class MediaTimebase: MediaTimeSource, @unchecked Sendable {
    /// What a change did, for those who want to know.
    public struct Change: OptionSet, Sendable {
        public var rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let jumped = Change(rawValue: 1), rateChanged = Change(rawValue: 2)
    }

    private struct State {
        var source: any MediaTimeSource
        var line: MediaTimeLine
        var followers: [Follower] = []
        var alarms: [ObjectIdentifier: MediaTime?] = [:]
    }

    private struct Follower { weak var timebase: MediaTimebase? }

    private static let badTime = MediaError(-12748), badArgument = MediaError(-12749)
    private let lock = NSLock()
    private var state: State
    /// Told of changes to this timebase or one it follows, after they are made.
    private let changed: @Sendable (MediaTimebase, Change) -> Void

    public init(source: any MediaTimeSource, changed: @escaping @Sendable (MediaTimebase, Change) -> Void = { _, _ in }) {
        (state, self.changed) = (State(source: source, line: MediaTimeLine(rate: 0, anchor: .zero, sourceAnchor: source.time)), changed)
        (source as? MediaTimebase)?.addFollower(self)
    }

    private func addFollower(_ timebase: MediaTimebase) {
        lock.withLock { state.followers = state.followers.filter { $0.timebase != nil } + [Follower(timebase: timebase)] }
    }

    private func removeFollower(_ timebase: MediaTimebase) {
        lock.withLock { state.followers.removeAll { $0.timebase === timebase || $0.timebase == nil } }
    }

    public var line: MediaTimeLine { lock.withLock { state.line } }
    public var source: any MediaTimeSource { lock.withLock { state.source } }
    public var mediaSource: (any MediaTimeSource)? { source }
    public var rate: Double { line.rate }

    /// The rate against the clock at the end of the chain.
    public var effectiveRate: Double { rate * ((source as? MediaTimebase)?.effectiveRate ?? 1) }

    public var time: MediaTime {
        let (source, line) = lock.withLock { (state.source, state.line) }
        return line.rate == 0 ? line.anchor : line.time(at: source.time)
    }

    /// The time in a scale, or as it is if the scale isn't above 0.
    public func time(scale: Int32, _ rounding: MediaTime.Rounding) -> MediaTime { scale > 0 ? time.converted(to: scale, rounding) : time }

    // MARK: Changes

    public func setRate(_ rate: Double) {
        let now = source.time
        set(MediaTimeLine(rate: rate, anchor: time, sourceAnchor: now), isMove: false)
    }

    public func setTime(_ time: MediaTime) throws(MediaError) {
        guard time.isNumeric else { throw Self.badTime }
        set(MediaTimeLine(rate: rate, anchor: time, sourceAnchor: source.time), isMove: true)
    }

    /// Sets the time that goes with one of the source, and the rate too if there is one.
    public func setAnchor(_ time: MediaTime, source sourceTime: MediaTime, rate: Double? = nil) throws(MediaError) {
        guard time.isNumeric, sourceTime.isNumeric else { throw Self.badArgument }
        set(MediaTimeLine(rate: rate ?? self.rate, anchor: time, sourceAnchor: sourceTime), isMove: true)
    }

    /// Follows another source from now on, with the same time and rate.
    public func setSource(_ source: any MediaTimeSource) throws(MediaError) {
        for link in sequence(first: source, next: { $0.mediaSource }) where link === self { throw Self.badArgument }
        let oldRate = effectiveRate, time = time
        let old = lock.withLock {
            let old = state.source
            state.source = source
            state.line = MediaTimeLine(rate: state.line.rate, anchor: time, sourceAnchor: source.time)
            return old
        }
        (old as? MediaTimebase)?.removeFollower(self)
        (source as? MediaTimebase)?.addFollower(self)
        tell(effectiveRate == oldRate ? [] : .rateChanged)
    }

    private func set(_ line: MediaTimeLine, isMove: Bool) {
        let old = self.line, now = source.time
        lock.withLock { state.line = line }
        var change = Change()
        if isMove {
            let distance = line.time(at: now) - old.time(at: now)
            // While the time runs, a move that no one can see is none.
            if !distance.isNumeric || (old.rate == 0 ? distance.value != 0 : abs(distance.seconds) > 1e-6) { change.insert(.jumped) }
        }
        if line.rate != old.rate { change.insert(.rateChanged) }
        tell(change)
    }

    private func tell(_ change: Change) {
        if !change.isEmpty { changed(self, change) }
        let followers = lock.withLock { state.followers }
        for follower in followers {
            guard let timebase = follower.timebase else { continue }
            timebase.tell(timebase.rate == 0 ? [] : change)
        }
    }

    // MARK: Alarms

    /// What to do with a timer: how many seconds of the clock are left, or nil if it isn't to go off now.
    public typealias Wait = Double?

    public func addAlarm(_ id: ObjectIdentifier) { lock.withLock { if state.alarms[id] == nil { state.alarms[id] = .some(nil) } } }

    public func removeAlarm(_ id: ObjectIdentifier) throws(MediaError) {
        if lock.withLock({ state.alarms.removeValue(forKey: id) }) == nil { throw Self.badArgument }
    }

    /// Sets when an alarm goes off, which is at once for a time that has passed.
    public func setAlarm(_ id: ObjectIdentifier, at time: MediaTime) throws(MediaError) -> Wait {
        guard time.isNumeric, lock.withLock({ state.alarms[id] != nil }) else { throw Self.badArgument }
        lock.withLock { state.alarms[id] = .some(time) }
        guard let left = wait(until: time) else { return nil }
        return max(left, 0)
    }

    public func hasAlarm(_ id: ObjectIdentifier) -> Bool { lock.withLock { state.alarms[id] != nil } }

    /// How long an alarm waits after a change.
    ///
    /// QUIRK: one whose time was jumped over doesn't go off. Observed on macOS 27.0; alarmJumpedOver pins it.
    public func waitAfterChange(_ id: ObjectIdentifier) -> Wait {
        guard let time = lock.withLock({ state.alarms[id] ?? nil }), let left = wait(until: time), left >= 0 else { return nil }
        return left
    }

    /// Seconds of the clock until a time, below 0 if it has passed, or nil if the time stands still.
    private func wait(until time: MediaTime) -> Double? {
        let rate = effectiveRate
        let left = (time - self.time).seconds
        if rate == 0 { return left <= 0 ? left : nil }
        return left / rate
    }
}

/// How two sources go together.
public enum MediaSync {
    /// A source and all it follows, the clock last.
    private static func chain(_ source: any MediaTimeSource) -> [any MediaTimeSource] { Array(sequence(first: source, next: { $0.mediaSource })) }

    /// The first source that both follow, or the clock of each if there is none: clocks of one computer go alike.
    private static func meeting(_ first: any MediaTimeSource, _ second: any MediaTimeSource) -> (up: [MediaTimebase], down: [MediaTimebase]) {
        let one = chain(first), other = chain(second)
        let common = one.first { candidate in other.contains { $0 === candidate } }
        func path(_ chain: [any MediaTimeSource]) -> [MediaTimebase] { chain.prefix { $0 !== common }.compactMap { $0 as? MediaTimebase } }
        return (path(one), path(other))
    }

    /// The line from a common source to the end of a path below it.
    private static func line(down path: [MediaTimebase]) -> MediaTimeLine? {
        guard var result = path.last?.line else { return nil }
        for timebase in path.dropLast().reversed() {
            let next = timebase.line
            result = MediaTimeLine(rate: result.rate * next.rate, anchor: next.anchor, sourceAnchor: result.sourceTime(at: next.sourceAnchor))
        }
        return result
    }

    public static func convert(_ time: MediaTime, from first: any MediaTimeSource, to second: any MediaTimeSource) -> MediaTime {
        guard time.isNumeric else { return .invalid }
        let (up, down) = meeting(first, second)
        func descend(_ time: MediaTime) -> MediaTime {
            guard let line = line(down: down) else { return time }
            // Where one in between stands still there is no single line, but the time is still known.
            return line.sourceAnchor.isNumeric ? line.time(at: time) : down.reversed().reduce(time) { $1.line.time(at: $0) }
        }
        guard let way = line(down: up) else { return descend(time) }
        guard way.rate != 0, way.sourceAnchor.isNumeric else { return .invalid }
        // One line for the whole way rounds only once.
        var anchor = descend(way.sourceAnchor)
        // QUIRK: over more than one step the result is in nanoseconds, even for whole numbers. Observed on macOS 27.0; convertingBack pins it.
        if up.count + down.count > 1, anchor.isNumeric { anchor = anchor.converted(to: 1_000_000_000) }
        return MediaTimeLine(rate: down.reduce(1) { $0 * $1.rate } / way.rate, anchor: anchor, sourceAnchor: way.anchor).time(at: time)
    }

    /// The rate of one source as the other sees it. It isn't a number if the other stands still.
    public static func rate(of first: any MediaTimeSource, relativeTo second: any MediaTimeSource) -> Double {
        let (up, down) = meeting(first, second)
        let divisor = down.reduce(1) { $0 * $1.rate }
        return divisor == 0 ? .nan : up.reduce(1) { $0 * $1.rate } / divisor
    }
}

/// The units in which the system counts time, as a fraction of nanoseconds.
public struct MediaTimeUnits: Sendable {
    public var numerator: Int64
    public var denominator: Int64
    public init(numerator: Int64, denominator: Int64) { (self.numerator, self.denominator) = (numerator, denominator) }

    private static func scale(_ value: Int64, _ factor: Int64, _ divisor: Int64) -> Int64 {
        let product = value.multipliedFullWidth(by: factor)
        // More than fits can only come from units that are no time at all.
        guard divisor > 0, product.high.magnitude < divisor.magnitude else { return 0 }
        return divisor.dividingFullWidth(product).quotient
    }

    public func time(units: UInt64) -> MediaTime {
        MediaTime(value: Self.scale(Int64(bitPattern: units), numerator, denominator), scale: 1_000_000_000)
    }

    public func units(of time: MediaTime) -> UInt64 {
        guard time.isNumeric else { return 0 }
        return UInt64(bitPattern: Self.scale(time.converted(to: 1_000_000_000).value, denominator, numerator))
    }
}
