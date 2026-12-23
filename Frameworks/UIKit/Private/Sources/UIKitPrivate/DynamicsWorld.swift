import Foundation

// A small two-dimensional rigid-body simulation for the dynamics animator.
// Lengths are in points and time in seconds, with y growing downward as on
// screen. A body of density 1 that is 100 by 100 points has a mass of 1.

/// One moving body: an item of the animator.
public struct DynamicsBody: Equatable, Sendable {
    /// The centre.
    public var x: Double, y: Double
    /// The speed of the centre, in points a second.
    public var vx: Double = 0, vy: Double = 0
    /// The rotation, in radians clockwise on screen.
    public var angle: Double = 0
    /// The speed of rotation, in radians a second.
    public var spin: Double = 0
    /// The size of the body's bounds.
    public var width: Double, height: Double
    /// Mass per 10,000 square points.
    public var density: Double = 1
    /// How much speed a collision keeps, from 0 to 1.
    public var elasticity: Double = 0
    /// How much sliding a contact resists, from 0.
    public var friction: Double = 0
    /// How much the body's speed is damped, from 0.
    public var resistance: Double = 0
    /// How much the body's spin is damped, from 0.
    public var angularResistance: Double = 0
    /// The charge electric and magnetic fields act on.
    public var charge: Double = 0
    /// An anchored body collides but does not move.
    public var anchored = false
    /// Whether the body may turn.
    public var allowsRotation = true

    /// Makes a body at a centre with a size.
    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    /// The body's mass; never zero, so that forces stay finite.
    public var mass: Double { Swift.max(density * width * height / 10_000, 1e-6) }

    /// The body's resistance to turning, for a solid rectangle.
    public var inertia: Double { mass * (width * width + height * height) / 12 }

    /// Half the body's extent across a direction (nx, ny), ignoring turn.
    func reach(_ nx: Double, _ ny: Double) -> Double { abs(nx) * width / 2 + abs(ny) * height / 2 }

    /// Whether the body is still enough to stop simulating.
    var resting: Bool { anchored || (vx * vx + vy * vy < 0.25 && abs(spin) < 0.01) }
}

/// A line the bodies cannot cross.
public struct DynamicsSegment: Equatable, Sendable {
    /// The ends.
    public var x1: Double, y1: Double, x2: Double, y2: Double
    /// The index of the boundary this segment belongs to, for contact reports.
    public var boundary: Int
    /// Makes a segment.
    public init(x1: Double, y1: Double, x2: Double, y2: Double, boundary: Int) {
        self.x1 = x1; self.y1 = y1; self.x2 = x2; self.y2 = y2; self.boundary = boundary
    }
}

/// A kind of field, with what each kind needs.
public enum DynamicsFieldKind: Equatable, Sendable {
    case drag, vortex, radialGravity, linearGravity, velocity, noise, turbulence, spring, electric, magnetic
}

/// A field acting on some bodies.
public struct DynamicsField: Equatable, Sendable {
    /// What the field does.
    public var kind: DynamicsFieldKind
    /// The bodies it may act on.
    public var bodies: [Int]
    /// The field's origin.
    public var x: Double = 0, y: Double = 0
    /// Where the field acts, around its origin.
    public var region: RegionShape = .infinite
    /// How strong the field is.
    public var strength: Double = 1
    /// The exponent of the fall-off with distance past the minimum radius.
    public var falloff: Double = 0
    /// The distance under which there is no fall-off.
    public var minimumRadius: Double = 0
    /// The direction of linear gravity and velocity fields.
    public var dx: Double = 0, dy: Double = 0
    /// How smooth noise is, from 0 to 1.
    public var smoothness: Double = 0
    /// How fast noise changes, in cycles a second.
    public var animationSpeed: Double = 0

    /// Makes a field of a kind for some bodies.
    public init(kind: DynamicsFieldKind, bodies: [Int]) {
        self.kind = kind
        self.bodies = bodies
    }
}

