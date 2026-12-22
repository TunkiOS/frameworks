import Foundation

nonisolated(unsafe) private var failures = 0

/// Counts something that isn't so, and says where, so that one run finds all of them.
func check(_ isSo: Bool, _ message: @autoclosure () -> String = "", file: StaticString = #fileID, line: UInt = #line) {
    if isSo { return }
    failures += 1
    print("\(file):\(line): failed \(message())")
    // So that it is seen even if a later check stops the program.
    fflush(stdout)
}

/// Ends the program, as failed if anything was.
func finishChecks() -> Never {
    print(failures == 0 ? "CoreText tests passed" : "\(failures) CoreText tests failed")
    exit(failures == 0 ? 0 : 1)
}
