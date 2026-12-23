import AppKit
import JavaScriptCore
import Metal
import ModelIO
import QuartzCore
import SceneKit
import SceneKit.ModelIO
import simd

// The expected values were recorded from Apple's SceneKit on macOS 27.0.

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
func near(_ a: CGFloat, _ b: CGFloat, _ tolerance: CGFloat = 1e-3) -> Bool { abs(a - b) <= tolerance }
func near(_ a: SCNVector3, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ tolerance: CGFloat = 1e-3) -> Bool {
    near(a.x, x, tolerance) && near(a.y, y, tolerance) && near(a.z, z, tolerance)
}
func near(_ a: SCNVector4, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat, _ tolerance: CGFloat = 1e-3) -> Bool {
    near(a.x, x, tolerance) && near(a.y, y, tolerance) && near(a.z, z, tolerance) && near(a.w, w, tolerance)
}
func numbers(_ m: SCNMatrix4) -> [CGFloat] {
    [m.m11, m.m12, m.m13, m.m14, m.m21, m.m22, m.m23, m.m24, m.m31, m.m32, m.m33, m.m34, m.m41, m.m42, m.m43, m.m44]
}
func near(_ m: SCNMatrix4, _ expected: [CGFloat], _ tolerance: CGFloat = 1e-3) -> Bool {
    zip(numbers(m), expected).allSatisfy { near($0, $1, tolerance) }
}
func bounds(_ volume: any SCNBoundingVolume) -> (min: SCNVector3, max: SCNVector3)? {
    var low = SCNVector3Zero, high = SCNVector3Zero
    return volume.__getBoundingBoxMin(&low, max: &high) ? (low, high) : nil
}
func radius(_ volume: any SCNBoundingVolume) -> CGFloat {
    var center = SCNVector3Zero, radius: CGFloat = 0
    return volume.__getBoundingSphereCenter(&center, radius: &radius) ? radius : -1
}

/// A renderer whose time the tests move.
final class Stage {
    let scene = SCNScene(), renderer: SCNRenderer
    var time = 0.0
    init() {
        renderer = SCNRenderer(device: MTLCreateSystemDefaultDevice(), options: nil)
        renderer.scene = scene
    }
    func update(at time: Double) {
        self.time = time
        SCNTransaction.flush()
        renderer.update(atTime: time)
    }
    func advance(by step: Double) { update(at: time + step) }
    func node(_ geometry: SCNGeometry? = nil, at place: SCNVector3 = SCNVector3Zero) -> SCNNode {
        let node = SCNNode(geometry: geometry)
        node.position = place
        scene.rootNode.addChildNode(node)
        return node
    }
}

func testVectors() {
    let rotation = SCNMatrix4MakeRotation(1, 0, 1, 0)
    check(near(rotation.m11, 0.5403) && near(rotation.m13, -0.8415) && near(rotation.m31, 0.8415), "rotation")
    let moved = SCNMatrix4MakeTranslation(1, 2, 3)
    check(near(SCNMatrix4Mult(moved, SCNMatrix4MakeScale(2, 2, 2)), [2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 2, 0, 2, 4, 6, 1]), "product")
    check(near(SCNMatrix4Scale(moved, 2, 2, 2), [2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 2, 0, 1, 2, 3, 1]), "a scale first")
    check(SCNMatrix4IsIdentity(SCNMatrix4Mult(moved, SCNMatrix4Invert(moved))), "inverse")
    check(SCNMatrix4EqualToMatrix4(SCNMatrix4Invert(SCNMatrix4MakeScale(0, 1, 1)), SCNMatrix4MakeScale(0, 1, 1)), "no inverse")
    check(SCNVector3EqualToVector3(SCNVector3Make(1, 2, 3), SCNVector3(x: 1, y: 2, z: 3)) && !SCNVector4EqualToVector4(SCNVector4Zero, SCNVector4Make(0, 0, 0, 1)), "equal")
    check(near(NSValue(scnVector3: SCNVector3Make(1, 2, 3)).scnVector3Value, 1, 2, 3), "in an object")
    check(NSValue(scnMatrix4: moved).scnMatrix4Value.m43 == 3, "a matrix in an object")
}

