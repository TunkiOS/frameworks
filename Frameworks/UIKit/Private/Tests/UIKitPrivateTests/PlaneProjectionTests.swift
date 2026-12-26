import Testing
@testable import UIKitPrivate

@Suite struct PlaneProjectionTests {
    /// A turn about the y axis seen from a distance: x' = x cos / (1 + x sin / distance).
    private func turned(cos: Double, sin: Double, distance: Double) -> PlaneProjection {
        PlaneProjection(transform: [cos, 0, -sin, sin / distance, 0, 1, 0, 0, sin, 0, cos, -cos / distance, 0, 0, 0, 1])
    }

    @Test func pointsGetSmallerWithTheirDistance() {
        let projection = turned(cos: 0.6, sin: 0.8, distance: 200)
        let far = projection.project(100, 50)!, near = projection.project(-100, 50)!
        #expect(abs(far.x - 60 / 1.4) < 1e-9 && abs(far.y - 50 / 1.4) < 1e-9)
        #expect(abs(near.x + 60 / 0.6) < 1e-9 && abs(near.y - 50 / 0.6) < 1e-9)
        #expect(projection.project(-250, 0) == nil && projection.affine == nil)
        #expect(projection.hides(x: -300, y: 0, width: 50, height: 10) && !projection.hides(x: -300, y: 0, width: 400, height: 10))
        #expect(!projection.showsBack(at: 0, 0) && turned(cos: -0.6, sin: 0.8, distance: 200).showsBack(at: 0, 0))
    }

    @Test func aLayerPushedAwayIsScaled() {
        // z = -100 seen from 100 away: half as large, about the origin.
        let pushed = PlaneProjection(transform: [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, -0.01, 10, 0, -100, 2])
        #expect(pushed.affine == [0.5, 0, 0, 0.5, 5, 0])
    }

    @Test func inversesUndo() {
        let projection = turned(cos: 0.6, sin: 0.8, distance: 200).then(PlaneProjection(scale: 2, x: 30, y: 40))
        let there = projection.project(20, 10)!, back = projection.inverse!.project(there.x, there.y)!
        #expect(abs(back.x - 20) < 1e-9 && abs(back.y - 10) < 1e-9)
        #expect(PlaneProjection(matrix: [0, 0, 0, 0, 1, 0, 0, 0, 1]).inverse == nil)
    }

    @Test func whatIsSeenIsBounded() {
        let all = (x: -1000.0, y: -1000.0, width: 2000.0, height: 2000.0)
        let projection = turned(cos: 0.6, sin: 0.8, distance: 200)
        let seen = projection.bounds(x: -100, y: 0, width: 200, height: 60, within: all)!
        #expect(abs(seen.x + 100) < 1e-9 && seen.y == 0 && abs(seen.height - 100) < 1e-9)
        #expect(projection.bounds(x: -300, y: 0, width: 10, height: 10, within: all) == nil)
        #expect(projection.bounds(x: -300, y: 0, width: 400, height: 10, within: all)!.width == 2000)
    }

    @Test func picturesAreDrawnThrough() {
        // Two pixels, red and green, twice as large and one to the right.
        let source: [UInt8] = [255, 0, 0, 255, 0, 255, 0, 255]
        let drawn = source.withUnsafeBufferPointer { PlaneProjection(scale: 4, x: 1, y: 0).draw($0, width: 2, height: 1, into: (10, 4)) }
        func pixel(_ x: Int, _ y: Int) -> [UInt8] { Array(drawn[(y * 10 + x) * 4..<(y * 10 + x) * 4 + 4]) }
        // Each is its share of the nearest source pixels, by the distance between the middles.
        #expect(pixel(3, 2) == [195, 28, 0, 223] && pixel(5, 2) == [84, 139, 0, 223] && pixel(7, 2) == [0, 195, 0, 195])
        #expect(pixel(0, 0)[3] == 60 && pixel(9, 3)[3] == 60)
    }
}