/// What a behaviour asks of the simulation for one step.
public enum DynamicsInfluence: Equatable, Sendable {
    /// Accelerates bodies, in points a second squared.
    case acceleration(bodies: [Int], ax: Double, ay: Double)
    /// Pushes a body, in units where 1 accelerates a body of mass 1 by 100
    /// points a second squared, at an offset from its centre.
    case force(body: Int, fx: Double, fy: Double, offsetX: Double, offsetY: Double)
    /// Changes a body's speed at once, in the same units as `force`.
    case impulse(body: Int, fx: Double, fy: Double, offsetX: Double, offsetY: Double)
    /// Ties a point of a body (an offset from its centre) to a point of
    /// another body or to a fixed anchor. A frequency of 0 holds the distance
    /// fixed; otherwise the tie is a spring of that frequency and damping
    /// ratio. A range limits the distance to between its ends instead.
    case attachment(DynamicsAttachment)
    /// Pulls a body to a point and keeps it from turning.
    case snap(body: Int, x: Double, y: Double, damping: Double)
    /// Keeps bodies from crossing segments or each other.
    case collision(DynamicsCollision)
    /// A field.
    case field(DynamicsField)
    /// Lets a body move only along an axis (a unit vector) through a point,
    /// or, with another body, only along the axis relative to it, within a
    /// range of distances from where it started; neither turns.
    case slide(DynamicsSlide)
}

/// A slide of a body along an axis.
public struct DynamicsSlide: Equatable, Sendable {
    /// The body that slides.
    public var body: Int
    /// The body it slides against, or nil for a fixed line.
    public var other: Int?
    /// A point of the line, or, with another body, its offset from that body.
    public var x: Double, y: Double
    /// The axis.
    public var axisX: Double, axisY: Double
    /// How far along the axis the body may be from the point.
    public var minimum: Double = -.infinity, maximum: Double = .infinity
    /// Makes a slide through a point.
    public init(body: Int, other: Int? = nil, x: Double, y: Double, axisX: Double, axisY: Double) {
        self.body = body
        self.other = other
        self.x = x
        self.y = y
        let length = (axisX * axisX + axisY * axisY).squareRoot()
        self.axisX = length > 0 ? axisX / length : 1
        self.axisY = length > 0 ? axisY / length : 0
    }
}

/// A tie between bodies, or between a body and a fixed point.
public struct DynamicsAttachment: Equatable, Sendable {
    /// The first body and the point of it tied, as an offset from its centre.
    public var body: Int, offsetX: Double = 0, offsetY: Double = 0
    /// The second body and its point, or nil for a fixed anchor.
    public var other: Int?, otherOffsetX: Double = 0, otherOffsetY: Double = 0
    /// The fixed anchor, when there is no second body.
    public var anchorX: Double = 0, anchorY: Double = 0
    /// The distance kept.
    public var length: Double = 0
    /// Spring frequency in hertz; 0 for a rigid tie.
    public var frequency: Double = 0
    /// Spring damping ratio; 1 is critical.
    public var damping: Double = 0
    /// For a rope: the tie only pulls, never pushes.
    public var onlyPulls = false
    /// The ends are fused, so the bodies also turn together.
    public var keepsAngle = false
    /// Makes a tie of a body's centre to a fixed point.
    public init(body: Int) { self.body = body }
}

/// Bodies that collide, with the segments they collide with.
public struct DynamicsCollision: Equatable, Sendable {
    /// The bodies.
    public var bodies: [Int]
    /// The segments, used when boundaries collide.
    public var segments: [DynamicsSegment]
    /// A rectangle the bodies stay in (x, y, width, height), from the
    /// reference bounds, given its boundary index.
    public var container: (x: Double, y: Double, width: Double, height: Double, boundary: Int)?
    /// Whether bodies collide with each other.
    public var items: Bool
    /// Whether bodies collide with the segments and container.
    public var boundaries: Bool

    /// Makes a collision set.
    public init(bodies: [Int], segments: [DynamicsSegment] = [], container: (x: Double, y: Double, width: Double, height: Double, boundary: Int)? = nil, items: Bool = true, boundaries: Bool = true) {
        self.bodies = bodies
        self.segments = segments
        self.container = container
        self.items = items
        self.boundaries = boundaries
    }

