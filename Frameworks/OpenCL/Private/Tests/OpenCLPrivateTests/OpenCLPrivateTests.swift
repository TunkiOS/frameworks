import Testing
import OpenCLPrivate

@Suite struct OpenCLTests {
    @Test(arguments: [
        (0, false, false, .invalidValue), (4, false, false, .invalidValue), (0, true, true, .invalidValue),
        (0, false, true, .deviceNotFound), (4, true, false, .deviceNotFound), (4, true, true, .deviceNotFound),
    ] as [(UInt32, Bool, Bool, Failure)])
    func `a call for a list needs room or a count`(capacity: UInt32, hasList: Bool, hasCount: Bool, expected: Failure) {
        #expect(Listing(capacity: capacity, hasList: hasList, hasCount: hasCount).failure(orNone: .deviceNotFound) == expected)
    }

    @Test func `errors have their names`() {
        #expect(FailureName.of(0) == "CL_SUCCESS")
        #expect(FailureName.of(-30) == "CL_INVALID_VALUE")
        #expect(FailureName.of(-9999) == "error -9999")
        for failure in Failure.allCases { #expect(FailureName.of(failure.rawValue).hasPrefix("CL_")) }
    }

    /// The rows of a box, as pairs of places.
    private func rows(_ box: Box, _ from: Layout, _ to: Layout) -> [[Int]] {
        var found: [[Int]] = []
        box.forEachRow(from: from, to: to) { found.append([$0, $1]) }
        return found
    }

    @Test func `a box is copied row by row`() {
        let from = Layout(origin: (2, 0, 0), rowPitch: 4, slicePitch: 0), to = Layout(origin: (1, 1, 0), rowPitch: 4, slicePitch: 16)
        #expect(rows(Box(width: 2, height: 2, depth: 2), from, to) == [[2, 5], [6, 9], [10, 21], [14, 25]])
    }

    @Test func `without pitches rows follow at once`() {
        let plain = Layout(origin: (0, 0, 1), rowPitch: 0, slicePitch: 0)
        #expect(rows(Box(width: 3, height: 2, depth: 1), plain, plain) == [[6, 6], [9, 9]])
        #expect(rows(Box(width: 0, height: 2, depth: 1), plain, plain).isEmpty)
    }

    @Test func `messages go where the environment says`() {
        #expect(LogTarget("stdout") == .output)
        #expect(LogTarget("stderr") == .errors)
        #expect(LogTarget("console") == .system)
        #expect(LogTarget("yes") == nil)
        #expect(LogTarget(nil) == nil)
    }

    @Test func `a message names its kind and error`() {
        #expect(LogLine(kind: .warning, message: "slow", error: nil).text == "OpenCL warning: slow")
        #expect(LogLine(kind: .fatal, message: "no", error: -34).text == "OpenCL fatal error: no (CL_INVALID_CONTEXT)")
    }
}
