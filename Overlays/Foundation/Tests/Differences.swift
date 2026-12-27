// CollectionDifference as NSOrderedCollectionDifference and back. The
// expectations were observed with Apple's Foundation on macOS 27.0.1.
import Foundation

nonisolated(unsafe) var failures = 0
func expect<T: Equatable>(_ got: T, _ wanted: T, _ what: String) {
    if got != wanted { failures += 1; print("FAIL \(what): \(got), not \(wanted)") }
}
func describe(_ change: NSOrderedCollectionChange) -> String {
    let partner = change.associatedIndex == NSNotFound ? "-" : String(change.associatedIndex)
    return "\(change.changeType == .insert ? "+" : "-")\(change.object ?? "nil")@\(change.index)/\(partner)"
}

let difference = CollectionDifference<String>([
    .remove(offset: 1, element: "b", associatedWith: 3), .insert(offset: 3, element: "b", associatedWith: 1),
    .insert(offset: 0, element: "z", associatedWith: nil), .remove(offset: 4, element: "q", associatedWith: nil),
])!
let object = difference._bridgeToObjectiveC()
expect((object.value(forKey: "insertions") as! [NSOrderedCollectionChange]).map(describe), ["+z@0/-", "+b@3/1"], "insertions")
expect((object.value(forKey: "removals") as! [NSOrderedCollectionChange]).map(describe), ["-b@1/3", "-q@4/-"], "removals")

var back: CollectionDifference<String>?
expect(CollectionDifference._conditionallyBridgeFromObjectiveC(object, result: &back), true, "back")
expect(back, difference, "the same difference")
var numbers: CollectionDifference<Int>?
expect(CollectionDifference._conditionallyBridgeFromObjectiveC(object, result: &numbers), false, "elements of another type")
expect(numbers, nil, "nothing then")

typealias Change = CollectionDifference<String>.Change
var change: Change?
let empty = NSOrderedCollectionChange(object: nil, type: .remove, index: 2, associatedIndex: 5)
expect(Change._conditionallyBridgeFromObjectiveC(empty, result: &change), false, "a change with no object")
let named = NSOrderedCollectionChange(object: "x", type: .remove, index: 2, associatedIndex: 5)
expect(Change._conditionallyBridgeFromObjectiveC(named, result: &change), true, "a change")
expect(change, .remove(offset: 2, element: "x", associatedWith: 5), "the same change")

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
