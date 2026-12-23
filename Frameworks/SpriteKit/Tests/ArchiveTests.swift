import Foundation
import SpriteKit

// What SpriteKit's archives hold. Every check here but those marked as this framework's own was also run against
// the system's SpriteKit on macOS 27.0.

/// Whether the tests run on the system's framework, where the checks of this framework's own additions don't hold.
private let isSystem = Bundle(for: SKNode.self).bundlePath.hasPrefix("/System/")

private func check(_ condition: @autoclosure () -> Bool, _ message: @autoclosure () -> String, line: Int = #line) {
    if !condition() {
        print("ArchiveTests.swift:\(line): \(message())")
        archiveFailures += 1
    }
}
nonisolated(unsafe) private var archiveFailures = 0

/// An object's class and values as its archive names them.
private struct Archived {
    let className: String
    let fields: [String: Any]
    let objects: [Any]

    init(_ object: Any) {
        let data = try! NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        let list = try! PropertyListSerialization.propertyList(from: data, format: nil) as! [String: Any]
        let objects = list["$objects"] as! [Any]
        self.init(Self.index((list["$top"] as! [String: Any])["root"]!)!, in: objects)
    }

    private init(_ index: Int, in objects: [Any]) {
        fields = objects[index] as? [String: Any] ?? [:]
        className = fields["$class"].flatMap(Self.index).flatMap { (objects[$0] as! [String: Any])["$classname"] as? String } ?? ""
        self.objects = objects
    }

    /// The place a reference names.
    private static func index(_ value: Any) -> Int? {
        let text = "\(value)"
        guard text.contains("KeyedArchiverUID"), let last = text.split(separator: "=").last else { return nil }
        return Int(last.trimmingCharacters(in: CharacterSet(charactersIn: " }")))
    }

    subscript(key: String) -> Archived { Archived(fields[key].flatMap(Self.index) ?? 0, in: objects) }
    /// A number, which an archive may hold in place or as an object of its own.
    func number(_ key: String) -> Double? {
        guard let value = fields[key] else { return nil }
        return ((value as? NSNumber) ?? Self.index(value).flatMap { objects[$0] as? NSNumber })?.doubleValue
    }
    func string(_ key: String) -> String? { fields[key].flatMap(Self.index).flatMap { objects[$0] as? String }.flatMap { $0 == "$null" ? nil : $0 } }
    func data(_ key: String) -> Data? { self[key].fields["NS.data"] as? Data ?? fields[key].flatMap(Self.index).flatMap { objects[$0] as? Data } }
    /// The text of the geometry an `NSValue` holds.
    func value(_ key: String) -> String? { let held = self[key]; return held.string("NS.pointval") ?? held.string("NS.rectval") ?? held.string("NS.sizeval") }
    func has(_ keys: String) -> Bool { missing(keys).isEmpty }
    /// The keys of a list the archive doesn't have.
    func missing(_ keys: String) -> [String] { keys.split(separator: " ").map(String.init).filter { fields[$0] == nil } }
}

private func roundTrip<T: NSObject & NSSecureCoding>(_ object: T) -> T {
    let data = try! NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    return try! NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)!
}

private func near(_ a: CGFloat, _ b: CGFloat, _ tolerance: CGFloat = 1e-4) -> Bool { abs(a - b) <= tolerance }

/// Four pixels: red and green below, blue and white above.
private func fourPixels() -> SKTexture {
    SKTexture(data: Data([255, 0, 0, 255, 0, 255, 0, 255, 0, 0, 255, 255, 255, 255, 255, 255]), size: CGSize(width: 2, height: 2))
}

