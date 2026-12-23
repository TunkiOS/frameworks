import Testing
@testable import UIKitPrivate

private func run(_ bodies: inout [DynamicsBody], _ influences: [DynamicsInfluence], seconds: Double) -> [DynamicsContact] {
    var contacts: [DynamicsContact] = []
    var time = 0.0
    while time < seconds - 1e-9 {
        contacts = DynamicsWorld.step(&bodies, influences: influences, by: 1.0 / 60, time: time)
        time += 1.0 / 60
    }
    return contacts
}

@Test func gravityOfMagnitudeOneIsAThousandPointsASecondSquared() {
    var bodies = [DynamicsBody(x: 0, y: 0, width: 10, height: 10)]
    _ = run(&bodies, [.acceleration(bodies: [0], ax: 0, ay: DynamicsWorld.gravityAcceleration)], seconds: 1)
    #expect(abs(bodies[0].vy - 1000) < 1e-6)
    #expect(bodies[0].y > 480 && bodies[0].y < 520)
}

@Test func aForceOfOneMovesAHundredPointSquareAHundredPointsASecondSquared() {
    var bodies = [DynamicsBody(x: 0, y: 0, width: 100, height: 100)]
    _ = run(&bodies, [.force(body: 0, fx: 1, fy: 0, offsetX: 0, offsetY: 0)], seconds: 1)
    #expect(abs(bodies[0].vx - 100) < 1e-6)
    var heavy = [DynamicsBody(x: 0, y: 0, width: 100, height: 100)]
    heavy[0].density = 2
    _ = run(&heavy, [.force(body: 0, fx: 1, fy: 0, offsetX: 0, offsetY: 0)], seconds: 1)
    #expect(abs(heavy[0].vx - 50) < 1e-6)
}

@Test func anImpulseChangesSpeedOnce() {
    var bodies = [DynamicsBody(x: 0, y: 0, width: 100, height: 100)]
    DynamicsWorld.step(&bodies, influences: [.impulse(body: 0, fx: 0, fy: 2, offsetX: 0, offsetY: 0)], by: 0.1)
    #expect(abs(bodies[0].vy - 200) < 1e-6)
}

@Test func anchoredBodiesDoNotMove() {
    var bodies = [DynamicsBody(x: 5, y: 5, width: 10, height: 10)]
    bodies[0].anchored = true
    _ = run(&bodies, [.acceleration(bodies: [0], ax: 0, ay: 1000)], seconds: 0.5)
    #expect(bodies[0].x == 5 && bodies[0].y == 5)
}

@Test func resistanceSlowsABody() {
    var bodies = [DynamicsBody(x: 0, y: 0, width: 10, height: 10)]
    bodies[0].vx = 100
    bodies[0].resistance = 2
    _ = run(&bodies, [], seconds: 1)
    #expect(bodies[0].vx < 20 && bodies[0].vx > 0)
}

@Test func aRigidTieKeepsItsLength() {
    var bodies = [DynamicsBody(x: 100, y: 0, width: 10, height: 10)]
    var tie = DynamicsAttachment(body: 0)
    tie.length = 100
    _ = run(&bodies, [.acceleration(bodies: [0], ax: 0, ay: 1000), .attachment(tie)], seconds: 2)
    let length = (bodies[0].x * bodies[0].x + bodies[0].y * bodies[0].y).squareRoot()
    #expect(abs(length - 100) < 5)
    #expect(bodies[0].y > 50)
}

@Test func aSpringTieSettlesAtItsLength() {
    var bodies = [DynamicsBody(x: 0, y: 300, width: 10, height: 10)]
    var tie = DynamicsAttachment(body: 0)
    tie.length = 100
    tie.frequency = 1
    tie.damping = 1
    _ = run(&bodies, [.attachment(tie)], seconds: 8)
    #expect(abs(bodies[0].y - 100) < 5)
}

@Test func aRopeOnlyPulls() {
    var bodies = [DynamicsBody(x: 0, y: 0, width: 10, height: 10), DynamicsBody(x: 50, y: 0, width: 10, height: 10)]
    var tie = DynamicsAttachment(body: 0)
    tie.other = 1
    tie.length = 100
    tie.onlyPulls = true
    _ = run(&bodies, [.attachment(tie)], seconds: 1)
    #expect(bodies[0].x == 0 && bodies[1].x == 50)
}

@Test func anElasticBodyComesToRestOnTheFloor() {
    var body = DynamicsBody(x: 50, y: 50, width: 20, height: 20)
    body.elasticity = 0.2
    var bodies = [body]
    let collision = DynamicsCollision(bodies: [0], container: (0, 0, 100, 200, 0))
    _ = run(&bodies, [.acceleration(bodies: [0], ax: 0, ay: 1000), .collision(collision)], seconds: 3)
    #expect(abs(bodies[0].y - 190) < 1e-6)
    #expect(DynamicsWorld.isAtRest(bodies))
}

@Test func aSnapSettlesOnItsPoint() {
    var bodies = [DynamicsBody(x: 0, y: 0, width: 10, height: 10)]
    _ = run(&bodies, [.snap(body: 0, x: 200, y: -100, damping: 0.5)], seconds: 5)
    #expect(abs(bodies[0].x - 200) < 2 && abs(bodies[0].y + 100) < 2)
}

@Test func aContainerStopsAFallingBody() {
    var bodies = [DynamicsBody(x: 50, y: 50, width: 20, height: 20)]
    let collision = DynamicsCollision(bodies: [0], container: (0, 0, 100, 200, 0))
    let contacts = run(&bodies, [.acceleration(bodies: [0], ax: 0, ay: 1000), .collision(collision)], seconds: 2)
    #expect(abs(bodies[0].y - 190) < 1e-6)
    #expect(contacts.contains { $0.key == DynamicsContactKey(set: 1, first: 0, second: 0, boundary: true) })
    #expect(DynamicsWorld.isAtRest(bodies))
}

