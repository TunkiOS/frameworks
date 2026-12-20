import Testing
@testable import QuartzCorePrivate

@Suite struct BezierCurveTests {
    @Test func namedCurvesExist() {
        for name in ["linear", "easeIn", "easeOut", "easeInEaseOut", "default"] {
            #expect(BezierCurve.named(name) != nil)
        }
        #expect(BezierCurve.named("bogus") == nil)
    }

    @Test func endsAreFixed() throws {
        for name in ["linear", "easeIn", "easeOut", "easeInEaseOut", "default"] {
            let curve = try #require(BezierCurve.named(name))
            #expect(abs(curve.value(at: 0)) < 1e-9)
            #expect(abs(curve.value(at: 1) - 1) < 1e-9)
        }
    }

    @Test func linearIsIdentity() throws {
        let curve = try #require(BezierCurve.named("linear"))
        for t in stride(from: 0.0, through: 1.0, by: 0.1) {
            #expect(abs(curve.value(at: t) - t) < 1e-6)
        }
    }

    @Test func easeInStartsSlowAndEaseOutStartsFast() throws {
        let easeIn = try #require(BezierCurve.named("easeIn"))
        let easeOut = try #require(BezierCurve.named("easeOut"))
        #expect(easeIn.value(at: 0.25) < 0.25)
        #expect(easeOut.value(at: 0.25) > 0.25)
    }

    @Test func easeInEaseOutIsSymmetric() throws {
        let curve = try #require(BezierCurve.named("easeInEaseOut"))
        #expect(abs(curve.value(at: 0.5) - 0.5) < 1e-6)
        #expect(abs(curve.value(at: 0.3) + curve.value(at: 0.7) - 1) < 1e-6)
    }
}