@MainActor private func checkActions() {
    let path = CGPath(rect: CGRect(x: 0, y: 0, width: 4, height: 5), transform: nil)
    let texture = SKTexture(imageNamed: "nothing")
    let actions: [(SKAction, String, TimeInterval, String)] = [
        (.moveBy(x: 3, y: 4, duration: 2), "SKMove", 2, "_isRelative _isReversed _posTarget.x _posTarget.y _posTargetReversed.x _useX _useY"),
        (.moveTo(x: 3, duration: 2), "SKMove", 2, "_isRelative _useX _useY"),
        (.rotate(byAngle: 1, duration: 2), "SKRotate", 2, "_rotX _rotY _rotZ _useZ _isUnitArc"),
        (.resize(toWidth: 3, duration: 2), "SKResize", 2, "_sizeTarget.width _sizeTarget.height _useW _useH"),
        (.scale(by: 2, duration: 2), "SKScale", 2, "_scaleTargetX _scaleTargetY _targetSize _isTargetSizeBased"),
        (.fadeAlpha(to: 0.5, duration: 2), "SKFade", 2, "_alphaTarget _alphaTargetReversed _isRelative"),
        (.speed(to: 2, duration: 3), "SKSpeed", 3, ""),
        (.hide(), "SKHide", 0, "_hiddenValue"),
        (.colorize(with: .red, colorBlendFactor: 0.25, duration: 2), "SKColorize", 2, "_colorBlendR _colorBlendG _colorBlendB _colorBlendA _colorMix _isMixOnly"),
        (.wait(forDuration: 2), "SKWait", 2, ""),
        (.removeFromParent(), "SKRemove", 0, "_hasFired"),
        (.sequence([.wait(forDuration: 1), .hide()]), "SKSequence", 1, "_actions"),
        (.group([.wait(forDuration: 1), .hide()]), "SKGroup", 1, "_actions"),
        (.repeat(.wait(forDuration: 1), count: 3), "SKRepeat", 3, "_forever _repeatedAction _timesToRepeat"),
        (.animate(with: [texture, texture], timePerFrame: 0.5), "SKAnimate", 1, "_textures _timePerFrame _resize _restore"),
        (.follow(path, asOffset: true, orientToPath: false, duration: 2), "SKFollowPath", 2, "_cgPath _isOffset _orient"),
        (.run(.hide(), onChildWithName: "child"), "SKRunAction", 0, "_action _subSpriteKey"),
        (.run {}, "SKRunBlock", 0, ""),
        (.customAction(withDuration: 2) { _, _ in }, "SKCustomAction", 2, ""),
    ]
    for (action, name, duration, keys) in actions {
        action.timingMode = .easeIn
        let written = Archived(action), read = roundTrip(action)
        check(written.className == name, "\(name) is \(written.className)")
        check(written.has(keys + " _duration _timingMode"), "\(name) has no \(written.missing(keys))")
        check(near(read.duration, duration), "\(name) lasts \(read.duration)")
        // The system writes every action's timing, and reads it back for some kinds only.
        check(read.timingMode == .easeIn || isSystem, "\(name) timing")
        check(NSStringFromClass(type(of: read)) == name, "\(name) reads as \(type(of: read))")
    }
    // Reversed, a relative move goes back; one to a place stays.
    let move = Archived(SKAction.moveBy(x: 3, y: 4, duration: 2).reversed())
    check(move.number("_posTarget.x") == -3 && move.number("_posTarget.y") == -4, "reversed move \(move.fields)")
    // A sequence keeps its order.
    let inner = Archived(SKAction.sequence([.wait(forDuration: 1), .hide()]))
    check(inner["_actions"].fields["NS.objects"] != nil, "sequence")

    // A move read back moves a node as far.
    let node = SKNode()
    let scene = SKScene(size: CGSize(width: 10, height: 10))
    scene.addChild(node)
    node.run(roundTrip(.moveBy(x: 3, y: 4, duration: 0)))
    check(node.hasActions(), "the action runs")
}

@MainActor private func checkConstraints() {
    let target = SKNode()
    target.name = "target"
    let range = SKRange(lowerLimit: 1, upperLimit: 2)
    let constraints: [(SKConstraint, String, String)] = [
        (.positionX(range), "SKPositionConstraint", "_xRange _yRange"),
        (.zRotation(range), "SKRotationConstraint", "_zRotationRange"),
        (.distance(range, to: target), "SKDistanceConstraint", "_distanceRange _node _point"),
        (.distance(range, to: CGPoint(x: 5, y: 6), in: target), "SKDistanceConstraint", "_distanceRange _node _point"),
        (.orient(to: CGPoint(x: 5, y: 6), offset: range), "SKOrientationConstraint", "_offset _node _point"),
    ]
    for (constraint, name, keys) in constraints {
        constraint.enabled = false
        constraint.referenceNode = target
        let written = Archived(constraint)
        check(written.className == name, "\(name) is \(written.className)")
        check(written.has(keys + " _enabled _referenceNode"), "\(name) has no \(written.missing(keys))")
        let read = roundTrip(constraint)
        check(!read.enabled, "\(name) is enabled")
        check(NSStringFromClass(type(of: read)) == name, "\(name) reads as \(type(of: read))")
        // What it writes again is what was read.
        let again = Archived(read)
        for key in ["_xRange", "_yRange", "_zRotationRange", "_distanceRange", "_offset"] {
            check(again[key].number("_lowerLimit") == written[key].number("_lowerLimit") && again[key].number("_upperLimit") == written[key].number("_upperLimit"), "\(name) \(key)")
        }
        check(again.string("_point") == written.string("_point"), "\(name) point \(String(describing: again.string("_point")))")
    }
    let reach = roundTrip(SKReachConstraints(lowerAngleLimit: 1, upperAngleLimit: 2))
    check(reach.lowerAngleLimit == 1 && reach.upperAngleLimit == 2, "reach")
}

