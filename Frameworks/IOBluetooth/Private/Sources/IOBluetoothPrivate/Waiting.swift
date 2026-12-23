import Foundation

/// Holds a value for one thread at a time.
final class Guarded<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Value
    init(_ value: Value) { self.value = value }
    func callAsFunction<Answer>(_ body: (inout Value) throws -> Answer) rethrows -> Answer {
        lock.lock()
        defer { lock.unlock() }
        return try body(&value)
    }
}

/// Does something that calls back when it is done, and waits for that. It always calls back: the radio ends what takes too long.
public func waiting<Answer: Sendable>(_ begin: (@escaping @Sendable (Answer) -> Void) -> Void) -> Answer {
    let answer = Guarded<Answer?>(nil), isDone = DispatchSemaphore(value: 0)
    begin { value in
        answer { $0 = value }
        isDone.signal()
    }
    isDone.wait()
    return answer { $0! }
}