    public static func == (a: Self, b: Self) -> Bool {
        a.bodies == b.bodies && a.segments == b.segments && a.items == b.items && a.boundaries == b.boundaries
            && a.container?.x == b.container?.x && a.container?.y == b.container?.y
            && a.container?.width == b.container?.width && a.container?.height == b.container?.height
            && a.container?.boundary == b.container?.boundary
    }
}

/// A contact in force at the end of a step.
public enum DynamicsContact: Hashable, Sendable {
    /// Two bodies of a collision set touch, the lower index first.
    case bodies(set: Int, Int, Int, x: Double, y: Double)
    /// A body touches a boundary of a collision set.
    case boundary(set: Int, body: Int, boundary: Int, x: Double, y: Double)

    /// The contact without its point, to tell when it began and ended.
    public var key: DynamicsContactKey {
        switch self {
        case .bodies(let set, let a, let b, _, _): return DynamicsContactKey(set: set, first: a, second: b, boundary: false)
        case .boundary(let set, let body, let boundary, _, _): return DynamicsContactKey(set: set, first: body, second: boundary, boundary: true)
        }
    }
}

/// A contact's identity.
public struct DynamicsContactKey: Hashable, Sendable {
    /// The collision set.
    public var set: Int
    /// The first body.
    public var first: Int
    /// The second body, or the boundary.
    public var second: Int
    /// Whether `second` is a boundary.
    public var boundary: Bool
}

/// The simulation: advances bodies under influences.
public enum DynamicsWorld {
    /// Points a second squared of gravity of magnitude 1.
    public static let gravityAcceleration = 1000.0
    /// The acceleration of a mass of 1 under a force of 1.
    public static let forceScale = 100.0
    /// The approach speed, in points per second, below which a contact
    /// stops a body instead of bouncing it, so a body lying on a surface
    /// settles rather than hopping by a frame's worth of gravity forever.
    static let restingSpeed = 50.0
    /// The longest step simulated at once; longer gaps are cut into these.
    public static let maximumStep = 1.0 / 60

    /// Advances the bodies by a time, returning the contacts at its end.
    /// `time` is the simulation's clock, which noise fields follow.
    @discardableResult
    public static func step(_ bodies: inout [DynamicsBody], influences: [DynamicsInfluence], by interval: Double, time: Double = 0) -> [DynamicsContact] {
        guard interval > 0, !bodies.isEmpty else { return [] }
        var remaining = Swift.min(interval, 0.25)
        var clock = time
        var contacts: [DynamicsContact] = []
        var impulsesApplied = false
        while remaining > 1e-9 {
            let dt = Swift.min(remaining, maximumStep)
            contacts = substep(&bodies, influences, dt, clock, applyImpulses: !impulsesApplied)
            impulsesApplied = true
            remaining -= dt
            clock += dt
        }
        return contacts
    }

