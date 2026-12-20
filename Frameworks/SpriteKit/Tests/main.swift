import Foundation
import SpriteKit

// Every factory makes a transition that pauses both scenes.
let transitions: [SKTransition] = [
    .crossFade(withDuration: 1), .fade(withDuration: 1), .fade(with: .red, duration: 1),
    .flipHorizontal(withDuration: 1), .flipVertical(withDuration: 1),
    .reveal(with: .left, duration: 1), .moveIn(with: .up, duration: 1), .push(with: .down, duration: 1),
    .doorsOpenHorizontal(withDuration: 1), .doorsOpenVertical(withDuration: 1),
    .doorsCloseHorizontal(withDuration: 1), .doorsCloseVertical(withDuration: 1), .doorway(withDuration: 1),
]
for transition in transitions {
    precondition(transition.pausesIncomingScene && transition.pausesOutgoingScene)
}

// The direction values follow the SDK's order.
precondition(SKTransitionDirection.up.rawValue == 0)
precondition(SKTransitionDirection.down.rawValue == 1)
precondition(SKTransitionDirection.right.rawValue == 2)
precondition(SKTransitionDirection.left.rawValue == 3)

// The flags are writable, and a copy keeps them without sharing them.
let original = SKTransition.crossFade(withDuration: 2)
original.pausesIncomingScene = false
let copy = original.copy() as! SKTransition
precondition(!copy.pausesIncomingScene && copy.pausesOutgoingScene)
copy.pausesOutgoingScene = false
precondition(original.pausesOutgoingScene)

// Factories that Swift imports as initializers still make objects of the right class.
precondition(SKUniform(name: "u").isKind(of: SKUniform.self))
precondition(SKSpriteNode(color: .red, size: CGSize(width: 4, height: 2)).anchorPoint == CGPoint(x: 0.5, y: 0.5))
precondition(SKNode().xScale == 1 && SKNode().alpha == 1)
precondition(SKScene(size: CGSize(width: 10, height: 10)) is SKNode)

// SKWarpGeometryGrid keeps its size and vertex positions.
let regular = SKWarpGeometryGrid(columns: 2, rows: 1)
precondition(regular.numberOfColumns == 2 && regular.numberOfRows == 1 && regular.vertexCount == 6)
precondition(regular.sourcePosition(at: 1) == SIMD2<Float>(0.5, 0))
precondition(regular.destPosition(at: 5) == SIMD2<Float>(1, 1))
let moved = (0..<6).map { SIMD2<Float>(Float($0), 0) }
let custom = SKWarpGeometryGrid(columns: 2, rows: 1, sourcePositions: [], destinationPositions: moved)
precondition(custom.destPosition(at: 3) == SIMD2<Float>(3, 0))
precondition(custom.sourcePosition(at: 3) == regular.sourcePosition(at: 3))
let replaced = custom.replacingBySourcePositions(positions: moved)
precondition(replaced.sourcePosition(at: 4) == SIMD2<Float>(4, 0) && replaced.destPosition(at: 4) == custom.destPosition(at: 4))

// The initializing entry point that code built against the SDK calls on an allocated object.
@_silgen_name("$sSo18SKWarpGeometryGridC9SpriteKitE7columns4rows15sourcePositions011destinationI0ABSi_SiSays5SIMD2VySfGGAKtcfc")
func sdkInitializer(_ columns: Int, _ rows: Int, _ source: [SIMD2<Float>], _ destination: [SIMD2<Float>], _ allocated: SKWarpGeometryGrid) -> SKWarpGeometryGrid
let allocated = (SKWarpGeometryGrid.self as NSObject.Type).perform(NSSelectorFromString("alloc")).takeUnretainedValue() as! SKWarpGeometryGrid
let viaSDK = sdkInitializer(2, 1, [], moved, allocated)
precondition(viaSDK.vertexCount == 6 && viaSDK.destPosition(at: 2) == SIMD2<Float>(2, 0))

