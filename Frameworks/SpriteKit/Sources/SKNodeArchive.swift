import Foundation
import CoreGraphics
import CoreImage
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

// Nodes in archives. SKNode's initWithCoder: and encodeWithCoder: call the methods here, which each kind of node
// adds its own part to.
//
// QUIRK: the keys and types are those SpriteKit writes, observed on macOS 27.0 by archiving a node of every kind with
// each property set; pinned by the node archive checks in Tests/ArchiveTests.swift. SpriteKit leaves out a node's speed and
// whether it takes input, a label's line breaking, a shape's blend mode and shaders, an emitter's render order, a
// field's block and texture, and a scene's listener.

extension NSCoder {
    // SpriteKit writes some numbers as objects of their own and others in place, and reads each only as it wrote it.
    // These methods read both.

    /// The number a key holds as an object of its own, or nil when it is held in place.
    private func boxed(_ key: String) -> NSNumber? { decodeObject(of: NSNumber.self, forKey: key) }
    /// Writes a number as an object of its own.
    func archive(boxed value: Double, forKey key: String) { encode(NSNumber(value: value), forKey: key) }
    func archive(boxed value: Int, forKey key: String) { encode(NSNumber(value: value), forKey: key) }
    func archive(boxed value: Bool, forKey key: String) { encode(NSNumber(value: value), forKey: key) }

    /// The number of a key, or the fallback when the archive has none.
    func number(_ key: String, _ fallback: CGFloat = 0) -> CGFloat { containsValue(forKey: key) ? CGFloat(boxed(key)?.doubleValue ?? decodeDouble(forKey: key)) : fallback }
    func integer(_ key: String, _ fallback: Int = 0) -> Int { containsValue(forKey: key) ? boxed(key)?.intValue ?? decodeInteger(forKey: key) : fallback }
    func flag(_ key: String, _ fallback: Bool = false) -> Bool { containsValue(forKey: key) ? boxed(key)?.boolValue ?? decodeBool(forKey: key) : fallback }
    /// A mask, which an archive holds as a signed number.
    func mask(_ key: String, _ fallback: UInt32 = 0) -> UInt32 { containsValue(forKey: key) ? UInt32(truncatingIfNeeded: boxed(key)?.int64Value ?? decodeInt64(forKey: key)) : fallback }
    func archive(mask: UInt32, forKey key: String) { encode(Int32(bitPattern: mask), forKey: key) }
    func string(_ key: String) -> String? { decodeObject(of: NSString.self, forKey: key) as String? }

    /// The bytes a key holds, in place or as an object.
    func bytes(_ key: String) -> Data? {
        if let data = decodeObject(of: NSData.self, forKey: key) { return data as Data }
        var count = 0
        guard containsValue(forKey: key), let start = decodeBytes(forKey: key, returnedLength: &count) else { return nil }
        return Data(bytes: start, count: count)
    }

    /// The objects of an array under a key that are of the class.
    func objects<T: NSObject & NSCoding>(of cls: T.Type, forKey key: String) -> [T] {
        (decodeObject(of: [NSArray.self, cls], forKey: key) as? NSArray)?.compactMap { $0 as? T } ?? []
    }

    /// Writes a point as an object.
    func archiveValue(_ point: CGPoint, forKey key: String) { encode(point.archivedValue, forKey: key) }
    /// The point an object of the key holds.
    func pointValue(_ key: String, _ fallback: CGPoint = .zero) -> CGPoint {
        switch decodeObject(of: [NSValue.self, NSString.self], forKey: key) {
        case let value as NSValue: CGPoint(archivedValue: value)
        case let string as String: CGPoint(archivedString: string)
        default: fallback
        }
    }

    /// Writes a rectangle as an object.
    func archiveValue(_ rect: CGRect, forKey key: String) {
        #if canImport(AppKit) && !targetEnvironment(macCatalyst)
        encode(NSValue(rect: rect), forKey: key)
        #else
        encode(NSValue(cgRect: rect), forKey: key)
        #endif
    }
    /// The rectangle an object of the key holds.
    func rectValue(_ key: String, _ fallback: CGRect = .zero) -> CGRect {
        guard let value = decodeObject(of: NSValue.self, forKey: key) else { return fallback }
        #if canImport(AppKit) && !targetEnvironment(macCatalyst)
        return value.rectValue
        #else
        return value.cgRectValue
        #endif
    }

