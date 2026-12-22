#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// Distances on the earth.
public enum Geodesy {
    private static let radians = Double.pi / 180

    // The usual series for the lengths of a degree on the WGS 84 ellipsoid.

    /// Meters in a degree of latitude.
    public static func metersPerDegreeOfLatitude(at latitude: Double) -> Double {
        let angle = latitude * radians
        return 111_132.92 - 559.82 * cos(2 * angle) + 1.175 * cos(4 * angle) - 0.0023 * cos(6 * angle)
    }
    /// Meters in a degree of longitude.
    public static func metersPerDegreeOfLongitude(at latitude: Double) -> Double {
        let angle = latitude * radians
        return 111_412.84 * cos(angle) - 93.5 * cos(3 * angle) + 0.118 * cos(5 * angle)
    }

    /// Meters that a point of the map covers.
    // QUIRK: this is measured along the meridian, over a degree around the latitude, so that it is 0.7% less than along the equator at
    // latitude 0. Observed on macOS 27.0 and pinned by the private tests ("scales").
    public static func metersPerMapPoint(at latitude: Double) -> Double {
        let points = abs(MapPoint(Coordinate(latitude - 0.5, 0)).y - MapPoint(Coordinate(latitude + 0.5, 0)).y)
        return metersPerDegreeOfLatitude(at: latitude) / points
    }

    /// A region around a center that is so many meters high and wide.
    public static func region(center: Coordinate, latitudinalMeters: Double, longitudinalMeters: Double) -> Region {
        Region(center: center, latitudeDelta: latitudinalMeters / metersPerDegreeOfLatitude(at: center.latitude),
               longitudeDelta: longitudinalMeters / metersPerDegreeOfLongitude(at: center.latitude))
    }

    /// The distance on a sphere of the equator's radius.
    public static func sphericalDistance(_ a: Coordinate, _ b: Coordinate) -> Double {
        let dLatitude = sin((b.latitude - a.latitude) * radians / 2), dLongitude = sin((b.longitude - a.longitude) * radians / 2)
        let square = dLatitude * dLatitude + cos(a.latitude * radians) * cos(b.latitude * radians) * dLongitude * dLongitude
        return 2 * 6_378_160 * asin(min(square.squareRoot(), 1))
    }

    // Vincenty's formulas for the shortest line on the ellipsoid.
    private static let a = 6_378_137.0, f = 1 / 298.257223563
    private static let b = a * (1 - f)

    private static func series(_ cosSquaredAlpha: Double) -> (A: Double, B: Double) {
        let u = cosSquaredAlpha * (a * a - b * b) / (b * b)
        return (1 + u / 16384 * (4096 + u * (-768 + u * (320 - 175 * u))), u / 1024 * (256 + u * (-128 + u * (74 - 47 * u))))
    }
    private static func correction(_ B: Double, _ sinSigma: Double, _ cosSigma: Double, _ cosMiddle: Double) -> Double {
        let middle = 2 * cosMiddle * cosMiddle - 1
        return B * sinSigma * (cosMiddle + B / 4 * (cosSigma * middle - B / 6 * cosMiddle * (4 * sinSigma * sinSigma - 3) * (4 * cosMiddle * cosMiddle - 3)))
    }
    private static func longitudeFactor(_ cosSquaredAlpha: Double) -> Double { f / 16 * cosSquaredAlpha * (4 + f * (4 - 3 * cosSquaredAlpha)) }

