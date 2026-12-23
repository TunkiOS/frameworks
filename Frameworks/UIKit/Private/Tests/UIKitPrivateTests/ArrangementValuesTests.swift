import Testing
@testable import UIKitPrivate

// The split arrangement's sizes. Arrangements are iOS 27.1 API, which the
// reference machine (Mac Catalyst 27.0) does not run, so these follow
// Apple's documentation of UISplitArrangement.

@Test func splitDimensionLengths() {
    #expect(SplitDimensionValue.automatic.length(in: 400, intrinsic: 50) == nil)
    #expect(SplitDimensionValue.intrinsic.length(in: 400, intrinsic: 50) == 50)
    #expect(SplitDimensionValue.intrinsic.length(in: 400, intrinsic: nil) == nil)
    #expect(SplitDimensionValue(kind: .fractional, amount: 0.25).length(in: 400, intrinsic: nil) == 100)
    #expect(SplitDimensionValue(kind: .absolute, amount: 120).length(in: 400, intrinsic: nil) == 120)
}

@Test func splitDimensionEquality() {
    #expect(SplitDimensionValue(kind: .automatic, amount: 3) == .automatic)
    #expect(SplitDimensionValue(kind: .absolute, amount: 3) != SplitDimensionValue(kind: .fractional, amount: 3))
    #expect(SplitDimensionValue(kind: .absolute, amount: 3) == SplitDimensionValue(kind: .absolute, amount: 3))
}

@Test func splitRangeLengths() {
    var range = SplitRangeValue()
    #expect(range.length(in: 400, intrinsic: nil) == nil)
    range.preferred = SplitDimensionValue(kind: .fractional, amount: 0.5)
    #expect(range.length(in: 400, intrinsic: nil) == 200)
    range.maximum = SplitDimensionValue(kind: .absolute, amount: 150)
    #expect(range.length(in: 400, intrinsic: nil) == 150)
    range.minimum = SplitDimensionValue(kind: .absolute, amount: 180)
    #expect(range.length(in: 400, intrinsic: nil) == 180)
}

@Test func arrangementPlaces() {
    #expect(ArrangementPlace.primary.rawValue == 1 && ArrangementPlace.secondary.rawValue == 2)
    #expect(ArrangementPlace(rawValue: 0) == nil)
}
