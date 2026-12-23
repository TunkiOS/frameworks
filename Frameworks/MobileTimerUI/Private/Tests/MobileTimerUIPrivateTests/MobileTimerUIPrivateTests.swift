#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif
import MobileTimerUIPrivate
import Testing

@Suite struct ClockTextTests {
    // Recorded from the system's framework on macOS 27.0.
    @Test func stopwatch() {
        let expected = [(0, "00:00.00"), (0.005, "00:00.00"), (0.999, "00:00.99"), (59.996, "00:59.99"), (61.5, "01:01.50"), (3599.99, "59:59.98"),
                        (3661.25, "1:01:01.25"), (360000, "100:00:00.00"), (-61.5, "00:00.00")]
        for (seconds, text) in expected { #expect(ClockText.stopwatch(seconds) == text) }
        #expect(ClockText.stopwatch(.nan) == "00:00.00" && ClockText.stopwatch(.infinity) == "00:00.00")
    }

    @Test func distances() {
        let expected = [(0, "+0HRS"), (3600, "+1HR"), (-3600, "-1HR"), (19800, "+5:30"), (-18300, "-5:05"), (1800, "+30MINS"), (90, "+1MINS"), (-30, "-0MINS"), (50400, "+14HRS")]
        for (offset, text) in expected {
            #expect(ClockText.dayAndDistance(secondOfDay: 20000, offset: offset, abbreviation: nil, space: false) == "Today, " + text)
        }
        #expect(ClockText.dayAndDistance(secondOfDay: 0, offset: -60, abbreviation: "ABC", space: true) == "Yesterday, ABC, -1 MINS")
        #expect(ClockText.dayAndDistance(secondOfDay: 82800, offset: 3600, abbreviation: nil, space: true) == "Tomorrow, +1 HR")
        #expect(ClockText.dayAndDistance(secondOfDay: 82799, offset: 3600, abbreviation: nil, space: true) == "Today, +1 HR")
    }
}

@Suite struct ClockFaceTests {
    @Test func nights() {
        #expect((0...23).filter { !ClockFace.isNight(hour: $0) } == Array(6...17))
    }

    @Test func hands() {
        let turns = ClockFace.turns(hour: 15, minute: 15, second: 30)
        #expect(abs(turns.hour * 360 - 97.5) < 1e-9 && turns.minute == 0.25 && turns.second == 0.5)
    }

    @Test func numerals() {
        let twelve = ClockFace.cell.center(of: 12, sine: sin, cosine: cos), three = ClockFace.cell.center(of: 3, sine: sin, cosine: cos)
        #expect(abs(twelve.x - 60) < 1e-9 && abs(twelve.y - 11.5) < 1e-9)
        #expect(abs(three.x - 108.5) < 1e-9 && abs(three.y - 60) < 1e-9)
    }
}

@Suite struct CountdownTests {
    @Test func angles() {
        #expect([0, 15, 60, 90, -1].map { Countdown.angle($0, of: 60) } == [-90, 0, 270, 270, -90] && Countdown.angle(1, of: 0) == -90)
    }

    @Test func states() {
        var countdown = Countdown()
        #expect(countdown.pause() == .none && countdown.state == .stopped)
        #expect(countdown.start() == .begin && countdown.state == .running)
        #expect(countdown.resume() == .none && countdown.state == .running)
        #expect(countdown.pause() == .hold && countdown.pause() == .none && countdown.state == .paused)
        #expect(countdown.resume() == .goOn && countdown.state == .running)
        #expect(countdown.stop() == .end && countdown.state == .stopped)
        #expect(countdown.resume() == .begin && countdown.state == .running)
    }
}
