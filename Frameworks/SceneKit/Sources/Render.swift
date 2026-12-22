import AppKit
import ModelIO
import SceneKitPrivate
import SpriteKit

// What surfaces look like, and drawing.

private func makeKey() -> UnsafeRawPointer { UnsafeRawPointer(UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)) }
private let materialKey = makeKey(), slotKey = makeKey(), controllersKey = makeKey()

/// Contents as the engine was given them.
private final class SlotMirror {
    var contents: AnyObject?
    var made: Any?
    var isKnown = false
    /// The engine's property that has them.
    weak var target: EngineMaterialProperty?
}
private final class MaterialMirror {
    let engine = EngineMaterial()
}
private final class Controllers {
    var known: [ObjectIdentifier] = []
}

// MARK: Colors and images

/// A color's parts in sRGB, for a color of either framework.
func engineColor(_ value: Any?) -> SIMD4<Float>? {
    guard let value else { return nil }
    var color = value as? NSColor
    if color == nil, CFGetTypeID(value as CFTypeRef) == CGColor.typeID { color = NSColor(cgColor: value as! CGColor) }
    guard let rgb = color?.usingColorSpace(.sRGB) else { return nil }
    return SIMD4(Float(rgb.redComponent), Float(rgb.greenComponent), Float(rgb.blueComponent), Float(rgb.alphaComponent))
}

private func engineImage(width: Int, height: Int, _ draw: (CGContext) -> Void) -> EngineImage? {
    guard width > 0, height > 0, width <= 16384, height <= 16384 else { return nil }
    var pixels = [UInt8](repeating: 0, count: width * height * 4)
    let isDrawn = pixels.withUnsafeMutableBytes { bytes in
        guard let context = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
        draw(context)
        return true
    }
    guard isDrawn else { return nil }
    // Core Graphics' colors have their alpha in them already, and the engine's don't.
    for i in stride(from: 0, to: pixels.count, by: 4) where pixels[i + 3] != 255 && pixels[i + 3] != 0 {
        let alpha = Int(pixels[i + 3])
        for part in i..<i + 3 { pixels[part] = UInt8(min((Int(pixels[part]) * 255 + alpha / 2) / alpha, 255)) }
    }
    return EngineImage(width: width, height: height, format: .rgba8, pixels: pixels)
}
private func engineImage(_ image: CGImage) -> EngineImage? {
    engineImage(width: image.width, height: image.height) { context in
        context.setBlendMode(.copy)
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    }
}

/// An image from any of the kinds of contents that are images.
private func image(_ contents: Any) -> EngineImage? {
    let object = contents as AnyObject
    if CFGetTypeID(object) == CGImage.typeID { return engineImage(object as! CGImage) }
    switch contents {
    case let image as NSImage: return image.cgImage(forProposedRect: nil, context: nil, hints: nil).flatMap(engineImage)
    case let url as URL: return NSImage(contentsOf: url).flatMap { SceneKit.image($0) }
    case let name as String:
        // A path, or the name of something in the program's bundle.
        if let found = NSImage(contentsOfFile: name) { return SceneKit.image(found) }
        if let url = URL(string: name), url.isFileURL { return SceneKit.image(url) }
        let file = name as NSString
        if let url = Bundle.main.url(forResource: file.deletingPathExtension, withExtension: file.pathExtension.isEmpty ? "png" : file.pathExtension) { return SceneKit.image(url) }
        return NSImage(named: name).flatMap { SceneKit.image($0) }
    case let layer as CALayer:
        let scale = max(layer.contentsScale, 1), size = layer.bounds.size
        return engineImage(width: Int(size.width * scale), height: Int(size.height * scale)) { context in
            context.scaleBy(x: scale, y: scale)
            layer.render(in: context)
        }
    case let texture as SKTexture: return engineImage(texture.cgImage())
    case let texture as MDLTexture: return texture.imageFromTexture().flatMap { engineImage($0.takeUnretainedValue()) }
    case let texture as MTLTexture:
        let isBlueFirst = texture.pixelFormat == .bgra8Unorm || texture.pixelFormat == .bgra8Unorm_srgb
        guard isBlueFirst || texture.pixelFormat == .rgba8Unorm || texture.pixelFormat == .rgba8Unorm_srgb, texture.storageMode != .private else { return nil }
        var pixels = [UInt8](repeating: 0, count: texture.width * texture.height * 4)
        pixels.withUnsafeMutableBytes {
            texture.getBytes($0.baseAddress!, bytesPerRow: texture.width * 4, from: MTLRegionMake2D(0, 0, texture.width, texture.height), mipmapLevel: 0)
        }
        return EngineImage(width: texture.width, height: texture.height, format: isBlueFirst ? .bgra8 : .rgba8, pixels: pixels)
    default: return nil
    }
}

