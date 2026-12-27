// NSLocking's Swift API, for NSLock, NSRecursiveLock, NSCondition and any
// other class with a lock and an unlock. Apple's library exports no symbol
// for it: a program has its own copy.

extension NSLocking {
    /// Runs a closure with the lock held, and gives what it returns. The lock is released when it throws too.
    @_alwaysEmitIntoClient
    public func withLock<R>(_ body: () throws -> R) rethrows -> R {
        self.lock()
        defer { self.unlock() }
        return try body()
    }
}