// The scene graph: hierarchy, transforms, names and coordinate conversion.
let root = SKNode()
let childA = SKNode(), childB = SKNode()
childA.name = "a"; childB.name = "b"
root.addChild(childA); root.insertChild(childB, at: 0)
precondition(root.children == [childB, childA])
precondition(childA.parent === root && root.childNode(withName: "b") === childB)
childA.position = CGPoint(x: 10, y: 20)
childA.zRotation = 0
precondition(childA.convert(CGPoint(x: 1, y: 1), to: root) == CGPoint(x: 11, y: 21))
childA.setScale(2)
precondition(childA.xScale == 2 && childA.yScale == 2)
childB.removeFromParent()
precondition(root.children == [childA] && childB.parent == nil)
let world = SKScene(size: CGSize(width: 320, height: 480))
world.addChild(root)
precondition(root.scene === world && childA.scene === world && world.size.height == 480)
world.scaleMode = .aspectFit
precondition(world.scaleMode == .aspectFit)
world.backgroundColor = SKColor(red: 1, green: 0, blue: 0, alpha: 1)
var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
world.backgroundColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
precondition(red == 1 && green == 0)
let camera = SKCameraNode()
world.camera = camera
precondition(world.camera === camera)

// Sprites: size, color, anchor and textures made from pixel data.
let pixels = Data([255, 0, 0, 255,  0, 255, 0, 255,  0, 0, 255, 255,  255, 255, 255, 255])
let texture = SKTexture(data: pixels, size: CGSize(width: 2, height: 2), flipped: true)
precondition(texture.size() == CGSize(width: 2, height: 2))
let half = SKTexture(rect: CGRect(x: 0, y: 0.5, width: 1, height: 0.5), in: texture)
precondition(half.size() == CGSize(width: 2, height: 1) && half.textureRect() == CGRect(x: 0, y: 0.5, width: 1, height: 0.5))
let sprite = SKSpriteNode(texture: texture)
precondition(sprite.size == CGSize(width: 2, height: 2) && sprite.anchorPoint == CGPoint(x: 0.5, y: 0.5) && sprite.texture === texture)
sprite.scale(to: CGSize(width: 10, height: 6))
precondition(sprite.frame == CGRect(x: -5, y: -3, width: 10, height: 6))
sprite.position = CGPoint(x: 100, y: 50)
precondition(sprite.frame.origin == CGPoint(x: 95, y: 47))
let solid = SKSpriteNode(color: .blue, size: CGSize(width: 4, height: 4))
precondition(solid.colorBlendFactor == 1 && solid.texture == nil)
solid.blendMode = .add
precondition(solid.blendMode == .add)
precondition(texture.cgImage().width == 2)

// Presenting a scene draws it, runs its actions and calls its callbacks.
final class Probe: SKScene {
    var updates = 0, moved = false
    override func update(_ currentTime: TimeInterval) { updates += 1 }
    override func didMove(to view: SKView) { moved = true }
}
let probe = Probe(size: CGSize(width: 40, height: 40))
probe.backgroundColor = SKColor(red: 0, green: 0, blue: 1, alpha: 1)
let square = SKSpriteNode(color: SKColor(red: 1, green: 0, blue: 0, alpha: 1), size: CGSize(width: 10, height: 10))
square.position = CGPoint(x: 10, y: 10)
probe.addChild(square)
square.run(SKAction.move(to: CGPoint(x: 30, y: 30), duration: 1))
let skView = SKView(frame: NSRect(x: 0, y: 0, width: 40, height: 40))
skView.presentScene(probe)
precondition(probe.view === skView && probe.moved && skView.scene === probe)
let renderSel = NSSelectorFromString("sk_renderFrameAtTime:")
typealias Render = @convention(c) (AnyObject, Selector, Double) -> Void
let render = unsafeBitCast(skView.method(for: renderSel), to: Render.self)
render(skView, renderSel, 0)
render(skView, renderSel, 1.0)
precondition(probe.updates >= 1)
precondition(abs(square.position.x - 30) < 0.5 && abs(square.position.y - 30) < 0.5, "moved to \(square.position)")
precondition(!square.hasActions())
let bits = skView.texture(from: square)
precondition(bits?.size() == CGSize(width: 10, height: 10))

// MARK: - Physics, fields, constraints

@MainActor final class PhysicsHarness {
    let scene: SKScene
    let view: SKView
    private let selector = NSSelectorFromString("sk_renderFrameAtTime:")
    private let render: @convention(c) (AnyObject, Selector, Double) -> Void
    private var time = 0.0