    /// The length of the shortest line between two places, and its direction at the first one in degrees east of north. The formulas
    /// have no answer for places that are nearly opposite each other, which get the sphere's.
    public static func line(from start: Coordinate, to end: Coordinate) -> (meters: Double, heading: Double) {
        if start == end { return (0, 0) }
        let U1 = atan((1 - f) * tan(start.latitude * radians)), U2 = atan((1 - f) * tan(end.latitude * radians))
        let difference = remainder(end.longitude - start.longitude, 360) * radians
        var lambda = difference
        for _ in 0..<200 {
            let first = cos(U2) * sin(lambda), second = cos(U1) * sin(U2) - sin(U1) * cos(U2) * cos(lambda)
            let sinSigma = (first * first + second * second).squareRoot()
            if sinSigma == 0 { return (0, 0) }
            let cosSigma = sin(U1) * sin(U2) + cos(U1) * cos(U2) * cos(lambda), sigma = atan2(sinSigma, cosSigma)
            let sinAlpha = cos(U1) * cos(U2) * sin(lambda) / sinSigma, cosSquaredAlpha = 1 - sinAlpha * sinAlpha
            let cosMiddle = cosSquaredAlpha > 1e-15 ? cosSigma - 2 * sin(U1) * sin(U2) / cosSquaredAlpha : 0
            let C = longitudeFactor(cosSquaredAlpha), last = lambda
            lambda = difference + (1 - C) * f * sinAlpha * (sigma + C * sinSigma * (cosMiddle + C * cosSigma * (2 * cosMiddle * cosMiddle - 1)))
            if abs(lambda - last) < 1e-12 {
                let (A, B) = series(cosSquaredAlpha)
                return (b * A * (sigma - correction(B, sinSigma, cosSigma, cosMiddle)), atan2(first, second) / radians)
            }
        }
        let first = cos(end.latitude * radians) * sin(difference)
        let second = cos(start.latitude * radians) * sin(end.latitude * radians) - sin(start.latitude * radians) * cos(end.latitude * radians) * cos(difference)
        return (sphericalDistance(start, end), atan2(first, second) / radians)
    }

    /// The place that is some meters from another one in a direction.
    public static func place(from start: Coordinate, meters: Double, heading: Double) -> Coordinate {
        let U1 = atan((1 - f) * tan(start.latitude * radians)), direction = heading * radians
        let sigma1 = atan2(tan(U1), cos(direction)), sinAlpha = cos(U1) * sin(direction), cosSquaredAlpha = 1 - sinAlpha * sinAlpha
        let (A, B) = series(cosSquaredAlpha)
        var sigma = meters / (b * A), cosMiddle = cos(2 * sigma1 + sigma)
        for _ in 0..<200 {
            let last = sigma
            cosMiddle = cos(2 * sigma1 + sigma)
            sigma = meters / (b * A) + correction(B, sin(sigma), cos(sigma), cosMiddle)
            if abs(sigma - last) < 1e-12 { break }
        }
        let part = sin(U1) * sin(sigma) - cos(U1) * cos(sigma) * cos(direction)
        let latitude = atan2(sin(U1) * cos(sigma) + cos(U1) * sin(sigma) * cos(direction), (1 - f) * (sinAlpha * sinAlpha + part * part).squareRoot())
        let lambda = atan2(sin(sigma) * sin(direction), cos(U1) * cos(sigma) - sin(U1) * sin(sigma) * cos(direction)), C = longitudeFactor(cosSquaredAlpha)
        let difference = lambda - (1 - C) * f * sinAlpha * (sigma + C * sin(sigma) * (cosMiddle + C * cos(sigma) * (2 * cosMiddle * cosMiddle - 1)))
        return Coordinate(latitude / radians, remainder(start.longitude + difference / radians, 360))
    }

    /// The places along the shortest lines through some others, a kilometer apart. The last piece of each line is what is left.
    public static func path(through places: [Coordinate]) -> [Coordinate] {
        guard var last = places.first else { return [] }
        var path = [last]
        for next in places.dropFirst() {
            let (meters, heading) = line(from: last, to: next)
            let steps = max(Int((meters / 1000).rounded(.up)), 1)
            for step in stride(from: 1, to: steps, by: 1) { path.append(place(from: last, meters: Double(step) * 1000, heading: heading)) }
            path.append(next)
            last = next
        }
        return path
    }
}
