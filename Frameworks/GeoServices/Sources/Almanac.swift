import Foundation
import GeoServicesPrivate

/// The model, in a class so that its layout stays out of the public one's.
private final class Box { var almanac = Almanac() }

// QUIRK: a day without sunrise and sunset has the distant future and past for them, whether it is light or dark all day. Observed
// on macOS 27.0 above the arctic circle and at the pole; "polar" in Tests/main.swift pins it.
private func riseDate(_ day: SolarDay?) -> Date? { day.map { $0.rise.map(Date.init(timeIntervalSinceReferenceDate:)) ?? .distantFuture } }
private func setDate(_ day: SolarDay?) -> Date? { day.map { $0.set.map(Date.init(timeIntervalSinceReferenceDate:)) ?? .distantPast } }
private func transitDate(_ day: SolarDay?) -> Date? { day.map { Date(timeIntervalSinceReferenceDate: $0.transit) } }

@objc @implementation
extension GEOAlmanac {
    private final var days = Box()

    var isDayLight: Bool { days.almanac.isLight(at: Date().timeIntervalSinceReferenceDate) }

    var previousSunrise: Date? { riseDate(days.almanac.previous) }
    var previousTransit: Date? { transitDate(days.almanac.previous) }
    var previousSunset: Date? { setDate(days.almanac.previous) }
    var sunrise: Date? { riseDate(days.almanac.current) }
    var transit: Date? { transitDate(days.almanac.current) }
    var sunset: Date? { setDate(days.almanac.current) }
    var nextSunrise: Date? { riseDate(days.almanac.next) }
    var nextTransit: Date? { transitDate(days.almanac.next) }
    var nextSunset: Date? { setDate(days.almanac.next) }

    @objc(calculateAstronomicalTimeForLocation:)
    func calculateAstronomicalTime(forLocation location: GEOLocationCoordinate2D) {
        calculate(location, Date().timeIntervalSinceReferenceDate, Almanac.usualAltitude)
    }
    @objc(calculateAstronomicalTimeForLocation:altitudeInDegrees:)
    func calculateAstronomicalTime(forLocation location: GEOLocationCoordinate2D, altitudeInDegrees altitude: Double) {
        calculate(location, Date().timeIntervalSinceReferenceDate, altitude)
    }
    @objc(calculateAstronomicalTimeForLocation:time:)
    func calculateAstronomicalTime(forLocation location: GEOLocationCoordinate2D, time: Double) {
        calculate(location, time, Almanac.usualAltitude)
    }
    @objc(calculateAstronomicalTimeForLocation:time:altitudeInDegrees:)
    func calculateAstronomicalTime(forLocation location: GEOLocationCoordinate2D, time: Double, altitudeInDegrees altitude: Double) {
        calculate(location, time, altitude)
    }
    @objc(calculateAstronomicalTimeForLocation:time:altitudeInDegrees:options:)
    func calculateAstronomicalTime(forLocation location: GEOLocationCoordinate2D, time: Double, altitudeInDegrees altitude: Double, options: GEOAlmanacOptions) {
        calculate(location, time, altitude, options)
    }
    @objc(calculateAstronomicalTimeForLocation:date:altitudeInDegrees:options:)
    func calculateAstronomicalTime(forLocation location: GEOLocationCoordinate2D, date: Date, altitudeInDegrees altitude: Double, options: GEOAlmanacOptions) {
        calculate(location, date.timeIntervalSinceReferenceDate, altitude, options)
    }

    @objc(isDayLightForTime:)
    func isDayLight(forTime time: Double) -> Bool { days.almanac.isLight(at: time) }
    @objc(isDayLightForDate:)
    func isDayLight(for date: Date) -> Bool { days.almanac.isLight(at: date.timeIntervalSinceReferenceDate) }

    @nonobjc private final func calculate(_ location: GEOLocationCoordinate2D, _ time: Double, _ altitude: Double, _ options: GEOAlmanacOptions = [.previousDay, .currentDay, .nextDay]) {
        days.almanac = Almanac(latitude: location.latitude, longitude: location.longitude, time: time, altitude: altitude, days: AlmanacDays(rawValue: UInt(options.rawValue)))
    }
}
