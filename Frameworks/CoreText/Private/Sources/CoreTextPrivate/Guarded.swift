import Foundation

/// A value that one thread at a time can use.
public final class Guarded<Value>: @unchecked Sendable {
    private var value: Value
    private let lock = NSRecursiveLock()

    /// A value to be used that way.
    public init(_ value: Value) { self.value = value }

    /// Uses the value, which no one else does meanwhile.
    public func callAsFunction<Result>(_ body: (inout Value) throws -> Result) rethrows -> Result {
        lock.lock()
        defer { lock.unlock() }
        return try body(&value)
    }
}
