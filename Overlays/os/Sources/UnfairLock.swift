import os.lock

/// OSAllocatedUnfairLock: a lock and the state it guards in one
/// allocation. Its methods and initializers are compiled into callers, for
/// macOS's library has no symbols for them; the type, its
/// ownership test's enumeration and the lock flags are here.
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
@frozen public struct OSAllocatedUnfairLock<State>: @unchecked Sendable {
    @usableFromInline
    internal let __lock: ManagedBuffer<State, os_unfair_lock>

    /// A lock guarding `initialState`, which need not be `Sendable`: the
    /// caller makes sure the state is safe to share.
    @_alwaysEmitIntoClient
    public init(uncheckedState initialState: State) {
        __lock = .create(minimumCapacity: 1) { buffer in
            buffer.withUnsafeMutablePointerToElements { $0.initialize(to: .init()) }
            return initialState
        }
    }

    /// What precondition(_:) asserts of the calling thread.
    @frozen public enum Ownership: Hashable, Sendable, BitwiseCopyable {
        /// The calling thread holds the lock.
        case owner

        /// The calling thread does not hold the lock.
        case notOwner
    }
}

/// Options for taking an OSAllocatedUnfairLock.
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
public struct OSAllocatedUnfairLockFlags: OptionSet, RawRepresentable {
    /// The options' bits.
    public let rawValue: UInt32

    /// Options from their bits.
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    /// Spin while the owner runs, rather than block at once.
    public static let adaptiveSpin = OSAllocatedUnfairLockFlags(rawValue: 1 << 1)

    /// The os_unfair_lock flags these options make:
    /// OS_UNFAIR_LOCK_ADAPTIVE_SPIN is 0x40000.
    @usableFromInline
    internal var _translatedValue: __os_unfair_lock_flags_t {
        __os_unfair_lock_flags_t(rawValue: contains(.adaptiveSpin) ? 0x0004_0000 : 0)
    }
}

// Everything below is compiled into its callers and has no symbol here.

@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension OSAllocatedUnfairLock {
    /// Runs `body` on the state with the lock held, and gives its result.
    /// Neither has to be `Sendable`.
    @_alwaysEmitIntoClient
    public func withLockUnchecked<R>(_ body: (inout State) throws -> R) rethrows -> R {
        try __lock.withUnsafeMutablePointers { state, unfair in
            os_unfair_lock_lock(unfair)
            defer { os_unfair_lock_unlock(unfair) }
            return try body(&state.pointee)
        }
    }

    /// Runs `body` on the state with the lock held, and gives its result.
    @_alwaysEmitIntoClient
    public func withLock<R: Sendable>(_ body: @Sendable (inout State) throws -> R) rethrows -> R {
        try withLockUnchecked(body)
    }

    /// Runs `body` as withLockUnchecked(_:) does, unless another thread has
    /// the lock: then it gives nil at once.
    @_alwaysEmitIntoClient
    public func withLockIfAvailableUnchecked<R>(_ body: (inout State) throws -> R) rethrows -> R? {
        try __lock.withUnsafeMutablePointers { state, unfair in
            guard os_unfair_lock_trylock(unfair) else { return nil }
            defer { os_unfair_lock_unlock(unfair) }
            return try body(&state.pointee)
        }
    }

    /// Runs `body` as withLock(_:) does, unless another thread has the lock:
    /// then it gives nil at once.
    @_alwaysEmitIntoClient
    public func withLockIfAvailable<R: Sendable>(_ body: @Sendable (inout State) throws -> R) rethrows -> R? {
        try withLockIfAvailableUnchecked(body)
    }

    /// Stops the program unless the calling thread holds the lock, or
    /// doesn't, as `condition` says.
    @_alwaysEmitIntoClient
    public func precondition(_ condition: Ownership) {
        __lock.withUnsafeMutablePointerToElements { unfair in
            switch condition {
            case .owner: os_unfair_lock_assert_owner(unfair)
            case .notOwner: os_unfair_lock_assert_not_owner(unfair)
            }
        }
    }
}