func testNodes() {
    let pivoted = SCNNode(), child = SCNNode()
    pivoted.pivot = SCNMatrix4MakeTranslation(1, 0, 0)
    pivoted.position = SCNVector3Make(5, 0, 0)
    pivoted.addChildNode(child)
    check(pivoted.transform.m41 == 5 && pivoted.worldTransform.m41 == 4 && child.worldPosition.x == 4, "pivot")
    let node = SCNNode()
    node.rotation = SCNVector4Make(0, 2, 0, 1)
    check(near(node.rotation, 0, 2, 0, 1) && near(node.orientation, 0, 0.4794, 0, 0.8776) && near(node.eulerAngles, 0, 1, 0), "rotation")
    node.eulerAngles = SCNVector3Make(0.3, 0.5, 0.7)
    check(near(node.orientation, 0.05213, 0.2794, 0.2938, 0.9126) && near(node.rotation, 0.1275, 0.6836, 0.7186, 0.8423), "Euler angles")
    check(near(node.transform, [0.6712, 0.5654, -0.4794, 0, -0.5071, 0.822, 0.2593, 0, 0.5407, 0.06903, 0.8384, 0, 0, 0, 0, 1]), "their matrix")
    node.eulerAngles = SCNVector3Make(4, 0.5, 0.7)
    check(near(node.eulerAngles, 4, 0.5, 0.7), "kept as given")
    // A mirrored transform.
    node.transform = SCNMatrix4MakeScale(-1, 1, 1)
    check(near(node.scale, -1, -1, -1) && near(node.rotation, 1, 0, 0, .pi), "mirrored transform")
    check(near(node.transform, [-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]), "and back")

    let parent = SCNNode(), inside = SCNNode()
    parent.position = SCNVector3Make(1, 0, 0)
    parent.scale = SCNVector3Make(2, 2, 2)
    inside.position = SCNVector3Make(1, 1, 1)
    parent.addChildNode(inside)
    check(near(inside.worldPosition, 3, 2, 2), "world position")
    inside.worldPosition = SCNVector3Zero
    check(near(inside.position, -0.5, 0, 0) && near(inside.convertVector(SCNVector3Make(1, 0, 0), to: nil), 2, 0, 0), "set in the world")
    inside.look(at: SCNVector3Make(10, 0, 0))
    check(near(inside.orientation, 0, -0.7071, 0, 0.7071) && near(inside.worldFront, 1, 0, 0), "look")
    inside.localTranslate(by: SCNVector3Make(0, 0, -1))
    check(near(inside.position, 0.5, 0, 0) && abs(inside.simdPosition.x - 0.5) < 1e-4, "local move")

    let other = SCNNode()
    other.addChildNode(inside)
    check(parent.childNodes.isEmpty && inside.parent === other, "a node has one parent")
    inside.name = "kid"
    check(other.childNode(withName: "kid", recursively: true) === inside && other.childNode(withName: "x", recursively: true) == nil, "by name")
    check(other.description.hasSuffix(" | 1 child>") && inside.description.hasPrefix("<SCNNode: 0x"), "description")

    let box = SCNBox(width: 1, height: 1, length: 1, chamferRadius: 0), shown = SCNNode(geometry: box), above = SCNNode()
    shown.position = SCNVector3Make(3, 0, 0)
    shown.name = "shown"
    above.addChildNode(shown)
    check(bounds(above).map { near($0.min, 2.5, -0.5, -0.5) && near($0.max, 3.5, 0.5, 0.5) } == true && bounds(SCNNode()) == nil, "bounds")
    let clone = above.clone()
    check(clone.childNodes.count == 1 && clone.childNodes[0].geometry === box && (above.copy() as! SCNNode).childNodes.isEmpty, "clone and copy")
    let flat = above.flattenedClone()
    check(flat.childNodes.isEmpty && flat.geometry != nil, "flattened")
    box.firstMaterial!.shaderModifiers = [.surface: "_surface.diffuse.r = 1.0;"]
    let data = try! NSKeyedArchiver.archivedData(withRootObject: above, requiringSecureCoding: true)
    // The Swift overlay brings the system's SceneKit too: the names are to mean ours, and arrays, which check their elements by name, are not read.
    let reader = try! NSKeyedUnarchiver(forReadingFrom: data)
    for type in [SCNNode.self, SCNBox.self, SCNGeometrySource.self, SCNGeometryElement.self, SCNMaterial.self, SCNMaterialProperty.self] as [AnyClass] { reader.setClass(type, forClassName: NSStringFromClass(type)) }
    let read = reader.decodeObject(of: SCNNode.self, forKey: NSKeyedArchiveRootObjectKey)!
    let inner = read.childNode(withName: "shown", recursively: true)
    check(inner?.position.x == 3 && inner?.geometry?.boundingBox.max.x == 0.5 && inner?.geometry?.firstMaterial?.shaderModifiers?.count == 1, "archive")
    check(bounds(read).map { near($0.min, 2.5, -0.5, -0.5) } == true, "archived bounds")
}