/// Contents in the engine's terms: a number, a color, an image, or six images.
private func engineContents(_ contents: Any?) -> Any? {
    guard let contents else { return nil }
    if let color = engineColor(contents) { return color }
    if let number = contents as? NSNumber { return number.doubleValue }
    if let list = contents as? [Any] {
        let images = list.compactMap(image)
        return images.count == 6 && list.count == 6 ? images : images.first
    }
    return image(contents)
}

extension Stage {

    // MARK: Materials

    private func push(_ slot: SCNMaterialProperty, to engine: EngineMaterialProperty, onlyImages: Bool = false) {
        let mirror: SlotMirror = companion(of: slot, slotKey) { SlotMirror() }
        let contents = slot.contents as AnyObject?
        // A layer may have been drawn in since.
        let isSame = mirror.isKnown && (mirror.contents === contents || (contents as? NSObject)?.isEqual(mirror.contents) == true) && !(contents is CALayer)
        if !isSame {
            mirror.contents = contents
            mirror.made = engineContents(contents)
            mirror.isKnown = true
        }
        if !isSame || mirror.target !== engine {
            mirror.target = engine
            engine.contents = onlyImages && !(mirror.made is EngineImage) ? nil : mirror.made
        }
        if engine.intensity != slot.intensity { engine.intensity = slot.intensity }
        let wrapS = EngineWrapMode(rawValue: slot.wrapS.rawValue) ?? .clamp, wrapT = EngineWrapMode(rawValue: slot.wrapT.rawValue) ?? .clamp
        if engine.wrapS != wrapS { engine.wrapS = wrapS }
        if engine.wrapT != wrapT { engine.wrapT = wrapT }
        func filter(_ mode: SCNFilterMode) -> EngineFilterMode { EngineFilterMode(rawValue: mode.rawValue) ?? .linear }
        if engine.minificationFilter != filter(slot.minificationFilter) { engine.minificationFilter = filter(slot.minificationFilter) }
        if engine.magnificationFilter != filter(slot.magnificationFilter) { engine.magnificationFilter = filter(slot.magnificationFilter) }
        if engine.mipFilter != filter(slot.mipFilter) { engine.mipFilter = filter(slot.mipFilter) }
        let transform = EngineMatrix4(slot.contentsTransform.floats)
        if engine.contentsTransform != transform { engine.contentsTransform = transform }
        if engine.mappingChannel != slot.mappingChannel { engine.mappingChannel = slot.mappingChannel }
    }