    static func substep(_ bodies: inout [DynamicsBody], _ influences: [DynamicsInfluence], _ dt: Double, _ time: Double, applyImpulses: Bool) -> [DynamicsContact] {
        let n = bodies.count
        var ax = [Double](repeating: 0, count: n), ay = ax, torque = ax
        var fixedVelocity = [(Double, Double)?](repeating: nil, count: n)
        func valid(_ i: Int) -> Bool { i >= 0 && i < n && !bodies[i].anchored }

        for influence in influences {
            switch influence {
            case .acceleration(let list, let gx, let gy):
                for i in list where valid(i) { ax[i] += gx; ay[i] += gy }
            case .force(let i, let fx, let fy, let ox, let oy) where valid(i):
                let m = bodies[i].mass
                ax[i] += fx * forceScale / m
                ay[i] += fy * forceScale / m
                torque[i] += (ox * fy - oy * fx) * forceScale
            case .impulse(let i, let fx, let fy, let ox, let oy) where valid(i) && applyImpulses:
                let m = bodies[i].mass
                bodies[i].vx += fx * forceScale / m
                bodies[i].vy += fy * forceScale / m
                if bodies[i].allowsRotation { bodies[i].spin += (ox * fy - oy * fx) * forceScale / bodies[i].inertia }
            case .field(let field):
                for i in field.bodies where valid(i) {
                    guard let effect = fieldEffect(field, bodies[i], time) else { continue }
                    switch effect {
                    case .force(let fx, let fy):
                        ax[i] += fx / bodies[i].mass
                        ay[i] += fy / bodies[i].mass
                    case .acceleration(let gx, let gy):
                        ax[i] += gx
                        ay[i] += gy
                    case .velocity(let vx, let vy):
                        fixedVelocity[i] = (vx, vy)
                    }
                }
            default:
                break
            }
        }

        for i in 0..<n where !bodies[i].anchored {
            var b = bodies[i]
            if let (vx, vy) = fixedVelocity[i] {
                b.vx = vx
                b.vy = vy
            } else {
                b.vx += ax[i] * dt
                b.vy += ay[i] * dt
            }
            if b.allowsRotation { b.spin += torque[i] / b.inertia * dt } else { b.spin = 0 }
            let linear = Swift.max(0, 1 - b.resistance * dt), angular = Swift.max(0, 1 - b.angularResistance * dt)
            b.vx *= linear
            b.vy *= linear
            b.spin *= angular
            bodies[i] = b
        }

        // Ties and snaps act on speeds, a few passes so that chains settle.
        for _ in 0..<4 {
            for influence in influences {
                switch influence {
                case .attachment(let tie): solve(tie, &bodies, dt)
                case .snap(let i, let x, let y, let damping) where valid(i): snap(&bodies[i], x, y, damping, dt)
                default: break
                }
            }
        }

        for i in 0..<n where !bodies[i].anchored {
            bodies[i].x += bodies[i].vx * dt
            bodies[i].y += bodies[i].vy * dt
            bodies[i].angle += bodies[i].spin * dt
        }

        for influence in influences {
            guard case .slide(let slide) = influence, valid(slide.body) else { continue }
            var b = bodies[slide.body]
            var ox = slide.x, oy = slide.y, ovx = 0.0, ovy = 0.0
            if let o = slide.other, o >= 0, o < n {
                ox += bodies[o].x
                oy += bodies[o].y
                ovx = bodies[o].vx
                ovy = bodies[o].vy
            }
            let along = Swift.min(Swift.max((b.x - ox) * slide.axisX + (b.y - oy) * slide.axisY, slide.minimum), slide.maximum)
            b.x = ox + along * slide.axisX
            b.y = oy + along * slide.axisY
            let speed = (b.vx - ovx) * slide.axisX + (b.vy - ovy) * slide.axisY
            b.vx = ovx + speed * slide.axisX
            b.vy = ovy + speed * slide.axisY
            b.spin = 0
            bodies[slide.body] = b
        }

        var contacts: [DynamicsContact] = []
        for (set, influence) in influences.enumerated() {
            guard case .collision(let collision) = influence else { continue }
            contacts += collide(collision, set: set, &bodies)
        }
        return contacts
    }

    // MARK: Fields

    enum FieldEffect { case force(Double, Double), acceleration(Double, Double), velocity(Double, Double) }