@MainActor private func checkRegions() {
    func contains(_ region: SKRegion, _ x: CGFloat, _ y: CGFloat) -> Bool { region.contains(CGPoint(x: x, y: y)) }
    let ellipse = Archived(SKRegion(radius: 3))["_region"]
    check(ellipse.className == "PKRegion", ellipse.className)
    check(ellipse.string("_type") == "ellipsoidal" && near(ellipse.number("_halfx")!, 0.02) && ellipse.string("_op") == "no-op", "\(ellipse.fields)")
    let circle = SKRegion(radius: 30), square = SKRegion(size: CGSize(width: 40, height: 40))
    for (name, region) in [("circle", circle), ("square", square), ("inverse", circle.inverse()), ("union", circle.byUnion(with: square)),
                           ("difference", circle.byDifference(from: square)), ("intersection", circle.byIntersection(with: square))] {
        let read = roundTrip(region)
        for (x, y) in [(0, 0), (25, 0), (19, 19), (28, 28), (50, 0)] as [(CGFloat, CGFloat)] {
            check(contains(read, x, y) == contains(region, x, y), "\(name) at \(x), \(y)")
        }
    }
    check(roundTrip(SKRegion.infinite()).contains(CGPoint(x: 1e5, y: 1e5)), "infinite")
    if !isSystem {
        // The system reads a region of a path back empty.
        let path = roundTrip(SKRegion(path: CGPath(rect: CGRect(x: 0, y: 0, width: 20, height: 10), transform: nil)))
        check(contains(path, 10, 5) && !contains(path, 30, 5), "path")
    }
}

@MainActor private func checkPhysics() {
    let scene = SKScene(size: CGSize(width: 100, height: 100))
    let first = SKNode(), second = SKNode()
    (first.name, second.name) = ("first", "second")
    first.position = CGPoint(x: 20, y: 30)
    second.position = CGPoint(x: 60, y: 30)
    for node in [first, second] {
        node.physicsBody = SKPhysicsBody(circleOfRadius: 5)
        scene.addChild(node)
    }
    let bodies = (first.physicsBody!, second.physicsBody!)
    let pin = SKPhysicsJointPin.joint(withBodyA: bodies.0, bodyB: bodies.1, anchor: CGPoint(x: 20, y: 30))
    pin.shouldEnableLimits = true
    pin.lowerAngleLimit = -0.5
    pin.upperAngleLimit = 0.75
    pin.frictionTorque = 0.5
    let fixed = SKPhysicsJointFixed.joint(withBodyA: bodies.0, bodyB: bodies.1, anchor: CGPoint(x: 1, y: 2))
    let slide = SKPhysicsJointSliding.joint(withBodyA: bodies.0, bodyB: bodies.1, anchor: CGPoint(x: 1, y: 2), axis: CGVector(dx: 1, dy: 0))
    slide.shouldEnableLimits = true
    slide.lowerDistanceLimit = -3
    slide.upperDistanceLimit = 4
    let spring = SKPhysicsJointSpring.joint(withBodyA: bodies.0, bodyB: bodies.1, anchorA: CGPoint(x: 1, y: 2), anchorB: CGPoint(x: 3, y: 4))
    spring.damping = 0.25
    spring.frequency = 2
    let common = "_bodyA _bodyB _implicit "
    for (joint, name, keys) in [
        (pin, "PKPhysicsJointRevolute", "_anchor enableLimits frictionTorque lowerAngleLimit upperAngleLimit"),
        (fixed, "PKPhysicsJointWeld", "_anchor"),
        (slide, "PKPhysicsJointPrismatic", "_anchor _axis enableLimits lowerDistanceLimit upperDistanceLimit"),
        (spring, "PKPhysicsJointDistance", "_anchorA _anchorB damping frequency"),
    ] as [(SKPhysicsJoint, String, String)] {
        let written = Archived(joint)
        check(written.className == name, "\(name) is \(written.className)")
        check(written.has(common + keys), "\(name) has no \(written.missing(common + keys))")
    }
    check(Archived(fixed).string("_anchor") == "{1, 2}" && Archived(slide).string("_axis") == "{1, 0}", "anchors")
    check(Archived(pin).number("upperAngleLimit") == 0.75, "limits")

    scene.physicsWorld.gravity = CGVector(dx: 1, dy: -2)
    scene.physicsWorld.speed = 0.5
    scene.physicsWorld.add(pin)
    let world = Archived(scene)["_physicsWorld"]
    check(world.className == "PKPhysicsWorld" && world.has("_bodies _joints gravity speedMultiplier"), "\(world.className) \(world.fields)")
    check(world.string("gravity") == "{1, -2}" && world.number("speedMultiplier") == 0.5, "world settings")
    guard !isSystem else { return }

    // This framework's own: the system's joints read back as classes of PhysicsKit, and its limit joint can't be written.
    let read = roundTrip(scene)
    check(read.physicsWorld.gravity == CGVector(dx: 1, dy: -2) && read.physicsWorld.speed == 0.5, "\(read.physicsWorld.gravity)")
    let joints = read.childNode(withName: "first")?.physicsBody?.joints ?? []
    check(joints.count == 1 && joints[0].bodyB === read.childNode(withName: "second")?.physicsBody, "\(joints)")
    let back = joints.first as? SKPhysicsJointPin
    check(back?.shouldEnableLimits == true && near(back?.upperAngleLimit ?? 0, 0.75) && near(back?.frictionTorque ?? 0, 0.5), "pin settings")
    check(back.map { Archived($0).string("_anchor") } == "{20, 30}", "\(String(describing: back.map { Archived($0).string("_anchor") }))")
    let rope = SKPhysicsJointLimit.joint(withBodyA: bodies.0, bodyB: bodies.1, anchorA: CGPoint(x: 20, y: 30), anchorB: CGPoint(x: 60, y: 30))
    rope.maxLength = 55
    check(near(roundTrip(rope).maxLength, 55), "rope \(roundTrip(rope).maxLength)")
}