func testGeometry() {
    func count(_ geometry: SCNGeometry) -> Int { Int(geometry.sources(for: .vertex)[0].vectorCount) }
    func triangles(_ geometry: SCNGeometry) -> [Int] { (geometry.value(forKeyPath: "geometryElements.primitiveCount") as! [NSNumber]).map(\.intValue) }
    let box = SCNBox(width: 1, height: 2, length: 3, chamferRadius: 0)
    check(count(box) == 24 && triangles(box) == [12] && near(radius(box), 1.8708) && box.materials.count == 1, "box")
    let source = box.sources(for: .texcoord)[0]
    check(source.dataOffset == 24 && source.dataStride == 32 && source.componentsPerVector == 2 && source.usesFloatComponents, "layout")
    check(count(SCNSphere(radius: 1)) == 625 && triangles(SCNSphere(radius: 1)) == [1104] && radius(SCNSphere(radius: 2)) == 2, "sphere")
    let cylinder = SCNCylinder(radius: 1, height: 2)
    check(count(cylinder) == 294 && triangles(cylinder) == [96, 48, 48] && near(radius(cylinder), 1.4142), "cylinder")
    check(triangles(SCNCone(topRadius: 0, bottomRadius: 1, height: 3)).count == 2 && near(radius(SCNCone(topRadius: 0, bottomRadius: 1, height: 3)), 1.8028), "cone")
    check(triangles(SCNTube(innerRadius: 0.5, outerRadius: 1, height: 2)).count == 4, "tube")
    check(radius(SCNCapsule(capRadius: 0.5, height: 3)) == 1.5 && radius(SCNTorus(ringRadius: 1, pipeRadius: 0.25)) == 1.25, "capsule and torus")
    check(triangles(SCNPyramid(width: 1, height: 2, length: 3)).count == 5, "pyramid")
    // A floor without a size.
    check(bounds(SCNFloor()).map { near($0.min, -1e9, 0, -1e9) && near($0.max, 1e9, 1e-5, 1e9) } == true, "floor")
    let shape = SCNShape(path: NSBezierPath(rect: NSRect(x: 0, y: 0, width: 2, height: 1)), extrusionDepth: 1)
    check(bounds(shape).map { near($0.min, 0, 0, -0.5) && near($0.max, 2, 1, 0.5) } == true, "shape")

    let corners = [SCNVector3Make(0, 0, 0), SCNVector3Make(4, 0, 0), SCNVector3Make(0, 1, 0)]
    let made = SCNGeometry(sources: [SCNGeometrySource(vertices: corners)], elements: [SCNGeometryElement(indices: [Int32(0), 1, 2], primitiveType: .triangles)])
    check(near(radius(made), 2.0616) && made.element(at: 0).bytesPerIndex == 4 && made.materials.count == 1, "a program's own")
    let empty = SCNGeometry(), first = SCNMaterial(), second = SCNMaterial()
    empty.firstMaterial = first
    second.name = "z"
    empty.insertMaterial(second, at: 0)
    check(empty.firstMaterial === second && empty.material(named: "z") === second && empty.materials.count == 2, "materials")
    let copy = box.copy() as! SCNBox
    copy.width = 9
    check(box.width == 1 && bounds(copy)?.max.x == 4.5, "a copy's own size")
}

