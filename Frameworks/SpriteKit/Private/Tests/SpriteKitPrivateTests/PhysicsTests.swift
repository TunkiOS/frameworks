import SpriteCore
import SpriteGraph
import SpritePhysics
import Testing
@testable import SpriteKitPrivate

// Units were measured from SpriteKit: 150 points to the meter.
@Test func gravityAndDensityConvertAtOneHundredFiftyPointsToTheMeter() {
    #expect(PhysicsUnits.engineGravity(Vector2(0, -9.8)) == Vector2(0, -1470))
    #expect(PhysicsUnits.gravity(fromEngine: Vector2(0, -1470)) == Vector2(0, -9.8))
    #expect(PhysicsUnits.engineDensity(22500) == 1)
    #expect(PhysicsUnits.density(fromEngine: PhysicsUnits.engineDensity(3)) == 3)
    #expect(abs(PhysicsUnits.area(fromEngine: 100 * 100) - 0.4444444) < 1e-6)
    #expect(PhysicsUnits.engineAngular(1) == 22500)
}

// A ten-point circle at SpriteKit's default density has the mass SpriteKit reports.
@Test func defaultBodiesHaveSpriteKitsMass() {
    let body = PhysicsBody(circleOfRadius: 10)
    body.density = PhysicsUnits.engineDensity(1)
    #expect(abs(body.mass - 0.013962636) < 1e-6)
    #expect(abs(PhysicsUnits.area(fromEngine: body.area) - body.mass) < 1e-9)
    // An impulse of 1 gives 71.6 points a second, as measured.
    body.applyImpulse(Vector2(1, 0))
    #expect(abs(body.velocity.x - 71.6197) < 0.01)
}

@Test func angularImpulsesFollowTheMeasuredScale() {
    let body = PhysicsBody(circleOfRadius: 10)
    body.density = PhysicsUnits.engineDensity(1)
    body.applyAngularImpulse(PhysicsUnits.engineAngular(1))
    #expect(abs(body.angularVelocity - 32228.87) < 5)
}

// A body held still by a fixed joint reads its weight over 120 steps a second: 0.0011403 for the ten-point
// circle at a gravity of -9.8, and the weight times the 0.1 meter arm for the torque.
@Test func jointReactionsAreImpulsesOfAStep() {
    let world = PhysicsWorld()
    world.gravity = PhysicsUnits.engineGravity(Vector2(0, -9.8))
    let anchor = PhysicsBody(circleOfRadius: 5)
    anchor.isDynamic = false
    anchor.position = Vector2(200, 300)
    anchor.collisionBitMask = .none
    let weight = PhysicsBody(circleOfRadius: 10)
    weight.density = PhysicsUnits.engineDensity(1)
    weight.position = Vector2(230, 300)
    weight.collisionBitMask = .none
    world.add(anchor)
    world.add(weight)
    let joint = FixedJoint(bodyA: anchor, bodyB: weight, anchor: Vector2(215, 300))
    world.add(joint)
    for _ in 0 ..< 12 { world.step(1.0 / 60) }
    let force = PhysicsUnits.reactionForce(fromEngine: joint.reactionForce)
    #expect(abs(force.y - 0.0011403) < 1e-5 && abs(force.x) < 1e-5)
    #expect(abs(PhysicsUnits.reactionTorque(fromEngine: joint.reactionTorque) - 0.00011403) < 2e-6)
}

// A circle includes its rim and a rectangle leaves out its edges.
@Test func regionsTreatEdgesAsSpriteKitDoes() {
    let circle = PhysicsFieldRegion.circle(radius: 10)
    #expect(PhysicsRegionMath.contains(circle, Vector2(10, 0)))
    #expect(!PhysicsRegionMath.contains(circle, Vector2(10.001, 0)))
    let rectangle = PhysicsFieldRegion.rectangle(size: Vector2(20, 10))
    #expect(PhysicsRegionMath.contains(rectangle, Vector2(9.9, 4.9)))
    #expect(!PhysicsRegionMath.contains(rectangle, Vector2(10, 5)))
    #expect(!PhysicsRegionMath.contains(rectangle, Vector2(-10, -5)))
}

