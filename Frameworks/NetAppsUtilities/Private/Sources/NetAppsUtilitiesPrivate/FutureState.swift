import Foundation

/// How a future ended.
public struct Outcome<Value, Failure> {
    public var value: Value?, failure: Failure?, isCanceled: Bool
    public init(value: Value? = nil, failure: Failure? = nil, isCanceled: Bool = false) {
        (self.value, self.failure, self.isCanceled) = (value, failure, isCanceled)
    }
}

/// Whether a future has ended, and who waits for that.
public final class FutureState<Value, Failure>: @unchecked Sendable {
    public typealias Handler = (Outcome<Value, Failure>) -> Void

    private let lock = NSLock()
    private var ended: Outcome<Value, Failure>?, waiting: [Handler] = [], start: (() -> Void)?

    public init() {}
    /// Runs the block when somebody first waits, unless it has ended before. Nobody may wait yet.
    public func startWhenWanted(_ start: @escaping () -> Void) { lock.withLock { self.start = start } }

    public var outcome: Outcome<Value, Failure>? { lock.withLock { ended } }

    /// Ends it if it hasn't, and says whether it did.
    @discardableResult
    public func end(_ outcome: Outcome<Value, Failure>) -> Bool {
        let handlers: [Handler]? = lock.withLock {
            guard ended == nil else { return nil }
            defer { (waiting, start) = ([], nil) }
            ended = outcome
            return waiting
        }
        handlers?.forEach { $0(outcome) }
        return handlers != nil
    }

    /// Calls the handler at the end, or at once if that was before.
    public func wait(_ handler: @escaping Handler) {
        let (outcome, start) = lock.withLock {
            if ended == nil { waiting.append(handler) }
            defer { self.start = nil }
            return (ended, self.start)
        }
        if let outcome { handler(outcome) }
        start?()
    }
}

/// Something to wait for.
public typealias Waiting<Value, Failure> = (@escaping (Value?, Failure?) -> Void) -> Void

private final class Progress<Value>: @unchecked Sendable {
    let lock = NSLock()
    var results: [Value?], missing: Int, isOver = false
    init(_ count: Int) { (results, missing) = (Array(repeating: nil, count: count), count) }
}

/// Waits for all at once, and gives the results in their order, or the first failure as soon as there is one.
/// `result` turns one future's end into its part of the results, or else a failure.
public func combineAll<Value, Failure>(
    _ futures: [Waiting<Value, Failure>], result: @escaping (Value?, Failure?) -> (Value?, Failure?), done: @escaping ([Value], Failure?) -> Void
) {
    guard !futures.isEmpty else { return done([], nil) }
    let progress = Progress<Value>(futures.count)
    for (index, wait) in futures.enumerated() {
        wait { value, failure in
            let (value, failure) = result(value, failure)
            let isOver = progress.lock.withLock {
                guard !progress.isOver else { return false }
                progress.results[index] = value
                progress.missing -= 1
                progress.isOver = failure != nil || progress.missing == 0
                return progress.isOver
            }
            if isOver { done(failure == nil ? progress.results.compactMap { $0 } : [], failure) }
        }
    }
}

/// Waits for one after the other, and gives the last one's value, or the first failure.
public func chainAll<Value, Failure>(_ futures: [Waiting<Value, Failure>], last: Value?, done: @escaping (Value?, Failure?) -> Void) {
    guard let first = futures.first else { return done(last, nil) }
    first { value, failure in
        if let failure { done(nil, failure) } else { chainAll(Array(futures.dropFirst()), last: value, done: done) }
    }
}
