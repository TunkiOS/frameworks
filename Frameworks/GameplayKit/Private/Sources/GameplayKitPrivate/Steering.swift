import Foundation

public typealias Vector = SIMD3<Float>

public func dot(_ a: Vector, _ b: Vector) -> Float { (a * b).sum() }
public func cross(_ a: Vector, _ b: Vector) -> Vector {
    Vector(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
}
extension SIMD3 where Scalar == Float {
    public var length: Float { dot(self, self).squareRoot() }
    /// The vector of length 1 in the same direction, or zero if it has none.
    public var unit: Vector { length > 0 ? self / length : .zero }
    /// What is left without the part along a unit vector.
    func across(_ axis: Vector) -> Vector { self - axis * dot(self, axis) }
}

/// What an agent steers: a point that has a direction, and moves only along it. This is the vehicle of Craig Reynolds'
/// "Steering Behaviors For Autonomous Characters" (1999), whose names for the behaviors the framework's goals have.
/// The fields are in the order of the C structure of the framework that has the same memory.
public struct Vehicle {
    public var position = Vector.zero
    public var forward = Vector(0, 0, 1)
    public var up = Vector(0, 1, 0)
    /// The acceleration, which follows the wanted one with a delay.
    public var acceleration = Vector.zero
    public var speed: Float = 0
    public var mass: Float = 1
    public var radius: Float = 0.5
    public var maximumSpeed: Float = 1
    public var maximumAcceleration: Float = 1
    /// 1 if the side is at forward × up, and -1 if it is opposite.
    public var handedness: Float = 1

    public init() {}

    public var velocity: Vector { forward * speed }
    public var side: Vector { cross(forward, up) * handedness }
    func position(after seconds: Float) -> Vector { position + velocity * seconds }

    /// Turns to a direction, with the head as far up as it goes.
    public mutating func turn(to direction: Vector) {
        guard direction.length > 0 else { return }
        forward = direction.unit
        var side = cross(forward, up)
        if side.length < 1e-6 { side = cross(forward, abs(forward.x) < 0.9 ? Vector(1, 0, 0) : Vector(0, 0, 1)) }
        up = cross(side.unit, forward).unit
    }

    /// Moves for a time under a force.
    // QUIRK: a vehicle slower than a fifth of its maximum speed turns less the slower it is, not at all when it stands.
    // The acceleration goes 9 parts a second of the way to the wanted one, at least 0.15 and at most 0.4 of it a step.
    // Seen by the speeds of agents after steps on macOS 27.0; pinned by "steering" in the tests.
    public mutating func move(under force: Vector, for seconds: Float) {
        var force = force
        let share = speed / (0.2 * maximumSpeed)
        if share <= 1 { force = Self.limit(force, toward: forward, cosine: 1 - 2 * pow(share, 20)) }
        if force.length > maximumAcceleration { force = force.unit * maximumAcceleration }
        if seconds > 0 {
            let part = min(max(9 * seconds, 0.15), 0.4)
            acceleration += (force / mass - acceleration) * part
        }
        var velocity = velocity + acceleration * seconds
        if velocity.length > maximumSpeed { velocity = velocity.unit * maximumSpeed }
        speed = velocity.length
        position += velocity * seconds
        turn(to: velocity)
    }

    /// The vector as long as another that is at most an angle from an axis.
    static func limit(_ vector: Vector, toward axis: Vector, cosine: Float) -> Vector {
        let length = vector.length
        guard length > 0, dot(vector, axis) < length * cosine else { return vector }
        let across = vector.across(axis).unit * (max(0, 1 - cosine * cosine)).squareRoot()
        return (axis * cosine + across) * length
    }
}

/// A line through points, with a width.
public struct Route {
    public var points: [Vector]
    public var radius: Float
    public var isCyclical: Bool
    public init(points: [Vector], radius: Float, isCyclical: Bool) {
        (self.points, self.radius, self.isCyclical) = (points, radius, isCyclical)
    }

    private var segments: [(start: Vector, end: Vector)] {
        let ends = Array(zip(points, points.dropFirst()))
        guard isCyclical, let first = points.first, let last = points.last, points.count > 1 else { return ends }
        return ends + [(last, first)]
    }

    /// The point of the line nearest to another, how far along the line it is, and how far away.
    func nearest(to position: Vector) -> (point: Vector, along: Float, distance: Float) {
        var best = (point: points.first ?? .zero, along: Float(0), distance: Float.infinity), passed: Float = 0
        for (start, end) in segments {
            let line = end - start, length = line.length
            let part = length > 0 ? min(max(dot(position - start, line.unit), 0), length) : 0
            let point = start + line.unit * part
            if (position - point).length < best.distance { best = (point, passed + part, (position - point).length) }
            passed += length
        }
        return best
    }

    /// The point so far along the line, from its start.
    func point(at distance: Float) -> Vector {
        let total = segments.reduce(0) { $0 + ($1.end - $1.start).length }
        var left = distance
        if isCyclical, total > 0 {
            left = distance.truncatingRemainder(dividingBy: total)
            if left < 0 { left += total }
        } else if distance <= 0 {
            return points.first ?? .zero
        }
        for (start, end) in segments {
            let length = (end - start).length
            if left <= length { return length > 0 ? start + (end - start) * (left / length) : start }
            left -= length
        }
        return points.last ?? .zero
    }
}

/// Something to go around.
public enum Barrier {
    case sphere(center: Vector, radius: Float)
    /// A polygon on the ground, whose points have an x and a z.
    case polygon([SIMD2<Float>])
}

/// What a goal wants of an agent: the force that changes its velocity to a better one.
public enum Steering {
    case seek(Vehicle)
    case flee(Vehicle)
    case avoidBarriers([Barrier], seconds: Float)
    case avoid([Vehicle], seconds: Float)
    case separate([Vehicle], distance: Float, angle: Float)
    case align([Vehicle], distance: Float, angle: Float)
    case cohere([Vehicle], distance: Float, angle: Float)
    case speed(Float)
    case intercept(Vehicle, seconds: Float)
    case follow(Route, seconds: Float, forward: Bool)
    case stay(Route, seconds: Float)

    public func force(on vehicle: Vehicle) -> Vector {
        switch self {
        case .seek(let target): return Self.toward(target.position, vehicle)
        case .flee(let target): return vehicle.position - target.position - vehicle.velocity
        case .speed(let speed): return vehicle.forward * (speed - vehicle.speed)
        case .intercept(let target, let seconds): return Self.toward(target.position(after: min(seconds, Self.meeting(vehicle, target))), vehicle)

        case .follow(let route, let seconds, let isForward):
            let distance = vehicle.speed * seconds * (isForward ? 1 : -1)
            let now = route.nearest(to: vehicle.position), later = route.nearest(to: vehicle.position(after: seconds))
            let isRightWay = distance > 0 ? now.along < later.along : now.along > later.along
            if later.distance < route.radius, isRightWay { return .zero }
            return Self.toward(route.point(at: now.along + distance), vehicle)
        case .stay(let route, let seconds):
            let later = route.nearest(to: vehicle.position(after: seconds))
            return later.distance < route.radius ? .zero : Self.toward(later.point, vehicle)

        case .separate(let others, let distance, let angle):
            return Self.neighbors(others, of: vehicle, distance, angle).reduce(Vector.zero) { sum, other in
                let offset = vehicle.position - other.position
                return sum + offset / max(dot(offset, offset), .leastNormalMagnitude)
            }.unit
        case .align(let others, let distance, let angle):
            let near = Self.neighbors(others, of: vehicle, distance, angle)
            guard !near.isEmpty else { return .zero }
            return (near.reduce(Vector.zero) { $0 + $1.forward } / Float(near.count) - vehicle.forward).unit
        case .cohere(let others, let distance, let angle):
            let near = Self.neighbors(others, of: vehicle, distance, angle)
            guard !near.isEmpty else { return .zero }
            return (near.reduce(Vector.zero) { $0 + $1.position } / Float(near.count) - vehicle.position).unit

        case .avoid(let others, let seconds): return Self.avoid(others, vehicle, within: seconds)
        case .avoidBarriers(let barriers, let seconds): return Self.avoid(barriers, vehicle, within: seconds)
        }
    }

    private static func toward(_ point: Vector, _ vehicle: Vehicle) -> Vector { point - vehicle.position - vehicle.velocity }

    /// Those near the vehicle, or not as near but in front of it.
    private static func neighbors(_ others: [Vehicle], of vehicle: Vehicle, _ distance: Float, _ angle: Float) -> [Vehicle] {
        others.filter {
            let offset = $0.position - vehicle.position, length = offset.length
            if length < 3 * vehicle.radius { return true }
            return length <= distance && dot(vehicle.forward, offset / length) > cos(angle)
        }
    }

    /// How long the vehicle takes to where it meets another.
    // QUIRK: the time that the distance takes, times a factor for where the other is and where it goes. Seen by the
    // forces of goals in the nine cases on macOS 27.0; pinned by "steering" in the tests.
    private static func meeting(_ vehicle: Vehicle, _ target: Vehicle) -> Float {
        func third(_ cosine: Float) -> Int { cosine < -0.707 ? 0 : cosine > 0.707 ? 2 : 1 }
        let offset = target.position - vehicle.position
        let factors: [[Float]] = [[2, 2, 0.5], [4, 0.8, 1], [0.85, 1.8, 4]]
        let factor = factors[third(dot(vehicle.forward, offset.unit))][third(dot(vehicle.forward, target.forward))]
        return vehicle.speed > 0 ? offset.length / vehicle.speed * factor : .infinity
    }

    private static func avoid(_ others: [Vehicle], _ vehicle: Vehicle, within seconds: Float) -> Vector {
        for other in others where (other.position - vehicle.position).length < other.radius + vehicle.radius {
            return (vehicle.position - other.position).across(vehicle.forward)
        }
        // The first that would come too near.
        var time = seconds, threat: Vehicle?
        for other in others {
            let velocity = other.velocity - vehicle.velocity, speed = velocity.length
            let nearest = speed > 0 ? dot(velocity / speed, vehicle.position - other.position) / speed : 0
            guard nearest >= 0, nearest < time else { continue }
            guard (other.position(after: nearest) - vehicle.position(after: nearest)).length < 2 * vehicle.radius else { continue }
            (time, threat) = (nearest, other)
        }
        guard let threat else { return .zero }
        let parallel = dot(vehicle.forward, threat.forward)
        let away: Float
        if parallel < -0.707 {
            away = dot(threat.position(after: time) - vehicle.position, vehicle.side)
        } else if parallel > 0.707 {
            away = dot(threat.position - vehicle.position, vehicle.side)
        } else {
            // Something faster that crosses the way passes by itself.
            guard threat.speed <= vehicle.speed else { return .zero }
            away = dot(threat.velocity, vehicle.side)
        }
        return vehicle.side * (away > 0 ? -1 : 1)
    }

    private static func avoid(_ barriers: [Barrier], _ vehicle: Vehicle, within seconds: Float) -> Vector {
        var nearest = vehicle.speed * seconds, direction = Vector.zero
        for barrier in barriers {
            switch barrier {
            case .sphere(let center, let radius):
                let offset = center - vehicle.position, along = dot(offset, vehicle.forward), across = offset.across(vehicle.forward).length
                let reach = radius + vehicle.radius
                guard across < reach else { continue }
                let half = (reach * reach - across * across).squareRoot()
                guard along + half > 0, along - half < nearest else { continue }
                (nearest, direction) = (max(0, along - half), (-offset).across(vehicle.forward).unit)
            case .polygon(let points):
                let start = SIMD2(vehicle.position.x, vehicle.position.z), forward = SIMD2(vehicle.forward.x, vehicle.forward.z)
                let outline = outline(of: points, radius: vehicle.radius)
                guard let distance = distance(from: start, along: forward, to: outline), distance < nearest else { continue }
                // To the side on which less of it is in the way.
                let side = SIMD2(-forward.y, forward.x)
                let extents = outline.map { (($0 - start) * side).sum() }
                let sign: Float = extents.max()! < -extents.min()! ? 1 : -1
                (nearest, direction) = (distance, Vector(side.x, 0, side.y) * sign)
            }
        }
        return direction * vehicle.maximumAcceleration
    }
}
