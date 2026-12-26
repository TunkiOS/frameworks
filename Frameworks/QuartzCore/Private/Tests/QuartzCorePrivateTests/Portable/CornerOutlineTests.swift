import Foundation
import Testing
@testable import QuartzCorePrivate

private typealias Radius = CornerOutline.Radius

/// The points along an outline's corner, each cubic cut into pieces.
private func sampled(_ corner: [CornerOutline.Point]) -> [CornerOutline.Point] {
    guard corner.count == 10 else { return corner }
    return stride(from: 0, to: 9, by: 3).flatMap { start -> [CornerOutline.Point] in
        (0...20).map { step in
            let t = Double(step) / 20, s = 1 - t
            let w = [s * s * s, 3 * s * s * t, 3 * s * t * t, t * t * t]
            return CornerOutline.Point((0..<4).reduce(0) { $0 + w[$1] * corner[start + $1].x }, (0..<4).reduce(0) { $0 + w[$1] * corner[start + $1].y })
        }
    }
}

@Test func circularCornersAreArcs() {
    let outline = CornerOutline(x: 5, y: 7, width: 200, height: 100, radii: Array(repeating: Radius(20), count: 4), continuous: false)
    let centers = [(25.0, 27.0), (185.0, 27.0), (185.0, 87.0), (25.0, 87.0)]
    for (corner, center) in zip(outline.corners, centers) {
        for point in sampled(corner) {
            let distance = ((point.x - center.0) * (point.x - center.0) + (point.y - center.1) * (point.y - center.1)).squareRoot()
            #expect(abs(distance - 20) < 0.01)
        }
    }
    func isNear(_ a: CornerOutline.Point?, _ x: Double, _ y: Double) -> Bool { a.map { abs($0.x - x) < 1e-9 && abs($0.y - y) < 1e-9 } ?? false }
    #expect(isNear(outline.corners[0].first, 5, 27) && isNear(outline.corners[0].last, 25, 7))
    #expect(isNear(outline.corners[1].first, 185, 7) && isNear(outline.corners[1].last, 205, 27))
}

@Test func continuousCornersReachFarther() {
    let outline = CornerOutline(x: 0, y: 0, width: 400, height: 400, radii: Array(repeating: Radius(100), count: 4), continuous: true)
    #expect(abs(outline.corners[0][0].y - 152.8665) < 1e-9 && outline.corners[0][0].x == 0)
    // The points of the middle piece, read off a path of the system's.
    #expect(abs(outline.corners[0][3].x - 7.4911) < 1e-3 && abs(outline.corners[0][3].y - 63.1494) < 1e-3)
    #expect(abs(outline.corners[2][5].x - (400 - 37.2824)) < 1e-3 && abs(outline.corners[2][5].y - (400 - 16.9060)) < 1e-3)
}

@Test func tightSidesTurnContinuousCornersIntoArcs() {
    // The height leaves no room beyond the radius, the width all of it.
    let outline = CornerOutline(x: 0, y: 0, width: 400, height: 100, radii: Array(repeating: Radius(50), count: 4), continuous: true)
    #expect(abs(outline.corners[0][0].y - 50) < 1e-9)
    #expect(abs(outline.corners[0][9].x - 50 * CornerOutline.continuousReach) < 1e-9)
    let circle = CornerOutline(x: 0, y: 0, width: 100, height: 100, radii: Array(repeating: Radius(50), count: 4), continuous: true)
    #expect(circle == CornerOutline(x: 0, y: 0, width: 100, height: 100, radii: Array(repeating: Radius(50), count: 4), continuous: false))
}

@Test func cornersHaveRadiiOfTheirOwn() {
    let outline = CornerOutline(x: 0, y: 0, width: 100, height: 60, radii: [Radius(10), Radius(0), Radius(80), Radius(-5)], continuous: false)
    #expect(outline.corners[1] == [CornerOutline.Point(100, 0)] && outline.corners[3] == [CornerOutline.Point(0, 60)])
    // No radius is more than half the shorter side.
    #expect(abs(outline.corners[2].first!.y - 30) < 1e-9 && abs(outline.corners[2].last!.x - 70) < 1e-9)
    #expect(Radius(10).inset(by: 4) == Radius(6) && Radius(10).inset(by: 12).isSquare)
}
