import Testing
@testable import QuartzCorePrivate

@Suite struct AnimationTimingTests {
    private func timing(duration: Double = 2, _ configure: (inout AnimationTiming) -> Void = { _ in }) -> AnimationTiming {
        var t = AnimationTiming()
        t.duration = duration
        configure(&t)
        return t
    }

    @Test func progressRunsFromZeroToOne() {
        let t = timing()
        #expect(t.progress(at: 0, duration: 2) == 0)
        #expect(t.progress(at: 1, duration: 2) == 0.5)
        #expect(t.progress(at: 1.5, duration: 2) == 0.75)
    }

    @Test func noEffectBeforeBeginOrAfterEndWithoutFill() {
        let t = timing { $0.beginTime = 1 }
        #expect(t.progress(at: 0.5, duration: 2) == nil)
        #expect(t.progress(at: 3, duration: 2) == nil)
    }

    @Test func fillModes() {
        let backwards = timing { $0.beginTime = 1; $0.fillMode = "backwards" }
        #expect(backwards.progress(at: 0, duration: 2) == 0)
        #expect(backwards.progress(at: 5, duration: 2) == nil)
        let forwards = timing { $0.beginTime = 1; $0.fillMode = "forwards" }
        #expect(forwards.progress(at: 0, duration: 2) == nil)
        #expect(forwards.progress(at: 5, duration: 2) == 1)
        let both = timing { $0.beginTime = 1; $0.fillMode = "both" }
        #expect(both.progress(at: 0, duration: 2) == 0)
        #expect(both.progress(at: 5, duration: 2) == 1)
    }

    @Test func repeatCountAndDuration() {
        let counted = timing { $0.repeatCount = 2.5 }
        #expect(counted.activeDuration(duration: 2) == 5)
        #expect(counted.progress(at: 3, duration: 2) == 0.5)
        let timed = timing { $0.repeatCount = 5; $0.repeatDuration = 3 }
        #expect(timed.activeDuration(duration: 2) == 3)
        let forever = timing { $0.repeatCount = .infinity }
        #expect(forever.activeDuration(duration: 2) == .infinity)
        #expect(forever.endTime(duration: 2) == .infinity)
    }

    @Test func autoreverseCountsBackDown() {
        let t = timing { $0.autoreverses = true }
        #expect(t.cycle(duration: 2) == 4)
        #expect(t.progress(at: 1, duration: 2) == 0.5)
        #expect(t.progress(at: 3, duration: 2) == 0.5)
        #expect(t.progress(at: 3.5, duration: 2) == 0.25)
    }

    @Test func speedAndOffset() {
        let fast = timing { $0.speed = 2 }
        #expect(fast.progress(at: 0.5, duration: 2) == 0.5)
        #expect(fast.endTime(duration: 2) == 1)
        let offset = timing { $0.timeOffset = 1 }
        #expect(offset.progress(at: 0, duration: 2) == 0.5)
        #expect(offset.endTime(duration: 2) == 1)
        #expect(timing { $0.speed = 0 }.endTime(duration: 2) == .infinity)
    }

    @Test func zeroDurationIsDoneOnceBegun() {
        let t = timing(duration: 0) { $0.beginTime = 1 }
        #expect(t.progress(at: 0, duration: 0) == nil)
        #expect(t.progress(at: 1, duration: 0) == 1)
    }

    @Test func holdsEndKeepsTheEndInEffect() {
        let t = timing()
        #expect(t.progress(at: 2, duration: 2) == nil)
        #expect(t.progress(at: 2, duration: 2, holdsEnd: true) == 1)
    }

    @Test func completedPasses() {
        let t = timing { $0.repeatCount = 3 }
        #expect(t.completedPasses(at: 0.5, duration: 2) == 0)
        #expect(t.completedPasses(at: 2.5, duration: 2) == 1)
        #expect(t.completedPasses(at: 100, duration: 2) == 3)
        #expect(t.completedPasses(at: 1, duration: 0) == 0)
    }
}