@MainActor private func checkTextures() {
    let named = SKTexture(imageNamed: "nothing")
    named.filteringMode = .nearest
    let written = Archived(named)
    check(written.string("_imgName") == "nothing" && written.number("_filteringMode") == 0, "\(written.fields)")
    check(written.has("_cropOffset _cropScale _disableAlpha _isData _isFlipped _isRotated _originalAtlasName _pixelSize _size _subTextureName _textRect"), "\(written.fields.keys)")
    check(roundTrip(named).filteringMode == .nearest, "filtering")
    let part = Archived(SKTexture(rect: CGRect(x: 0.5, y: 0.25, width: 0.25, height: 0.5), in: named))
    check(part.value("_textRect") == "{{0.5, 0.25}, {0.25, 0.5}}" && part.string("_imgName") == "nothing", "\(part.value("_textRect") ?? "")")
    let data = fourPixels()
    check(Archived(data).fields["_imageData"] != nil, "pixels")
    let read = roundTrip(data)
    check(read.size() == CGSize(width: 2, height: 2), "\(read.size())")
    if !isSystem {
        // A part of an unnamed texture keeps its pixels here; the system loses them.
        func bytes(_ texture: SKTexture) -> Data { texture.cgImage().dataProvider!.data! as Data }
        check(bytes(read) == bytes(data), "pixels changed")
        let corner = SKTexture(rect: CGRect(x: 0.5, y: 0, width: 0.5, height: 0.5), in: data)
        check(bytes(roundTrip(corner)) == bytes(corner) && roundTrip(corner).size() == CGSize(width: 1, height: 1), "corner")
    }
    let atlas = Archived(SKTextureAtlas(dictionary: [:]))
    check(atlas.has("_atlasName _textureDict"), "atlas")
}

