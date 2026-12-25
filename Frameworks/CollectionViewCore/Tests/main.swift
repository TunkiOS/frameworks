import Foundation
import CollectionViewCore

// The collection classes AppKit and UIKit share, tested with neither loaded.
// What is expected was read from the system's classes through AppKit on
// macOS 27.0 and through UIKit on Mac Catalyst 27.0;
// Scripts/test-collectionviewcore.sh runs the same program against the
// system's CollectionViewCore as well.

var failures = 0
func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    if !isTrue { failures += 1; print("FAIL line \(line): \(what)") }
}

/// Whether the classes under test are this repository's: only they have what AppKit and UIKit read below their public interface.
let testsThisRepository = NSCollectionLayoutGroup.instancesRespond(to: NSSelectorFromString("_compatArrangement"))

/// Whether a block raises an Objective-C exception of a name. Swift cannot catch one, so the block is run by
/// ExceptionCatcher.m.
func raises(_ name: NSExceptionName = .internalInconsistencyException, _ body: () -> Void) -> Bool {
    CVCTestCaughtExceptionName(body) == name.rawValue
}

runSharedClassImageTests()
runCollectionLayoutTests()
runSnapshotTests()
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
