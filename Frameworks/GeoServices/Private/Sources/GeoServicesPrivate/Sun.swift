import Foundation

/// Where the sun stands, from the usual short series for its mean place, its orbit's ellipse and the tilt of the Earth's axis
/// (NOAA's solar calculations use the same). Good to about a hundredth of a degree for some centuries around 2000.
public enum Sun {
    /// The direction of the sun from the center of the Earth, in degrees.
    struct Place { var rightAscension: Double, declination: Double, siderealTime: Double }

    /// Times are in seconds since the start of 2001 in UTC.
    static func place(at time: Double) -> Place {
        // Noon on January 1, 2000 is what the series count from, 365.5 days before.
        let days = time / 86400 + 365.5, centuries = days / 36525
        let anomaly = radians(357.52911 + 35999.05029 * centuries - 0.0001537 * centuries * centuries)
        let center = (1.914602 - 0.004817 * centuries) * sin(anomaly) + (0.019993 - 0.000101 * centuries) * sin(2 * anomaly) + 0.000289 * sin(3 * anomaly)
        let node = radians(125.04 - 1934.136 * centuries)
        let longitude = radians(280.46646 + 36000.76983 * centuries + 0.0003032 * centuries * centuries + center - 0.00569 - 0.00478 * sin(node))
        let tilt = radians(23.4392911 - 0.0130042 * centuries + 0.00256 * cos(node))
        return Place(
            rightAscension: degrees(atan2(cos(tilt) * sin(longitude), cos(longitude))),
            declination: degrees(asin(sin(tilt) * sin(longitude))),
            siderealTime: 280.46061837 + 360.98564736629 * days)
    }

    /// How far the sun is past its highest place in the sky, from -180 to 180 degrees.
    static func hourAngle(_ place: Place, longitude: Double) -> Double { wrapped(place.siderealTime + longitude - place.rightAscension) }

    /// How high it stands above the horizon, in degrees. The air's refraction is left out.
    public static func altitude(at time: Double, latitude: Double, longitude: Double) -> Double {
        let place = place(at: time), latitude = radians(latitude), declination = radians(place.declination)
        let angle = radians(hourAngle(place, longitude: longitude))
        let sine = sin(latitude) * sin(declination) + cos(latitude) * cos(declination) * cos(angle)
        // Rounding can take it a little past 1. What isn't a number stays so.
        return degrees(asin(abs(sine) > 1 ? sine.sign == .minus ? -1 : 1 : sine))
    }

    /// When it is highest, next to some time.
    static func transit(near time: Double, longitude: Double) -> Double {
        var time = time
        for _ in 0..<4 { time -= hourAngle(place(at: time), longitude: longitude) * secondsPerDegree }
        return time
    }

    /// When it crosses an altitude before (-1) or after (1) a transit. Nil if it stays on one side.
    static func crossing(_ side: Double, of transit: Double, altitude: Double, latitude: Double, longitude: Double) -> Double? {
        var time = transit
        let latitude = radians(latitude)
        // The sun moves among the stars all the while, so that each round is nearer than the last.
        for _ in 0..<8 {
            let place = place(at: time), declination = radians(place.declination)
            let cosine = (sin(radians(altitude)) - sin(latitude) * sin(declination)) / (cos(latitude) * cos(declination))
            guard abs(cosine) <= 1 else { return nil }
            time += wrapped(side * degrees(acos(cosine)) - hourAngle(place, longitude: longitude)) * secondsPerDegree
        }
        return time
    }

    /// How long the Earth takes to turn by a degree, next to the sun.
    private static let secondsPerDegree = 240.0
    private static func radians(_ degrees: Double) -> Double { degrees * .pi / 180 }
    private static func degrees(_ radians: Double) -> Double { radians * 180 / .pi }
    /// The same angle between -180 and 180 degrees.
    static func wrapped(_ angle: Double) -> Double { angle - 360 * ((angle / 360).rounded()) }
}