    /// Writes a size as an object.
    func archiveValue(_ size: CGSize, forKey key: String) {
        #if canImport(AppKit) && !targetEnvironment(macCatalyst)
        encode(NSValue(size: size), forKey: key)
        #else
        encode(NSValue(cgSize: size), forKey: key)
        #endif
    }
    /// The size an object of the key holds.
    func sizeValue(_ key: String) -> CGSize {
        guard let value = decodeObject(of: NSValue.self, forKey: key) else { return .zero }
        #if canImport(AppKit) && !targetEnvironment(macCatalyst)
        return value.sizeValue
        #else
        return value.cgSizeValue
        #endif
    }

    /// Writes a color as its four components, under the prefix and a suffix for each.
    func archive(_ color: SKColor, prefix: String, suffixes: [String] = ["R", "G", "B", "A"], boxed: Bool = false) {
        let value = color.engine
        for (component, suffix) in zip([value.red, value.green, value.blue, value.alpha], suffixes) {
            if boxed { archive(boxed: Double(component), forKey: prefix + suffix) } else { encode(Double(component), forKey: prefix + suffix) }
        }
    }
    /// The color of four components, or nil when the archive has none.
    func color(prefix: String, suffixes: [String] = ["R", "G", "B", "A"]) -> SKColor? {
        guard containsValue(forKey: prefix + suffixes[0]) else { return nil }
        let parts = suffixes.map { number(prefix + $0, 1) }
        return SKColor(red: parts[0], green: parts[1], blue: parts[2], alpha: parts[3])
    }
}

extension SKNode {
    /// The classes a node's user data may hold in a secure archive.
    @nonobjc static let userDataClasses: [AnyClass] = [NSDictionary.self, NSArray.self, NSString.self, NSNumber.self, NSData.self, NSDate.self, NSValue.self, SKColor.self]

    /// Gives the node the engine node of its class, before an archive is read into it.
    @objc(sk_installEngineNode) func installEngineNode() {}

    /// The children an archive holds.
    @objc(sk_archivedChildren) var archivedChildren: [SKNode] { children }

    @objc(sk_writeArchive:) func writeArchive(_ coder: NSCoder) {
        let turned = self as? SKTransformNode
        // The number SpriteKit marks its own archives with; what it reads depends on it.
        coder.archive(boxed: 53_000_002, forKey: "_version")
        coder.encode(name, forKey: "_name")
        coder.archiveValue(position, forKey: "_position")
        coder.archive(boxed: Double(turned?.xRotation ?? 0), forKey: "_xRotation")
        coder.archive(boxed: Double(turned?.yRotation ?? 0), forKey: "_yRotation")
        coder.archive(boxed: Double(zRotation), forKey: "_zRotation")
        coder.archive(boxed: Double(xScale), forKey: "_xScale")
        coder.archive(boxed: Double(yScale), forKey: "_yScale")
        coder.archive(boxed: Double(zPosition), forKey: "_zPosition")
        coder.archive(boxed: Double(alpha), forKey: "_opacity")
        coder.archive(boxed: isHidden, forKey: "_hidden")
        coder.archive(boxed: isPaused, forKey: "_paused")
        coder.archive(boxed: isPaused, forKey: "_skcPaused")
        coder.encode(archivedChildren as NSArray, forKey: "_children")
        coder.encode(physicsBody, forKey: "_PKPhysicsBody")
        coder.encode(constraints as NSArray?, forKey: "_constraints")
        coder.encode(reachConstraints, forKey: "_reachConstraints")
        coder.encode(userData, forKey: "_userData")
        coder.encode(attributeValues as NSDictionary, forKey: "_attributeValues")
        let running = runningActions
        coder.encode(running.isEmpty ? nil : running.map(\.action) as NSArray, forKey: "_actions")
        let keyed = NSMutableDictionary()
        for case let (action, key?) in running { keyed[key] = action }
        coder.encode(keyed.count == 0 ? nil : keyed, forKey: "_keyedActions")
        coder.encode(NSStringFromClass(type(of: self)), forKey: "_originalClass")
    }

