import Foundation

/// One day at a place. Times are in seconds since the start of 2001 in UTC.
public struct SolarDay: Equatable, Sendable {
    /// When the sun crosses the altitude on its way up, and down. Both are nil if it doesn't.
    public var rise: Double?, set: Double?
    public var transit: Double
}

/// Which days to work out. The numbers are those that programs pass.
public struct AlmanacDays: OptionSet, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let previous = AlmanacDays(rawValue: 1), current = AlmanacDays(rawValue: 2), next = AlmanacDays(rawValue: 4)
}

/// The days around a time at a place.
public struct Almanac: Sendable {
    /// What the sun's altitude is taken to be at sunrise and sunset, unless a program says otherwise.
    ///
    /// QUIRK: 3 degrees below the horizon, not the usual 0.83. Apple's describes itself so on macOS 27.0; `theDefaultAltitude` pins it.
    public static let usualAltitude = -3.0

    public private(set) var previous: SolarDay?, current: SolarDay?, next: SolarDay?
    private let latitude: Double, longitude: Double, altitude: Double

    /// Nothing worked out yet, on the equator at Greenwich.
    public init() { (latitude, longitude, altitude) = (0, 0, 0) }

    public init(latitude: Double, longitude: Double, time: Double, altitude: Double = usualAltitude, days: AlmanacDays = [.previous, .current, .next]) {
        (self.latitude, self.longitude, self.altitude) = (latitude, longitude, altitude)
        guard latitude.isFinite, longitude.isFinite, time.isFinite, altitude.isFinite else { return }
        // The current day is the first that isn't over: whose sunset, or without one whose noon, is still to come.
        func day(_ number: Int) -> SolarDay { Self.day(number, from: time, latitude: latitude, longitude: longitude, altitude: altitude) }
        guard let number = (-2...3).first(where: { let day = day($0); return day.set ?? day.transit > time }) else { return }
        if days.contains(.previous) { previous = day(number - 1) }
        // The next day comes with the current one.
        if !days.isDisjoint(with: [.current, .next]) { current = day(number) }
        if days.contains(.next) { next = day(number + 1) }
    }

    private static func day(_ number: Int, from time: Double, latitude: Double, longitude: Double, altitude: Double) -> SolarDay {
        let transit = Sun.transit(near: Sun.transit(near: time, longitude: longitude) + Double(number) * 86400, longitude: longitude)
        guard let rise = Sun.crossing(-1, of: transit, altitude: altitude, latitude: latitude, longitude: longitude),
              let set = Sun.crossing(1, of: transit, altitude: altitude, latitude: latitude, longitude: longitude) else { return SolarDay(transit: transit) }
        return SolarDay(rise: rise, set: set, transit: transit)
    }

    /// Whether the sun is above the altitude.
    public func isLight(at time: Double) -> Bool { Sun.altitude(at: time, latitude: latitude, longitude: longitude) > altitude }
}
