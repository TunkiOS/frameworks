import SpriteCore
import SpritePhysics
import Testing
@testable import SpriteKitPrivate

private let circle = PhysicsFieldRegion.circle(radius: 30)
private let square = PhysicsFieldRegion.rectangle(size: Vector2(40, 60))

// Lengths are halves, in units of 150 points.
@Test func shapesMeasureInUnitsOf150Points() {
    let circle = RegionArchive(circle), square = RegionArchive(square)
    #expect(circle.first.typeName == "ellipsoidal" && abs(circle.first.halves.x - 0.2) < 1e-6)
    #expect(square.first.typeName == "box" && abs(square.first.halves.y - 0.2) < 1e-6)
    #expect(RegionArchive(.infinite).first.typeName == "infinite")
    #expect(RegionArchive.Shape(typeName: "ellipsoidal", halves: (0.2, 0.2), path: Path()) == .circle(radius: 30))
    #expect(RegionArchive.Shape(typeName: "something", halves: (0, 0), path: Path()) == nil)
}

// Every region of two shapes that an archive can say contains the same points after it.
@Test func regionsKeepTheirPoints() {
    let regions: [PhysicsFieldRegion] = [
        circle, square, .infinite, .inverse(circle), .inverse(.inverse(square)),
        .union(circle, square), .difference(circle, square), .intersection(circle, square),
        .union(circle, .inverse(square)), .union(.inverse(circle), square),
        .difference(circle, .inverse(square)), .intersection(circle, .inverse(square)),
        .inverse(.union(circle, square)), .inverse(.difference(circle, square)),
    ]
    for region in regions {
        let archived = RegionArchive(region).region
        for x in stride(from: Float(-45), through: 45, by: 7) {
            for y in stride(from: Float(-45), through: 45, by: 7) {
                #expect(archived.contains(Vector2(x, y)) == region.contains(Vector2(x, y)), "\(region) at \(x), \(y)")
            }
        }
    }
}

// More shapes than two keep the first and the last.
@Test func threeShapesKeepTheFirstAndLast() {
    let region = RegionArchive(.union(.union(circle, square), .circle(radius: 5)))
    #expect(region == RegionArchive(first: .circle(radius: 30), operation: .union, second: .circle(radius: 5)))
}