    @objc(sk_readArchive:) func readArchive(_ coder: NSCoder) {
        name = coder.string("_name")
        position = coder.pointValue("_position")
        if let turned = self as? SKTransformNode {
            turned.xRotation = coder.number("_xRotation")
            turned.yRotation = coder.number("_yRotation")
        }
        zRotation = coder.number("_zRotation")
        xScale = coder.number("_xScale", 1)
        yScale = coder.number("_yScale", 1)
        zPosition = coder.number("_zPosition")
        alpha = coder.number("_opacity", 1)
        isHidden = coder.flag("_hidden")
        isPaused = coder.flag("_paused")
        for child in coder.objects(of: SKNode.self, forKey: "_children") where child.parent == nil { addChild(child) }
        if let body = coder.decodeObject(of: SKPhysicsBody.self, forKey: "_PKPhysicsBody") { physicsBody = body }
        let limits = coder.objects(of: SKConstraint.self, forKey: "_constraints")
        if !limits.isEmpty { constraints = limits }
        if let limits = coder.decodeObject(of: SKReachConstraints.self, forKey: "_reachConstraints") { reachConstraints = limits }
        if let data = coder.decodeObject(of: SKNode.userDataClasses, forKey: "_userData") as? NSDictionary {
            userData = data as? NSMutableDictionary ?? NSMutableDictionary(dictionary: data)
        }
        let values = coder.decodeObject(of: [NSDictionary.self, NSString.self, SKAttributeValue.self], forKey: "_attributeValues") as? NSDictionary
        if let values = values as? [String: SKAttributeValue], !values.isEmpty { attributeValues = values }
        let keyed = coder.decodeObject(of: [NSDictionary.self, NSString.self, SKAction.self], forKey: "_keyedActions") as? NSDictionary
        for action in coder.objects(of: SKAction.self, forKey: "_actions") {
            if let key = keyed?.allKeys(for: action).first as? String { run(action, withKey: key) } else { run(action) }
        }
    }
}

// MARK: - Drawn nodes

extension SKSpriteNode {
    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        coder.encode(texture, forKey: "_texture")
        coder.encode(normalTexture, forKey: "_normalTexture")
        coder.archiveValue(anchorPoint, forKey: "_anchorPoint")
        coder.archiveValue(CGRect(x: 0 - anchorPoint.x * size.width, y: 0 - anchorPoint.y * size.height, width: size.width, height: size.height), forKey: "_bounds")
        coder.archiveValue(centerRect, forKey: "_centerRect")
        coder.archive(color, prefix: "_baseColor", boxed: true)
        coder.archive(boxed: Double(colorBlendFactor), forKey: "_colorMix")
        coder.archive(boxed: blendMode.rawValue, forKey: "_blendMode")
        coder.archive(mask: lightingBitMask, forKey: "_lightingBitMask")
        coder.archive(mask: shadowCastBitMask, forKey: "_shadowCastBitMask")
        coder.archive(mask: shadowedBitMask, forKey: "_shadowedBitMask")
        coder.encode(shader, forKey: "_shader")
        coder.encode(warpGeometry, forKey: "_warpGeometry")
        coder.encode(subdivisionLevels, forKey: "_subdivisionLevels")
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        texture = coder.decodeObject(of: SKTexture.self, forKey: "_texture")
        normalTexture = coder.decodeObject(of: SKTexture.self, forKey: "_normalTexture")
        anchorPoint = coder.pointValue("_anchorPoint", CGPoint(x: 0.5, y: 0.5))
        size = coder.rectValue("_bounds").size
        centerRect = coder.rectValue("_centerRect", CGRect(x: 0, y: 0, width: 1, height: 1))
        if let archived = coder.color(prefix: "_baseColor") { color = archived }
        colorBlendFactor = coder.number("_colorMix")
        blendMode = SKBlendMode(rawValue: coder.integer("_blendMode")) ?? .alpha
        lightingBitMask = coder.mask("_lightingBitMask")
        shadowCastBitMask = coder.mask("_shadowCastBitMask")
        shadowedBitMask = coder.mask("_shadowedBitMask")
        shader = coder.decodeObject(of: SKShader.self, forKey: "_shader")
        if let warp = coder.decodeObject(of: SKWarpGeometryGrid.self, forKey: "_warpGeometry") { warpGeometry = warp }
        subdivisionLevels = coder.integer("_subdivisionLevels", subdivisionLevels)
    }
}

