import Testing
@testable import UIKitPrivate

@Suite struct DropGapTests {
    @Test func aNewItemPushesTheOnesAfterIt() {
        let gap = DropGap(destination: 1)
        #expect((0..<4).map { gap.slot(of: $0) } == [0, 2, 3, 4])
    }

    @Test func theSectionsOwnItemLeavesItsPlace() {
        #expect((0..<5).map { DropGap(destination: 3, source: 1).slot(of: $0) } == [0, 3, 1, 2, 4])
        #expect((0..<5).map { DropGap(destination: 0, source: 2).slot(of: $0) } == [1, 2, 0, 3, 4])
        #expect((0..<3).map { DropGap(destination: 1, source: 1).slot(of: $0) } == [0, 1, 2])
    }
}
