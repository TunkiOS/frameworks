import QuickLookPrivate
import Testing

@Test func thumbnailSizes() {
    func side(_ width: Int, _ height: Int, _ room: (Double, Double), _ scale: Double = 1) -> Int? {
        ThumbnailSize.longestSide(ofWidth: width, height: height, inWidth: room.0, height: room.1, scale: scale)
    }
    #expect(side(400, 200, (100, 100)) == 100)
    #expect(side(400, 200, (100, 20)) == 40)
    #expect(side(400, 200, (100, 100), 2) == 200)
    #expect(side(20, 10, (100, 100), 2) == 20)
    #expect(side(401, 200, (33.5, 33.5)) == 34)
    #expect(side(3, 900, (100, 100)) == 100)
    #expect(side(400, 200, (.infinity, .infinity)) == 400)
    #expect(side(400, 200, (100, 100), .nan) == 100)
    #expect(side(400, 200, (0, 0)) == nil && side(0, 10, (100, 100)) == nil)
}