extension SKLabelNode {
    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        coder.encode(text, forKey: "_text")
        coder.encode(attributedText, forKey: "_attributedText")
        coder.encode(fontName, forKey: "_fontName")
        coder.encode(Double(fontSize), forKey: "_fontSize")
        coder.archive(fontColor ?? .white, prefix: "_fontColor")
        coder.archive(color ?? .white, prefix: "_color")
        coder.encode(Double(colorBlendFactor), forKey: "_labelColorBlend")
        coder.encode(blendMode.rawValue, forKey: "_labelBlendMode")
        coder.archive(boxed: Double(horizontalAlignmentMode.rawValue), forKey: "_horizontalAlignmentMode")
        coder.archive(boxed: Double(verticalAlignmentMode.rawValue), forKey: "_verticalAlignmentMode")
        coder.archive(boxed: numberOfLines, forKey: "_numberOfLines")
        coder.archive(boxed: Double(preferredMaxLayoutWidth), forKey: "_preferredMaxLayoutWidth")
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        fontName = coder.string("_fontName") ?? fontName
        fontSize = coder.number("_fontSize", 32)
        if let archived = coder.color(prefix: "_fontColor") { fontColor = archived }
        if let archived = coder.color(prefix: "_color") { color = archived }
        colorBlendFactor = coder.number("_labelColorBlend")
        blendMode = SKBlendMode(rawValue: coder.integer("_labelBlendMode")) ?? .alpha
        horizontalAlignmentMode = SKLabelHorizontalAlignmentMode(rawValue: Int(coder.number("_horizontalAlignmentMode"))) ?? horizontalAlignmentMode
        verticalAlignmentMode = SKLabelVerticalAlignmentMode(rawValue: Int(coder.number("_verticalAlignmentMode"))) ?? verticalAlignmentMode
        numberOfLines = coder.integer("_numberOfLines", 1)
        preferredMaxLayoutWidth = coder.number("_preferredMaxLayoutWidth")
        if let string = coder.decodeObject(of: NSAttributedString.self, forKey: "_attributedText") {
            attributedText = string
        } else {
            text = coder.string("_text")
        }
    }
}

extension SKShapeNode {
    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        coder.encode(path.map { ArchivedPath.elements(of: $0) }, forKey: "_cgPath")
        coder.archive(strokeColor, prefix: "_strokeColor", boxed: true)
        coder.archive(fillColor, prefix: "_fillColor", boxed: true)
        coder.encode(strokeTexture, forKey: "_strokeTexture")
        coder.encode(fillTexture, forKey: "_fillTexture")
        coder.archive(boxed: Double(lineWidth), forKey: "_lineWidth")
        coder.archive(boxed: Double(glowWidth), forKey: "_smoothWidth")
        coder.archive(boxed: isAntialiased, forKey: "_smoothStroke")
        coder.encode(Int(lineCap.rawValue), forKey: "_lineCap")
        coder.encode(Int(lineJoin.rawValue), forKey: "_lineJoin")
        coder.encode(Double(miterLimit), forKey: "_miterLimit")
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        if let elements = coder.decodeObject(of: ArchivedPath.classes, forKey: "_cgPath") { path = ArchivedPath.path(of: elements) }
        if let color = coder.color(prefix: "_strokeColor") { strokeColor = color }
        if let color = coder.color(prefix: "_fillColor") { fillColor = color }
        if let texture = coder.decodeObject(of: SKTexture.self, forKey: "_strokeTexture") { strokeTexture = texture }
        if let texture = coder.decodeObject(of: SKTexture.self, forKey: "_fillTexture") { fillTexture = texture }
        lineWidth = coder.number("_lineWidth", lineWidth)
        glowWidth = coder.number("_smoothWidth", glowWidth)
        isAntialiased = coder.flag("_smoothStroke", true)
        lineCap = CGLineCap(rawValue: Int32(truncatingIfNeeded: coder.integer("_lineCap", Int(lineCap.rawValue)))) ?? lineCap
        lineJoin = CGLineJoin(rawValue: Int32(truncatingIfNeeded: coder.integer("_lineJoin", Int(lineJoin.rawValue)))) ?? lineJoin
        miterLimit = coder.number("_miterLimit", miterLimit)
    }
}

