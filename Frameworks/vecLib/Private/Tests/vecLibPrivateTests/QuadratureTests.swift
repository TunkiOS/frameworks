import Testing
import vecLibPrivate

@Suite struct QuadratureTests {
    func options(_ integrator: Quadrature.Integrator, absolute: Double = 1e-10, relative: Double = 1e-10, points: Int = 0,
                 intervals: Int = 50) -> Quadrature.Options {
        .init(integrator: integrator.rawValue, absoluteTolerance: absolute, relativeTolerance: relative, pointsPerInterval: points,
              maxIntervals: intervals)
    }

    /// An integrand from a function of one value.
    func each(_ f: @escaping (Double) -> Double) -> Quadrature.Function {
        { count, x, y in for i in 0..<count { y[i] = f(x[i]) } }
    }

    @Test(arguments: [Quadrature.Integrator.simple, .adaptive, .adaptiveSingular]) func aPolynomial(kind: Quadrature.Integrator) {
        let result = Quadrature.integrate(each { $0 * $0 }, from: 0, to: 3, options(kind), workspace: nil)
        #expect(abs(result.value - 9) < 1e-12 && result.status == .success)
        #expect(result.error != nil && result.error! <= 1e-9)
    }

    @Test func boundsInTheOtherOrderChangeTheSign() {
        let result = Quadrature.integrate(each { Double.sin($0) }, from: Double.pi, to: 0, options(.adaptive), workspace: nil)
        #expect(abs(result.value + 2) < 1e-10 && result.status == .success)
    }

    @Test func adaptingReachesWhatOnePassCannot() {
        let f = each { 1 / (1e-3 + $0 * $0) }
        let exact = 2 * Double.atan(1 / 1e-3.squareRoot()) / 1e-3.squareRoot()
        let simple = Quadrature.integrate(f, from: -1, to: 1, options(.simple), workspace: nil)
        #expect(simple.status == .maxEvaluations)
        let adaptive = Quadrature.integrate(f, from: -1, to: 1, options(.adaptive, intervals: 200), workspace: nil)
        #expect(adaptive.status == .success && abs(adaptive.value - exact) < 1e-8)
        let few = Quadrature.integrate(f, from: -1, to: 1, options(.adaptive, intervals: 2), workspace: nil)
        #expect(few.status == .maxEvaluations)
    }

    @Test func infiniteBounds() {
        let bell = each { Double.exp(-$0 * $0) }
        let whole = Quadrature.integrate(bell, from: -.infinity, to: .infinity, options(.adaptiveSingular), workspace: nil)
        #expect(whole.status == .success && abs(whole.value - Double.pi.squareRoot()) < 1e-8)
        let upward = Quadrature.integrate(each { Double.exp(-$0) }, from: 1, to: .infinity, options(.adaptiveSingular), workspace: nil)
        #expect(upward.status == .success && abs(upward.value - Double.exp(-1)) < 1e-8)
        let downward = Quadrature.integrate(each { Double.exp($0) }, from: -.infinity, to: 0, options(.adaptiveSingular), workspace: nil)
        #expect(downward.status == .success && abs(downward.value - 1) < 1e-8)
    }

    @Test func infiniteBoundsWithoutAMapping() {
        let bell = each { Double.exp(-$0 * $0) }
        let both = Quadrature.integrate(bell, from: -.infinity, to: .infinity, options(.adaptive), workspace: nil)
        #expect(both.value.isNaN && both.status == .maxEvaluations && both.error?.isNaN == true)
        let one = Quadrature.integrate(bell, from: 0, to: .infinity, options(.adaptive), workspace: nil)
        #expect(one.value.isNaN && one.status == .badBehaviour)
        let simple = Quadrature.integrate(bell, from: 0, to: .infinity, options(.simple), workspace: nil)
        #expect(simple.value == 0 && simple.status == .invalidArgument && simple.error == 0)
    }

    @Test func refusals() {
        let f = each { $0 }
        var unknown = options(.simple)
        unknown.integrator = 7
        let first = Quadrature.integrate(f, from: 0, to: 1, unknown, workspace: nil)
        #expect(first.value == 0 && first.status == .error && first.error == nil)
        let refused: [Quadrature.Options] = [
            options(.simple, absolute: 0, relative: 0),
            options(.adaptive, intervals: 0),
            options(.adaptive, points: 16),
        ]
        for asked in refused {
            let result = Quadrature.integrate(f, from: 0, to: 1, asked, workspace: nil)
            #expect(result.value == 0 && result.status == .invalidArgument && result.error == 0)
        }
        let small = Quadrature.integrate(f, from: 0, to: 1, options(.adaptive, intervals: 10), workspace: 319)
        #expect(small.status == .invalidArgument)
        let enough = Quadrature.integrate(f, from: 0, to: 1, options(.adaptive, intervals: 10), workspace: 320)
        #expect(enough.status == .success && abs(enough.value - 0.5) < 1e-14)
        let singular = Quadrature.integrate(f, from: 0, to: 1, options(.adaptiveSingular, intervals: 10), workspace: 320)
        #expect(singular.status == .invalidArgument)
        for points in [15, 21, 31, 41, 51, 61] {
            #expect(Quadrature.integrate(f, from: 0, to: 1, options(.adaptive, points: points), workspace: nil).status == .success)
        }
    }

    @Test func oneIntervalAllowed() {
        let f = each { $0 }
        let singular = Quadrature.integrate(f, from: 0, to: 1, options(.adaptiveSingular, intervals: 1), workspace: nil)
        #expect(singular.status == .maxEvaluations && abs(singular.value - 0.5) < 1e-14)
        let plain = Quadrature.integrate(f, from: 0, to: 1, options(.adaptive, intervals: 1), workspace: nil)
        #expect(plain.status == .success)
    }

    @Test func anIntegrandThatIsNotANumberStops() {
        let result = Quadrature.integrate(each { _ in .nan }, from: 0, to: 1, options(.adaptive), workspace: nil)
        #expect(result.status == .maxEvaluations && result.value.isNaN)
    }
}
