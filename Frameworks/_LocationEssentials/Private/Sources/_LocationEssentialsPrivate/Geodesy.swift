#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Distances over the WGS 84 ellipsoid (NGA.STND.0036), in meters.
enum Ellipsoid {
    static let equatorialRadius = 6_378_137.0
    static let flattening = 1 / 298.257223563
    static let polarRadius = equatorialRadius * (1 - flattening)
    /// The square of the first eccentricity.
    static let eccentricity = flattening * (2 - flattening)
    /// From one pole to the other along a meridian, which is also the shortest way between opposite points.
    static let halfMeridian = 20_003_931.458_6
}

extension Coordinate {
    /// The length of the shortest path to another place at the ellipsoid's surface, in meters.
    ///
    /// QUIRK: places less than 2 degrees of latitude and 3 of longitude apart are measured on a plane, with the
    /// ellipsoid's radii at the middle latitude, which is up to 15 meters longer than the shortest path at the far
    /// end of that range. Observed by comparing -distanceFromLocation: for places ever farther apart, on macOS 27.
    /// Pinned by `shortDistances`.
    public func distance(to other: Coordinate) -> Double {
        let radians = Double.pi / 180
        let north = other.latitude - latitude, east = other.longitude - longitude
        if abs(north) < 2, abs(east) < 3 {
            let middle = (latitude + other.latitude) / 2 * radians
            let shape = 1 - Ellipsoid.eccentricity * sin(middle) * sin(middle)
            let normal = Ellipsoid.equatorialRadius / shape.squareRoot()
            let meridional = normal * (1 - Ellipsoid.eccentricity) / shape
            return hypot(meridional * north * radians, normal * cos(middle) * east * radians)
        }
        guard !(abs(latitude) > 90), !(abs(other.latitude) > 90) else { return 0 }
        return Coordinate.geodesic(from: latitude * radians, to: other.latitude * radians,
                                   apart: remainder(east, 360) * radians)
    }

    /// The length of the geodesic between two latitudes that many radians of longitude apart, by the inverse method
    /// of T. Vincenty, "Direct and Inverse Solutions of Geodesics on the Ellipsoid", Survey Review 23 (1975).
    private static func geodesic(from start: Double, to end: Double, apart: Double) -> Double {
        let f = Ellipsoid.flattening
        // Latitudes on the auxiliary sphere.
        let u1 = atan((1 - f) * tan(start)), u2 = atan((1 - f) * tan(end))
        let sines = sin(u1) * sin(u2), cosines = cos(u1) * cos(u2)
        var longitude = apart
        for _ in 0..<200 {
            let sinArc = hypot(cos(u2) * sin(longitude), cos(u1) * sin(u2) - sin(u1) * cos(u2) * cos(longitude))
            let cosArc = sines + cosines * cos(longitude)
            if sinArc == 0 { return cosArc > 0 ? 0 : Ellipsoid.halfMeridian }
            let arc = atan2(sinArc, cosArc)
            let sinAzimuth = cosines * sin(longitude) / sinArc
            let cosAzimuth2 = 1 - sinAzimuth * sinAzimuth
            // Along the equator there is no middle term.
            let middle = cosAzimuth2 > 0 ? cosArc - 2 * sines / cosAzimuth2 : 0
            let c = f / 16 * cosAzimuth2 * (4 + f * (4 - 3 * cosAzimuth2))
            let previous = longitude
            longitude = apart + (1 - c) * f * sinAzimuth
                * (arc + c * sinArc * (middle + c * cosArc * (2 * middle * middle - 1)))
            if longitude.isNaN { return .nan }
            // Nearly opposite places have no solution of this form.
            if abs(longitude) > .pi { break }
            guard abs(longitude - previous) < 1e-12 else { continue }

            let b = Ellipsoid.polarRadius
            let u = cosAzimuth2 * (Ellipsoid.equatorialRadius * Ellipsoid.equatorialRadius - b * b) / (b * b)
            let scale = 1 + u / 16384 * (4096 + u * (-768 + u * (320 - 175 * u)))
            let d = u / 1024 * (256 + u * (-128 + u * (74 - 47 * u)))
            let correction = d * sinArc * (middle + d / 4 * (cosArc * (2 * middle * middle - 1)
                - d / 6 * middle * (4 * sinArc * sinArc - 3) * (4 * middle * middle - 3)))
            return b * scale * (arc - correction)
        }
        return Ellipsoid.halfMeridian
    }
}
