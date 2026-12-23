import Foundation

/// A queue of media buffers, in the order they come or in one of their own, which tells programs when it gets full or empty.
public final class MediaBufferQueue<Buffer>: @unchecked Sendable {
    /// What the queue asks about a buffer. Where a question is missing, no buffer has an answer.
    public struct Questions {
        public var decode: ((Buffer) -> MediaTime)?
        public var presentation: ((Buffer) -> MediaTime)?
        public var duration: (Buffer) -> MediaTime
        public var isReady: ((Buffer) -> Bool)?
        /// Below 0 if the first comes before the second.
        public var compare: ((Buffer, Buffer) -> Int)?
        public var size: ((Buffer) -> Int)?

        public init(duration: @escaping (Buffer) -> MediaTime) { self.duration = duration }
    }

    /// When a trigger goes off. The numbers are those of the interface.
    public enum Condition: Equatable {
        case durationBelow(MediaTime), durationAtMost(MediaTime), durationAbove(MediaTime), durationAtLeast(MediaTime)
        case leastPresentationChanged, greatestPresentationChanged, dataReady, endReached, reset
        case countBelow(Int), countAbove(Int)

        public init(_ number: Int32, time: MediaTime) throws(MediaError) {
            guard (1...9).contains(number) else { throw MediaError(-12767) }
            guard number > 4 || time.isNumeric else { throw MediaError(-12765) }
            self = switch number {
            case 1: .durationBelow(time)
            case 2: .durationAtMost(time)
            case 3: .durationAbove(time)
            case 4: .durationAtLeast(time)
            case 5: .leastPresentationChanged
            case 6: .greatestPresentationChanged
            case 7: .dataReady
            case 8: .endReached
            default: .reset
            }
        }

        public init(_ number: Int32, count: Int) throws(MediaError) {
            switch number {
            case 10: self = .countBelow(count)
            case 11: self = .countAbove(count)
            default: throw MediaError(-12767)
            }
        }

        /// Whether the condition is a change, so that one can follow the other, and not a state.
        var isChange: Bool { self == .leastPresentationChanged || self == .greatestPresentationChanged }
    }

    private struct Trigger {
        var condition: Condition
        var isMet: Bool
        var action: (() -> Void)?
    }

    public static var missing: MediaError { MediaError(-12761) }
    private static var afterEnd: MediaError { MediaError(-12763) }
    private static var full: MediaError { MediaError(-12764) }
    private static var changedByTrigger: MediaError { MediaError(-12766) }

    // A trigger's action runs with the lock, and may ask the queue on the same thread.
    private let lock = NSRecursiveLock()
    private let capacity: Int
    private let questions: Questions
    private var buffers: [Buffer] = []
    private var hasEnd = false
    private var wasReset = false
    private var isTriggering = false
    private var triggers: [Int: Trigger] = [:]
    private var lastToken = 0
    private var least = MediaTime.invalid
    private var greatest = MediaTime.invalid
    private var validate: ((Buffer) -> Int32)?

    /// A queue without a limit if the capacity isn't above 0.
    public init(capacity: Int, questions: Questions) { (self.capacity, self.questions) = (capacity, questions) }

    // MARK: Buffers

    public func setValidation(_ validate: @escaping (Buffer) -> Int32) { lock.withLock { self.validate = validate } }

    private func change<Result>(_ body: () throws(MediaError) -> Result) throws(MediaError) -> Result {
        lock.lock()
        defer { lock.unlock() }
        if isTriggering { throw Self.changedByTrigger }
        return try body()
    }

    public func enqueue(_ buffer: Buffer) throws(MediaError) {
        try change { () throws(MediaError) in
            if hasEnd { throw Self.afterEnd }
            if capacity > 0, buffers.count >= capacity { throw Self.full }
            if let code = validate?(buffer), code != 0 { throw MediaError(code) }
            // Those that are equal stay in the order they came.
            let index = questions.compare.map { compare in buffers.lastIndex { compare($0, buffer) <= 0 }.map { $0 + 1 } ?? 0 }
            buffers.insert(buffer, at: index ?? buffers.count)
            runTriggers()
        }
    }

    /// Takes the first buffer. One that isn't ready stays, if only ready ones are asked for.
    public func dequeue(onlyIfReady: Bool = false) -> Buffer? {
        try? change { () throws(MediaError) in
            guard let first = buffers.first, !onlyIfReady || isReady(first) else { return nil }
            buffers.removeFirst()
            runTriggers()
            return first
        }
    }

    public func markEnd() throws(MediaError) {
        try change { () throws(MediaError) in
            hasEnd = true
            runTriggers()
        }
    }

    /// Takes all buffers and lets new ones in after an end. The removed ones are returned.
    @discardableResult
    public func reset() throws(MediaError) -> [Buffer] {
        try change { () throws(MediaError) in
            let removed = buffers
            (buffers, hasEnd, wasReset) = ([], false, true)
            runTriggers()
            wasReset = false
            return removed
        }
    }

