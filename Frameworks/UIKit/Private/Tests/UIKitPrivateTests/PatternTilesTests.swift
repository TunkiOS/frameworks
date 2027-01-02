import Testing
@testable import UIKitPrivate

@Test func patternTilesStandUpright() {
    #expect(PatternTiles.matrix(tileHeight: 4) == [1, 0, 0, -1, 0, 4])
    // A bitmap of 24 pixels at two to a point, whose drawing starts at its top left: the first tile's 8 pixels are its top ones.
    #expect(PatternTiles.matrix(tileHeight: 4, in: [2, 0, 0, -2, 0, 24]) == [2, 0, 0, 2, 0, 16])
    // One whose drawing starts 3 and 5 points further in.
    #expect(PatternTiles.matrix(tileHeight: 4, in: [2, 0, 0, -2, 6, 14]) == [2, 0, 0, 2, 6, 6])
    // The same space the other way up.
    #expect(PatternTiles.matrix(tileHeight: 4, in: [1, 0, 0, 1, 0, 0]) == [1, 0, 0, -1, 0, 4])
}
