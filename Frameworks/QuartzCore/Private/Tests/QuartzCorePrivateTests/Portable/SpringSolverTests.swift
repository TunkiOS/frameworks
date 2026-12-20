import Testing
@testable import QuartzCorePrivate

@Suite struct SpringSolverTests {
    private func spring(damping: Double, velocity: Double = 0, overdamping: Bool = false) -> SpringSolver {
        SpringSolver(mass: 1, stiffness: 100, damping: damping, velocity: velocity, allowsOverdamping: overdamping)
    }

    @Test func startsAtZeroAndEndsAtOne() {
        for damping in [2.0, 20, 40] {
            let s = spring(damping: damping, overdamping: true)
            #expect(abs(s.progress(at: 0)) < 1e-9)
            #expect(abs(s.progress(at: 30) - 1) < 1e-6)
        }
    }

    @Test func negativeTimeIsTheStart() {
        #expect(spring(damping: 10).progress(at: -5) == spring(damping: 10).progress(at: 0))
    }

    @Test func underdampedOvershoots() {
        let s = spring(damping: 2)
        let peak = stride(from: 0.0, through: 3, by: 0.01).map { s.progress(at: $0) }.max() ?? 0
        #expect(peak > 1)
    }

    @Test func criticallyDampedDoesNotOvershoot() {
        let s = spring(damping: 20)
        #expect(abs(s.ratio - 1) < 1e-9)
        let peak = stride(from: 0.0, through: 5, by: 0.01).map { s.progress(at: $0) }.max() ?? 0
        #expect(peak <= 1 + 1e-9)
    }

    @Test func overdampingIsCappedUnlessAllowed() {
        let capped = spring(damping: 40)
        let allowed = spring(damping: 40, overdamping: true)
        #expect(capped.progress(at: 0.3) != allowed.progress(at: 0.3))
        #expect(capped.progress(at: 0.3) == spring(damping: 20).progress(at: 0.3))
    }

    @Test func initialVelocityMovesTheSpringFaster() {
        #expect(spring(damping: 20, velocity: 5).progress(at: 0.05) > spring(damping: 20).progress(at: 0.05))
    }

    @Test func settlingDuration() {
        #expect(spring(damping: 0).settlingDuration == Double(Float.greatestFiniteMagnitude))
        #expect(spring(damping: .infinity).settlingDuration == 0)
        let s = spring(damping: 4)
        // Past the settling time the spring stays within a thousandth of its end.
        for t in stride(from: s.settlingDuration, through: s.settlingDuration + 3, by: 0.05) {
            #expect(abs(s.progress(at: t) - 1) <= 0.001 + 1e-9)
        }
    }

    @Test func perceptualDurationAndBounceRoundTrip() {
        let s = SpringSolver.perceptual(duration: 0.5, bounce: 0.3)
        #expect(abs(s.perceptualDuration - 0.5) < 1e-6)
        #expect(abs(s.bounce - 0.3) < 1e-6)
    }

    @Test func parametersAreClamped() {
        let s = SpringSolver(mass: 0, stiffness: 0, damping: -3, velocity: 0, allowsOverdamping: false)
        #expect(s.mass > 0 && s.stiffness > 0 && s.damping == 0)
    }
}