    func engineMaterial(_ material: SCNMaterial, on geometry: SCNGeometry) -> EngineMaterial {
        let engine = companion(of: material, materialKey) { MaterialMirror() }.engine
        func set<Value: Equatable>(_ path: ReferenceWritableKeyPath<EngineMaterial, Value>, _ value: Value) { if engine[keyPath: path] != value { engine[keyPath: path] = value } }
        set(\.name, material.name)
        set(\.lightingModel, .init(rawValue: material.lightingModel.rawValue))
        push(material.diffuse, to: engine.diffuse)
        if material.locksAmbientWithDiffuse { if engine.ambient.contents != nil { engine.ambient.contents = nil } } else { push(material.ambient, to: engine.ambient) }
        push(material.specular, to: engine.specular)
        push(material.emission, to: engine.emission)
        push(material.transparent, to: engine.transparent)
        push(material.normal, to: engine.normal, onlyImages: true)
        push(material.ambientOcclusion, to: engine.ambientOcclusion)
        push(material.metalness, to: engine.metalness)
        push(material.roughness, to: engine.roughness)
        push(material.multiply, to: engine.multiply)
        push(material.reflective, to: engine.reflective)
        push(material.selfIllumination, to: engine.selfIllumination)
        push(material.displacement, to: engine.displacement, onlyImages: true)
        set(\.shininess, material.shininess)
        set(\.transparency, material.transparency)
        set(\.isDoubleSided, material.isDoubleSided)
        set(\.cullMode, .init(rawValue: material.cullMode.rawValue) ?? .back)
        set(\.blendMode, .init(rawValue: material.blendMode.rawValue) ?? .alpha)
        set(\.writesToDepthBuffer, material.writesToDepthBuffer)
        set(\.readsFromDepthBuffer, material.readsFromDepthBuffer)
        let modifiers = (geometry.shaderModifiers ?? [:]).merging(material.shaderModifiers ?? [:]) { $1 }
        let made = Dictionary(uniqueKeysWithValues: modifiers.map { (EngineShaderModifierEntryPoint(rawValue: $0.key.rawValue), $0.value) })
        if (engine.shaderModifiers ?? [:]) != made { engine.shaderModifiers = made }
        if !made.isEmpty {
            var uniforms: [String: EngineUniform] = [:]
            for own in [hidden(geometry).scnx_uniforms, hidden(material).scnx_uniforms] {
                for (key, value) in own ?? [:] { if let key = key as? String, let made = uniform(value) { uniforms[key] = made } }
            }
            set(\.shaderUniforms, uniforms)
        }
        return engine
    }

    private func uniform(_ value: Any) -> EngineUniform? {
        if let color = engineColor(value) { return .vector4(color) }
        if let number = value as? NSNumber { return CFNumberIsFloatType(number) ? .float(number.floatValue) : .int(number.int32Value) }
        guard let value = value as? NSValue else { return nil }
        var size = 0
        NSGetSizeAndAlignment(value.objCType, &size, nil)
        switch size {
        case MemoryLayout<CGPoint>.size: return .vector2(SIMD2(Float(value.pointValue.x), Float(value.pointValue.y)))
        case MemoryLayout<SCNVector3>.size: return .vector3(value.scnVector3Value.floats)
        case MemoryLayout<SCNVector4>.size:
            let v = value.scnVector4Value
            return .vector4(SIMD4(Float(v.x), Float(v.y), Float(v.z), Float(v.w)))
        default: return nil
        }
    }

    // MARK: Particles