    static func fieldEffect(_ f: DynamicsField, _ b: DynamicsBody, _ time: Double) -> FieldEffect? {
        let rx = b.x - f.x, ry = b.y - f.y
        guard f.region.contains(x: rx, y: ry) else { return nil }
        let distance = (rx * rx + ry * ry).squareRoot()
        let scale: Double
        if f.falloff == 0 || distance <= f.minimumRadius {
            scale = 1
        } else {
            scale = pow(Swift.max(distance, 1e-6) / Swift.max(f.minimumRadius, 1), -f.falloff)
        }
        let s = f.strength * scale
        let ux = distance > 1e-9 ? rx / distance : 0, uy = distance > 1e-9 ? ry / distance : 0
        switch f.kind {
        case .drag:
            return .force(-b.vx * s * b.mass, -b.vy * s * b.mass)
        case .vortex:
            // Counterclockwise on screen, where y grows downward.
            return .force(ry * s * b.mass, -rx * s * b.mass)
        case .radialGravity:
            return .force(-ux * s * forceScale * b.mass, -uy * s * forceScale * b.mass)
        case .linearGravity:
            return .acceleration(f.dx * s * forceScale, f.dy * s * forceScale)
        case .velocity:
            return .velocity(f.dx * s, f.dy * s)
        case .noise, .turbulence:
            let cell = 50 + 450 * Swift.min(Swift.max(f.smoothness, 0), 1)
            let t = time * f.animationSpeed
            var nx = noise(b.x / cell, b.y / cell, t, seed: 1), ny = noise(b.x / cell, b.y / cell, t, seed: 2)
            if f.kind == .turbulence {
                let speed = (b.vx * b.vx + b.vy * b.vy).squareRoot() / forceScale
                nx *= speed
                ny *= speed
            }
            return .acceleration(nx * s * forceScale, ny * s * forceScale)
        case .spring:
            return .force(-rx * s * b.mass, -ry * s * b.mass)
        case .electric:
            return .force(ux * s * b.charge * forceScale, uy * s * b.charge * forceScale)
        case .magnetic:
            // A field out of the screen turns a moving charge counterclockwise.
            return .force(b.vy * s * b.charge, -b.vx * s * b.charge)
        }
    }

    /// Smooth noise from -1 to 1 over a lattice of whole numbers in space
    /// and time.
    static func noise(_ x: Double, _ y: Double, _ t: Double, seed: UInt64) -> Double {
        func lattice(_ i: Int, _ j: Int, _ k: Int) -> Double {
            var h = UInt64(bitPattern: Int64(i)) &* 0x9E37_79B9_7F4A_7C15
            h ^= UInt64(bitPattern: Int64(j)) &* 0xC2B2_AE3D_27D4_EB4F
            h ^= UInt64(bitPattern: Int64(k)) &* 0x1656_67B1_9E37_79F9
            h ^= seed &* 0x27D4_EB2F_1656_67C5
            h ^= h >> 31
            h = h &* 0xBF58_476D_1CE4_E5B9
            h ^= h >> 29
            return Double(h >> 11) / Double(1 << 53) * 2 - 1
        }
        func fade(_ v: Double) -> Double { v * v * (3 - 2 * v) }
        let fx = x.rounded(.down), fy = y.rounded(.down), ft = t.rounded(.down)
        let i = Int(fx), j = Int(fy), k = Int(ft)
        let u = fade(x - fx), v = fade(y - fy), w = fade(t - ft)
        func mix(_ a: Double, _ b: Double, _ f: Double) -> Double { a + (b - a) * f }
        func plane(_ k: Int) -> Double {
            mix(mix(lattice(i, j, k), lattice(i + 1, j, k), u), mix(lattice(i, j + 1, k), lattice(i + 1, j + 1, k), u), v)
        }
        return mix(plane(k), plane(k + 1), w)
    }

    // MARK: Ties

    static func rotate(_ x: Double, _ y: Double, _ angle: Double) -> (Double, Double) {
        let c = cos(angle), s = sin(angle)
        return (x * c - y * s, x * s + y * c)
    }

