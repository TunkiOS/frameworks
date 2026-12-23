#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// The direction, the distance and the tilt of a camera.
public struct CameraPose: Equatable, Sendable {
    /// Meters above the ground.
    public var altitude: Double
    /// Degrees from straight down.
    public var pitch: Double
    /// Degrees east of north.
    public var heading: Double
    public init(altitude: Double = 0, pitch: Double = 0, heading: Double = 0) { (self.altitude, self.pitch, self.heading) = (altitude, pitch, heading) }

    /// Meters to what is in the middle of the picture. The altitude is kept when the pitch changes.
    public var distance: Double {
        get { pitch == 0 ? altitude : altitude / cos(pitch * .pi / 180) }
        set { altitude = pitch == 0 ? newValue : newValue * cos(pitch * .pi / 180) }
    }

    /// The pose of a camera above one place that looks at another.
    public init(center: Coordinate, eye: Coordinate, altitude: Double) {
        let (meters, heading) = Geodesy.line(from: eye, to: center)
        self.init(altitude: altitude, pitch: atan2(meters, altitude) * 180 / .pi, heading: heading)
    }
}
