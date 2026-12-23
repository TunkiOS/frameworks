import Foundation
import GeoServices

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

/// The start of 2026 in UTC.
let newYear = 788_918_400.0
func isNear(_ date: Date?, _ seconds: Double, by tolerance: Double = 10) -> Bool {
    date.map { abs($0.timeIntervalSinceReferenceDate - seconds) < tolerance } ?? false
}

func testAlmanac() {
    let almanac = GEOAlmanac()
    check(almanac.sunrise == nil && almanac.transit == nil && almanac.nextSunset == nil && almanac.previousSunrise == nil, "nothing worked out")
    check(almanac.isDayLight(forTime: newYear + 43200) && !almanac.isDayLight(forTime: newYear), "light without a place")

    let london = GEOLocationCoordinate2D(latitude: 51.5, longitude: 0)
    almanac.calculateAstronomicalTime(forLocation: london, time: newYear + 3600)
    check(isNear(almanac.previousSunrise, 788860109.0) && isNear(almanac.previousTransit, 788875390.4) && isNear(almanac.previousSunset, 788890672.5), "previous")
    check(isNear(almanac.sunrise, 788946506.6) && isNear(almanac.transit, 788961819.1) && isNear(almanac.sunset, 788977132.5), "current")
    check(isNear(almanac.nextSunrise, 789032901.0) && isNear(almanac.nextTransit, 789048247.7) && isNear(almanac.nextSunset, 789063595.1), "next")
    check(almanac.isDayLight(for: Date(timeIntervalSinceReferenceDate: newYear + 43200)) && !almanac.isDayLight(for: Date(timeIntervalSinceReferenceDate: newYear)), "light")

    almanac.calculateAstronomicalTime(forLocation: london, time: newYear + 43200, altitudeInDegrees: 0)
    check(isNear(almanac.sunrise, 788947946.3) && isNear(almanac.sunset, 788975692.6), "altitude")
    almanac.calculateAstronomicalTime(forLocation: london, time: newYear + 43200, altitudeInDegrees: 0, options: .previousDay)
    check(isNear(almanac.previousSunrise, 788861551.5) && almanac.sunrise == nil && almanac.nextSunrise == nil, "one day")
    almanac.calculateAstronomicalTime(forLocation: london, date: Date(timeIntervalSinceReferenceDate: newYear + 43200), altitudeInDegrees: 0, options: .nextDay)
    check(almanac.previousSunrise == nil && isNear(almanac.sunrise, 788947946.3) && isNear(almanac.nextSunrise, 789034337.7), "next day")

    almanac.calculateAstronomicalTime(forLocation: london)
    check(isNear(almanac.transit, Date().timeIntervalSinceReferenceDate, by: 86400) && almanac.isDayLight == almanac.isDayLight(for: Date()), "now")
    almanac.calculateAstronomicalTime(forLocation: london, altitudeInDegrees: -6)
    check(isNear(almanac.transit, Date().timeIntervalSinceReferenceDate, by: 86400), "now with an altitude")

    let polar = GEOLocationCoordinate2D(latitude: 69.65, longitude: 18.96)
    almanac.calculateAstronomicalTime(forLocation: polar, time: newYear + 172.5 * 86400)
    check(almanac.sunrise == .distantFuture && almanac.sunset == .distantPast && isNear(almanac.transit, 803904383), "polar")
}

func testCountry() {
    let configuration = GEOCountryConfiguration.shared()
    check(configuration === GEOCountryConfiguration.shared(), "one configuration")
    check(configuration.countryCode == Locale.current.region?.identifier, "country")
}

func testTraits() {
    let traits = GEOMapService.shared().defaultTraits()
    traits.displayRegion = nil
    check(!traits.hasDisplayRegion, "no region")
    traits.displayRegion = "GB"
    let copy = traits.copy() as! GEOMapServiceTraits
    check(copy !== traits && copy.displayRegion == "GB" && copy.hasDisplayRegion && copy.isEqual(traits), "copy")
    copy.displayRegion = "FR"
    check(traits.displayRegion == "GB" && !copy.isEqual(traits), "copies are apart")
}

/// Apple's asks its servers, so this is only for ours.
func testTickets() {
    func code(_ ticket: any GEOMapServiceTicket, cancels: Bool = false) -> Int? {
        var code: Int?, count = 0
        let done = DispatchSemaphore(value: 0), queue = DispatchQueue(label: "tickets")
        ticket.submit(handler: { items, error in
            check(items == nil && (error as NSError?)?.domain == "kCLErrorDomain", "answer")
            dispatchPrecondition(condition: .onQueue(queue))
            (code, count) = ((error as NSError?)?.code, count + 1)
            done.signal()
        }, auditToken: nil, timeout: 1, networkActivity: nil, queue: queue)
        check(done.wait(timeout: .now() + 5) == .success, "an answer comes")
        queue.sync {}
        check(count == 1, "one answer")
        return code
    }
    let service = GEOMapService.shared(), place = GEOLocationCoordinate2D(latitude: 51.5, longitude: 0)
    check(service === GEOMapService.shared(), "one service")
    check(code(service.ticket(forForwardGeocodeString: "London", maxResults: 1, traits: nil)) == 8, "search")
    check(code(service.ticket(forReverseGeocodeCoordinate: place, shiftLocationsIfNeeded: false, traits: nil)) == 8, "reverse search")
    let ticket = service.ticket(forReverseGeocodeCoordinate: place, shiftLocationsIfNeeded: false, preserveOriginalLocation: true, traits: service.defaultTraits())
    ticket.cancel()
    check(code(ticket) == 10, "given up")
}

testAlmanac()
testCountry()
testTraits()
if !Bundle(for: GEOAlmanac.self).bundlePath.hasPrefix("/System/") { testTickets() }
print("GeoServices tests passed")