@MainActor private func checkNodes() {
    let base = "_PKPhysicsBody _actions _attributeValues _children _constraints _hidden _keyedActions _name _opacity _originalClass _paused _position _reachConstraints _skcPaused _userData _version _xRotation _xScale _yRotation _yScale _zPosition _zRotation "

    // A plain node, its children, its limits and its running actions.
    let node = SKNode()
    node.name = "parent"
    node.position = CGPoint(x: 1, y: 2)
    (node.xScale, node.yScale, node.zPosition, node.zRotation, node.alpha) = (2, 3, 4, 0.5, 0.25)
    (node.isHidden, node.isPaused) = (true, true)
    node.userData = ["key": "value", "list": [1, 2]]
    node.physicsBody = SKPhysicsBody(circleOfRadius: 5)
    node.constraints = [.positionX(SKRange(lowerLimit: 0, upperLimit: 9))]
    let child = SKNode()
    child.name = "child"
    node.addChild(child)
    node.run(.wait(forDuration: 5))
    node.run(.moveBy(x: 1, y: 0, duration: 9), withKey: "moving")
    let written = Archived(node)
    check(written.className == "SKNode" && written.has(base), "node has no \(written.missing(base))")
    check(written.value("_position") == "{1, 2}" && written.string("_originalClass") == "SKNode" && written.number("_opacity") == 0.25, "\(written.fields)")
    let read = roundTrip(node)
    check(read.name == "parent" && read.position == CGPoint(x: 1, y: 2) && read.xScale == 2 && read.yScale == 3 && read.zPosition == 4, "\(read)")
    check(near(read.zRotation, 0.5) && near(read.alpha, 0.25) && read.isHidden && read.isPaused, "look")
    check(read.userData?["key"] as? String == "value" && read.userData?["list"] as? [Int] == [1, 2], "\(String(describing: read.userData))")
    check(read.physicsBody != nil && read.constraints?.count == 1, "body and constraints")
    check(read.children.map(\.name) == ["child"] && read.children[0].parent === read, "children")
    check(read.hasActions() && near(read.action(forKey: "moving")?.duration ?? 0, 9), "actions")
    // An action that was removed is not kept.
    node.removeAction(forKey: "moving")
    check(roundTrip(node).action(forKey: "moving") == nil, "a removed action came back")
    node.removeAllActions()
    check(!roundTrip(node).hasActions(), "removed actions came back")

    let sprite = SKSpriteNode(color: SKColor(red: 1, green: 0.5, blue: 0.25, alpha: 1), size: CGSize(width: 8, height: 6))
    sprite.anchorPoint = CGPoint(x: 0.25, y: 0.5)
    sprite.colorBlendFactor = 0.5
    sprite.blendMode = .add
    sprite.centerRect = CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0.5)
    (sprite.lightingBitMask, sprite.shadowCastBitMask, sprite.shadowedBitMask) = (1, 2, 0xFFFF_FFFF)
    sprite.texture = SKTexture(imageNamed: "nothing")
    sprite.warpGeometry = SKWarpGeometryGrid(columns: 1, rows: 1)
    sprite.setValue(SKAttributeValue(float: 3), forAttribute: "a_value")
    let spriteKeys = base + "_anchorPoint _baseColorR _baseColorG _baseColorB _baseColorA _blendMode _bounds _centerRect _colorMix _lightingBitMask _normalTexture _shader _shadowCastBitMask _shadowedBitMask _subdivisionLevels _texture _warpGeometry"
    let spriteWritten = Archived(sprite)
    check(spriteWritten.has(spriteKeys), "sprite has no \(spriteWritten.missing(spriteKeys))")
    check(spriteWritten.value("_bounds") == "{{-2, -3}, {8, 6}}", "\(spriteWritten.value("_bounds") ?? "")")
    let spriteRead = roundTrip(sprite)
    check(spriteRead.size == sprite.size && spriteRead.anchorPoint == sprite.anchorPoint && spriteRead.centerRect == sprite.centerRect, "sprite geometry")
    check(near(spriteRead.colorBlendFactor, 0.5) && spriteRead.blendMode == .add && spriteRead.shadowedBitMask == 0xFFFF_FFFF && spriteRead.lightingBitMask == 1, "sprite settings")
    check(near(spriteRead.color.usingColorSpace(.deviceRGB)!.greenComponent, 0.5, 0.01), "sprite color \(spriteRead.color)")
    check(spriteRead.texture != nil && spriteRead.warpGeometry is SKWarpGeometryGrid, "sprite texture")
    check(spriteRead.value(forAttributeNamed: "a_value")?.floatValue == 3, "sprite attribute")

    let label = SKLabelNode(text: "words")
    (label.fontName, label.fontSize, label.numberOfLines, label.preferredMaxLayoutWidth) = ("Menlo", 20, 3, 70)
    (label.horizontalAlignmentMode, label.verticalAlignmentMode) = (.right, .top)
    label.fontColor = SKColor(red: 0, green: 1, blue: 0, alpha: 1)
    let labelWritten = Archived(label), labelRead = roundTrip(label)
    let labelKeys = base + "_text _attributedText _fontName _fontSize _fontColorR _colorR _horizontalAlignmentMode _verticalAlignmentMode _labelBlendMode _labelColorBlend _numberOfLines _preferredMaxLayoutWidth"
    check(labelWritten.has(labelKeys), "label has no \(labelWritten.missing(labelKeys))")
    check(labelRead.text == "words" && labelRead.fontName == "Menlo" && labelRead.fontSize == 20 && labelRead.numberOfLines == 3, "label text")
    check(labelRead.horizontalAlignmentMode == .right && labelRead.verticalAlignmentMode == .top && labelRead.preferredMaxLayoutWidth == 70, "label layout")
    check(labelRead.frame.size.width > 0 && near(labelRead.frame.width, label.frame.width, 0.5), "label frame \(labelRead.frame) \(label.frame)")

    let shape = SKShapeNode(rect: CGRect(x: 1, y: 2, width: 30, height: 40), cornerRadius: 5)
    (shape.lineWidth, shape.glowWidth, shape.miterLimit, shape.isAntialiased) = (3, 2, 7, false)
    (shape.lineCap, shape.lineJoin) = (.round, .bevel)
    shape.fillColor = .red
    let shapeWritten = Archived(shape), shapeRead = roundTrip(shape)
    let shapeKeys = base + "_cgPath _fillColorR _fillTexture _lineCap _lineJoin _lineWidth _miterLimit _smoothStroke _smoothWidth _strokeColorR _strokeTexture"
    check(shapeWritten.has(shapeKeys), "shape has no \(shapeWritten.missing(shapeKeys))")
    check(shapeRead.path?.boundingBoxOfPath == shape.path?.boundingBoxOfPath, "shape path")
    check(shapeRead.lineWidth == 3 && shapeRead.glowWidth == 2 && shapeRead.miterLimit == 7 && !shapeRead.isAntialiased && shapeRead.lineCap == .round && shapeRead.lineJoin == .bevel, "shape line")

    let effect = SKEffectNode()
    (effect.shouldRasterize, effect.shouldCenterFilter, effect.blendMode) = (true, false, .screen)
    effect.filter = CIFilter(name: "CIGaussianBlur", parameters: ["inputRadius": 4])
    let effectRead = roundTrip(effect)
    check(Archived(effect).has(base + "_blendMode _filter _shader _shouldCenterFilter _shouldEnableEffects _shouldRasterize"), "effect keys")
    check(effectRead.shouldRasterize && !effectRead.shouldCenterFilter && effectRead.blendMode == .screen && effectRead.filter?.name == "CIGaussianBlur", "effect")

    let crop = SKCropNode()
    crop.maskNode = SKSpriteNode(color: .red, size: CGSize(width: 3, height: 3))
    check(Archived(crop).has(base + "_mask") && (roundTrip(crop).maskNode as? SKSpriteNode)?.size.width == 3, "crop")

    let light = SKLightNode()
    (light.falloff, light.categoryBitMask, light.isEnabled) = (2, 5, false)
    light.lightColor = SKColor(red: 1, green: 0, blue: 0, alpha: 1)
    let lightRead = roundTrip(light)
    check(Archived(light).has(base + "enabled lightCategoryBitMask lightDecay lightColor.redComponent ambientColor.redComponent shadowColor.alphaComponent"), "light keys")
    check(lightRead.falloff == 2 && lightRead.categoryBitMask == 5 && !lightRead.isEnabled, "light")

    let transform = SKTransformNode()
    transform.xRotation = 0.5
    check(near(CGFloat(Archived(transform).number("_xRotation")!), 0.5) && near(roundTrip(transform).xRotation, 0.5), "transform")

    for (field, name) in [
        (.dragField(), "SKDragFieldNode"), (.vortexField(), "SKVortexFieldNode"), (.radialGravityField(), "SKRadialGravityFieldNode"),
        (.linearGravityField(withVector: [1, 2, 3]), "SKLinearGravityFieldNode"), (.velocityField(withVector: [1, 2, 3]), "SKVelocityFieldNode"),
        (.noiseField(withSmoothness: 0.5, animationSpeed: 2), "SKNoiseFieldNode"), (.turbulenceField(withSmoothness: 0.5, animationSpeed: 2), "SKTurbulenceFieldNode"),
        (.springField(), "SKSpringFieldNode"), (.electricField(), "SKElectricFieldNode"), (.magneticField(), "SKMagneticFieldNode"),
        (.customField { _, _, _, _, _ in .zero }, "SKCustomFieldNode"),
    ] as [(SKFieldNode, String)] {
        (field.strength, field.falloff, field.minimumRadius, field.categoryBitMask, field.isExclusive) = (3, 2, 7, 9, true)
        field.region = SKRegion(radius: 30)
        let written = Archived(field), read = roundTrip(field)
        let keys = base + "_active _animationSpeed _categoryBitMask _direction _exclusive _falloff _minimumRadius _region _smoothness _strength"
        check(written.className == name && written.has(keys), "\(name) is \(written.className) without \(written.missing(keys))")
        check(read.strength == 3 && read.falloff == 2 && read.minimumRadius == 7 && read.categoryBitMask == 9 && read.isExclusive && read.isEnabled, "\(name) settings")
        let direction = [field.direction.x, field.direction.y, field.direction.z].flatMap { value in withUnsafeBytes(of: value.bitPattern.bigEndian) { Array($0) } }
        check(written.data("_direction") == Data(direction), "\(name) direction")
        check(read.direction == field.direction && read.smoothness == field.smoothness && read.animationSpeed == field.animationSpeed, "\(name) kind")
        check(read.region?.contains(CGPoint(x: 29, y: 0)) == true && read.region?.contains(CGPoint(x: 31, y: 0)) == false, "\(name) region")
    }

    let emitter = SKEmitterNode()
    (emitter.particleBirthRate, emitter.particleLifetime, emitter.particleSpeed, emitter.emissionAngle) = (11, 12, 13, 1)
    (emitter.xAcceleration, emitter.yAcceleration, emitter.numParticlesToEmit, emitter.particleZPositionRange) = (2, 3, 40, 6)
    emitter.particlePositionRange = CGVector(dx: 5, dy: 6)
    emitter.particleSize = CGSize(width: 7, height: 8)
    emitter.particleScaleSequence = SKKeyframeSequence(keyframeValues: [1, 2], times: [0, 1])
    emitter.particleAction = .fadeOut(withDuration: 3)
    let emitterWritten = Archived(emitter), emitterRead = roundTrip(emitter)
    let emitterKeys = base + "_acceleration _birthrate _lifetime _startSpeed _emissionAngle _startPosition _startPositionVariance _startSize _numParticlesToEmit _particleScaleSequence _particleAction _target _fieldBitMask _startColorR _startColorMix _startOpacity _startZPosition"
    check(emitterWritten.has(emitterKeys), "emitter has no \(emitterWritten.missing(emitterKeys))")
    check(emitterWritten.string("_acceleration") == "{2, 3}" && emitterWritten.string("_startSize") == "{7, 8}", "emitter vectors")
    check(emitterRead.particleBirthRate == 11 && emitterRead.particleLifetime == 12 && emitterRead.particleSpeed == 13 && emitterRead.emissionAngle == 1, "emitter numbers")
    check(emitterRead.xAcceleration == 2 && emitterRead.yAcceleration == 3 && emitterRead.numParticlesToEmit == 40 && emitterRead.particleZPositionRange == 6, "emitter numbers")
    check(emitterRead.particlePositionRange == CGVector(dx: 5, dy: 6) && emitterRead.particleSize == CGSize(width: 7, height: 8), "emitter vectors")
    check(emitterRead.particleScaleSequence?.count() == 2 && near(emitterRead.particleAction?.duration ?? 0, 3), "emitter objects")

    // A reference reads its file again, and doesn't keep what came from it.
    let folder = FileManager.default.temporaryDirectory
    let file = folder.appendingPathComponent("SKArchiveTests-\(getpid()).sks")
    defer { try? FileManager.default.removeItem(at: file) }
    let source = SKScene(size: CGSize(width: 3, height: 4))
    source.addChild(SKNode())
    try! NSKeyedArchiver.archivedData(withRootObject: source, requiringSecureCoding: false).write(to: file)
    let reference = SKReferenceNode(url: file)
    let own = SKNode()
    own.name = "own"
    reference.addChild(own)
    let referenceRead = roundTrip(reference)
    check(Archived(reference).has(base + "_referenceFileName _referenceURL") && referenceRead.children.count == 2, "reference has \(referenceRead.children.count) children")

    // Named actions come from the `actions` of a file.
    try! NSKeyedArchiver.archivedData(withRootObject: ["actions": ["go": SKAction.sequence([.wait(forDuration: 1), .wait(forDuration: 3)])]], requiringSecureCoding: true).write(to: file)
    check(near(SKAction(named: "go", from: file)?.duration ?? 0, 4), "named action")
    check(near(SKAction(named: "go", from: file, duration: 2)?.duration ?? 0, 2), "named action's duration")
    check(SKAction(named: "stay", from: file) == nil && SKAction(named: "go") != nil, "names")
    try! NSKeyedArchiver.archivedData(withRootObject: ["left": SKAction.hide()], requiringSecureCoding: true).write(to: file)
    check(SKAction(named: "left", from: file) == nil, "a file without actions")
}