    func push(_ system: SCNParticleSystem, to engine: EngineParticleSystem) {
        engine.birthRate = system.birthRate
        engine.birthRateVariation = system.birthRateVariation
        engine.loops = system.loops
        engine.emissionDuration = system.emissionDuration
        engine.idleDuration = system.idleDuration
        engine.warmupDuration = system.warmupDuration
        let shape = system.emitterShape.map(engineGeometry)
        if engine.emitterShape !== shape { engine.emitterShape = shape }
        engine.birthLocation = .init(rawValue: system.birthLocation.rawValue) ?? .surface
        engine.birthDirection = .init(rawValue: system.birthDirection.rawValue) ?? .constant
        engine.emittingDirection = EngineVector3(system.emittingDirection.floats)
        engine.spreadingAngle = system.spreadingAngle
        engine.acceleration = EngineVector3(system.acceleration.floats)
        engine.isLocal = system.isLocal
        engine.particleLifeSpan = system.particleLifeSpan
        engine.particleLifeSpanVariation = system.particleLifeSpanVariation
        engine.particleSize = system.particleSize
        engine.particleSizeVariation = system.particleSizeVariation
        engine.particleVelocity = system.particleVelocity
        engine.particleVelocityVariation = system.particleVelocityVariation
        engine.particleAngle = system.particleAngle
        engine.particleAngleVariation = system.particleAngleVariation
        engine.particleAngularVelocity = system.particleAngularVelocity
        engine.particleAngularVelocityVariation = system.particleAngularVelocityVariation
        engine.particleColor = engineColor(system.particleColor) ?? SIMD4(1, 1, 1, 1)
        let spread = system.particleColorVariation
        engine.particleColorVariation = EngineVector4(SIMD4(Float(spread.x), Float(spread.y), Float(spread.z), Float(spread.w)))
        engine.stretchFactor = system.stretchFactor
        engine.orientationMode = .init(rawValue: system.orientationMode.rawValue) ?? .billboardScreenAligned
        engine.sortingMode = .init(rawValue: system.sortingMode.rawValue) ?? .none
        engine.blendMode = .init(rawValue: system.blendMode.rawValue) ?? .additive
        engine.isLightingEnabled = system.isLightingEnabled
        engine.speedFactor = system.speedFactor
        let mirror: SlotMirror = companion(of: system, slotKey) { SlotMirror() }
        let picture = system.particleImage as AnyObject?
        if !mirror.isKnown || mirror.contents !== picture {
            mirror.contents = picture
            mirror.made = picture.flatMap { engineContents($0) }
            mirror.isKnown = true
        }
        if (engine.particleImage as? EngineImage) != (mirror.made as? EngineImage) { engine.particleImage = mirror.made as? EngineImage }

        let controllers = system.propertyControllers ?? [:], known = controllers.values.map { ObjectIdentifier($0) }.sorted { $0 < $1 }
        let last = companion(of: engine, controllersKey) { Controllers() }
        guard last.known != known else { return }
        last.known = known
        engine.propertyControllers = Dictionary(uniqueKeysWithValues: controllers.compactMap { key, controller in
            engineController(controller).map { (.init(rawValue: key.rawValue), $0) }
        })
    }

    private func engineController(_ controller: SCNParticlePropertyController) -> EngineParticlePropertyController? {
        func plain(_ value: Any?) -> Any? {
            if let color = engineColor(value) { return color }
            if let number = value as? NSNumber { return number.doubleValue }
            return (value as? NSValue).map { EngineVector3($0.scnVector3Value.floats) }
        }
        let made: EnginePropertyAnimation
        switch controller.animation {
        case let own as CABasicAnimation:
            let basic = EngineBasicAnimation(keyPath: own.keyPath)
            basic.fromValue = plain(own.fromValue)
            basic.toValue = plain(own.toValue)
            basic.byValue = plain(own.byValue)
            made = basic
        case let own as CAKeyframeAnimation:
            let frames = EngineKeyframeAnimation(keyPath: own.keyPath)
            frames.values = own.values?.compactMap(plain)
            frames.keyTimes = own.keyTimes
            made = frames
        default: return nil
        }
        made.duration = controller.animation.duration
        let engine = EngineParticlePropertyController(animation: made)
        engine.inputMode = .init(rawValue: controller.inputMode.rawValue) ?? .overLife
        engine.inputBias = controller.inputBias
        engine.inputScale = controller.inputScale
        engine.inputOrigin = controller.inputOrigin.map { NodeMirror.of($0).engine }
        engine.inputProperty = controller.inputProperty.map { .init(rawValue: $0.rawValue) }
        return engine
    }

    // MARK: Drawing

    /// The engine's node to see from.
    private func engineEye(_ node: SCNNode?) -> EngineNode? {
        guard let node else { return nil }
        if let mirror = shown(node), mirror.stage === self { return mirror.engine }
        eye.simdTransform = shownWorld(node).floats
        let camera = node.camera.map(engineCamera)
        if eye.camera !== camera { eye.camera = camera }
        return eye
    }