func testText() {
    let text = SCNText(string: "H", extrusionDepth: 0)
    text.font = NSFont(name: "Helvetica", size: 36)
    let one = bounds(text)!
    check(near(one.min, 2.83, 9, 0, 0.01), "a letter's place")
    // The text's size is its ink's.
    check(near(text.textSize.width, 20.496, 0.01) && near(text.textSize.height, 25.822, 0.01), "text size")
    text.string = "H\nH\nH"
    check(near(bounds(text)!.min.y, 9, 0.01) && near(bounds(text)!.max.y, 120.822, 0.01), "lines")
    text.string = "HHH HHH HHH"
    text.containerFrame = CGRect(x: 5, y: 7, width: 100, height: 200)
    text.isWrapped = true
    check(near(bounds(text)!.min.y, 86, 0.01) && near(bounds(text)!.max.x, 80.322, 0.01), "wrapped")
    text.alignmentMode = CATextLayerAlignmentMode.right.rawValue
    check(near(bounds(text)!.min.x, 29.836, 0.01), "at the right")
}

func testCamera() {
    let camera = SCNCamera()
    check(camera.fieldOfView == 60 && camera.zNear == 1 && camera.zFar == 100 && camera.projectionDirection == .vertical, "defaults")
    camera.fieldOfView = 30
    camera.usesOrthographicProjection = true
    camera.orthographicScale = 3
    let wide = camera.projectionTransform(withViewportSize: CGSize(width: 200, height: 100))
    check(near(wide.m11, 1 / 6) && near(wide.m22, 1 / 3) && wide.m44 == 1, "orthographic")
    let lens = SCNCamera().projectionTransform(withViewportSize: CGSize(width: 200, height: 100))
    check(near(lens.m11, 0.866) && near(lens.m22, 1.732) && lens.m34 == -1, "perspective")

    let node = SCNNode(), controller = SCNCameraController()
    node.camera = SCNCamera()
    controller.pointOfView = node
    func start(_ mode: SCNInteractionMode = .fly) {
        node.transform = SCNMatrix4MakeTranslation(0, 0, 10)
        controller.interactionMode = mode
    }
    start()
    controller.translateInCameraSpaceBy(x: 1, y: 2, z: 3)
    check(near(node.position, 1, 2, 13), "translate")
    start()
    controller.rotateBy(x: 10, y: 20)
    check(near(node.orientation, 0.173, 0.08583, -0.01513, 0.9811) && near(node.position, 0, 0, 10), "fly")
    start(.orbitTurntable)
    controller.rotateBy(x: 10, y: 20)
    check(near(node.position, 1.632, -3.42, 9.254), "orbit")
    start()
    controller.dolly(toTarget: 2)
    check(near(node.position, 0, 0, 12), "dollyToTarget:")
    start()
    controller.rollAroundTarget(30)
    check(near(node.orientation, 0, 0, -0.2588, 0.9659), "roll")
    node.eulerAngles = SCNVector3Make(0.1, 0.2, 0.3)
    controller.clearRoll()
    check(near(node.eulerAngles, 0.03697, 0.22028, 0), "clearRoll, flying")
    controller.interactionMode = .orbitTurntable
    controller.target = SCNVector3Make(1, 1, 1)
    node.eulerAngles = SCNVector3Make(0.1, 0.2, 0.3)
    controller.clearRoll()
    check(near(node.eulerAngles, 0.13976, 0.22866, 0), "clearRoll, around a target")
}

