import AppKit
import SceneKitPrivate

// Scenes the engine has read from files, as the program's objects.

private final class SceneMaker {

    private let directory: URL?
    private var geometries: [ObjectIdentifier: SCNGeometry] = [:]
    private var materials: [ObjectIdentifier: SCNMaterial] = [:]

    init(directory: URL?) { self.directory = directory }

    func fill(_ scene: SCNScene, from engine: EngineScene) {
        let root = scene.rootNode, source = engine.rootNode
        copy(source, to: root)
        for child in source.childNodes { root.addChildNode(node(child)) }
        if let contents = contents(engine.background.contents) { scene.background.contents = contents }
        if let contents = contents(engine.lightingEnvironment.contents) { scene.lightingEnvironment.contents = contents }
    }

    private func node(_ engine: EngineNode) -> SCNNode {
        let node = SCNNode()
        copy(engine, to: node)
        for child in engine.childNodes { node.addChildNode(self.node(child)) }
        return node
    }

    private func copy(_ engine: EngineNode, to node: SCNNode) {
        node.name = engine.name
        node.simdPivot = engine.simdPivot
        node.simdPosition = engine.simdPosition
        node.simdOrientation = engine.simdOrientation
        node.simdScale = engine.simdScale
        node.isHidden = engine.isHidden
        node.opacity = engine.opacity
        node.renderingOrder = engine.renderingOrder
        node.castsShadow = engine.castsShadow
        node.geometry = engine.geometry.map(geometry)
        node.light = engine.light.map(light)
        node.camera = engine.camera.map(camera)
    }

    private func geometry(_ engine: EngineGeometry) -> SCNGeometry {
        if let known = geometries[ObjectIdentifier(engine)] { return known }
        let read = ReadGeometry(engine)
        let sources = read.sources.map { source in
            let data = source.values.withUnsafeBytes { Data($0) }
            return SCNGeometrySource(data: data, semantic: .init(rawValue: source.semantic), vectorCount: .init(source.values.count / source.components),
                                     usesFloatComponents: true, componentsPerVector: .init(source.components), bytesPerComponent: 4, dataOffset: 0,
                                     dataStride: .init(source.components * 4))
        }
        let elements = read.elements.map { element in
            SCNGeometryElement(data: element.indices.withUnsafeBytes { Data($0) }, primitiveType: .init(rawValue: element.primitive) ?? .triangles,
                               primitiveCount: .init(element.primitiveCount), bytesPerIndex: 4)
        }
        let made = SCNGeometry(sources: sources, elements: elements)
        made.name = engine.name
        // Elements take materials by their order here, and by number there.
        let known = engine.materials
        if !known.isEmpty { made.materials = read.elements.isEmpty ? known.map(material) : read.elements.map { material(known[$0.material % known.count]) } }
        geometries[ObjectIdentifier(engine)] = made
        return made
    }

    private func light(_ engine: EngineLight) -> SCNLight {
        let light = SCNLight()
        light.name = engine.name
        light.type = .init(rawValue: engine.type.rawValue)
        if let color = contents(engine.color) { light.color = color }
        light.intensity = engine.intensity
        light.temperature = engine.temperature
        light.castsShadow = engine.castsShadow
        light.attenuationStartDistance = engine.attenuationStartDistance
        light.attenuationEndDistance = engine.attenuationEndDistance.isFinite ? engine.attenuationEndDistance : 0
        light.attenuationFalloffExponent = engine.attenuationFalloffExponent
        light.spotInnerAngle = engine.spotInnerAngle
        light.spotOuterAngle = engine.spotOuterAngle
        return light
    }

    private func camera(_ engine: EngineCamera) -> SCNCamera {
        let camera = SCNCamera()
        camera.name = engine.name
        camera.projectionDirection = .init(rawValue: engine.projectionDirection.rawValue) ?? .vertical
        camera.fieldOfView = engine.fieldOfView
        camera.zNear = engine.zNear
        camera.zFar = engine.zFar
        camera.usesOrthographicProjection = engine.usesOrthographicProjection
        camera.orthographicScale = engine.orthographicScale
        return camera
    }