extension SKEffectNode {
    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        // A scene is an effect node by class, but its engine node has no effects, so it writes that it has none.
        let effects = self is SKScene ? nil : self
        coder.encode(effects?.filter, forKey: "_filter")
        coder.encode(effects?.shader, forKey: "_shader")
        coder.archive(boxed: effects?.blendMode.rawValue ?? 0, forKey: "_blendMode")
        coder.archive(boxed: effects?.shouldCenterFilter ?? true, forKey: "_shouldCenterFilter")
        coder.archive(boxed: effects?.shouldEnableEffects ?? false, forKey: "_shouldEnableEffects")
        coder.archive(boxed: effects?.shouldRasterize ?? false, forKey: "_shouldRasterize")
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        guard !(self is SKScene) else { return }
        if let archived = coder.decodeObject(of: CIFilter.self, forKey: "_filter") { filter = archived }
        if let archived = coder.decodeObject(of: SKShader.self, forKey: "_shader") { shader = archived }
        blendMode = SKBlendMode(rawValue: coder.integer("_blendMode")) ?? .alpha
        shouldCenterFilter = coder.flag("_shouldCenterFilter", true)
        shouldEnableEffects = coder.flag("_shouldEnableEffects", true)
        shouldRasterize = coder.flag("_shouldRasterize")
    }
}

extension SKCropNode {
    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        coder.encode(maskNode, forKey: "_mask")
        coder.encode(false, forKey: "_invertMask")
        coder.encode(false, forKey: "_prefersAlphaMask")
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        if let mask = coder.decodeObject(of: SKNode.self, forKey: "_mask") { maskNode = mask }
    }
}

extension SKLightNode {
    @nonobjc private static var components: [String] { [".redComponent", ".greenComponent", ".blueComponent", ".alphaComponent"] }

    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        coder.encode(isEnabled, forKey: "enabled")
        coder.encode(Double(falloff), forKey: "lightDecay")
        coder.archive(mask: categoryBitMask, forKey: "lightCategoryBitMask")
        coder.archive(lightColor, prefix: "lightColor", suffixes: Self.components)
        coder.archive(ambientColor, prefix: "ambientColor", suffixes: Self.components)
        coder.archive(shadowColor, prefix: "shadowColor", suffixes: Self.components)
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        isEnabled = coder.flag("enabled", true)
        falloff = coder.number("lightDecay", falloff)
        categoryBitMask = coder.mask("lightCategoryBitMask", categoryBitMask)
        if let color = coder.color(prefix: "lightColor", suffixes: Self.components) { lightColor = color }
        if let color = coder.color(prefix: "ambientColor", suffixes: Self.components) { ambientColor = color }
        if let color = coder.color(prefix: "shadowColor", suffixes: Self.components) { shadowColor = color }
    }
}