func testActions() {
    let stage = Stage()
    var done = 0
    let node = stage.node()
    let half = SCNAction.move(to: SCNVector3Make(10, 0, 0), duration: 1)
    stage.update(at: 0)
    node.runAction(half, forKey: "m") { done += 1 }
    check(node.hasActions && node.actionKeys == ["m"], "running")
    // An action starts at the first update after it is added.
    stage.update(at: 0)
    stage.update(at: 0.25)
    check(near(node.position.x, 2.5) && done == 0, "a quarter")
    stage.update(at: 1)
    check(node.position.x == 10 && !node.hasActions, "at the end")
    let eased = SCNAction.move(by: SCNVector3Make(10, 0, 0), duration: 1)
    eased.timingMode = .easeInEaseOut
    node.position = SCNVector3Zero
    node.runAction(eased)
    stage.advance(by: 0.25)
    check(node.position.x == 0, "not yet")
    stage.advance(by: 0.25)
    check(near(node.position.x, 1.5625), "eased")
    stage.advance(by: 1)
    node.runAction(.sequence([.scale(by: 3, duration: 1), .group([.fadeOut(duration: 1), .rotateBy(x: 0, y: 1, z: 0, duration: 1)]), .removeFromParentNode()]))
    stage.advance(by: 0)
    stage.advance(by: 1.5)
    check(near(node.scale.x, 3) && near(node.opacity, 0.5) && near(node.eulerAngles.y, 0.5), "in turn and together")
    stage.advance(by: 1)
    check(node.parent == nil, "gone")
    check(SCNAction.repeat(half, count: 3).duration == 3 && SCNAction.sequence([half, half]).duration == 2, "durations")
}

func testAnimations() {
    let stage = Stage(), node = stage.node(at: SCNVector3Make(1, 1, 1))
    let basic = CABasicAnimation(keyPath: "position.x")
    basic.fromValue = 0
    basic.toValue = 8
    basic.duration = 1
    node.addAnimation(basic, forKey: "a")
    check(node.animationKeys == ["a"], "keys")
    stage.update(at: 4)
    stage.update(at: 4.5)
    check(near(node.presentation.position.x, 4) && node.position.x == 1, "shown and kept apart")
    stage.update(at: 5.1)
    check(near(node.presentation.position.x, 1) && node.animationKeys.isEmpty, "over")
    let converted = SCNAnimation(caAnimation: basic)
    check(converted.keyPath == "position.x" && converted.duration == 1 && converted.isRemovedOnCompletion && converted.repeatCount == 0, "from Core Animation")
    check(CAAnimation(scnAnimation: converted) is CABasicAnimation, "and back")
    check(SCNTransaction.animationDuration == 0, "no implicit animation")
    SCNTransaction.begin()
    SCNTransaction.animationDuration = 1
    check(SCNTransaction.animationDuration == 1, "in a transaction")
    SCNTransaction.commit()
}

