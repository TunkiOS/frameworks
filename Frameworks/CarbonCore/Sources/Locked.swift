// A value threads share, one at a time, and one that each has its own of.
#if canImport(Darwin)
import Darwin
#else
import Foundation
#endif

final class Locked<Value>: @unchecked Sendable {
    private var value: Value
    #if canImport(Darwin)
    private let lock = UnsafeMutablePointer<os_unfair_lock>.allocate(capacity: 1)
    #else
    private let lock = NSLock()
    #endif

    init(_ value: Value) {
        self.value = value
        #if canImport(Darwin)
        lock.initialize(to: os_unfair_lock())
        #endif
    }

    #if canImport(Darwin)
    deinit { lock.deallocate() }
    #endif

    func with<Result>(_ body: (inout Value) -> Result) -> Result {
        #if canImport(Darwin)
        os_unfair_lock_lock(lock)
        defer { os_unfair_lock_unlock(lock) }
        #else
        lock.lock()
        defer { lock.unlock() }
        #endif
        return body(&value)
    }
}

/// A number each thread has its own of, 0 at first.
struct ThreadNumber: @unchecked Sendable {
    private let key: pthread_key_t
    init() {
        var key = pthread_key_t()
        pthread_key_create(&key, nil)
        self.key = key
    }
    var value: Int {
        get { Int(bitPattern: pthread_getspecific(key)) }
        nonmutating set { pthread_setspecific(key, UnsafeRawPointer(bitPattern: newValue)) }
    }
}