    func draw(from node: SCNNode?, width: Int, height: Int, samples: Int, lights: Bool, backdrop: NSColor?, inContext: Bool) -> CGImage? {
        guard let scene else { return nil }
        if !isSynced { sync() }
        let eye = engineEye(node), camera = model(of: node?.camera)
        prepare(eye: eye?.simdWorldPosition, viewHeight: Double(height), scale: camera.projection(aspectRatio: Double(width) / Double(height))[5])
        if scene.background.contents != nil {
            push(scene.background, to: engine.background)
        } else {
            companion(of: scene.background, slotKey) { SlotMirror() }.target = nil
            engine.background.contents = engineColor(backdrop)
        }
        push(scene.lightingEnvironment, to: engine.lightingEnvironment)
        let size = CGSize(width: width, height: height)
        func aim(_ renderer: EngineRenderer) {
            renderer.scene = engine
            renderer.pointOfView = eye
            renderer.autoenablesDefaultLighting = lights
        }
        if inContext, let context = EngineRenderer.currentContext {
            let own = Renderers.shared.own(in: context)
            if let own {
                aim(own)
                own.render(atTime: 0, viewport: CGRect(origin: .zero, size: size))
                own.scene = nil
                return nil
            }
        }
        guard let renderer = Renderers.shared.offscreen else { return nil }
        aim(renderer)
        defer { renderer.scene = nil }
        let mode: EngineAntialiasingMode = samples >= 8 ? .multisampling8X : samples >= 4 ? .multisampling4X : samples >= 2 ? .multisampling2X : .none
        guard let frame = renderer.snapshot(atTime: 0, with: size, antialiasingMode: mode) else { return nil }
        if inContext { Renderers.copy(frame) }
        guard let data = CGDataProvider(data: Data(frame.pixels) as CFData) else { return nil }
        return CGImage(width: frame.width, height: frame.height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: frame.bytesPerRow,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: data, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    // MARK: Rays

    func hits(under root: SCNNode?, from: SCNVector3, to: SCNVector3, options: [String: Any]) -> [SCNHitTestResult] {
        guard let scene else { return [] }
        if !isSynced { sync() }
        prepare(eye: nil, viewHeight: 1, scale: 1)
        let top = NodeMirror.of(root ?? hidden(scene).scnx_root).engine
        func flag(_ key: SCNHitTestOption) -> Bool? { (options[key.rawValue] as? NSNumber)?.boolValue }
        var asked: [String: Any] = [EngineHitTestOption.categoryBitMask.rawValue: (options[SCNHitTestOption.categoryBitMask.rawValue] as? NSNumber)?.intValue ?? -1]
        if let value = flag(.backFaceCulling) { asked[EngineHitTestOption.backFaceCulling.rawValue] = value }
        if let value = flag(.boundingBoxOnly) { asked[EngineHitTestOption.boundingBoxOnly.rawValue] = value }
        if let value = flag(.ignoreChildNodes) { asked[EngineHitTestOption.ignoreChildNodes.rawValue] = value }
        if let value = flag(.ignoreHiddenNodes) { asked[EngineHitTestOption.ignoreHiddenNodes.rawValue] = value }
        if let value = flag(.sortResults) { asked[EngineHitTestOption.sortResults.rawValue] = value }
        if flag(.firstFoundOnly) == true {
            asked[EngineHitTestOption.firstFoundOnly.rawValue] = true
        } else {
            // QUIRK: the mode "any" finds as much as "all" does. Observed on macOS 27; pinned by the hit tests.
            let mode = (options[SCNHitTestOption.searchMode.rawValue] as? NSNumber)?.intValue ?? 0
            asked[EngineHitTestOption.searchMode.rawValue] = mode == 0 ? 0 : 1
        }
        let world = top.simdWorldTransform.inverse
        func local(_ p: SCNVector3) -> EngineVector3 { EngineVector3(SCNVector3(Vector3(p).transformed(by: world)).floats) }
        return top.hitTestWithSegment(from: local(from), to: local(to), options: asked).compactMap(result)
    }

    func result(_ hit: EngineHitTestResult) -> SCNHitTestResult? {
        guard let node = NodeMirror.model(of: hit.node) else { return nil }
        let places = (0..<2).map { NSValue(point: hit.textureCoordinates(withMappingChannel: $0)) }
        return hidden(SCNHitTestResult.self).scnx_hit(node, geometry: hit.geometryIndex, face: hit.faceIndex,
            point: SCNVector3(Vector3(hit.simdLocalCoordinates)), normal: SCNVector3(Vector3(hit.simdLocalNormal)),
            world: SCNMatrix4(hit.simdModelTransform), coordinates: places)
    }
}

/// The engine's renderers. All frames that become images are drawn by one, which keeps meshes and images on the graphics card.
private final class Renderers {

    static let shared = Renderers()
    lazy var offscreen = EngineRenderer.offscreen()
    private var inContexts: [OpaquePointer: EngineRenderer] = [:]
    private var refused: Set<OpaquePointer> = []

    /// A renderer for the program's context; nil where the engine can't draw, as in one of the old profile.
    func own(in context: OpaquePointer) -> EngineRenderer? {
        if let known = inContexts[context] { return known }
        guard !refused.contains(context) else { return nil }
        guard let made = EngineRenderer.inCurrentContext() else {
            refused.insert(context)
            return nil
        }
        inContexts[context] = made
        return made
    }

    /// Puts an image in the corner of the viewport, with what OpenGL's old profile has for that.
    static func copy(_ image: EngineImage) {
        guard let library = dlopen("/System/Library/Frameworks/OpenGL.framework/OpenGL", RTLD_LAZY) else { return }
        func find<T>(_ name: String, as type: T.Type) -> T? { dlsym(library, name).map { unsafeBitCast($0, to: type) } }
        guard let place = find("glWindowPos2i", as: (@convention(c) (Int32, Int32) -> Void).self),
              let zoom = find("glPixelZoom", as: (@convention(c) (Float, Float) -> Void).self),
              let read = find("glGetIntegerv", as: (@convention(c) (UInt32, UnsafeMutablePointer<Int32>) -> Void).self),
              let draw = find("glDrawPixels", as: (@convention(c) (Int32, Int32, UInt32, UInt32, UnsafeRawPointer?) -> Void).self) else { return }
        var viewport: [Int32] = [0, 0, 0, 0]
        read(0x0BA2, &viewport)
        // Images start at the top and OpenGL's at the bottom.
        place(viewport[0], viewport[1] + Int32(image.height))
        zoom(1, -1)
        image.pixels.withUnsafeBytes { draw(Int32(image.width), Int32(image.height), 0x1908, 0x1401, $0.baseAddress) }
        zoom(1, 1)
    }
}

// MARK: What Objective-C calls

@_cdecl("SCNXStageDraw")
func drawStage(_ stage: AnyObject, _ node: SCNNode?, _ width: Int, _ height: Int, _ samples: Int, _ lights: ObjCBool, _ backdrop: NSColor?,
               _ inContext: ObjCBool) -> Unmanaged<CGImage>? {
    stageLock.lock()
    defer { stageLock.unlock() }
    return (stage as! Stage).draw(from: node, width: width, height: height, samples: samples, lights: lights.boolValue, backdrop: backdrop,
                                  inContext: inContext.boolValue).map { .passRetained($0) }
}

@_cdecl("SCNXStageHitTest")
func hitTestStage(_ stage: AnyObject, _ root: SCNNode?, _ from: SCNVector3, _ to: SCNVector3, _ options: NSDictionary?) -> Unmanaged<NSArray> {
    stageLock.lock()
    defer { stageLock.unlock() }
    return .passRetained((stage as! Stage).hits(under: root, from: from, to: to, options: options as? [String: Any] ?? [:]) as NSArray)
}

@_cdecl("SCNXViewProjection")
func viewProjection(_ node: SCNNode?, _ aspect: Double) -> SCNMatrix4 {
    let size = CGSize(width: aspect, height: 1)
    let projection = node?.camera?.projectionTransform(withViewportSize: size) ?? SCNMatrix4(rows: CameraModel().projection(aspectRatio: aspect))
    guard let node else { return projection }
    // Where a node was put is known to more places than where it's shown, which matters far from the middle.
    let world = shownWorld(node), own = node.worldTransform
    let isAlike = zip([world.m11, world.m22, world.m33, world.m41, world.m42, world.m43], [own.m11, own.m22, own.m33, own.m41, own.m42, own.m43])
        .allSatisfy { abs($0 - $1) <= 1e-5 * max(1, abs($1)) }
    return SCNMatrix4Mult(SCNMatrix4Invert(isAlike ? own : world), projection)
}