@Test func regionsCombineByTheirMembers() {
    let big = PhysicsFieldRegion.circle(radius: 10), small = PhysicsFieldRegion.circle(radius: 5)
    let ring = PhysicsFieldRegion.difference(big, small)
    #expect(PhysicsRegionMath.contains(ring, Vector2(7, 0)) && !PhysicsRegionMath.contains(ring, Vector2(3, 0)))
    #expect(!PhysicsRegionMath.contains(.difference(small, big), Vector2(3, 0)))
    #expect(PhysicsRegionMath.contains(.union(small, big), Vector2(9, 0)))
    #expect(!PhysicsRegionMath.contains(.intersection(small, big), Vector2(7, 0)))
    #expect(PhysicsRegionMath.contains(.inverse(big), Vector2(11, 0)) && !PhysicsRegionMath.contains(.inverse(big), .zero))
    #expect(PhysicsRegionMath.contains(.infinite, Vector2(1e9, 0)))
    #expect(!PhysicsRegionMath.contains(.inverse(.infinite), .zero))
    #expect(!PhysicsRegionMath.contains(PhysicsRegionMath.empty, .zero))
}

@Test func pathRegionsUseTheEnginesFill() {
    var path = Path()
    path.addRect(Rect(x: 0, y: 0, width: 10, height: 10))
    let region = PhysicsFieldRegion.path(path)
    #expect(PhysicsRegionMath.contains(region, Vector2(5, 5)) && !PhysicsRegionMath.contains(region, Vector2(-1, 5)))
}

// SKRange's factories, with the largest finite value standing for no limit.
@Test func rangesBuildTheirLimitsAsSpriteKitDoes() {
    let most = Double.greatestFiniteMagnitude
    #expect(RangeLimits.none == RangeLimits(lower: -most, upper: most))
    #expect(RangeLimits.lowerOnly(3) == RangeLimits(lower: 3, upper: most))
    #expect(RangeLimits.upperOnly(3) == RangeLimits(lower: -most, upper: 3))
    #expect(RangeLimits.constant(4) == RangeLimits(lower: 4, upper: 4))
    #expect(RangeLimits.around(5, variance: 2) == RangeLimits(lower: 3, upper: 7))
}

@Test func rangesConvertToTheEnginesInfinities() {
    let none = RangeLimits.none.engine
    #expect(none.lowerLimit == -.infinity && none.upperLimit == .infinity)
    let limited = RangeLimits.around(5, variance: 2).engine
    #expect(limited.lowerLimit == 3 && limited.upperLimit == 7)
    #expect(RangeLimits.lowerOnly(1).engine.upperLimit == .infinity)
}

@Test func fieldKindsGiveAndTakeTheirSettings() {
    let gravity = PhysicsField.Kind.linearGravity(Vector2(1, 2))
    #expect(PhysicsFieldKindMath.direction(of: gravity) == Vector2(1, 2))
    #expect(PhysicsFieldKindMath.direction(of: PhysicsFieldKindMath.kind(gravity, direction: Vector2(3, 4))) == Vector2(3, 4))
    #expect(PhysicsFieldKindMath.direction(of: .drag) == .zero)
    if case .drag = PhysicsFieldKindMath.kind(.drag, direction: Vector2(1, 1)) {} else { Issue.record("drag changed kind") }
    let noise = PhysicsField.Kind.noise(smoothness: 0.5, animationSpeed: 2)
    #expect(PhysicsFieldKindMath.noise(of: noise) == (0.5, 2))
    let changed = PhysicsFieldKindMath.kind(noise, smoothness: 0.25)
    #expect(PhysicsFieldKindMath.noise(of: changed) == (0.25, 2))
    #expect(PhysicsFieldKindMath.noise(of: PhysicsFieldKindMath.kind(changed, animationSpeed: 4)) == (0.25, 4))
    #expect(PhysicsFieldKindMath.noise(of: .vortex) == (0, 0))
}
