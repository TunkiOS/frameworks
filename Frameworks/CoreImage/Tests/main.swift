import CoreImage
import Foundation

nonisolated(unsafe) var failures = 0
func check(_ condition: @autoclosure () -> Bool, _ message: String, line: Int = #line) {
    if !condition() { print("FAIL line \(line): \(message)"); failures += 1 }
}

runLoadTests()
runVectorTests()
runColorTests()

if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
