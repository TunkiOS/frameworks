import SpriteCore
import Testing
@testable import SpriteKitPrivate

// Flat hexagons: odd columns sit half a cell higher, so the side neighbours of
// an even column's cell are at its own row and the row below.
@Test func flatHexagonNeighboursFollowColumnParity() {
    let even = TileNeighborhood.neighbours(layout: .hexagonalFlat, column: 2, row: 3)
    #expect(even.map { [$0.column, $0.row] } == [[2, 4], [3, 3], [3, 2], [2, 2], [1, 2], [1, 3]])
    let odd = TileNeighborhood.neighbours(layout: .hexagonalFlat, column: 3, row: 3)
    #expect(odd.map { [$0.column, $0.row] } == [[3, 4], [4, 4], [4, 3], [3, 2], [2, 3], [2, 4]])
    #expect(even.map { $0.flag.rawValue } == [1, 2, 4, 8, 16, 32])
}

@Test func pointyHexagonNeighboursFollowRowParity() {
    let even = TileNeighborhood.neighbours(layout: .hexagonalPointy, column: 2, row: 2)
    #expect(even.map { [$0.column, $0.row] } == [[1, 3], [2, 3], [3, 2], [2, 1], [1, 1], [1, 2]])
    let odd = TileNeighborhood.neighbours(layout: .hexagonalPointy, column: 2, row: 3)
    #expect(odd.map { [$0.column, $0.row] } == [[2, 4], [3, 4], [3, 3], [3, 2], [2, 2], [1, 3]])
}

// Neighbour relations are symmetric: if B touches A then A touches B.
@Test(arguments: [TileLayoutKind.grid, .hexagonalFlat, .hexagonalPointy])
func neighbourRelationIsSymmetric(layout: TileLayoutKind) {
    for column in 0..<5 {
        for row in 0..<5 {
            for n in TileNeighborhood.neighbours(layout: layout, column: column, row: row) {
                let back = TileNeighborhood.neighbours(layout: layout, column: n.column, row: n.row)
                #expect(back.contains { $0.column == column && $0.row == row })
            }
        }
    }
}

@Test func adjacencyCollectsFilledNeighbours() {
    let pattern = TileNeighborhood.adjacency(layout: .grid, column: 1, row: 1) { c, r in (c, r) == (1, 2) || (c, r) == (0, 1) }
    #expect(pattern == [.up, .left])
}

@Test func placementFollowsWeights() {
    #expect(TilePlacement.index(weights: [1, 3], roll: 0) == 0)
    #expect(TilePlacement.index(weights: [1, 3], roll: 1) == 1)
    #expect(TilePlacement.index(weights: [1, 3], roll: 3) == 1)
    #expect(TilePlacement.index(weights: [0, 0], roll: 0) == 0)
    var generator = SystemRandomNumberGenerator()
    #expect(TilePlacement.pick(weights: [0, 5], using: &generator) == 1)
    #expect(TilePlacement.pick(weights: [], using: &generator) == 0)
}

@Test func atlasPackingKeepsEveryImage() throws {
    let red = PixelBuffer(width: 4, height: 2, fill: Color(red: 1, green: 0, blue: 0, alpha: 1))
    let blue = PixelBuffer(width: 3, height: 3, fill: Color(red: 0, green: 0, blue: 1, alpha: 1))
    let atlas = try #require(AtlasBuilder.pack(["red": red, "blue": blue]))
    let r = try #require(atlas.frames["red"]), b = try #require(atlas.frames["blue"])
    #expect(r.size == Vector2(4, 2) && b.size == Vector2(3, 3))
    #expect(atlas.image[Int(r.origin.x), Int(r.origin.y)] == red[0, 0])
    #expect(atlas.image[Int(b.origin.x) + 2, Int(b.origin.y) + 2] == blue[0, 0])
    #expect(AtlasBuilder.pack(["big": PixelBuffer(width: 40, height: 40)], maxSize: 16) == nil)
}

@Test func noiseIsDeterministicAndSmoothnessMatters() {
    let a = NoiseTexture.make(width: 16, height: 16, smoothness: 0.5, kind: .grayscale, seed: 7)
    #expect(a == NoiseTexture.make(width: 16, height: 16, smoothness: 0.5, kind: .grayscale, seed: 7))
    #expect(a != NoiseTexture.make(width: 16, height: 16, smoothness: 0.5, kind: .grayscale, seed: 8))
    func roughness(_ image: PixelBuffer) -> Int {
        var total = 0
        for y in 0..<image.height { for x in 1..<image.width { total += abs(Int(image.pixels[(y * image.width + x) * 4]) - Int(image.pixels[(y * image.width + x - 1) * 4])) } }
        return total
    }
    let rough = NoiseTexture.make(width: 32, height: 32, smoothness: 0, kind: .grayscale, seed: 1)
    let smooth = NoiseTexture.make(width: 32, height: 32, smoothness: 1, kind: .grayscale, seed: 1)
    #expect(roughness(smooth) < roughness(rough) / 4)
    #expect(a.pixels[0] == a.pixels[1] && a.pixels[3] == 255)
    let colored = NoiseTexture.make(width: 8, height: 8, smoothness: 0, kind: .color, seed: 3)
    #expect(stride(from: 0, to: colored.pixels.count, by: 4).contains { colored.pixels[$0] != colored.pixels[$0 + 1] })
    let vectors = NoiseTexture.make(width: 8, height: 8, smoothness: 0.5, kind: .vector, seed: 3)
    for i in stride(from: 0, to: vectors.pixels.count, by: 4) {
        let x = Float(vectors.pixels[i]) / 255 * 2 - 1, y = Float(vectors.pixels[i + 1]) / 255 * 2 - 1
        #expect(abs(x * x + y * y - 1) < 0.05)
    }
}
