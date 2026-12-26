// A value threads share, one at a time.
import Darwin

final class Locked<Value>: @unchecked Sendable {
    private var value: Value
    private let lock = UnsafeMutablePointer<os_unfair_lock>.allocate(capacity: 1)

    init(_ value: Value) {
        self.value = value
        lock.initialize(to: os_unfair_lock())
    }

    deinit { lock.deallocate() }

    func with<Result>(_ body: (inout Value) -> Result) -> Result {
        os_unfair_lock_lock(lock)
        defer { os_unfair_lock_unlock(lock) }
        return body(&value)
    }
}
