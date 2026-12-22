import Testing
@testable import AppKitPrivate

// The integers are the "NSMatrixFlags" values macOS 27.0.1 archived for
// matrices with one setting changed at a time.

@Test func matrixFlagsReadEachMode() {
    #expect(MatrixFlags(rawValue: 0x4400_0000) == MatrixFlags(mode: .radio))
    #expect(MatrixFlags(rawValue: 0x8400_0000) == MatrixFlags(mode: .highlight))
    #expect(MatrixFlags(rawValue: 0x2400_0000) == MatrixFlags(mode: .list))
    #expect(MatrixFlags(rawValue: 0x0400_0000) == MatrixFlags(mode: .track))
}

@Test func matrixFlagsReadEachSetting() {
    #expect(MatrixFlags(rawValue: 0x5400_0000).allowsEmptySelection)
    #expect(MatrixFlags(rawValue: 0x4C00_0000).autoscroll)
    #expect(!MatrixFlags(rawValue: 0x4000_0000).selectionByRect)
    #expect(MatrixFlags(rawValue: 0x4600_0000).drawsCellBackground)
    #expect(MatrixFlags(rawValue: 0x4500_0000).drawsBackground)
    #expect(MatrixFlags(rawValue: 0x4480_0000).autosizesCells)
    #expect(MatrixFlags(rawValue: 0x4430_0000).tabKeyTraversesCells == true)
    #expect(MatrixFlags(rawValue: 0x4410_0000).tabKeyTraversesCells == false)
    #expect(MatrixFlags(rawValue: 0x4400_0000).tabKeyTraversesCells == nil)
}

@Test func matrixFlagsWithNoBitsAreATrackMatrixWithEverythingOff() {
    let flags = MatrixFlags(rawValue: 0)
    #expect(flags.mode == .track)
    #expect(!flags.selectionByRect && !flags.allowsEmptySelection && !flags.drawsBackground)
    #expect(flags.tabKeyTraversesCells == nil)
}

@Test func matrixFlagsPackAsTheyRead() {
    for raw: UInt32 in [0x4400_0000, 0x8400_0000, 0x2400_0000, 0x0400_0000, 0x5400_0000, 0x4C00_0000, 0x4000_0000,
                        0x4600_0000, 0x4500_0000, 0x4480_0000, 0x4430_0000, 0x4410_0000, 0] {
        #expect(MatrixFlags(rawValue: raw).rawValue == raw)
    }
}

@Test func matrixFlagsPreferRadioThenList() {
    #expect(MatrixFlags(rawValue: 0xE000_0000).mode == .radio)
    #expect(MatrixFlags(rawValue: 0xA000_0000).mode == .list)
}

@Test func tabTraversalFollowsTheModeUntilSet() {
    #expect(!MatrixFlags.traversesCells(set: nil, mode: .radio))
    #expect(MatrixFlags.traversesCells(set: nil, mode: .list))
    #expect(MatrixFlags.traversesCells(set: nil, mode: .track))
    #expect(MatrixFlags.traversesCells(set: true, mode: .radio))
    #expect(!MatrixFlags.traversesCells(set: false, mode: .list))
}