@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension OSAllocatedUnfairLock where State: Sendable {
    /// A lock guarding `initialState`.
    @_alwaysEmitIntoClient
    public init(initialState: State) {
        self.init(uncheckedState: initialState)
    }
}

@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension OSAllocatedUnfairLock where State == Void {
    /// A lock that guards no state of its own.
    @_alwaysEmitIntoClient
    public init() {
        self.init(uncheckedState: ())
    }

    /// Takes the lock, waiting for it. The thread that took it has to
    /// release it.
    @_alwaysEmitIntoClient
    public func lock() {
        __lock.withUnsafeMutablePointerToElements { os_unfair_lock_lock($0) }
    }

    /// Releases the lock.
    @_alwaysEmitIntoClient
    public func unlock() {
        __lock.withUnsafeMutablePointerToElements { os_unfair_lock_unlock($0) }
    }

    /// Takes the lock if no thread has it, and tells whether it did.
    @_alwaysEmitIntoClient
    public func lockIfAvailable() -> Bool {
        __lock.withUnsafeMutablePointerToElements { os_unfair_lock_trylock($0) }
    }

    /// Runs `body` with the lock held, and gives its result, which doesn't
    /// have to be `Sendable`.
    @_alwaysEmitIntoClient
    public func withLockUnchecked<R>(_ body: () throws -> R) rethrows -> R {
        try withLockUnchecked { (_: inout Void) in try body() }
    }

    /// Runs `body` with the lock held, and gives its result.
    @_alwaysEmitIntoClient
    public func withLock<R: Sendable>(_ body: @Sendable () throws -> R) rethrows -> R {
        try withLockUnchecked(body)
    }

    /// Runs `body` with the lock held, or gives nil if another thread has it.
    @_alwaysEmitIntoClient
    public func withLockIfAvailableUnchecked<R>(_ body: () throws -> R) rethrows -> R? {
        try withLockIfAvailableUnchecked { (_: inout Void) in try body() }
    }

    /// Runs `body` with the lock held, or gives nil if another thread has it.
    @_alwaysEmitIntoClient
    public func withLockIfAvailable<R: Sendable>(_ body: @Sendable () throws -> R) rethrows -> R? {
        try withLockIfAvailableUnchecked(body)
    }
}

@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension OSAllocatedUnfairLock {
    /// withLockUnchecked(_:), taking the lock with options.
    @_alwaysEmitIntoClient
    public func withLockUnchecked<R>(flags: OSAllocatedUnfairLockFlags, _ body: (inout State) throws -> R) rethrows -> R {
        try __lock.withUnsafeMutablePointers { state, unfair in
            os_unfair_lock_lock_with_flags(unfair, flags._translatedValue)
            defer { os_unfair_lock_unlock(unfair) }
            return try body(&state.pointee)
        }
    }

    /// withLock(_:), taking the lock with options.
    @_alwaysEmitIntoClient
    public func withLock<R: Sendable>(flags: OSAllocatedUnfairLockFlags, _ body: @Sendable (inout State) throws -> R) rethrows -> R {
        try withLockUnchecked(flags: flags, body)
    }
}

@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension OSAllocatedUnfairLock where State == Void {
    /// lock(), with options.
    @_alwaysEmitIntoClient
    public func lock(flags: OSAllocatedUnfairLockFlags) {
        __lock.withUnsafeMutablePointerToElements { os_unfair_lock_lock_with_flags($0, flags._translatedValue) }
    }

    /// withLockUnchecked(_:), taking the lock with options.
    @_alwaysEmitIntoClient
    public func withLockUnchecked<R>(flags: OSAllocatedUnfairLockFlags, _ body: () throws -> R) rethrows -> R {
        try withLockUnchecked(flags: flags) { (_: inout Void) in try body() }
    }

    /// withLock(_:), taking the lock with options.
    @_alwaysEmitIntoClient
    public func withLock<R: Sendable>(flags: OSAllocatedUnfairLockFlags, _ body: @Sendable () throws -> R) rethrows -> R {
        try withLockUnchecked(flags: flags, body)
    }
}