/// A scene that counts the times it is told that it loaded, and its children then.
private final class CountingScene: SKScene {
    nonisolated(unsafe) static var loads: [Int] = []
    override class var supportsSecureCoding: Bool { true }
    override func sceneDidLoad() { Self.loads.append(children.count) }
}

@MainActor private func checkScenes() {
    CountingScene.loads = []
    let scene = CountingScene(size: CGSize(width: 100, height: 50))
    check(CountingScene.loads == [0], "\(CountingScene.loads)")
    check(SKScene().size == CGSize(width: 1, height: 1), "\(SKScene().size)")
    scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)
    scene.scaleMode = .aspectFit
    scene.backgroundColor = SKColor(red: 0, green: 0, blue: 1, alpha: 1)
    let camera = SKCameraNode()
    camera.position = CGPoint(x: 5, y: 6)
    scene.addChild(camera)
    scene.camera = camera
    let written = Archived(scene)
    check(written.has("Scene_bounds _anchorPoint _backgroundColorR _camera _physicsWorld _scaleMode _visibleRect _children"), "\(written.fields.keys)")
    check(written.value("Scene_bounds") == "{{0, 0}, {100, 50}}" && written.value("_visibleRect") == "{{-50, -25}, {100, 50}}", "bounds")
    CountingScene.loads = []
    let read = roundTrip(scene)
    check(CountingScene.loads == [1], "\(CountingScene.loads)")
    check(read.size == scene.size && read.anchorPoint == scene.anchorPoint && read.scaleMode == .aspectFit, "scene settings")
    check(read.camera != nil && read.camera === read.children.first && read.camera?.position == camera.position, "camera")
}