func testPhysics() {
    /// How far a box that starts at 4 m/s slides, or how high a ball from 4 m bounces.
    func run(friction: (CGFloat, CGFloat) = (0.5, 0.5), restitution: (CGFloat, CGFloat) = (0, 0), isBall: Bool) -> CGFloat {
        let stage = Stage()
        let ground = stage.node(SCNBox(width: 100, height: 1, length: 100, chamferRadius: 0), at: SCNVector3Make(0, -0.5, 0))
        ground.physicsBody = .static()
        ground.physicsBody!.friction = friction.0
        ground.physicsBody!.restitution = restitution.0
        let body = isBall ? stage.node(SCNSphere(radius: 0.5), at: SCNVector3Make(0, 4.5, 0))
            : stage.node(SCNBox(width: 1, height: 0.4, length: 1, chamferRadius: 0), at: SCNVector3Make(0, 0.2, 0))
        body.physicsBody = .dynamic()
        body.physicsBody!.friction = friction.1
        body.physicsBody!.restitution = restitution.1
        body.physicsBody!.damping = 0
        if !isBall { body.physicsBody!.velocity = SCNVector3Make(4, 0, 0) }
        var top: CGFloat = 0, last: CGFloat = 5, isUp = false
        for i in 0..<300 {
            stage.update(at: Double(i) / 60)
            let y = body.presentation.position.y
            if i > 10, y > last + 1e-4 { isUp = true }
            if isUp { top = max(top, y - 0.5) }
            last = y
        }
        return isBall ? top : body.presentation.position.x
    }
    // The slide: two frictions multiply.
    check(near(run(isBall: false), 3.21, 0.2) && near(run(friction: (0.2, 0.5), isBall: false), 8.06, 0.3), "slide")
    // The bounce: two restitutions multiply.
    check(near(run(restitution: (0.5, 0.5), isBall: true), 0.26, 0.08) && near(run(restitution: (0.9, 0.9), isBall: true), 2.66, 0.3), "bounce")

    final class Watcher: NSObject, SCNPhysicsContactDelegate {
        var began = 0
        func physicsWorld(_ world: SCNPhysicsWorld, didBegin contact: SCNPhysicsContact) { began += 1 }
    }
    let stage = Stage(), watcher = Watcher()
    stage.scene.physicsWorld.contactDelegate = watcher
    let ground = SCNNode(geometry: SCNBox(width: 10, height: 1, length: 10, chamferRadius: 0)), ball = SCNNode(geometry: SCNSphere(radius: 0.5))
    ball.position = SCNVector3Make(0, 3, 0)
    ground.physicsBody = .static()
    ball.physicsBody = .dynamic()
    ball.physicsBody!.contactTestBitMask = ~0
    stage.scene.rootNode.addChildNode(ground)
    stage.scene.rootNode.addChildNode(ball)
    check(ground.physicsBody!.mass == 0 && ground.physicsBody!.categoryBitMask == 2 && ball.physicsBody!.mass == 1 && ball.physicsBody!.categoryBitMask == 1, "bodies")
    for i in 0..<240 { stage.update(at: Double(i) / 60) }
    check(watcher.began > 0 && near(ball.presentation.position.y, 1, 0.02) && ball.position.y == 3, "at rest on the ground")
    let hits = stage.scene.physicsWorld.rayTestWithSegment(from: SCNVector3Make(3, 5, 0), to: SCNVector3Make(3, -5, 0), options: nil)
    check(hits.count == 1 && hits[0].node === ground && near(hits[0].worldCoordinates, 3, 0.5, 0) && near(hits[0].worldNormal, 0, 1, 0), "ray")
    check(!stage.scene.physicsWorld.contactTestBetween(ball.physicsBody!, ground.physicsBody!, options: nil).isEmpty, "touching")
    let joint = SCNPhysicsHingeJoint(body: ball.physicsBody!, axis: SCNVector3Make(0, 0, 1), anchor: SCNVector3Zero)
    stage.scene.physicsWorld.addBehavior(joint)
    check(stage.scene.physicsWorld.allBehaviors.count == 1 && joint.bodyB == nil, "joint")
}

func testConstraints() {
    let stage = Stage(), target = stage.node(at: SCNVector3Make(10, 0, 0)), looker = stage.node(), follower = stage.node()
    looker.constraints = [SCNLookAtConstraint(target: target)]
    let replicator = SCNReplicatorConstraint(target: target)
    replicator.positionOffset = SCNVector3Make(0, 1, 0)
    follower.constraints = [replicator]
    stage.update(at: 0)
    stage.update(at: 0.1)
    check(near(looker.presentation.worldFront, 1, 0, 0) && near(looker.worldFront, 0, 0, -1), "look at")
    check(near(follower.presentation.worldPosition, 10, 1, 0), "replicate")
}

