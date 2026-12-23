import Testing
@testable import UIKitPrivate

// Expectations recorded from UITextView.selectedRanges on Mac Catalyst 27.0, over text 18 characters long.

@Test func selectedRangesMakeOneSpanFromFirstToLast() {
    let set = SelectedRanges([TextSpan(location: 1, length: 2), TextSpan(location: 6, length: 3)], length: 18, selectionEnd: 18)
    #expect(set.ranges == [TextSpan(location: 1, length: 2), TextSpan(location: 6, length: 3)])
    #expect(set.union == TextSpan(location: 1, length: 8))
}

@Test func selectedRangesKeepTheirOrder() {
    let reversed = SelectedRanges([TextSpan(location: 6, length: 3), TextSpan(location: 1, length: 2)], length: 18, selectionEnd: 0)
    #expect(reversed.ranges == [TextSpan(location: 6, length: 3), TextSpan(location: 1, length: 2)])
    #expect(reversed.union == TextSpan(location: 1, length: 8))
    let overlapping = SelectedRanges([TextSpan(location: 1, length: 5), TextSpan(location: 3, length: 5)], length: 18, selectionEnd: 0)
    #expect(overlapping.ranges.count == 2)
    #expect(overlapping.union == TextSpan(location: 1, length: 7))
}

@Test func noSelectedRangesLeaveAnInsertionPointAtTheEnd() {
    let set = SelectedRanges([], length: 18, selectionEnd: 9)
    #expect(set.ranges == [TextSpan(location: 9, length: 0)])
    #expect(set.union == TextSpan(location: 9, length: 0))
}

@Test func selectedRangesAreCutToTheText() {
    let set = SelectedRanges([TextSpan(location: 100, length: 5)], length: 18, selectionEnd: 0)
    #expect(set.ranges == [TextSpan(location: 18, length: 0)])
    let partly = SelectedRanges([TextSpan(location: 15, length: 10)], length: 18, selectionEnd: 0)
    #expect(partly.ranges == [TextSpan(location: 15, length: 3)])
}

@Test func anotherSelectionReplacesTheRanges() {
    let set = SelectedRanges([TextSpan(location: 1, length: 2), TextSpan(location: 6, length: 3)], length: 18, selectionEnd: 0)
    #expect(set.ranges(for: TextSpan(location: 1, length: 8)).count == 2)
    #expect(set.ranges(for: TextSpan(location: 4, length: 0)) == [TextSpan(location: 4, length: 0)])
}