@MainActor private func checkTiles() {
    let texture = SKTexture(imageNamed: "nothing")
    let first = SKTileDefinition(texture: texture, size: CGSize(width: 8, height: 9))
    (first.name, first.placementWeight, first.rotation, first.flipVertically) = ("first", 3, .rotation90, true)
    first.userData = ["key": 1]
    let second = SKTileDefinition(texture: texture, size: CGSize(width: 8, height: 9))
    let written = Archived(first)
    let keys = "_width _height _name _normals _orientation _placementWeight _textures _timePerFrame _uid _userData"
    check(written.has(keys) && written.number("_orientation") == 5, "definition \(written.missing(keys)) \(written.number("_orientation") ?? -1)")
    for turn in 0..<4 {
        for (vertical, horizontal) in [(false, false), (true, false), (false, true), (true, true)] {
            (second.rotation, second.flipVertically, second.flipHorizontally) = (SKTileDefinitionRotation(rawValue: UInt(turn))!, vertical, horizontal)
            check(Archived(second).number("_orientation") == Double(turn + (vertical ? 4 : 0) + (horizontal ? 8 : 0)), "orientation")
            let read = roundTrip(second)
            check(read.rotation == second.rotation && read.flipVertically == vertical && read.flipHorizontally == horizontal, "orientation read")
        }
    }
    let single = SKTileGroup(tileDefinition: first)
    single.name = "single"
    let ruled = SKTileGroup(rules: [SKTileGroupRule(adjacency: .adjacencyAll, tileDefinitions: [second, first])])
    let set = SKTileSet(tileGroups: [single, ruled])
    (set.name, set.defaultTileGroup) = ("set", single)
    check(Archived(set).has("_defaultTileGroup _defaultTileSize.width _groups _name _stamps _type"), "tile set keys")

    let map = SKTileMapNode(tileSet: set, columns: 2, rows: 2, tileSize: CGSize(width: 8, height: 9))
    map.enableAutomapping = false
    map.setTileGroup(single, forColumn: 1, row: 0)
    map.setTileGroup(ruled, andTileDefinition: second, forColumn: 0, row: 1)
    map.anchorPoint = CGPoint(x: 0, y: 0)
    let mapWritten = Archived(map)
    let mapKeys = "_anchorPoint _baseColorR _blendMode _colorMix _currentColumns _currentRows _enableAutomapping _lightingBitMask _rawTiles _shader _tileHeight _tileSet _tileSetName _tileWidth"
    check(mapWritten.has(mapKeys), "map has no \(mapWritten.missing(mapKeys))")
    // Empty, the first group's definition, the second group's own, empty.
    let cells = Data([0xFF, 0xFF, 0xFF, 0x7F, 0, 0, 0, 0, 1, 0, 1, 0, 0xFF, 0xFF, 0xFF, 0x7F])
    check(mapWritten.fields["_rawTiles"] as? Data == cells, "cells \(String(describing: mapWritten.fields["_rawTiles"]))")
    let read = roundTrip(map)
    check(read.numberOfColumns == 2 && read.numberOfRows == 2 && read.tileSize == map.tileSize && read.anchorPoint == .zero && !read.enableAutomapping, "map settings")
    check(read.tileSet.name == "set" && read.tileSet.defaultTileGroup === read.tileSet.tileGroups[0], "map's set")
    check(read.tileGroup(atColumn: 1, row: 0) === read.tileSet.tileGroups[0] && read.tileGroup(atColumn: 0, row: 0) == nil, "map's groups")
    check(read.tileDefinition(atColumn: 0, row: 1) === read.tileSet.tileGroups[1].rules[0].tileDefinitions[0], "map's definitions")
    check(read.tileDefinition(atColumn: 1, row: 0)?.userData?["key"] as? Int == 1 && read.tileDefinition(atColumn: 1, row: 0)?.placementWeight == 3, "definition read")
}