func testHits() {
    let stage = Stage(), root = stage.scene.rootNode
    let node = stage.node(SCNBox(width: 1, height: 1, length: 1, chamferRadius: 0), at: SCNVector3Make(3, 0, 0))
    _ = stage.node(SCNSphere(radius: 1), at: SCNVector3Make(3, 0, -5))
    stage.update(at: 0)
    func hits(_ options: [String: Any]? = nil, x: CGFloat = 3.1) -> [SCNHitTestResult] {
        root.hitTestWithSegment(from: SCNVector3Make(x, 0.2, 10), to: SCNVector3Make(x, 0.2, -10), options: options)
    }
    let first = hits()
    guard !first.isEmpty else { return check(false, "nothing hit") }
    check(first.count == 1 && near(first[0].localCoordinates, 0.1, 0.2, 0.5) && near(first[0].worldCoordinates, 3.1, 0.2, 0.5), "the closest")
    check(near(first[0].localNormal, 0, 0, 1) && first[0].geometryIndex == 0 && first[0].node === node, "what it is")
    check(near(first[0].textureCoordinates(withMappingChannel: 0).x, 0.6) && near(first[0].textureCoordinates(withMappingChannel: 0).y, 0.3), "in the texture")
    let mode = SCNHitTestOption.searchMode.rawValue
    // The mode "any" gives them all.
    check(hits([mode: 1]).count == 2 && hits([mode: 2]).count == 2, "all, and any")
    check(hits([mode: 1, SCNHitTestOption.backFaceCulling.rawValue: false]).count == 4 && hits(x: 8).isEmpty, "back faces and a miss")
}

func testRenderer() {
    final class Watcher: NSObject, SCNSceneRendererDelegate {
        var told: [String] = []
        func renderer(_ renderer: any SCNSceneRenderer, updateAtTime time: TimeInterval) { told.append("update") }
        func renderer(_ renderer: any SCNSceneRenderer, didApplyAnimationsAtTime time: TimeInterval) { told.append("animations") }
        func renderer(_ renderer: any SCNSceneRenderer, didSimulatePhysicsAtTime time: TimeInterval) { told.append("physics") }
        func renderer(_ renderer: any SCNSceneRenderer, didApplyConstraintsAtTime time: TimeInterval) { told.append("constraints") }
        func renderer(_ renderer: any SCNSceneRenderer, willRenderScene scene: SCNScene, atTime time: TimeInterval) { told.append("will") }
        func renderer(_ renderer: any SCNSceneRenderer, didRenderScene scene: SCNScene, atTime time: TimeInterval) { told.append("did") }
    }
    let stage = Stage(), watcher = Watcher()
    stage.renderer.delegate = watcher
    stage.update(at: 0)
    check(watcher.told == ["update", "animations", "physics", "constraints"], "an update")
    watcher.told = []
    let eye = stage.node(at: SCNVector3Make(0, 0, 10))
    eye.camera = SCNCamera()
    let square = stage.node(SCNPlane(width: 2, height: 2))
    square.geometry!.firstMaterial!.lightingModel = .constant
    square.geometry!.firstMaterial!.diffuse.contents = NSColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
    stage.scene.background.contents = NSColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)
    check(stage.renderer.pointOfView == nil, "no point of view yet")
    let image = stage.renderer.snapshot(atTime: 1, with: CGSize(width: 200, height: 100), antialiasingMode: .none)
    check(watcher.told == ["update", "animations", "physics", "constraints", "will", "did"], "a frame")
    check(stage.renderer.pointOfView === eye && image.size == CGSize(width: 200, height: 100), "the first camera, a picture")
    check(near(stage.renderer.projectPoint(SCNVector3Make(1, 1, 0)), 108.66, 58.66, 0.909, 0.1), "projected")
    let place = stage.renderer.unprojectPoint(stage.renderer.projectPoint(SCNVector3Make(0.5, -1, 2)))
    check(near(place, 0.5, -1, 2), "and back")
    check((stage.renderer.hitTest(CGPoint(x: 100, y: 50), options: nil) as NSArray).firstObject.map { ($0 as AnyObject).value(forKey: "node") as AnyObject === square } == true, "what is in the middle")
    check(stage.renderer.isNode(square, insideFrustumOf: eye), "in view")
    // A machine may have nothing to draw with.
    if let picture = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
        let bitmap = NSBitmapImageRep(cgImage: picture)
        let middle = bitmap.colorAt(x: 100, y: 50)!, corner = bitmap.colorAt(x: 2, y: 2)!
        if corner.blueComponent > 0.9 { check(middle.redComponent > 0.8 && middle.blueComponent < 0.2, "a red square") }
    }
}