    /// Looks at the triggers again, since a buffer's data came.
    public func dataBecameReady(where isBuffer: (Buffer) -> Bool) {
        lock.withLock { if !isTriggering, buffers.contains(where: isBuffer) { runTriggers() } }
    }

    private func isReady(_ buffer: Buffer) -> Bool { questions.isReady?(buffer) ?? true }

    // MARK: What is in it

    public var all: [Buffer] { lock.withLock { buffers } }
    public var first: Buffer? { lock.withLock { buffers.first } }
    public var count: Int { lock.withLock { buffers.count } }
    public var containsEnd: Bool { lock.withLock { hasEnd } }
    public var isAtEnd: Bool { lock.withLock { hasEnd && buffers.isEmpty } }
    public var duration: MediaTime { lock.withLock { buffers.reduce(.zero) { $0 + questions.duration($1) } } }
    public var size: Int { lock.withLock { questions.size.map { size in buffers.reduce(0) { $0 + size($1) } } ?? 0 } }
    public var firstDecode: MediaTime { lock.withLock { buffers.first.flatMap { questions.decode?($0) } ?? .invalid } }
    public var firstPresentation: MediaTime { lock.withLock { buffers.first.flatMap { questions.presentation?($0) } ?? .invalid } }
    public var leastDecode: MediaTime { lock.withLock { extreme(questions.decode, MediaTime.minimum) } }
    public var leastPresentation: MediaTime { lock.withLock { extreme(questions.presentation, MediaTime.minimum) } }
    public var greatestPresentation: MediaTime { lock.withLock { extreme(questions.presentation, MediaTime.maximum) } }

    /// The latest time that a buffer ends.
    public var end: MediaTime {
        lock.withLock { extreme(questions.presentation.map { time in { [questions] in time($0) + questions.duration($0) } }, MediaTime.maximum) }
    }

    /// The least or greatest valid time. The caller has the lock.
    private func extreme(_ time: ((Buffer) -> MediaTime)?, _ choose: (MediaTime, MediaTime) -> MediaTime) -> MediaTime {
        guard let time else { return .invalid }
        return buffers.map(time).filter(\.isValid).reduce(nil) { chosen, next in chosen.map { choose($0, next) } ?? next } ?? .invalid
    }

    // MARK: Triggers

    /// Whether a condition is met. What changed is told by the caller, who has the lock.
    private func isMet(_ condition: Condition, leastChanged: Bool, greatestChanged: Bool) -> Bool {
        switch condition {
        case .durationBelow(let time): duration.compare(time) < 0
        case .durationAtMost(let time): duration.compare(time) <= 0
        case .durationAbove(let time): duration.compare(time) > 0
        case .durationAtLeast(let time): duration.compare(time) >= 0
        case .leastPresentationChanged: leastChanged
        case .greatestPresentationChanged: greatestChanged
        case .dataReady: buffers.first.map(isReady) ?? false
        case .endReached: hasEnd && buffers.isEmpty
        case .reset: wasReset
        case .countBelow(let count): buffers.count < count
        case .countAbove(let count): buffers.count > count
        }
    }

    /// Runs the actions of the conditions that came to be met. The caller has the lock.
    private func runTriggers() {
        let (oldLeast, oldGreatest) = (least, greatest)
        (least, greatest) = (leastPresentation, greatestPresentation)
        var actions: [() -> Void] = []
        for token in triggers.keys.sorted() {
            guard var trigger = triggers[token] else { continue }
            let wasMet = trigger.isMet
            trigger.isMet = isMet(trigger.condition, leastChanged: least != oldLeast, greatestChanged: greatest != oldGreatest)
            if trigger.isMet, !wasMet || trigger.condition.isChange, let action = trigger.action { actions.append(action) }
            // QUIRK: after a reset the trigger goes off but isn't met. Observed on macOS 27.0; triggerOfTimesAfterReset pins it.
            if trigger.condition.isChange, wasReset { trigger.isMet = false }
            triggers[token] = trigger
        }
        run(actions)
    }

    private func run(_ actions: [() -> Void]) {
        isTriggering = true
        defer { isTriggering = false }
        for action in actions { action() }
    }

    /// Adds a trigger, whose action gets the token. It runs at once if the condition is met already.
    @discardableResult
    public func addTrigger(_ condition: Condition, tokenOut: (Int) -> Void = { _ in }, action: ((_ token: Int) -> Void)?) -> Int {
        lock.withLock {
            lastToken += 1
            let token = lastToken, isMet = isMet(condition, leastChanged: false, greatestChanged: false)
            triggers[token] = Trigger(condition: condition, isMet: isMet, action: action.map { action in { action(token) } })
            tokenOut(token)
            if isMet, let action, !isTriggering { run([{ action(token) }]) }
            return token
        }
    }

    public func removeTrigger(_ token: Int) throws(MediaError) {
        if lock.withLock({ triggers.removeValue(forKey: token) }) == nil { throw MediaError(-12768) }
    }

    /// Whether the condition of a trigger was met after the last change.
    public func testTrigger(_ token: Int) -> Bool { lock.withLock { triggers[token]?.isMet ?? false } }
}