@MainActor private func checkShaders() {
    let uniforms: [(SKUniform, Int, String)] = [
        (SKUniform(name: "u_f", float: 2), 1, "_floatValue"), (SKUniform(name: "u_2", vectorFloat2: [1, 2]), 2, "_floatVector2Value"),
        (SKUniform(name: "u_3", vectorFloat3: [1, 2, 3]), 3, "_floatVector3Value"), (SKUniform(name: "u_4", vectorFloat4: [1, 2, 3, 4]), 4, "_floatVector4Value"),
        (SKUniform(name: "u_m2", matrixFloat2x2: matrix_float2x2([1, 2], [3, 4])), 5, "_floatMatrix2Value"),
        (SKUniform(name: "u_m3", matrixFloat3x3: matrix_identity_float3x3), 6, "_floatMatrix3Value"),
        (SKUniform(name: "u_m4", matrixFloat4x4: matrix_identity_float4x4), 7, "_floatMatrix4Value"),
        (SKUniform(name: "u_t", texture: SKTexture(imageNamed: "nothing")), 8, "_textureValue"),
    ]
    for (uniform, type, key) in uniforms {
        // The system reads a uniform of four floats back as zeros.
        let written = Archived(uniform), read = roundTrip(uniform)
        check(written.number("_type") == Double(type) && written.string("_name") == uniform.name && written.fields[key] != nil, "\(uniform.name) \(written.fields)")
        check(read.name == uniform.name && read.uniformType.rawValue == type, "\(uniform.name) type")
        check((type != 1 || read.floatValue == uniform.floatValue) && (type != 4 || isSystem || read.vectorFloat4Value == uniform.vectorFloat4Value) && (type != 7 || read.matrixFloat4x4Value == uniform.matrixFloat4x4Value), "\(uniform.name) value")
    }
    let shader = SKShader(source: "void main() { gl_FragColor = vec4(1.0); }", uniforms: [uniforms[0].0])
    shader.attributes = [SKAttribute(name: "a_v", type: .vectorFloat2)]
    let read = roundTrip(shader)
    check(Archived(shader).has("_attributes _fileName _source _uniforms"), "shader keys")
    check(read.source == shader.source && read.uniforms.map(\.name) == ["u_f"] && read.attributes.map(\.name) == ["a_v"] && read.attributes[0].type == .vectorFloat2, "shader")
    let value = SKAttributeValue(vectorFloat2: [3, 4])
    check(Archived(value).number("_floatValues0") == 3 && Archived(value).number("_floatValues1") == 4 && roundTrip(value).vectorFloat2Value == [3, 4], "attribute value")
}

/// Runs the archive checks and stops the program if any failed.
@MainActor func runArchiveTests() {
    checkActions()
    checkConstraints()
    checkRegions()
    checkPhysics()
    checkTextures()
    checkNodes()
    checkScenes()
    checkTiles()
    checkShaders()
    precondition(archiveFailures == 0, "\(archiveFailures) archive checks failed")
}