func testScenes() {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("SceneKitTests-\(UUID().uuidString)")
    try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let scene = SCNScene(), node = SCNNode(geometry: SCNSphere(radius: 2))
    node.name = "ball"
    node.position = SCNVector3Make(1, 2, 3)
    node.geometry!.firstMaterial!.shininess = 0.5
    scene.rootNode.addChildNode(node)
    let file = folder.appendingPathComponent("a.scn")
    check(scene.write(to: file, options: nil, delegate: nil, progressHandler: nil), "written")
    let read = try! SCNScene(url: file, options: nil), ball = read.rootNode.childNode(withName: "ball", recursively: true)!
    check((ball.geometry as? SCNSphere)?.radius == 2 && near(ball.position, 1, 2, 3) && ball.geometry!.firstMaterial!.shininess == 0.5, "read")
    let object = folder.appendingPathComponent("b.obj")
    try! Data("o tri\nv 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n".utf8).write(to: object)
    let loaded = try! SCNScene(url: object, options: nil)
    var found: SCNGeometry?
    loaded.rootNode.enumerateHierarchy { node, _ in found = found ?? node.geometry }
    check(found.map { ($0.value(forKeyPath: "geometryElements.@sum.primitiveCount") as! NSNumber).intValue } == 1, "an object file")
    let reference = SCNReferenceNode(url: object)!
    check(!reference.isLoaded && reference.childNodes.isEmpty, "a reference waits")
    reference.load()
    check(reference.isLoaded && !reference.childNodes.isEmpty, "a reference's nodes")
    do {
        _ = try SCNScene(url: folder.appendingPathComponent("none.scn"), options: nil)
        check(false, "a missing file")
    } catch {}
    let asset = MDLAsset(scnScene: scene)
    check(asset.count > 0 && !SCNScene(mdlAsset: asset).rootNode.childNodes.isEmpty, "through Model I/O")
}

func testValues() {
    let light = SCNLight(), material = SCNMaterial()
    check(light.type == .omni && light.intensity == 1000 && light.temperature == 6500, "light")
    light.setAttribute(7, forKey: "kSCNLightAttenuationEnd")
    check(material.lightingModel == .blinn && material.transparency == 1 && material.diffuse.intensity == 1 && !material.isDoubleSided, "material")
    check((material.diffuse.contents as? NSColor)?.usingColorSpace(.sRGB)?.redComponent == 1, "white")
    let system = SCNParticleSystem()
    system.birthRate = 10
    system.particleLifeSpan = 1
    let copy = system.copy() as! SCNParticleSystem
    check(copy.birthRate == 10 && copy.particleLifeSpan == 1, "particles")
    let morpher = SCNMorpher()
    morpher.targets = [SCNSphere(radius: 1)]
    morpher.setWeight(0.5, forTargetAt: 0)
    check(morpher.weight(forTargetAt: 0) == 0.5, "morpher")
    let view = SCNView(frame: NSRect(x: 0, y: 0, width: 100, height: 50), options: nil)
    check(view.scene == nil && !view.allowsCameraControl && !view.isPlaying, "view")
    view.scene = SCNScene()
    check(view.scene != nil, "a view's scene")
}

func testJavaScript() {
    let context = JSContext()!
    SCNExportJavaScriptModule(context)
    func run(_ script: String) -> String? { context.evaluateScript(script)?.toString() }
    check(run("var n = SCNNode.node(); n.name = 'a'; n.position = {x: 4, y: 5, z: 6}; n.position.y") == "5", "a node")
    check(run("String(n)") == "[object SCNNode]" && run("SCNBox.boxWithWidthHeightLengthChamferRadius(1, 2, 3, 0).height") == "2", "names")
}

testVectors()
testNodes()
testGeometry()
testText()
testCamera()
testActions()
testAnimations()
testPhysics()
testConstraints()
testHits()
testRenderer()
testScenes()
testValues()
testJavaScript()
print("SceneKit tests passed")