    init(size: CGSize = CGSize(width: 400, height: 400), gravity: CGVector? = nil) {
        scene = SKScene(size: size)
        view = SKView(frame: NSRect(origin: .zero, size: size))
        render = unsafeBitCast(view.method(for: selector), to: (@convention(c) (AnyObject, Selector, Double) -> Void).self)
        if let gravity { scene.physicsWorld.gravity = gravity }
        view.presentScene(scene)
        render(view, selector, 0)
    }

    /// Steps the scene for `seconds` in sixtieths of a second.
    func step(_ seconds: Double) {
        for _ in 0 ..< Int((seconds * 60).rounded()) {
            time += 1.0 / 60
            render(view, selector, time)
        }
    }
}

final class ContactLog: NSObject, SKPhysicsContactDelegate {
    var began: [SKPhysicsContact] = []
    var ended = 0
    func didBegin(_ contact: SKPhysicsContact) { began.append(contact) }
    func didEnd(_ contact: SKPhysicsContact) { ended += 1 }
}

@MainActor func ballNode(radius: CGFloat = 10, at point: CGPoint) -> SKNode {
    let node = SKNode()
    node.position = point
    node.physicsBody = SKPhysicsBody(circleOfRadius: radius)
    return node
}

@MainActor func physicsTests() {
    // Bodies start as SpriteKit's do, in its units.
    let circle = SKPhysicsBody(circleOfRadius: 10)
    precondition(abs(circle.mass - 0.013962636) < 1e-6 && abs(circle.area - circle.mass) < 1e-9 && circle.density == 1)
    let box = SKPhysicsBody(rectangleOf: CGSize(width: 100, height: 100))
    precondition(abs(box.area - 0.4444444) < 1e-5 && abs(box.mass - 0.4444444) < 1e-5)
    precondition(abs(circle.friction - 0.2) < 1e-6 && abs(circle.restitution - 0.2) < 1e-6)
    precondition(abs(circle.linearDamping - 0.1) < 1e-6 && abs(circle.angularDamping - 0.1) < 1e-6)
    precondition(circle.isDynamic && circle.affectedByGravity && circle.allowsRotation && !circle.pinned && !circle.usesPreciseCollisionDetection)
    precondition(circle.categoryBitMask == .max && circle.collisionBitMask == .max && circle.fieldBitMask == .max && circle.contactTestBitMask == 0)
    box.mass = 2
    precondition(abs(box.mass - 2) < 1e-5 && abs(box.density - 2 / box.area) < 1e-2)
    box.density = 3
    precondition(abs(box.mass - 3 * box.area) < 1e-6)
    let edge = SKPhysicsBody(edgeFrom: .zero, to: CGPoint(x: 10, y: 0))
    precondition(edge.mass == 0 && edge.area == 0 && edge.isDynamic)
    let triangle = CGMutablePath()
    triangle.move(to: .zero); triangle.addLine(to: CGPoint(x: 10, y: 0)); triangle.addLine(to: CGPoint(x: 0, y: 10)); triangle.closeSubpath()
    precondition(abs(SKPhysicsBody(polygonFrom: triangle).area - 50 / 22500) < 1e-6)
    let compound = SKPhysicsBody(bodies: [SKPhysicsBody(circleOfRadius: 10), SKPhysicsBody(rectangleOf: CGSize(width: 10, height: 10))])
    precondition(abs(compound.mass - (0.013962636 + 100.0 / 22500)) < 1e-5)
    let clone = circle.copy() as! SKPhysicsBody
    precondition(clone !== circle && abs(clone.mass - circle.mass) < 1e-9)

    // A node and its body are linked both ways.
    let linked = SKNode()
    let linkedBody = SKPhysicsBody(circleOfRadius: 5)
    linked.physicsBody = linkedBody
    precondition(linked.physicsBody === linkedBody && linkedBody.node === linked)
    linked.physicsBody = nil
    precondition(linked.physicsBody == nil && linkedBody.node == nil)

    // Impulses change velocity by impulse over mass, and angular impulses by the SDK's units.
    do {
        let h = PhysicsHarness(gravity: .zero)
        let node = ballNode(at: CGPoint(x: 200, y: 200))
        node.physicsBody!.linearDamping = 0
        node.physicsBody!.angularDamping = 0
        h.scene.addChild(node)
        node.physicsBody!.applyImpulse(CGVector(dx: 1, dy: 0))
        precondition(abs(node.physicsBody!.velocity.dx - 71.6197) < 0.05, "impulse gave \(node.physicsBody!.velocity)")
        node.physicsBody!.velocity = .zero
        node.physicsBody!.applyAngularImpulse(1)
        precondition(abs(node.physicsBody!.angularVelocity - 32228.87) < 5, "angular impulse gave \(node.physicsBody!.angularVelocity)")
    }

    // A body falls under the world's gravity, and the node follows it.
    do {
        let h = PhysicsHarness()
        precondition(abs(h.scene.physicsWorld.gravity.dy + 9.8) < 1e-5 && h.scene.physicsWorld.speed == 1)
        let node = ballNode(at: CGPoint(x: 200, y: 300))
        h.scene.addChild(node)
        h.step(0.5)
        precondition(node.position.y < 200 && node.physicsBody!.velocity.dy < -500, "fell to \(node.position) at \(node.physicsBody!.velocity)")
        precondition(abs(node.position.x - 200) < 1e-3)
        // Without gravity, or with the body unaffected, nothing falls.
        let still = PhysicsHarness(gravity: .zero)
        let hovering = ballNode(at: CGPoint(x: 200, y: 300))
        still.scene.addChild(hovering)
        still.step(0.5)
        precondition(abs(hovering.position.y - 300) < 1e-3)
        let free = PhysicsHarness()
        let unaffected = ballNode(at: CGPoint(x: 200, y: 300))
        unaffected.physicsBody!.affectedByGravity = false
        free.scene.addChild(unaffected)
        free.step(0.5)
        precondition(abs(unaffected.position.y - 300) < 1e-3)
        // A static body stays put.
        let wall = ballNode(at: CGPoint(x: 100, y: 300))
        wall.physicsBody!.isDynamic = false
        free.scene.addChild(wall)
        free.step(0.5)
        precondition(abs(wall.position.y - 300) < 1e-3)
    }

    // A ball dropped in an edge loop lands on the floor and reports the contact.
    do {
        let h = PhysicsHarness()
        let log = ContactLog()
        h.scene.physicsWorld.contactDelegate = log
        precondition(h.scene.physicsWorld.contactDelegate === log)
        let floorBody = SKPhysicsBody(edgeLoopFrom: h.scene.frame)
        floorBody.categoryBitMask = 2
        h.scene.physicsBody = floorBody
        let node = ballNode(at: CGPoint(x: 200, y: 100))
        node.physicsBody!.categoryBitMask = 1
        node.physicsBody!.contactTestBitMask = 2
        h.scene.addChild(node)
        h.step(2)
        precondition(node.position.y > 5 && node.position.y < 30, "rests at \(node.position)")
        precondition(log.began.count >= 1, "no contact began")
        let contact = log.began[0]
        precondition((contact.bodyA === node.physicsBody && contact.bodyB === h.scene.physicsBody) || (contact.bodyB === node.physicsBody && contact.bodyA === h.scene.physicsBody))
        precondition(contact.contactPoint.y < 30 && abs(contact.contactNormal.dy) > 0.9, "contact at \(contact.contactPoint) normal \(contact.contactNormal)")
        precondition(contact.collisionImpulse > 0)
        precondition(node.physicsBody!.allContactedBodies().contains { $0 === floorBody })
        // A body that passes through still reports a contact when it tests for it.
        let ghost = PhysicsHarness()
        let ghostLog = ContactLog()
        ghost.scene.physicsWorld.contactDelegate = ghostLog
        let sensor = ballNode(at: CGPoint(x: 200, y: 100))
        sensor.physicsBody!.isDynamic = false
        sensor.physicsBody!.categoryBitMask = 4
        let passer = ballNode(at: CGPoint(x: 200, y: 160))
        passer.physicsBody!.categoryBitMask = 8
        passer.physicsBody!.collisionBitMask = 0
        passer.physicsBody!.contactTestBitMask = 4
        ghost.scene.addChild(sensor)
        ghost.scene.addChild(passer)
        ghost.step(1)
        precondition(ghostLog.began.count >= 1 && ghostLog.ended >= 1, "ghost contacts \(ghostLog.began.count) \(ghostLog.ended)")
        precondition(passer.position.y < 80, "passed through to \(passer.position)")
    }

    // Forces and impulses from actions reach the body.
    do {
        let h = PhysicsHarness(gravity: .zero)
        let node = ballNode(at: CGPoint(x: 200, y: 200))
        let body = node.physicsBody!
        body.linearDamping = 0
        h.scene.addChild(node)
        // A force of mass times 100 for a second adds 100 points a second.
        node.run(SKAction.applyForce(CGVector(dx: 100 * body.mass, dy: 0), duration: 1))
        h.step(1.5)
        precondition(abs(body.velocity.dx - 100) < 2, "force action gave \(body.velocity)")
        node.run(SKAction.applyImpulse(CGVector(dx: -100 * body.mass, dy: 0), duration: 0.5))
        h.step(1)
        precondition(abs(body.velocity.dx) < 2, "impulse action gave \(body.velocity)")
    }

    // Joints hold bodies together.
    do {
        let h = PhysicsHarness()
        let anchor = ballNode(at: CGPoint(x: 200, y: 300))
        anchor.physicsBody!.isDynamic = false
        let bob = ballNode(at: CGPoint(x: 260, y: 300))
        h.scene.addChild(anchor)
        h.scene.addChild(bob)
        let pin = SKPhysicsJointPin.joint(withBodyA: anchor.physicsBody!, bodyB: bob.physicsBody!, anchor: anchor.position)
        precondition(pin.bodyA === anchor.physicsBody && pin.bodyB === bob.physicsBody)
        h.scene.physicsWorld.add(pin)
        precondition(bob.physicsBody!.joints.count == 1 && bob.physicsBody!.joints[0] === pin)
        h.step(1)
        let reach = hypot(bob.position.x - 200, bob.position.y - 300)
        precondition(abs(reach - 60) < 2 && bob.position.y < 290, "pin swung to \(bob.position)")
        h.scene.physicsWorld.remove(pin)
        precondition(bob.physicsBody!.joints.isEmpty)
        let fall = bob.position.y
        h.step(0.5)
        precondition(bob.position.y < fall - 50, "freed bob stayed at \(bob.position)")
    }
    do {
        let h = PhysicsHarness()
        let anchor = ballNode(at: CGPoint(x: 200, y: 300))
        anchor.physicsBody!.isDynamic = false
        let weight = ballNode(at: CGPoint(x: 200, y: 250))
        h.scene.addChild(anchor)
        h.scene.addChild(weight)
        let rope = SKPhysicsJointLimit.joint(withBodyA: anchor.physicsBody!, bodyB: weight.physicsBody!, anchorA: anchor.position, anchorB: weight.position)
        precondition(abs(rope.maxLength - 50) < 1e-3)
        rope.maxLength = 80
        h.scene.physicsWorld.add(rope)
        h.step(2)
        let length = hypot(weight.position.x - 200, weight.position.y - 300)
        precondition(length > 70 && length < 85, "rope length \(length)")
    }
    do {
        let h = PhysicsHarness()
        let anchor = ballNode(at: CGPoint(x: 200, y: 300))
        anchor.physicsBody!.isDynamic = false
        let weight = ballNode(at: CGPoint(x: 200, y: 250))
        h.scene.addChild(anchor)
        h.scene.addChild(weight)
        let spring = SKPhysicsJointSpring.joint(withBodyA: anchor.physicsBody!, bodyB: weight.physicsBody!, anchorA: anchor.position, anchorB: weight.position)
        precondition(spring.frequency == 0 && spring.damping == 0)
        spring.frequency = 2
        spring.damping = 0.5
        precondition(spring.frequency == 2 && spring.damping == 0.5)
        h.scene.physicsWorld.add(spring)
        h.step(3)
        precondition(abs(weight.position.x - 200) < 5 && weight.position.y < 250, "spring settled at \(weight.position)")
        let fixedHarness = PhysicsHarness()
        let a = ballNode(at: CGPoint(x: 100, y: 300))
        a.physicsBody!.isDynamic = false
        let b = ballNode(at: CGPoint(x: 140, y: 300))
        fixedHarness.scene.addChild(a)
        fixedHarness.scene.addChild(b)
        fixedHarness.scene.physicsWorld.add(SKPhysicsJointFixed.joint(withBodyA: a.physicsBody!, bodyB: b.physicsBody!, anchor: CGPoint(x: 120, y: 300)))
        fixedHarness.step(1)
        precondition(abs(b.position.y - 300) < 2 && abs(b.position.x - 140) < 2, "fixed joint moved to \(b.position)")
        let slideHarness = PhysicsHarness()
        let rail = ballNode(at: CGPoint(x: 100, y: 300))
        rail.physicsBody!.isDynamic = false
        let cart = ballNode(at: CGPoint(x: 140, y: 300))
        slideHarness.scene.addChild(rail)
        slideHarness.scene.addChild(cart)
        let slide = SKPhysicsJointSliding.joint(withBodyA: rail.physicsBody!, bodyB: cart.physicsBody!, anchor: CGPoint(x: 120, y: 300), axis: CGVector(dx: 1, dy: 0))
        slide.shouldEnableLimits = true
        slide.lowerDistanceLimit = 0
        slide.upperDistanceLimit = 30
        slideHarness.scene.physicsWorld.add(slide)
        cart.physicsBody!.affectedByGravity = false
        cart.physicsBody!.applyImpulse(CGVector(dx: 2, dy: 0))
        slideHarness.step(1)
        precondition(abs(cart.position.y - 300) < 2 && cart.position.x > 150 && cart.position.x < 175, "slider at \(cart.position)")
    }

    // Fields push bodies, only inside their regions and categories.
    do {
        let h = PhysicsHarness(gravity: .zero)
        let near = ballNode(at: CGPoint(x: 100, y: 200))
        near.physicsBody!.linearDamping = 0
        let far = ballNode(at: CGPoint(x: 300, y: 200))
        far.physicsBody!.linearDamping = 0
        let field = SKFieldNode.linearGravityField(withVector: vector_float3(0, 5, 0))
        field.position = CGPoint(x: 100, y: 200)
        field.region = SKRegion(radius: 50)
        precondition(field.direction == vector_float3(0, 5, 0) && field.isEnabled && field.strength == 1)
        h.scene.addChild(near)
        h.scene.addChild(far)
        h.scene.addChild(field)
        h.step(0.5)
        precondition(near.physicsBody!.velocity.dy > 100, "field gave \(near.physicsBody!.velocity)")
        precondition(abs(far.physicsBody!.velocity.dy) < 1e-3)
        field.isEnabled = false
        let before = near.physicsBody!.velocity.dy
        h.step(0.5)
        precondition(abs(near.physicsBody!.velocity.dy - before) < 1)
        field.isEnabled = true
        near.physicsBody!.fieldBitMask = 0
        near.physicsBody!.velocity = .zero
        field.categoryBitMask = 1
        h.step(0.25)
        precondition(abs(near.physicsBody!.velocity.dy) < 1e-3, "masked body moved \(near.physicsBody!.velocity)")
        let sample = h.scene.physicsWorld.sampleFields(at: vector_float3(100, 200, 0))
        precondition(sample.y > 4.5 && sample.y < 5.5, "sampled \(sample)")
    }
    do {
        let h = PhysicsHarness(gravity: .zero)
        let ball = ballNode(at: CGPoint(x: 200, y: 200))
        ball.physicsBody!.linearDamping = 0
        h.scene.addChild(ball)
        let drag = SKFieldNode.dragField()
        drag.strength = 10
        h.scene.addChild(drag)
        ball.physicsBody!.velocity = CGVector(dx: 100, dy: 0)
        h.step(0.5)
        precondition(ball.physicsBody!.velocity.dx < 90, "drag left \(ball.physicsBody!.velocity)")
        let noise = SKFieldNode.noiseField(withSmoothness: 0.5, animationSpeed: 2)
        precondition(noise.smoothness == 0.5 && noise.animationSpeed == 2 && SKFieldNode.radialGravityField().falloff == 2)
        noise.smoothness = 0.25
        precondition(noise.smoothness == 0.25)
        let custom = SKFieldNode.customField { _, _, _, _, _ in vector_float3(0, 3, 0) }
        h.scene.addChild(custom)
        drag.isEnabled = false
        ball.physicsBody!.velocity = .zero
        h.step(0.5)
        precondition(ball.physicsBody!.velocity.dy > 100, "custom field gave \(ball.physicsBody!.velocity)")
        let plain = SKFieldNode()
        precondition(!plain.isEnabled && plain.strength == 0 && plain.categoryBitMask == 0)
    }

    // Regions follow SpriteKit's edges: a circle holds its rim, a rectangle does not.
    do {
        let big = SKRegion(radius: 10), small = SKRegion(radius: 5)
        precondition(big.contains(CGPoint(x: 10, y: 0)) && !big.contains(CGPoint(x: 10.001, y: 0)))
        precondition(!big.inverse().contains(.zero) && big.inverse().contains(CGPoint(x: 11, y: 0)))
        precondition(big.byDifference(from: small).contains(CGPoint(x: 7, y: 0)) && !big.byDifference(from: small).contains(CGPoint(x: 3, y: 0)))
        precondition(!small.byDifference(from: big).contains(CGPoint(x: 3, y: 0)))
        precondition(big.byUnion(with: small).contains(CGPoint(x: 9, y: 0)) && small.byIntersection(with: big).contains(CGPoint(x: 4, y: 0)))
        precondition(!big.byIntersection(with: small).contains(CGPoint(x: 7, y: 0)))
        let rectangle = SKRegion(size: CGSize(width: 20, height: 10))
        precondition(rectangle.contains(CGPoint(x: 9.9, y: 4.9)) && !rectangle.contains(CGPoint(x: 10, y: 5)) && !rectangle.contains(CGPoint(x: -10, y: -5)))
        precondition(SKRegion.infinite().contains(CGPoint(x: 1e9, y: 0)) && !SKRegion.infinite().inverse().contains(.zero) && !SKRegion().contains(.zero))
        let square = CGPath(rect: CGRect(x: 0, y: 0, width: 10, height: 10), transform: nil)
        let shaped = SKRegion(path: square)
        precondition(shaped.contains(CGPoint(x: 5, y: 5)) && !shaped.contains(CGPoint(x: -1, y: 5)) && shaped.path === square)
    }

    // Ranges and their factories.
    do {
        precondition(SKRange().lowerLimit == -.greatestFiniteMagnitude && SKRange().upperLimit == .greatestFiniteMagnitude)
        let lower = SKRange(lowerLimit: 3)
        precondition(lower.lowerLimit == 3 && lower.upperLimit == .greatestFiniteMagnitude)
        let upper = SKRange(upperLimit: 3)
        precondition(upper.lowerLimit == -.greatestFiniteMagnitude && upper.upperLimit == 3)
        let varied = SKRange(value: 5, variance: 2)
        precondition(varied.lowerLimit == 3 && varied.upperLimit == 7)
        let constant = SKRange(constantValue: 4)
        precondition(constant.lowerLimit == 4 && constant.upperLimit == 4)
        let both = SKRange(lowerLimit: 1, upperLimit: 2)
        precondition(both.lowerLimit == 1 && both.upperLimit == 2)
        let none = SKRange.withNoLimits()
        precondition(none.lowerLimit == -.greatestFiniteMagnitude && none.upperLimit == .greatestFiniteMagnitude)
    }

    // Constraints clamp a node after each frame, and keep their order and switches.
    do {
        let h = PhysicsHarness(gravity: .zero)
        let node = SKNode()
        node.position = CGPoint(x: 50, y: 50)
        h.scene.addChild(node)
        let clamp = SKConstraint.positionX(SKRange(lowerLimit: 0, upperLimit: 10), y: SKRange(constantValue: 20))
        precondition(clamp.enabled && clamp.referenceNode == nil)
        node.constraints = [clamp]
        precondition(node.constraints?.count == 1 && node.constraints?[0] === clamp)
        h.step(0.1)
        precondition(node.position == CGPoint(x: 10, y: 20), "constrained to \(node.position)")
        clamp.enabled = false
        node.position = CGPoint(x: 50, y: 50)
        h.step(0.1)
        precondition(node.position == CGPoint(x: 50, y: 50))
        node.constraints = nil
        precondition(node.constraints == nil)
        let target = SKNode()
        target.position = CGPoint(x: 100, y: 0)
        h.scene.addChild(target)
        let follower = SKNode()
        follower.position = CGPoint(x: 0, y: 0)
        h.scene.addChild(follower)
        follower.constraints = [SKConstraint.distance(SKRange(upperLimit: 40), to: target)]
        h.step(0.1)
        precondition(abs(follower.position.x - 60) < 1e-3, "followed to \(follower.position)")
        let pointer = SKNode()
        pointer.position = CGPoint(x: 0, y: 0)
        h.scene.addChild(pointer)
        pointer.constraints = [SKConstraint.orient(to: CGPoint(x: 0, y: 10), offset: SKRange(constantValue: 0))]
        h.step(0.1)
        precondition(abs(pointer.zRotation - .pi / 2) < 1e-3, "oriented to \(pointer.zRotation)")
        let turner = SKNode()
        turner.zRotation = 3
        h.scene.addChild(turner)
        turner.constraints = [SKConstraint.zRotation(SKRange(lowerLimit: -1, upperLimit: 1))]
        h.step(0.1)
        precondition(abs(turner.zRotation - 1) < 1e-3)
        let relative = SKNode()
        relative.position = CGPoint(x: 130, y: 0)
        h.scene.addChild(relative)
        let reference = SKConstraint.positionX(SKRange(upperLimit: 10))
        reference.referenceNode = target
        precondition(reference.referenceNode === target)
        relative.constraints = [reference]
        h.step(0.1)
        precondition(abs(relative.position.x - 110) < 1e-3, "reference clamp gave \(relative.position)")
    }

    // Reach constraints keep their limits, and changes reach the node holding them.
    do {
        let limits = SKReachConstraints(lowerAngleLimit: 1, upperAngleLimit: 2)!
        precondition(limits.lowerAngleLimit == 1 && limits.upperAngleLimit == 2)
        let joint = SKNode()
        joint.reachConstraints = limits
        precondition(joint.reachConstraints === limits)
        limits.upperAngleLimit = 3
        precondition(joint.reachConstraints?.upperAngleLimit == 3)
        precondition(SKReachConstraints().upperAngleLimit == 2 * .pi && SKReachConstraints().lowerAngleLimit == 0)
    }

    // The world answers questions about where its bodies are.
    do {
        let h = PhysicsHarness(gravity: .zero)
        let block = SKNode()
        block.position = CGPoint(x: 200, y: 200)
        block.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 40, height: 40))
        block.physicsBody!.isDynamic = false
        h.scene.addChild(block)
        let world = h.scene.physicsWorld
        precondition(world.body(at: CGPoint(x: 210, y: 190)) === block.physicsBody)
        precondition(world.body(at: CGPoint(x: 300, y: 300)) == nil)
        precondition(world.body(in: CGRect(x: 150, y: 150, width: 60, height: 60)) === block.physicsBody)
        precondition(world.body(in: CGRect(x: 0, y: 0, width: 50, height: 50)) == nil)
        precondition(world.body(alongRayStart: CGPoint(x: 100, y: 200), end: CGPoint(x: 300, y: 200)) === block.physicsBody)
        var hits = 0
        world.enumerateBodies(alongRayStart: CGPoint(x: 100, y: 200), end: CGPoint(x: 300, y: 200)) { body, point, normal, stop in
            hits += 1
            precondition(body === block.physicsBody && abs(point.x - 180) < 0.5 && normal.dx < -0.9)
        }
        precondition(hits == 1)
        var found = 0
        world.enumerateBodies(at: CGPoint(x: 200, y: 200)) { _, _ in found += 1 }
        world.enumerateBodies(in: CGRect(x: 0, y: 0, width: 400, height: 400)) { _, _ in found += 1 }
        precondition(found == 2)
        world.speed = 0
        precondition(world.speed == 0)
    }

    // A world that is paused (speed 0) lets nothing fall, and pinned bodies stay where they are.
    do {
        let h = PhysicsHarness()
        h.scene.physicsWorld.speed = 0
        let node = ballNode(at: CGPoint(x: 200, y: 300))
        h.scene.addChild(node)
        h.step(0.5)
        precondition(abs(node.position.y - 300) < 1e-3)
        h.scene.physicsWorld.speed = 1
        node.physicsBody!.pinned = true
        precondition(node.physicsBody!.pinned)
        h.step(0.5)
        precondition(abs(node.position.y - 300) < 1)
    }
}
MainActor.assumeIsolated { physicsTests() }