extension SKFieldNode {
    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        coder.encode(isEnabled, forKey: "_active")
        coder.encode(isExclusive, forKey: "_exclusive")
        coder.archive(mask: categoryBitMask, forKey: "_categoryBitMask")
        coder.encode(strength, forKey: "_strength")
        coder.encode(falloff, forKey: "_falloff")
        coder.encode(minimumRadius, forKey: "_minimumRadius")
        coder.encode(smoothness, forKey: "_smoothness")
        coder.encode(animationSpeed, forKey: "_animationSpeed")
        // Three big-endian floats.
        let direction = [self.direction.x, self.direction.y, self.direction.z].map(\.bitPattern.bigEndian)
        coder.encode(direction.withUnsafeBytes { NSData(bytes: $0.baseAddress!, length: $0.count) }, forKey: "_direction")
        if let region { coder.encode(region, forKey: "_region") }
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        if let data = coder.decodeObject(of: NSData.self, forKey: "_direction") as Data?, data.count >= 12 {
            let parts = data.withUnsafeBytes { bytes in (0..<3).map { Float(bitPattern: UInt32(bigEndian: bytes.loadUnaligned(fromByteOffset: $0 * 4, as: UInt32.self))) } }
            direction = vector_float3(parts[0], parts[1], parts[2])
        }
        smoothness = Float(coder.number("_smoothness"))
        animationSpeed = Float(coder.number("_animationSpeed"))
        isEnabled = coder.flag("_active", isEnabled)
        isExclusive = coder.flag("_exclusive")
        categoryBitMask = coder.mask("_categoryBitMask", categoryBitMask)
        strength = Float(coder.number("_strength", CGFloat(strength)))
        falloff = Float(coder.number("_falloff", CGFloat(falloff)))
        minimumRadius = Float(coder.number("_minimumRadius", CGFloat(minimumRadius)))
        if let archived = coder.decodeObject(of: SKRegion.self, forKey: "_region") { region = archived }
    }
}

extension SKScene {
    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        coder.archiveValue(CGRect(origin: .zero, size: size), forKey: "Scene_bounds")
        coder.archiveValue(CGRect(x: 0 - anchorPoint.x * size.width, y: 0 - anchorPoint.y * size.height, width: size.width, height: size.height), forKey: "_visibleRect")
        coder.archiveValue(anchorPoint, forKey: "_anchorPoint")
        coder.archive(backgroundColor, prefix: "_backgroundColor", boxed: true)
        coder.archive(boxed: scaleMode.rawValue, forKey: "_scaleMode")
        coder.encode(camera, forKey: "_camera")
        coder.encode(physicsWorld, forKey: "_physicsWorld")
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        size = coder.rectValue("Scene_bounds").size
        anchorPoint = coder.pointValue("_anchorPoint")
        if let color = coder.color(prefix: "_backgroundColor") { backgroundColor = color }
        scaleMode = SKSceneScaleMode(rawValue: coder.integer("_scaleMode", scaleMode.rawValue)) ?? scaleMode
        camera = coder.decodeObject(of: SKCameraNode.self, forKey: "_camera")
        if let world = coder.decodeObject(of: SKPhysicsWorld.self, forKey: "_physicsWorld") { physicsWorld.take(world) }
        // QUIRK: a scene is told that it loaded before initWithCoder: returns, with its children in place (observed
        // on macOS 27.0 with a subclass; pinned by the node archive checks in Tests/ArchiveTests.swift).
        sceneDidLoad()
    }
}

// MARK: - Emitters