    private func material(_ engine: EngineMaterial) -> SCNMaterial {
        if let known = materials[ObjectIdentifier(engine)] { return known }
        let made = SCNMaterial()
        made.name = engine.name
        made.lightingModel = .init(rawValue: engine.lightingModel.rawValue)
        copy(engine.diffuse, to: made.diffuse)
        copy(engine.specular, to: made.specular)
        copy(engine.emission, to: made.emission)
        copy(engine.transparent, to: made.transparent)
        copy(engine.normal, to: made.normal)
        copy(engine.ambientOcclusion, to: made.ambientOcclusion)
        copy(engine.metalness, to: made.metalness)
        copy(engine.roughness, to: made.roughness)
        copy(engine.multiply, to: made.multiply)
        copy(engine.reflective, to: made.reflective)
        copy(engine.selfIllumination, to: made.selfIllumination)
        copy(engine.displacement, to: made.displacement)
        if engine.ambient.contents != nil {
            made.locksAmbientWithDiffuse = false
            copy(engine.ambient, to: made.ambient)
        }
        made.shininess = engine.shininess
        made.transparency = engine.transparency
        made.isDoubleSided = engine.isDoubleSided
        made.cullMode = .init(rawValue: engine.cullMode.rawValue) ?? .back
        made.blendMode = .init(rawValue: engine.blendMode.rawValue) ?? .alpha
        made.writesToDepthBuffer = engine.writesToDepthBuffer
        made.readsFromDepthBuffer = engine.readsFromDepthBuffer
        materials[ObjectIdentifier(engine)] = made
        return made
    }

    private func copy(_ engine: EngineMaterialProperty, to slot: SCNMaterialProperty) {
        guard let contents = contents(engine.contents) else { return }
        slot.contents = contents
        slot.intensity = engine.intensity
        slot.wrapS = .init(rawValue: engine.wrapS.rawValue) ?? .clamp
        slot.wrapT = .init(rawValue: engine.wrapT.rawValue) ?? .clamp
        slot.minificationFilter = .init(rawValue: engine.minificationFilter.rawValue) ?? .linear
        slot.magnificationFilter = .init(rawValue: engine.magnificationFilter.rawValue) ?? .linear
        slot.mipFilter = .init(rawValue: engine.mipFilter.rawValue) ?? .none
        slot.mappingChannel = .init(engine.mappingChannel)
        let transform = SCNMatrix4(simd_float4x4(engine: engine.contentsTransform))
        if !SCNMatrix4IsIdentity(transform) { slot.contentsTransform = transform }
    }

    private func contents(_ contents: Any?) -> Any? {
        switch contents {
        case let color as SIMD4<Float>:
            let c = encodedColor(color)
            return NSColor(srgbRed: CGFloat(c.x), green: CGFloat(c.y), blue: CGFloat(c.z), alpha: CGFloat(c.w))
        case let number as Float: return NSNumber(value: number)
        case let image as EngineImage: return picture(image)
        case let name as String:
            // A file named in another is looked for beside it.
            guard let directory, !name.hasPrefix("/") else { return URL(fileURLWithPath: name) }
            return directory.appendingPathComponent(name)
        case let url as URL: return url
        default: return nil
        }
    }

    private func picture(_ image: EngineImage) -> NSImage? {
        let info: CGBitmapInfo, bits: Int
        var space = CGColorSpace(name: CGColorSpace.sRGB)!
        switch image.format {
        case .rgba8: (info, bits) = (CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue), 32)
        case .bgra8: (info, bits) = ([CGBitmapInfo(rawValue: CGImageAlphaInfo.first.rawValue), .byteOrder32Little], 32)
        case .argb8: (info, bits) = (CGBitmapInfo(rawValue: CGImageAlphaInfo.first.rawValue), 32)
        case .rgb8: (info, bits) = (CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), 24)
        case .rgb555: (info, bits) = (CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipFirst.rawValue), 16)
        case .r8:
            (info, bits) = (CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), 8)
            space = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
        case .rgba32Float: (info, bits) = ([CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue), .floatComponents, .byteOrder32Little], 128)
        }
        let depth = bits == 128 ? 32 : bits == 16 ? 5 : 8
        guard let data = CGDataProvider(data: Data(image.pixels) as CFData),
              let made = CGImage(width: image.width, height: image.height, bitsPerComponent: depth, bitsPerPixel: bits, bytesPerRow: image.bytesPerRow,
                                 space: space, bitmapInfo: info, provider: data, decode: nil, shouldInterpolate: true, intent: .defaultIntent) else { return nil }
        return NSImage(cgImage: made, size: NSSize(width: image.width, height: image.height))
    }
}

// MARK: What Objective-C calls

@_cdecl("SCNXReadScene")
func readScene(_ url: NSURL?, _ data: NSData, _ scene: SCNScene, _ error: AutoreleasingUnsafeMutablePointer<NSError?>?) -> ObjCBool {
    do {
        let url = url as URL?
        SceneMaker(directory: url?.deletingLastPathComponent()).fill(scene, from: try readEngineScene([UInt8](data as Data), url: url))
        return true
    } catch let failure {
        error?.pointee = NSError(domain: NSCocoaErrorDomain, code: NSFileReadCorruptFileError, userInfo: [NSDebugDescriptionErrorKey: "\(failure)"])
        return false
    }
}

@_cdecl("SCNXReadableExtensions")
func readableExtensions() -> Unmanaged<NSArray> { .passRetained(engineSceneExtensions as NSArray) }
