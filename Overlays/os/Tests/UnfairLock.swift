// OSAllocatedUnfairLock, as macOS 27.0.1's library has it. Compiled with this
// repository's module and run with macOS's library, it also shows that a
// program compiled so binds nothing that macOS lacks.
import os
import Dispatch

var failures = 0
func expect<T: Equatable>(_ value: T, _ expected: T, _ what: String) {
    if value != expected { print("FAIL \(what): \(value), not \(expected)"); failures += 1 }
}

let count = OSAllocatedUnfairLock(initialState: 0)
DispatchQueue.concurrentPerform(iterations: 1000) { _ in count.withLock { $0 += 1 } }
expect(count.withLock { $0 }, 1000, "a count kept under the lock")

final class Unshared { var value = 1 }
let object = OSAllocatedUnfairLock(uncheckedState: Unshared())
expect(object.withLockUnchecked { $0.value }, 1, "a state that isn't Sendable")

let plain = OSAllocatedUnfairLock()
plain.lock()
plain.precondition(.owner)
expect(plain.lockIfAvailable(), false, "taking a lock that is held")
plain.unlock()
plain.precondition(.notOwner)
expect(plain.withLockIfAvailable { 5 }, 5, "taking a lock that is free")

expect(OSAllocatedUnfairLockFlags.adaptiveSpin.rawValue, 2, "the option to spin")

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