extension SKEmitterNode {
    /// The numbers an emitter keeps, by their keys in an archive.
    @nonobjc private static var numbers: [(key: String, path: ReferenceWritableKeyPath<SKEmitterNode, CGFloat>)] {
        [("_birthrate", \.particleBirthRate), ("_lifetime", \.particleLifetime), ("_lifetimeVariance", \.particleLifetimeRange),
         ("_startSpeed", \.particleSpeed), ("_startSpeedVariance", \.particleSpeedRange),
         ("_emissionAngle", \.emissionAngle), ("_emissionAngleVariance", \.emissionAngleRange),
         ("_startRotation", \.particleRotation), ("_startRotationVariance", \.particleRotationRange), ("_rotationSpeed", \.particleRotationSpeed),
         ("_startScale", \.particleScale), ("_startScaleVariance", \.particleScaleRange), ("_scaleSpeed", \.particleScaleSpeed),
         ("_startOpacity", \.particleAlpha), ("_startOpacityVariance", \.particleAlphaRange), ("_opacitySpeed", \.particleAlphaSpeed),
         ("_startZPosition", \.particleZPosition), ("_startZPositionVariance", \.particleZPositionRange), ("_zPositionSpeed", \.particleZPositionSpeed),
         ("_startColorVarianceR", \.particleColorRedRange), ("_startColorVarianceG", \.particleColorGreenRange),
         ("_startColorVarianceB", \.particleColorBlueRange), ("_startColorVarianceA", \.particleColorAlphaRange),
         ("_colorSpeedR", \.particleColorRedSpeed), ("_colorSpeedG", \.particleColorGreenSpeed),
         ("_colorSpeedB", \.particleColorBlueSpeed), ("_colorSpeedA", \.particleColorAlphaSpeed),
         ("_startColorMix", \.particleColorBlendFactor), ("_startColorBlendVariance", \.particleColorBlendFactorRange),
         ("_colorBlendSpeed", \.particleColorBlendFactorSpeed)]
    }

    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        for (key, path) in Self.numbers { coder.encode(Double(self[keyPath: path]), forKey: key) }
        coder.archive(CGPoint(x: xAcceleration, y: yAcceleration), forKey: "_acceleration")
        coder.archive(particlePosition, forKey: "_startPosition")
        coder.archive(CGPoint(x: particlePositionRange.dx, y: particlePositionRange.dy), forKey: "_startPositionVariance")
        coder.archive(particleSize, forKey: "_startSize")
        coder.archive(particleColor, prefix: "_startColor")
        coder.archive(boxed: Int(numParticlesToEmit), forKey: "_numParticlesToEmit")
        coder.archive(mask: fieldBitMask, forKey: "_fieldBitMask")
        coder.encode(particleBlendMode.rawValue, forKey: "_particleBlendMode")
        coder.encode(particleTexture, forKey: "_particleTexture")
        coder.encode(particleAction, forKey: "_particleAction")
        coder.encode(particleColorSequence, forKey: "_particleColorSequence")
        coder.encode(particleColorBlendFactorSequence, forKey: "_particleColorBlendFactorSequence")
        coder.encode(particleScaleSequence, forKey: "_particleScaleSequence")
        coder.encode(particleAlphaSequence, forKey: "_particleAlphaSequence")
        coder.encode(shader, forKey: "_shader")
        coder.encode(targetNode, forKey: "_target")
        for key in ["_emissionDistance", "_emissionDistanceRange"] { coder.encode(0.0, forKey: key) }
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        for (key, path) in Self.numbers where coder.containsValue(forKey: key) { self[keyPath: path] = coder.number(key) }
        let acceleration = coder.archivedPoint(forKey: "_acceleration")
        xAcceleration = acceleration.x
        yAcceleration = acceleration.y
        particlePosition = coder.archivedPoint(forKey: "_startPosition")
        let range = coder.archivedPoint(forKey: "_startPositionVariance")
        particlePositionRange = CGVector(dx: range.x, dy: range.y)
        particleSize = coder.archivedSize(forKey: "_startSize")
        if let color = coder.color(prefix: "_startColor") { particleColor = color }
        numParticlesToEmit = UInt(max(coder.integer("_numParticlesToEmit"), 0))
        fieldBitMask = coder.mask("_fieldBitMask")
        particleBlendMode = SKBlendMode(rawValue: coder.integer("_particleBlendMode")) ?? .alpha
        particleTexture = coder.decodeObject(of: SKTexture.self, forKey: "_particleTexture")
        if let action = coder.decodeObject(of: SKAction.self, forKey: "_particleAction") { particleAction = action }
        func sequence(_ key: String) -> SKKeyframeSequence? { coder.decodeObject(of: SKKeyframeSequence.self, forKey: key) }
        if let frames = sequence("_particleColorSequence") { particleColorSequence = frames }
        if let frames = sequence("_particleColorBlendFactorSequence") { particleColorBlendFactorSequence = frames }
        if let frames = sequence("_particleScaleSequence") { particleScaleSequence = frames }
        if let frames = sequence("_particleAlphaSequence") { particleAlphaSequence = frames }
        if let archived = coder.decodeObject(of: SKShader.self, forKey: "_shader") { shader = archived }
        targetNode = coder.decodeObject(of: SKNode.self, forKey: "_target")
    }
}