    static func solve(_ tie: DynamicsAttachment, _ bodies: inout [DynamicsBody], _ dt: Double) {
        guard tie.body >= 0, tie.body < bodies.count else { return }
        let a = bodies[tie.body]
        let (oax, oay) = rotate(tie.offsetX, tie.offsetY, a.angle)
        var px = tie.anchorX, py = tie.anchorY, pvx = 0.0, pvy = 0.0, otherMass = Double.infinity
        if let o = tie.other {
            guard o >= 0, o < bodies.count, o != tie.body else { return }
            let b = bodies[o]
            let (obx, oby) = rotate(tie.otherOffsetX, tie.otherOffsetY, b.angle)
            px = b.x + obx
            py = b.y + oby
            pvx = b.vx
            pvy = b.vy
            if !b.anchored { otherMass = b.mass }
        }
        let qx = a.x + oax, qy = a.y + oay
        var dx = qx - px, dy = qy - py
        let distance = (dx * dx + dy * dy).squareRoot()
        let ownMass = a.anchored ? Double.infinity : a.mass
        guard ownMass.isFinite || otherMass.isFinite else { return }
        let reducedInverse = (ownMass.isFinite ? 1 / ownMass : 0) + (otherMass.isFinite ? 1 / otherMass : 0)
        let reduced = 1 / reducedInverse

        if distance < 1e-9 {
            if tie.length > 1e-9 { return }
            // A tie of no length moves the point onto the anchor directly.
            dx = 0; dy = 0
        }
        let nx = distance > 1e-9 ? dx / distance : 0, ny = distance > 1e-9 ? dy / distance : 0
        let stretch = distance - tie.length
        if tie.onlyPulls && stretch <= 0 { return }
        let relative = (a.vx - pvx) * nx + (a.vy - pvy) * ny

        let change: Double
        if tie.frequency > 0 {
            // A spring, applied over the step in a stable way.
            let omega = 2 * Double.pi * tie.frequency
            let k = reduced * omega * omega, c = 2 * reduced * tie.damping * omega
            let force = -(k * stretch + c * relative)
            change = force * dt / reduced / 4
        } else {
            // Rigid: remove the speed along the tie and correct the drift.
            change = -relative - stretch / dt * 0.2
        }
        let share = reduced * change
        if ownMass.isFinite, tie.body < bodies.count {
            bodies[tie.body].vx += nx * share / ownMass
            bodies[tie.body].vy += ny * share / ownMass
        }
        if let o = tie.other, otherMass.isFinite {
            bodies[o].vx -= nx * share / otherMass
            bodies[o].vy -= ny * share / otherMass
        }
        if tie.keepsAngle, let o = tie.other {
            let spin = (bodies[tie.body].spin + bodies[o].spin) / 2
            bodies[tie.body].spin = spin
            bodies[o].spin = spin
        }
    }

    static func snap(_ b: inout DynamicsBody, _ x: Double, _ y: Double, _ damping: Double, _ dt: Double) {
        // A spring of 3 hertz whose damping ratio grows with `damping`, so
        // that 1 settles with the least overshoot.
        let omega = 2 * Double.pi * 3, zeta = 0.1 + 0.9 * Swift.min(Swift.max(damping, 0), 1)
        let ax = -omega * omega * (b.x - x) - 2 * zeta * omega * b.vx
        let ay = -omega * omega * (b.y - y) - 2 * zeta * omega * b.vy
        b.vx += ax * dt / 4
        b.vy += ay * dt / 4
        b.spin = 0
        b.angle *= Swift.max(0, 1 - 10 * dt / 4)
    }

    // MARK: Collisions

    static func bounce(_ b: inout DynamicsBody, _ nx: Double, _ ny: Double, _ elasticity: Double) {
        let along = b.vx * nx + b.vy * ny
        guard along < 0 else { return }
        let elasticity = -along < restingSpeed ? 0 : elasticity
        b.vx -= (1 + elasticity) * along * nx
        b.vy -= (1 + elasticity) * along * ny
        if b.friction > 0 {
            let tx = -ny, ty = nx
            let slide = b.vx * tx + b.vy * ty
            let cut = Swift.min(abs(slide), b.friction * abs(along) * (1 + elasticity)) * (slide < 0 ? -1 : 1)
            b.vx -= cut * tx
            b.vy -= cut * ty
        }
    }

