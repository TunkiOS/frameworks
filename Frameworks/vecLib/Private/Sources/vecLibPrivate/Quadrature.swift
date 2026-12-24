/// The integral of a function over an interval, by 15-point Gauss-Kronrod rules.
///
/// The integrator that doesn't adapt tries the whole interval, then its halves, then its quarters. The adaptive ones
/// halve the piece with the largest error estimate until the tolerance is met or the pieces run out. An infinite
/// bound is mapped onto (0, 1] by x = a + (1 - t) / t and its mirror images.
public enum Quadrature {
    /// How the interval is worked.
    public enum Integrator: UInt32, Sendable {
        /// No adapting.
        case simple = 0
        /// Adaptive.
        case adaptive = 1
        /// Adaptive, meant for functions with singularities.
        case adaptiveSingular = 2

        /// Bytes of the caller's workspace an interval takes.
        var workspacePerInterval: Int { self == .adaptive ? 32 : 152 }
    }

    /// What was asked.
    public struct Options: Sendable {
        /// The integrator's number, which may be none of them.
        public var integrator: UInt32
        /// The error allowed, as it is.
        public var absoluteTolerance: Double
        /// The error allowed, as a share of the result.
        public var relativeTolerance: Double
        /// Points to an interval for the adaptive integrator: 0 or one of 15, 21, 31, 41, 51, 61.
        public var pointsPerInterval: Int
        /// The most pieces the interval is cut into.
        public var maxIntervals: Int

        /// Options from their five values.
        public init(integrator: UInt32, absoluteTolerance: Double, relativeTolerance: Double, pointsPerInterval: Int, maxIntervals: Int) {
            self.integrator = integrator
            self.absoluteTolerance = absoluteTolerance
            self.relativeTolerance = relativeTolerance
            self.pointsPerInterval = pointsPerInterval
            self.maxIntervals = maxIntervals
        }
    }

    /// How it went.
    public enum Status: Int32, Sendable {
        case success = 0
        case error = -1
        case invalidArgument = -2
        case allocation = -3
        case `internal` = -99
        case maxEvaluations = -101
        case badBehaviour = -102
    }

    /// The integral, how it went, and the estimate of its error; no estimate when the integrator is unknown.
    public typealias Result = (value: Double, status: Status, error: Double?)

    /// A function that fills `count` values of the integrand at `count` points.
    public typealias Function = (_ count: Int, _ x: UnsafePointer<Double>, _ y: UnsafeMutablePointer<Double>) -> Void

    static let nodes: [Double] = [
        0.991455371120812639206854697526329, 0.949107912342758524526189684047851, 0.864864423359769072789712788640926,
        0.741531185599394439863864773280788, 0.586087235467691130294144845693013, 0.405845151377397166906606412076961,
        0.207784955007898467600689403773245, 0.0,
    ]
    static let kronrodWeights: [Double] = [
        0.022935322010529224963732008058970, 0.063092092629978553290700663189204, 0.104790010322250183839876322541518,
        0.140653259715525918745189590510238, 0.169004726639267902826583426598550, 0.190350578064785409913256402421014,
        0.204432940075298892414161999234649, 0.209482141084727828012999174891714,
    ]
    /// The weights of the 7-point Gauss rule, at the odd nodes and the middle.
    static let gaussWeights: [Double] = [
        0.129484966168869693270611432679082, 0.279705391489276667901467771423780, 0.381830050505118944950369775488975,
        0.417959183673469387755102040816327,
    ]

    /// How the interval of integration is mapped onto the one the rule works over.
    enum Mapping { case finite, upward(Double), downward(Double), both }

    /// The integrand at 15 points of the working interval.
    static func evaluate(_ f: Function, _ mapping: Mapping, _ t: [Double]) -> [Double] {
        var x = t, y = [Double](repeating: 0, count: t.count)
        for (i, u) in t.enumerated() {
            switch mapping {
            case .finite: break
            case .upward(let bound): x[i] = bound + (1 - u) / u
            case .downward(let bound): x[i] = bound - (1 - u) / u
            case .both: x[i] = (1 - u) / u
            }
        }
        f(t.count, x, &y)
        if case .finite = mapping { return y }
        for (i, u) in t.enumerated() { y[i] /= u * u }
        if case .both = mapping {
            // f(x) + f(-x) over (0, 1]: the mirror image too.
            var z = [Double](repeating: 0, count: t.count)
            f(t.count, x.map { -$0 }, &z)
            for (i, u) in t.enumerated() { y[i] += z[i] / (u * u) }
        }
        return y
    }

