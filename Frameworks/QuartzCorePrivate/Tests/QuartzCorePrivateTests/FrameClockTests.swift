import Testing
@testable import QuartzCorePrivate

@Suite struct FrameClockTests {
    @Test func defaultsToTheDisplayRate() {
        let clock = FrameClock()
        #expect(clock.rate == 60)
        #expect(clock.duration == 1.0 / 60)
        #expect(clock.frameInterval == 1)
    }

    @Test func slowerRatesAreHonouredAndFasterOnesCapped() {
        var clock = FrameClock()
        clock.preferredFramesPerSecond = 30
        #expect(clock.rate == 30 && clock.frameInterval == 2)
        clock.preferredFramesPerSecond = 240
        #expect(clock.rate == 60)
    }

    @Test func frameIntervalSetsTheRate() {
        var clock = FrameClock()
        clock.frameInterval = 4
        #expect(clock.preferredFramesPerSecond == 15)
        clock.frameInterval = 0
        #expect(clock.preferredFramesPerSecond == 60)
    }

    @Test func timesFollowTheFrame() {
        var clock = FrameClock()
        clock.record(frameAt: 10)
        #expect(clock.timestamp == 10)
        #expect(clock.targetTimestamp == 10 + 1.0 / 60)
    }

    @Test func rangesChooseTheirPreferredRateElseTheirMaximum() {
        #expect(FrameClock.framesPerSecond(minimum: 10, maximum: 40, preferred: 30) == 30)
        #expect(FrameClock.framesPerSecond(minimum: 10, maximum: 40, preferred: 0) == 40)
        #expect(FrameClock.framesPerSecond(minimum: 0, maximum: 0, preferred: 0) == 0)
    }
}
