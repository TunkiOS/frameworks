import Testing
@testable import _LocationEssentialsPrivate

private func meters(_ a: Double, _ b: Double, _ c: Double, _ d: Double) -> Double {
    Coordinate(latitude: a, longitude: b).distance(to: Coordinate(latitude: c, longitude: d))
}

@Test func validity() {
    func valid(_ latitude: Double, _ longitude: Double) -> Bool { Coordinate(latitude: latitude, longitude: longitude).isValid }
    #expect(valid(90, 180) && valid(-90, -180) && valid(0, 0))
    #expect(!valid(90.0001, 0) && !valid(0, 180.001) && !valid(.nan, 0) && !valid(0, .nan) && !valid(0, 360))
}

// The distances in this file are the ones CLLocation measured on macOS 27.

@Test(arguments: [
    (0, 0, 60, 60, 8389654.7901), (0, 0, 30, 90, 10014576.8297), (-30, 0, 30, 90, 11610227.3686),
    (40, 0, 50, 20, 1919313.6152), (10, 0, 20, 0.5, 1107813.3446), (51.5, -0.12, 48.85, 2.35, 343492.8152),
    (-33.8, 151.2, 51.5, -0.12, 16982884.0701), (0, 0, 89, 179, 10113642.5823), (60, 0, 60, 90, 4621284.3667),
    (60, 0, 60, 3, 167385.6622), (0, 170, 0, 190, 2226389.8156), (0, 200, 0, 0, 17811118.5247), (0, 0, 90, 0, 10001965.7293),
] as [(Double, Double, Double, Double, Double)])
func longDistances(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ expected: Double) {
    #expect(abs(meters(a, b, c, d) - expected) < 0.01)
    #expect(abs(meters(c, d, a, b) - expected) < 0.01)
}

@Test(arguments: [
    (0, 0, 0, 1, 111319.490793), (0, 0, 1, 0, 110574.360377), (37.3, -122, 37.4, -122.1, 14201.342984),
    (60, 0, 60, 1, 55800.0016), (60, 0, 60, 2, 111600.003145), (60, 0, 61, 0, 111420.742396),
    (60, 0, 60.2, 0.2, 24906.177291), (-30, 10, -30.5, 10.3, 62497.627870), (10, 20, 10, 20, 0),
] as [(Double, Double, Double, Double, Double)])
func shortDistances(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ expected: Double) {
    #expect(abs(meters(a, b, c, d) - expected) < 0.0001)
    #expect(abs(meters(c, d, a, b) - expected) < 0.0001)
}

@Test func measuresChangeAtTwoAndThreeDegrees() {
    #expect(abs(meters(60, 0, 60, 2.9999999) - 167399.9991) < 0.01)
    #expect(abs(meters(45, 0, 46.9999999, 0) - 222302.6260) < 0.01)
}

@Test func oppositePlaces() {
    // Over a pole.
    #expect(meters(45, 45, -45, -135) == Ellipsoid.halfMeridian)
    #expect(meters(90, 0, -90, 0) - Ellipsoid.halfMeridian < 0.01)
    #expect(meters(0, 0, 0, 180) == Ellipsoid.halfMeridian)
    // Vincenty's method still converges here.
    #expect(abs(meters(0, 0, 0.5, 179.5) - 19936288.579) < 0.01)
}

@Test func placesThatAreNone() {
    #expect(meters(100, 0, 0, 0) == 0)
    #expect(meters(0, 0, 100, 0) == 0)
    #expect(meters(.nan, 0, 0, 0).isNaN)
    #expect(meters(0, 0, 50, .nan).isNaN)
}

@Test func descriptions() {
    var position = Position(coordinate: Coordinate(latitude: 1.5, longitude: -2.25))
    #expect(position.description(time: "now") == "<+1.50000000,-2.25000000> +/- 0.00m (speed -1.00 mps / course -1.00) @ now")
    (position.horizontalAccuracy, position.speed, position.course) = (5, 3, 90)
    #expect(position.description(time: "") == "<+1.50000000,-2.25000000> +/- 5.00m (speed 3.00 mps / course 90.00) @ ")
    #expect(fixed(1e300, places: 2).count == 304)
}
