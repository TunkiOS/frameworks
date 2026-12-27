// NSRange read from a string, and an undo handler that is given its target.
// Run by Scripts/test-foundation-additions.sh against this project's
// Foundation or, with no build directory, the system's; the expectations are
// what Apple's Foundation gave on macOS 27.0.1.
import Foundation

var failures = 0

func expect<T: Equatable>(_ actual: T, _ expected: T, _ label: String) {
    guard actual != expected else { return }
    print("FAIL \(label): \(actual), expected \(expected)")
    failures += 1
}

let ranges: [(String, NSRange?)] = [
    ("{1, 2}", NSRange(location: 1, length: 2)), ("a1b2c", NSRange(location: 1, length: 2)), ("12", nil), ("", nil),
    ("-1 -2", NSRange(location: 1, length: 2)), ("1,000 2", NSRange(location: 1, length: 0)), ("00012 003", NSRange(location: 12, length: 3)),
    // Too large for an Int.
    ("99999999999999999999 1", NSRange(location: .max, length: 1)), ("9223372036854775808 1", NSRange(location: .max, length: 1)),
    // A point makes a Double of it.
    ("1.0 2", NSRange(location: 1, length: 2)), ("1.5 2", nil), ("1 2.5", nil), ("1.", nil), ("1..2", NSRange(location: 1, length: 2)),
    ("1.0.2", NSRange(location: 1, length: 2)), ("1.2.3", nil), (".5 2", NSRange(location: 5, length: 2)),
    ("9007199254740993 2", NSRange(location: 9007199254740993, length: 2)),
    ("9007199254740993. 2", NSRange(location: 9007199254740992, length: 2)),
    ("99999999999999999999.0 1", nil), ("9223372036854775807.0 1", nil), ("0.99999999999999999999 2", NSRange(location: 1, length: 2)),
    // An exponent, only after a point.
    ("1.0e3", nil), ("1.0e3 2", NSRange(location: 1000, length: 2)), ("1.0E+3 2", NSRange(location: 1000, length: 2)),
    ("1.e3 2", NSRange(location: 1000, length: 2)), ("1.5e1 2", NSRange(location: 15, length: 2)), ("1.25e1 2", nil),
    ("1000.0e-3 2", NSRange(location: 1, length: 2)), ("1000.0e-4 7", nil), ("1.0e1 2.0e1", NSRange(location: 10, length: 20)),
    ("1e3 2", NSRange(location: 1, length: 3)), ("10e-1 2", NSRange(location: 10, length: 1)), ("1.0e 2", NSRange(location: 1, length: 2)),
    ("1.0e- 5", NSRange(location: 1, length: 5)), ("1.0e++3 2", NSRange(location: 1, length: 3)), ("1.0e3e2 7", NSRange(location: 1000, length: 2)),
    ("1.0e3.5 7", NSRange(location: 1000, length: 5)), ("1.0e400 2", nil), ("0.0e400 3", NSRange(location: 0, length: 3)),
    ("1.0e18 2", NSRange(location: 1_000_000_000_000_000_000, length: 2)), ("1.0e19 2", nil),
    // Digits of other scripts, and those outside the Basic Multilingual Plane.
    ("\u{0661} \u{0662}", NSRange(location: 1, length: 2)), ("\u{FF11} \u{FF12}", NSRange(location: 1, length: 2)),
    ("1.\u{0660}e\u{0663} 2", NSRange(location: 1000, length: 2)), ("\u{00B2} 3 4", NSRange(location: 3, length: 4)),
    ("\u{1D7CF} \u{1D7D0}", nil), ("\u{1D7CF} 5 6", nil), ("1 \u{1D7CF} 6", nil), ("1\u{1D7CF} 6", nil), ("1.\u{1D7CE} 6", nil),
    ("1.0e\u{1D7CF} 2", nil), ("1 6 \u{1D7CF}", NSRange(location: 1, length: 6)),
]
for (string, range) in ranges { expect(NSRange(string), range, "range of \(string.debugDescription)") }

final class Counter: NSObject { nonisolated(unsafe) var count = 1 }
let manager = UndoManager(), counter = Counter()
manager.registerUndo(withTarget: counter) { $0.count = 0 }
expect(manager.canUndo, true, "undo registered")
manager.undo()
expect(counter.count, 0, "undone")

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
