import Foundation

/// How a wheel on a spring holds up and drives a chassis.
public struct WheelModel: Equatable, Sendable {

    public var stiffness = 2.0
    public var compression = 4.4
    public var damping = 2.3
    public var restLength = 1.6
    public var maximumTravel = 5.0
    public var maximumForce = 6000.0
    public var frictionSlip = 1.0
    public var radius = 0.5

    public init() {}

    /// The spring's length when the ground is at a distance from where the wheel is connected; nil in the air.
    public func springLength(ground distance: Double) -> Double? {
        let length = distance - radius
        guard length <= restLength + maximumTravel else { return nil }
        let most = restLength + maximumTravel, least = max(restLength - maximumTravel, 0)
        return min(max(length, least), most)
    }

    /// The force of the spring at a length, with the chassis coming down at a speed, for a chassis of a mass.
    public func suspensionForce(length: Double, closing speed: Double, mass: Double) -> Double {
        let force = (stiffness * (restLength - length) + (speed > 0 ? compression : damping) * speed) * mass
        return min(max(force, 0), maximumForce)
    }

    /// The impulses along and across the wheel in a step of time: what drives it, less what brakes it, and what keeps
    /// it from sliding sideways, together no more than the ground's grip.
    public func impulses(engine: Double, brake: Double, forwardSpeed: Double, sideSpeed: Double, load: Double, sharedMass: Double,
                         time: Double) -> (forward: Double, side: Double) {
        let stop = -forwardSpeed * sharedMass
        var forward = engine * time
        if brake > 0 { forward += min(max(stop, -brake), brake) }
        var side = -sideSpeed * sharedMass
        let most = load * time * frictionSlip, size = (forward * forward + side * side).squareRoot()
        if size > most {
            let part = size > 0 ? most / size : 0
            forward *= part
            side *= part
        }
        return (forward, side)
    }
}
