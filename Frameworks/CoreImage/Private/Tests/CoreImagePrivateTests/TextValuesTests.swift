import Foundation
import Testing
@testable import CoreImagePrivate

@Suite struct TextValuesTests {
    // The rules were read from CIVector's and CIColor's string initializers on macOS 27.

    @Test func numbersStopAtWhatIsNone() {
        #expect(TextValues.numbers(in: "[1 2 3]") == [1, 2, 3])
        #expect(TextValues.numbers(in: "1 2 3") == [1, 2, 3])
        #expect(TextValues.numbers(in: "[1 2, 3]") == [1, 2])
        #expect(TextValues.numbers(in: ".5 -2e2") == [0.5, -200])
        #expect(TextValues.numbers(in: "abc") == [] && TextValues.numbers(in: "") == [])
    }

    @Test func numbersPrintShortly() {
        #expect(TextValues.join([3, -2, 0.25, 1e20]) == "3 -2 0.25 1e+20")
    }

    @Test func colorsFollowTheirLength() {
        #expect(TextValues.colorComponents(in: "") == [0, 0, 0, 1])
        #expect(TextValues.colorComponents(in: "0.5") == [0.5, 0.5, 0.5, 1])
        #expect(TextValues.colorComponents(in: "0.5 .2") == [0.5, 0.5, 0.5, 0.2])
        #expect(TextValues.colorComponents(in: "[1 0.5 0]") == [1, 0.5, 0, 1])
        #expect(TextValues.colorComponents(in: "1 0 0 0.5 9") == [1, 0, 0, 0.5])
    }
}
