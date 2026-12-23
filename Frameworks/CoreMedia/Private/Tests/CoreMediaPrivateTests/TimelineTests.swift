import Testing
@testable import CoreMediaPrivate

/// A clock that goes only when told to.
private final class ManualClock: MediaTimeSource, @unchecked Sendable {
    var time = MediaTime.zero
    var mediaSource: (any MediaTimeSource)? { nil }
}

@Suite struct TimelineTests {
    private func time(_ value: Int64, _ scale: Int32) -> MediaTime { MediaTime(value: value, scale: scale) }
    private let clock = ManualClock()

    /// Two seconds for each of the clock, and one that goes at half of that.
    private func chain() throws -> (first: MediaTimebase, second: MediaTimebase) {
        let first = MediaTimebase(source: clock), second = MediaTimebase(source: first)
        try first.setAnchor(time(10, 1), source: time(1000, 1), rate: 2)
        try second.setAnchor(time(100, 1), source: time(10, 1), rate: 0.5)
        return (first, second)
    }

    @Test func goingAlong() throws {
        let timebase = MediaTimebase(source: clock)
        #expect(timebase.time == time(0, 1) && timebase.rate == 0)
        try timebase.setTime(time(5, 1))
        timebase.setRate(2)
        clock.time = time(3, 1)
        #expect(timebase.time.compare(time(11, 1)) == 0)
        #expect(throws: MediaError(-12748)) { try timebase.setTime(.invalid) }
        #expect(throws: MediaError(-12749)) { try timebase.setSource(MediaTimebase(source: timebase)) }
    }

    @Test func converting() throws {
        let (first, second) = try chain()
        #expect(MediaSync.convert(time(1001, 1), from: clock, to: first) == time(12, 1))
        #expect(MediaSync.convert(time(600_601, 600), from: clock, to: first) == time(7202, 600))
        #expect(MediaSync.convert(time(1001, 1), from: clock, to: second) == time(101, 1))
        #expect(MediaSync.convert(time(1000, 1), from: second, to: first) == time(1810, 1))
        #expect(MediaSync.convert(.positiveInfinity, from: clock, to: first) == .invalid)
        #expect(MediaSync.rate(of: second, relativeTo: clock) == 1 && MediaSync.rate(of: clock, relativeTo: first) == 0.5)
        first.setRate(0)
        #expect(MediaSync.convert(time(1, 1), from: first, to: clock) == .invalid && MediaSync.rate(of: clock, relativeTo: first).isNaN)
    }

    @Test func convertingBack() throws {
        let (_, second) = try chain(), third = MediaTimebase(source: clock)
        try third.setAnchor(time(7, 1), source: time(1000, 1), rate: 4)
        #expect(MediaSync.convert(time(1000, 1), from: second, to: clock) == time(1_900_000_000_000, 1_000_000_000))
        #expect(MediaSync.convert(time(1000, 1), from: second, to: third) == time(3_607_000_000_000, 1_000_000_000))
    }

    @Test func changes() throws {
        nonisolated(unsafe) var changes: [MediaTimebase.Change] = []
        let timebase = MediaTimebase(source: clock) { changes.append($1) }
        try timebase.setTime(time(3, 1))
        try timebase.setTime(time(3, 1))
        timebase.setRate(1)
        timebase.setRate(1)
        #expect(changes == [.jumped, .rateChanged])
    }

    @Test func alarms() throws {
        let timebase = MediaTimebase(source: clock), id = ObjectIdentifier(clock)
        #expect(throws: MediaError(-12749)) { try timebase.setAlarm(id, at: time(1, 1)) }
        timebase.addAlarm(id)
        #expect(try timebase.setAlarm(id, at: time(4, 1)) == nil)
        timebase.setRate(2)
        #expect(timebase.waitAfterChange(id) == 2)
        #expect(try timebase.setAlarm(id, at: time(-1, 1)) == 0)
        try timebase.removeAlarm(id)
        #expect(!timebase.hasAlarm(id))
    }

    @Test func alarmJumpedOver() throws {
        let timebase = MediaTimebase(source: clock), id = ObjectIdentifier(clock)
        timebase.setRate(1)
        timebase.addAlarm(id)
        #expect(try timebase.setAlarm(id, at: time(5, 1)) == 5)
        try timebase.setTime(time(100, 1))
        #expect(timebase.waitAfterChange(id) == nil)
    }

    @Test func units() {
        let units = MediaTimeUnits(numerator: 125, denominator: 3)
        #expect(units.time(units: 24_000_000) == time(1_000_000_000, 1_000_000_000) && units.time(units: 1) == time(41, 1_000_000_000))
        #expect(units.units(of: time(1, 3)) == 7_999_999 && units.units(of: .invalid) == 0)
    }
}