    static func collide(_ c: DynamicsCollision, set: Int, _ bodies: inout [DynamicsBody]) -> [DynamicsContact] {
        var contacts: [DynamicsContact] = []
        let members = c.bodies.filter { $0 >= 0 && $0 < bodies.count }
        let touch = 0.5
        if c.boundaries {
            for i in members where !bodies[i].anchored {
                if let box = c.container {
                    var b = bodies[i]
                    let hw = b.width / 2, hh = b.height / 2
                    var touched: (Double, Double)?
                    if b.x - hw < box.x + touch { if b.x - hw < box.x { b.x = box.x + hw; bounce(&b, 1, 0, b.elasticity) }; touched = (box.x, b.y) }
                    if b.x + hw > box.x + box.width - touch { if b.x + hw > box.x + box.width { b.x = box.x + box.width - hw; bounce(&b, -1, 0, b.elasticity) }; touched = (box.x + box.width, b.y) }
                    if b.y - hh < box.y + touch { if b.y - hh < box.y { b.y = box.y + hh; bounce(&b, 0, 1, b.elasticity) }; touched = (b.x, box.y) }
                    if b.y + hh > box.y + box.height - touch { if b.y + hh > box.y + box.height { b.y = box.y + box.height - hh; bounce(&b, 0, -1, b.elasticity) }; touched = (b.x, box.y + box.height) }
                    bodies[i] = b
                    if let (px, py) = touched { contacts.append(.boundary(set: set, body: i, boundary: box.boundary, x: px, y: py)) }
                }
                for s in c.segments {
                    var b = bodies[i]
                    let sx = s.x2 - s.x1, sy = s.y2 - s.y1
                    let lengthSquared = sx * sx + sy * sy
                    let t = lengthSquared > 0 ? Swift.min(Swift.max(((b.x - s.x1) * sx + (b.y - s.y1) * sy) / lengthSquared, 0), 1) : 0
                    let cx = s.x1 + sx * t, cy = s.y1 + sy * t
                    var nx = b.x - cx, ny = b.y - cy
                    let d = (nx * nx + ny * ny).squareRoot()
                    if d > 1e-9 { nx /= d; ny /= d } else if lengthSquared > 0 { let l = lengthSquared.squareRoot(); nx = -sy / l; ny = sx / l } else { continue }
                    let reach = b.reach(nx, ny)
                    guard d < reach + touch else { continue }
                    if d < reach {
                        b.x += nx * (reach - d)
                        b.y += ny * (reach - d)
                        bounce(&b, nx, ny, b.elasticity)
                        bodies[i] = b
                    }
                    contacts.append(.boundary(set: set, body: i, boundary: s.boundary, x: cx, y: cy))
                }
            }
        }
        if c.items {
            for (p, i) in members.enumerated() {
                for j in members[(p + 1)...] where i != j {
                    var a = bodies[i], b = bodies[j]
                    if a.anchored && b.anchored { continue }
                    let ox = (a.width + b.width) / 2 - abs(a.x - b.x), oy = (a.height + b.height) / 2 - abs(a.y - b.y)
                    guard ox > -touch, oy > -touch else { continue }
                    let px = (Swift.max(a.x - a.width / 2, b.x - b.width / 2) + Swift.min(a.x + a.width / 2, b.x + b.width / 2)) / 2
                    let py = (Swift.max(a.y - a.height / 2, b.y - b.height / 2) + Swift.min(a.y + a.height / 2, b.y + b.height / 2)) / 2
                    contacts.append(.bodies(set: set, Swift.min(i, j), Swift.max(i, j), x: px, y: py))
                    guard ox > 0, oy > 0 else { continue }
                    var nx = 0.0, ny = 0.0, depth = 0.0
                    if ox < oy { nx = a.x < b.x ? -1 : 1; depth = ox } else { ny = a.y < b.y ? -1 : 1; depth = oy }
                    let ia = a.anchored ? 0 : 1 / a.mass, ib = b.anchored ? 0 : 1 / b.mass
                    let total = ia + ib
                    a.x += nx * depth * ia / total; a.y += ny * depth * ia / total
                    b.x -= nx * depth * ib / total; b.y -= ny * depth * ib / total
                    let relative = (a.vx - b.vx) * nx + (a.vy - b.vy) * ny
                    if relative < 0 {
                        let e = -relative < restingSpeed ? 0 : Swift.min(a.elasticity, b.elasticity)
                        let j = -(1 + e) * relative / total
                        a.vx += j * ia * nx; a.vy += j * ia * ny
                        b.vx -= j * ib * nx; b.vy -= j * ib * ny
                    }
                    bodies[i] = a
                    bodies[j] = b
                }
            }
        }
        return contacts
    }

    /// Whether every body is still, so the simulation may pause.
    public static func isAtRest(_ bodies: [DynamicsBody]) -> Bool { bodies.allSatisfy(\.resting) }
}
