import Foundation
import Testing
@testable import UIKitPrivate

// A slider's track configuration; the values were observed on Mac Catalyst 27.0.
@Suite struct SliderTrackTests {
    @Test func evenTicks() {
        #expect(SliderTrack.evenPositions(count: 5) == [0, 0.25, 0.5, 0.75, 1])
        #expect(SliderTrack.evenPositions(count: 1) == [0.5])
        #expect(SliderTrack.evenPositions(count: 0).isEmpty && SliderTrack.evenPositions(count: -3).isEmpty)
        #expect(SliderTrack.evenPositions(count: 4) == [0, Float(1) / 3, Float(2) / 3, 1])
    }

    @Test func order() {
        #expect(SliderTrack.sortedIndices(of: [1.5, -0.5, 0.5, 0.5]) == [1, 2, 3, 0])
        #expect(SliderTrack(tickPositions: [0.7, 0.2]).tickPositions == [0.2, 0.7])
    }

    @Test func fitting() {
        let ticks = SliderTrack(tickPositions: [0, 0.5, 1])
        #expect(ticks.fitted(0.33) == 0.5 && ticks.fitted(0.79) == 1 && ticks.fitted(0.2) == 0)
        let free = SliderTrack(allowsTickValuesOnly: false, neutralValue: 0.5, minimumEnabledValue: 0.2, maximumEnabledValue: 0.8, tickPositions: [0, 0.5, 1])
        #expect(free.fitted(0.95) == 0.8 && free.fitted(0.1) == 0.1 && free.fitted(0.5) == 0.5)
        let limited = SliderTrack(minimumEnabledValue: 0.3, maximumEnabledValue: 0.6, tickPositions: SliderTrack.evenPositions(count: 11))
        #expect(limited.fitted(0.29) == 0.3 && limited.fitted(1) == 0.6)
        #expect(SliderTrack(tickPositions: []).fitted(0.33) == 0.33)
    }

    @Test func ranges() {
        #expect(SliderTrack.isValidRange(minimum: 0.9, maximum: 1))
        #expect(!SliderTrack.isValidRange(minimum: 0.9, maximum: 0.1))
    }
}