    /// One step of the rule over [a, b]: the estimate and its error.
    static func rule(_ f: Function, _ mapping: Mapping, _ a: Double, _ b: Double) -> (Double, Double) {
        let centre = (a + b) / 2, half = (b - a) / 2
        var t = [Double](repeating: centre, count: 15)
        for i in 0..<7 {
            t[2 * i] = centre - half * nodes[i]
            t[2 * i + 1] = centre + half * nodes[i]
        }
        let y = evaluate(f, mapping, t)
        var kronrod = y[14] * kronrodWeights[7], gauss = y[14] * gaussWeights[3]
        for i in 0..<7 {
            let pair = y[2 * i] + y[2 * i + 1]
            kronrod += pair * kronrodWeights[i]
            if i & 1 != 0 { gauss += pair * gaussWeights[i / 2] }
        }
        return (kronrod * half, abs((kronrod - gauss) * half))
    }

    /// The integral of `f` from `a` to `b`. `workspace` is the size of the caller's workspace, when there is one.
    public static func integrate(_ f: Function, from a: Double, to b: Double, _ options: Options, workspace: Int?) -> Result {
        // QUIRK: the refusals below were observed on macOS 27.0 by calling quadrature_integrate with each option out
        // of range in turn: an unknown integrator gives an error and leaves the error estimate alone; the rest give
        // an invalid argument, 0 and an error estimate of 0. Pinned by "refusals" in Tests/main.m.
        guard let kind = Integrator(rawValue: options.integrator) else { return (0, .error, nil) }
        let adaptive = kind != .simple, unbounded = a.isInfinite || b.isInfinite
        let points = options.pointsPerInterval, limit = options.maxIntervals
        func met(_ error: Double, _ total: Double) -> Bool {
            error <= max(options.absoluteTolerance, options.relativeTolerance * abs(total))
        }
        // No tolerance at all: neither one as it is nor a share the arithmetic can reach.
        let noTolerance = options.absoluteTolerance <= 0 && options.relativeTolerance < max(50 * Double.ulpOfOne, 0.5e-28)
        let badPoints = kind == .adaptive && ![0, 15, 21, 31, 41, 51, 61].contains(points)
        let smallWorkspace = adaptive && workspace.map { UInt(bitPattern: $0) < UInt(bitPattern: limit) &* UInt(kind.workspacePerInterval) } == true
        if noTolerance || (!adaptive && unbounded) || (adaptive && limit == 0) || badPoints || smallWorkspace {
            return (0, .invalidArgument, 0)
        }
        // QUIRK: observed on macOS 27.0: the plain adaptive integrator has no mapping for an infinite bound and
        // answers NaN, with too many evaluations when both bounds are infinite and bad behaviour when one is.
        // Pinned by "infinite bounds" in Tests/main.m.
        if kind == .adaptive && unbounded {
            return (.nan, a.isInfinite && b.isInfinite ? .maxEvaluations : .badBehaviour, .nan)
        }

        var (low, high, sign) = a > b ? (b, a, -1.0) : (a, b, 1.0)
        var mapping = Mapping.finite
        if unbounded {
            mapping = low.isInfinite && high.isInfinite ? .both : high.isInfinite ? .upward(low) : .downward(high)
            (low, high) = (0, 1)
        }

        if !adaptive {
            // The whole interval, then 2 and 4 equal pieces of it.
            var total = 0.0, error = 0.0
            for pieces in [1, 2, 4] {
                (total, error) = (0, 0)
                let width = (high - low) / Double(pieces)
                for i in 0..<pieces {
                    let (value, e) = rule(f, mapping, low + Double(i) * width, i + 1 == pieces ? high : low + Double(i + 1) * width)
                    total += value
                    error += e
                }
                if met(error, total) { return (sign * total, .success, error) }
            }
            return (sign * total, .maxEvaluations, error)
        }

        struct Piece { var a, b, value, error: Double }
        let first = rule(f, mapping, low, high)
        var pieces = [Piece(a: low, b: high, value: first.0, error: first.1)]
        var total = first.0, error = first.1
        // QUIRK: observed on macOS 27.0: with one interval allowed, the integrator for singularities reports too
        // many evaluations beside a result that met the tolerance; the plain adaptive one reports success.
        // Pinned by "one interval" in Tests/main.m.
        var outcome: Status = kind == .adaptiveSingular && limit == 1 ? .maxEvaluations : .success
        while !met(error, total) {
            if UInt(bitPattern: pieces.count) >= UInt(bitPattern: limit) || error.isNaN || total.isNaN {
                outcome = .maxEvaluations
                break
            }
            var worst = 0
            for i in 1..<pieces.count where pieces[i].error > pieces[worst].error { worst = i }
            let piece = pieces[worst], middle = (piece.a + piece.b) / 2
            let left = rule(f, mapping, piece.a, middle), right = rule(f, mapping, middle, piece.b)
            pieces[worst] = Piece(a: piece.a, b: middle, value: left.0, error: left.1)
            pieces.append(Piece(a: middle, b: piece.b, value: right.0, error: right.1))
            (total, error) = (0, 0)
            for piece in pieces {
                total += piece.value
                error += piece.error
            }
        }
        return (sign * total, outcome, error)
    }
}
