import Testing
@testable import UIKitPrivate

@Test func segmentGeometry() {
    #expect(SegmentGeometry.naturalWidth(contentWidth: 5) == 32)
    #expect(SegmentGeometry.naturalWidth(contentWidth: 29.2) == 52)
    // Equal segments: the widest for each; a fixed width as given.
    #expect(SegmentGeometry.fittingWidth(natural: [32, 52], fixed: [0, 0], apportions: false) == 104)
    #expect(SegmentGeometry.fittingWidth(natural: [32, 32], fixed: [100, 0], apportions: false) == 132)
    #expect(SegmentGeometry.fittingWidth(natural: [32, 35, 163], fixed: [0, 0, 0], apportions: true) == 230)
    #expect(SegmentGeometry.widths(natural: [32, 32, 32], fixed: [50, 0, 0], apportions: false, totalWidth: 300) == [50, 125, 125])
    #expect(SegmentGeometry.widths(natural: [10, 30], fixed: [0, 0], apportions: true, totalWidth: 80) == [20, 60])
    #expect(SegmentGeometry.segment(atX: 10, widths: [50, 50]) == 0)
    #expect(SegmentGeometry.segment(atX: 50, widths: [50, 50]) == 1)
    #expect(SegmentGeometry.segment(atX: 100, widths: [50, 50]) == nil)
    #expect(SegmentGeometry.segment(atX: -1, widths: [50, 50]) == nil)
    #expect(SegmentGeometry.offset(of: 2, widths: [10, 20, 30]) == 30)
}

@Test func segmentSelectionFollowsEdits() {
    #expect(SegmentGeometry.selection(1, afterInsertingAt: 0) == 2)
    #expect(SegmentGeometry.selection(1, afterInsertingAt: 2) == 1)
    #expect(SegmentGeometry.selection(-1, afterInsertingAt: 0) == -1)
    #expect(SegmentGeometry.selection(2, afterRemovingAt: 0) == 1)
    #expect(SegmentGeometry.selection(2, afterRemovingAt: 2) == -1)
    #expect(SegmentGeometry.selection(0, afterRemovingAt: 1) == 0)
    #expect(SegmentGeometry.clamp(99, count: 3) == 3)
    #expect(SegmentGeometry.clamp(-1, count: 3) == 0)
}

/// Divider images take room between the segments: three segments in 300 points with dividers of 6 are 96 wide, recorded on
/// Mac Catalyst 27.0.
@Test func segmentsLeaveRoomForDividerImages() {
    let widths = SegmentGeometry.widths(natural: [40, 40, 40], fixed: [0, 0, 0], apportions: false,
                                        totalWidth: 300 - SegmentGeometry.dividers(6, count: 3))
    #expect(widths == [96, 96, 96])
    #expect((0..<3).map { SegmentGeometry.offset(of: $0, widths: widths, divider: 6) } == [0, 102, 204])
    #expect(SegmentGeometry.segment(atX: 101, widths: widths, divider: 6) == 0)
    #expect(SegmentGeometry.segment(atX: 102, widths: widths, divider: 6) == 1)
    #expect(SegmentGeometry.segment(atX: 299, widths: widths, divider: 6) == 2)
    #expect(SegmentGeometry.segment(atX: 300, widths: widths, divider: 6) == nil)
    #expect((0..<3).map { SegmentGeometry.kind(of: $0, count: 3) } == [1, 2, 3])
    #expect(SegmentGeometry.kind(of: 0, count: 1) == 4)
}
