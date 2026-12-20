internal import Synchronization

/// A value that is read and changed only while a lock is held.
final class LockedState<State>: @unchecked Sendable {
    private let storage: Mutex<Box>

    private struct Box: @unchecked Sendable {
        var value: State
    }

    init(initialState: State) {
        storage = Mutex(Box(value: initialState))
    }

    /// Runs `body` with exclusive access to the state and returns its result.
    func withLock<Result>(_ body: (inout State) throws -> Result) rethrows -> Result {
        try storage.withLock { try body(&$0.value) }
    }
}