@Test func aSegmentStopsABody() {
    var bodies = [DynamicsBody(x: 0, y: 0, width: 20, height: 20)]
    let floor = DynamicsSegment(x1: -100, y1: 100, x2: 100, y2: 100, boundary: 3)
    let contacts = run(&bodies, [.acceleration(bodies: [0], ax: 0, ay: 1000), .collision(DynamicsCollision(bodies: [0], segments: [floor]))], seconds: 2)
    #expect(abs(bodies[0].y - 90) < 1)
    #expect(contacts.contains { $0.key.second == 3 && $0.key.boundary })
}

@Test func elasticBodiesBounce() {
    var bodies = [DynamicsBody(x: 50, y: 150, width: 20, height: 20)]
    bodies[0].vy = 300
    bodies[0].elasticity = 1
    _ = run(&bodies, [.collision(DynamicsCollision(bodies: [0], container: (0, 0, 100, 200, 0)))], seconds: 0.2)
    #expect(bodies[0].vy < -290)
}

@Test func bodiesCollideWithEachOther() {
    var bodies = [DynamicsBody(x: 0, y: 0, width: 20, height: 20), DynamicsBody(x: 100, y: 0, width: 20, height: 20)]
    bodies[0].vx = 200
    bodies[0].elasticity = 1
    bodies[1].elasticity = 1
    let contacts = run(&bodies, [.collision(DynamicsCollision(bodies: [0, 1]))], seconds: 0.5)
    #expect(bodies[0].vx < 1 && bodies[1].vx > 199)
    #expect(bodies[1].x - bodies[0].x >= 20 - 1e-6)
    _ = contacts
    var apart = [DynamicsBody(x: 0, y: 0, width: 20, height: 20), DynamicsBody(x: 0, y: 0, width: 20, height: 20)]
    _ = run(&apart, [.collision(DynamicsCollision(bodies: [0, 1], items: false))], seconds: 0.1)
    #expect(apart[0].x == apart[1].x)
}

@Test func fieldsActOnlyInTheirRegion() {
    var field = DynamicsField(kind: .linearGravity, bodies: [0, 1])
    field.dx = 0
    field.dy = 1
    field.region = .rectangle(width: 100, height: 100)
    var bodies = [DynamicsBody(x: 0, y: 0, width: 10, height: 10), DynamicsBody(x: 500, y: 0, width: 10, height: 10)]
    DynamicsWorld.step(&bodies, influences: [.field(field)], by: 1.0 / 60)
    #expect(bodies[0].vy > 0 && bodies[1].vy == 0)
}

@Test func aVelocityFieldSetsSpeed() {
    var field = DynamicsField(kind: .velocity, bodies: [0])
    field.dx = 30
    field.dy = 0
    var bodies = [DynamicsBody(x: 0, y: 0, width: 10, height: 10)]
    bodies[0].vy = 500
    DynamicsWorld.step(&bodies, influences: [.field(field), .acceleration(bodies: [0], ax: 0, ay: 1000)], by: 1.0 / 60)
    #expect(bodies[0].vx == 30 && bodies[0].vy == 0)
}

@Test func radialGravityPullsTowardItsOrigin() {
    var field = DynamicsField(kind: .radialGravity, bodies: [0])
    field.x = 100
    var bodies = [DynamicsBody(x: 0, y: 0, width: 10, height: 10)]
    DynamicsWorld.step(&bodies, influences: [.field(field)], by: 1.0 / 60)
    #expect(bodies[0].vx > 0 && bodies[0].vy == 0)
}

@Test func dragAndChargeFields() {
    var bodies = [DynamicsBody(x: 0, y: 0, width: 10, height: 10)]
    bodies[0].vx = 100
    DynamicsWorld.step(&bodies, influences: [.field(DynamicsField(kind: .drag, bodies: [0]))], by: 1.0 / 60)
    #expect(bodies[0].vx < 100)
    var neutral = [DynamicsBody(x: 10, y: 0, width: 10, height: 10)]
    DynamicsWorld.step(&neutral, influences: [.field(DynamicsField(kind: .electric, bodies: [0]))], by: 1.0 / 60)
    #expect(neutral[0].vx == 0)
    neutral[0].charge = 1
    DynamicsWorld.step(&neutral, influences: [.field(DynamicsField(kind: .electric, bodies: [0]))], by: 1.0 / 60)
    #expect(neutral[0].vx > 0)
}

@Test func noiseIsSmoothAndBounded() {
    for i in 0..<200 {
        let v = DynamicsWorld.noise(Double(i) * 0.37, Double(i) * 0.11, 0.5, seed: 1)
        #expect(v >= -1 && v <= 1)
    }
    let a = DynamicsWorld.noise(1.5, 2.5, 0, seed: 1), b = DynamicsWorld.noise(1.5001, 2.5, 0, seed: 1)
    #expect(abs(a - b) < 0.01)
}

@Test func aSlideKeepsABodyOnItsAxis() {
    var bodies = [DynamicsBody(x: 0, y: 0, width: 10, height: 10)]
    var slide = DynamicsSlide(body: 0, x: 0, y: 0, axisX: 2, axisY: 0)
    slide.maximum = 50
    _ = run(&bodies, [.acceleration(bodies: [0], ax: 300, ay: 1000), .slide(slide)], seconds: 1)
    #expect(bodies[0].y == 0 && bodies[0].vy == 0)
    #expect(bodies[0].x == 50)
}
