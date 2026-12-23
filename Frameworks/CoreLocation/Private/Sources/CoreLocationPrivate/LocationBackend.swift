/// Whether the person lets the program know where they are.
public enum LocationPermission: Sendable {
    /// They have not been asked.
    case notDetermined
    case denied
    case allowed
    /// There is no permission to give here.
    case unsupported
}

/// A position a platform found.
public struct Fix: Equatable, Sendable {
    /// Degrees north and east.
    public var latitude, longitude: Double
    /// Meters above sea level; nil when not known.
    public var altitude: Double?
    /// The error radius in meters; nil when not known.
    public var accuracy: Double?
    /// Meters per second; nil when not known.
    public var speed: Double?
    /// Degrees clockwise from north; nil when not known.
    public var course: Double?
    /// Seconds since 1970.
    public var time: Double

    public init(latitude: Double, longitude: Double, altitude: Double? = nil, accuracy: Double? = nil, speed: Double? = nil,
                course: Double? = nil, time: Double = 0) {
        (self.latitude, self.longitude, self.altitude, self.accuracy) = (latitude, longitude, altitude, accuracy)
        (self.speed, self.course, self.time) = (speed, course, time)
    }
}

/// What finds the position: the platform layer, or a test's stand-in. Every call is made on the service's queue.
public protocol LocationBackend: AnyObject, Sendable {
    /// Hears what the platform reports, on the same queue.
    var delegate: (any LocationBackendDelegate)? { get set }
    /// Whether the platform can find the position. Opens it the first time.
    func isAvailable() -> Bool
    func permission() -> LocationPermission
    /// Asks the person; the delegate hears the answer. False when they can't be asked.
    func requestPermission() -> Bool
    /// Begins updates, or changes the accuracy asked for, in meters; 0 is the best there is.
    func startUpdates(accuracy: Double) -> Bool
    func stopUpdates()
    /// Lets the platform report what has happened.
    func pump()
}

/// What a backend calls when the platform reports something.
public protocol LocationBackendDelegate: AnyObject {
    func permissionChanged(_ permission: LocationPermission)
    func positionFound(_ fix: Fix)
    func positionFailed()
}
