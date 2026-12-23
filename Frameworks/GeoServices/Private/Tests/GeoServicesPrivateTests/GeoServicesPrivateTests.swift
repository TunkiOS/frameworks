import Testing
@testable import GeoServicesPrivate

// The numbers are what Apple's GeoServices gives on macOS 27.0, in seconds since the start of 2001. Its own differ by some seconds
// from one call to the next, more so where the sun crosses the horizon at a small angle.

/// The start of 2026 in UTC.
private let newYear = 788_918_400.0

private func isNear(_ day: SolarDay?, _ rise: Double, _ transit: Double, _ set: Double, by seconds: Double = 10) -> Bool {
    guard let day, let dayRise = day.rise, let daySet = day.set else { return false }
    return abs(dayRise - rise) < seconds && abs(day.transit - transit) < seconds && abs(daySet - set) < seconds
}

@Suite struct AlmanacTests {
    @Test func places() {
        let london = Almanac(latitude: 51.5, longitude: 0, time: newYear + 3600)
        #expect(isNear(london.previous, 788860109.0, 788875390.4, 788890672.5))
        #expect(isNear(london.current, 788946506.6, 788961819.1, 788977132.5))
        #expect(isNear(london.next, 789032901.0, 789048247.7, 789063595.1))
        let june = newYear + 172.5 * 86400 + 3600
        #expect(isNear(Almanac(latitude: 40.7128, longitude: -74.006, time: june).current, 803812291.3, 803840285.9, 803868279.1))
        #expect(isNear(Almanac(latitude: -33.87, longitude: 151.21, time: june).current, 803854118.0, 803872639.7, 803891161.1))
        #expect(isNear(Almanac(latitude: 69.65, longitude: 18.96, time: newYear + 3600).current, 788954516.2, 788957271.9, 788960027.7, by: 20))
    }
    @Test func placesNearTheDateLine() {
        #expect(isNear(Almanac(latitude: 52, longitude: -179, time: newYear + 43200).current, 788989596.6, 789004792.7, 789019991.0))
        #expect(isNear(Almanac(latitude: -40, longitude: 179.5, time: newYear + 43200).current, 788977432.3, 789005146.4, 789032847.9))
    }
    @Test func altitudes() {
        for (altitude, rise, set) in [(0.0, 788947946.3, 788975692.6), (-6, 788945141.4, 788978497.8), (-18, 788940129.2, 788983511.1), (6, 788951179.4, 788972459.3)] {
            #expect(isNear(Almanac(latitude: 51.5, longitude: 0, time: newYear + 43200, altitude: altitude).current, rise, 788961822.0, set))
        }
    }
    @Test func theDefaultAltitude() throws {
        let day = try #require(Almanac(latitude: 51.5, longitude: 0, time: newYear).current)
        #expect(abs(Sun.altitude(at: try #require(day.rise), latitude: 51.5, longitude: 0) + 3) < 0.001)
        #expect(abs(Sun.altitude(at: try #require(day.set), latitude: 51.5, longitude: 0) + 3) < 0.001)
    }
    /// A day lasts until its sunset, and at any time of it the same day is the current one.
    @Test func whichDayIsCurrent() throws {
        let set = try #require(Almanac(latitude: 51.5, longitude: 0, time: newYear).current?.set)
        #expect(isNear(Almanac(latitude: 51.5, longitude: 0, time: set - 5).current, 788946506.6, 788961819.3, 788977132.5))
        #expect(isNear(Almanac(latitude: 51.5, longitude: 0, time: set + 5).current, 789032901.0, 789048243.3, 789063595.1))
        for hour in 0..<24 {
            let day = Almanac(latitude: 37.7749, longitude: -122.4194, time: newYear + Double(hour) * 3600)
            // Its sunset is at 1:13 in UTC.
            #expect(isNear(hour < 2 ? day.current : day.previous, 788886755.4, 788904779.4, 788922803.4))
        }
    }
    @Test func someDays() {
        func days(_ options: UInt) -> [Bool] {
            let almanac = Almanac(latitude: 51.5, longitude: 0, time: newYear, altitude: 0, days: AlmanacDays(rawValue: options))
            return [almanac.previous != nil, almanac.current != nil, almanac.next != nil]
        }
        #expect(days(0) == [false, false, false] && days(8) == [false, false, false])
        #expect(days(1) == [true, false, false] && days(2) == [false, true, false] && days(3) == [true, true, false])
        #expect(days(4) == [false, true, true] && days(5) == [true, true, true] && days(7) == [true, true, true])
    }
    @Test func withoutSunrise() throws {
        let june = newYear + 172.5 * 86400
        for hour in stride(from: 0.0, to: 24, by: 4) {
            let almanac = Almanac(latitude: 69.65, longitude: 18.96, time: june + hour * 3600), day = try #require(almanac.current)
            #expect(day.rise == nil && day.set == nil && abs(day.transit - 803904383) < 10)
            #expect(almanac.isLight(at: june + hour * 3600))
        }
        #expect(Almanac(latitude: 90, longitude: 0, time: newYear).current?.rise == nil)
        #expect(!Almanac(latitude: 90, longitude: 0, time: newYear).isLight(at: newYear))
    }
    @Test func light() {
        func hours(_ almanac: Almanac, from start: Double) -> String { (0..<24).map { almanac.isLight(at: start + Double($0) * 3600) ? "1" : "0" }.joined() }
        #expect(hours(Almanac(), from: newYear) == "000000011111111111100000")
        #expect(hours(Almanac(latitude: 51.5, longitude: 0, time: newYear, altitude: -18), from: newYear) == "000000011111111111100000")
        #expect(hours(Almanac(latitude: 51.5, longitude: 0, time: newYear, altitude: 6), from: newYear) == "000000000011111100000000")
        #expect(hours(Almanac(latitude: 51.5, longitude: 0, time: newYear), from: newYear + 172.5 * 86400) == "111111111000000011111111")
    }
    @Test func noNumbers() {
        let almanac = Almanac(latitude: .nan, longitude: 0, time: newYear)
        #expect(almanac.current == nil && !almanac.isLight(at: newYear))
        #expect(Almanac(latitude: 0, longitude: 0, time: .infinity).current == nil)
        _ = Almanac(latitude: 0, longitude: 0, time: 1e300)
    }
}

@Suite struct TicketTests {
    @Test func answers() {
        let ticket = TicketState()
        #expect(ticket.answer == .nothingFound)
        ticket.cancel()
        #expect(ticket.answer == .cancelled)
    }
}
