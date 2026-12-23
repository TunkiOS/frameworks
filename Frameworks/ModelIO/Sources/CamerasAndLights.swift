import CoreGraphics
import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel
import simd

// Cameras and lights. The engine's camera or light of the matching class holds the values, projects and lights.

@objc @implementation extension MDLCamera {
    @nonobjc final var held: ModelCamera?

    override init() { super.init() }

    var projection: MDLCameraProjection {
        get { MDLCameraProjection(rawValue: camera.projection.rawValue) ?? .perspective }
        set { camera.projection = CameraProjection(rawValue: newValue.rawValue) ?? .perspective }
    }
    var nearVisibilityDistance: Float { get { camera.nearVisibilityDistance } set { camera.nearVisibilityDistance = newValue } }
    var farVisibilityDistance: Float { get { camera.farVisibilityDistance } set { camera.farVisibilityDistance = newValue } }
    var worldToMetersConversionScale: Float { get { camera.worldToMetersConversionScale } set { camera.worldToMetersConversionScale = newValue } }
    var barrelDistortion: Float { get { camera.barrelDistortion } set { camera.barrelDistortion = newValue } }
    var fisheyeDistortion: Float { get { camera.fisheyeDistortion } set { camera.fisheyeDistortion = newValue } }
    var opticalVignetting: Float { get { camera.opticalVignetting } set { camera.opticalVignetting = newValue } }
    var chromaticAberration: Float { get { camera.chromaticAberration } set { camera.chromaticAberration = newValue } }
    var focalLength: Float { get { camera.focalLength } set { camera.focalLength = newValue } }
    var focusDistance: Float { get { camera.focusDistance } set { camera.focusDistance = newValue } }
    var fieldOfView: Float { get { camera.fieldOfView } set { camera.fieldOfView = newValue } }
    var fStop: Float { get { camera.fStop } set { camera.fStop = newValue } }
    var maximumCircleOfConfusion: Float { get { camera.maximumCircleOfConfusion } set { camera.maximumCircleOfConfusion = newValue } }
    var sensorVerticalAperture: Float { get { camera.sensorVerticalAperture } set { camera.sensorVerticalAperture = newValue } }
    var sensorAspect: Float { get { camera.sensorAspect } set { camera.sensorAspect = newValue } }
    var sensorEnlargement: vector_float2 { get { camera.sensorEnlargement } set { camera.sensorEnlargement = newValue } }
    var sensorShift: vector_float2 { get { camera.sensorShift } set { camera.sensorShift = newValue } }
    var flash: vector_float3 { get { camera.flash } set { camera.flash = newValue } }
    var exposureCompression: vector_float2 { get { camera.exposureCompression } set { camera.exposureCompression = newValue } }
    var exposure: vector_float3 { get { camera.exposure } set { camera.exposure = newValue } }
    var shutterOpenInterval: TimeInterval { get { camera.shutterOpenInterval } set { camera.shutterOpenInterval = newValue } }
    var apertureBladeCount: UInt {
        get { UInt(camera.apertureBladeCount) }
        set { camera.apertureBladeCount = Int(newValue) }
    }

    var projectionMatrix: matrix_float4x4 { camera.projectionMatrix }

    func ray(to pixel: vector_int2, forViewPort size: vector_int2) -> vector_float3 { camera.ray(to: pixel, viewport: size) }
    func look(at focusPosition: vector_float3) { move { $0.look(at: focusPosition) } }
    func look(at focusPosition: vector_float3, from cameraPosition: vector_float3) {
        move { $0.look(at: focusPosition, from: cameraPosition) }
    }
    func frameBoundingBox(_ boundingBox: MDLAxisAlignedBoundingBox, setNearAndFar: Bool) {
        move { $0.frameBoundingBox(boundingBox.engine, setNearAndFar: setNearAndFar) }
    }

    // QUIRK: the opening is a hard-edged disc, or with blades a regular polygon with a corner to the right, white in an
    // opaque eight-bit picture named "bokeh". Seen on macOS 27.0; pinned by testCameras in Tests/main.swift.
    func bokehKernel(withSize size: vector_int2) -> MDLTexture {
        MDLTexture.peer(of: Bokeh.kernel(size: size, bladeCount: camera.apertureBladeCount))
    }
}

extension MDLCamera {
    /// The object, with an engine's camera as its own.
    final func holding(_ engine: ModelCamera) -> Self {
        held = engine
        return self
    }

    final var camera: ModelCamera {
        if let held { return held }
        let made = self is MDLStereoscopicCamera ? ModelStereoscopicCamera() : ModelCamera()
        held = made
        return made
    }

    /// Lets the engine move the camera from its present transform, and keeps the transform it leaves.
    fileprivate final func move(_ body: (ModelCamera) -> Void) {
        let current = transform
        camera.transform = current.map(engineTransform)
        body(camera)
        if current == nil, let made = camera.transform as? ModelTransform { transform = MDLTransform(engine: made) }
    }
}

@objc @implementation extension MDLStereoscopicCamera {
    var interPupillaryDistance: Float { get { stereo.interPupillaryDistance } set { stereo.interPupillaryDistance = newValue } }
    var leftVergence: Float { get { stereo.leftVergence } set { stereo.leftVergence = newValue } }
    var rightVergence: Float { get { stereo.rightVergence } set { stereo.rightVergence = newValue } }
    var overlap: Float { get { stereo.overlap } set { stereo.overlap = newValue } }
    var leftViewMatrix: matrix_float4x4 { stereo.leftViewMatrix }
    var rightViewMatrix: matrix_float4x4 { stereo.rightViewMatrix }
    var leftProjectionMatrix: matrix_float4x4 { stereo.leftProjectionMatrix }
    var rightProjectionMatrix: matrix_float4x4 { stereo.rightProjectionMatrix }
}

extension MDLStereoscopicCamera {
    private final var stereo: ModelStereoscopicCamera { camera as! ModelStereoscopicCamera }
}

// MARK: - Lights

@objc @implementation extension MDLLight {
    @nonobjc final var held: ModelLight?

    override init() { super.init() }

    var lightType: MDLLightType {
        get { MDLLightType(rawValue: light.lightType.rawValue) ?? .unknown }
        set { light.lightType = LightType(rawValue: newValue.rawValue) ?? .unknown }
    }
    var colorSpace: String { get { light.colorSpace } set { light.colorSpace = newValue } }

    func irradiance(atPoint point: vector_float3) -> Unmanaged<CGColor> {
        Unmanaged.passRetained(CGColor.make(light.irradiance(at: point))).autorelease()
    }

    func irradiance(atPoint point: vector_float3, colorSpace: CGColorSpace) -> Unmanaged<CGColor> {
        let color = CGColor.make(light.irradiance(at: point))
        return Unmanaged.passRetained(color.converted(to: colorSpace, intent: .defaultIntent, options: nil) ?? color).autorelease()
    }
}

extension MDLLight {
    /// The object, with an engine's light as its own.
    final func holding(_ engine: ModelLight) -> Self {
        held = engine
        return self
    }

    /// The engine's light, of the class that matches this one's.
    final var light: ModelLight {
        if let held { return held }
        let made: ModelLight = switch self {
        case is MDLLightProbe: LightProbe(reflectiveTexture: nil, irradianceTexture: nil)
        case is MDLPhotometricLight: PhotometricLight()
        case is MDLAreaLight: AreaLight()
        case is MDLPhysicallyPlausibleLight: PhysicallyPlausibleLight()
        default: ModelLight()
        }
        held = made
        return made
    }
}

@objc @implementation extension MDLPhysicallyPlausibleLight {
    /// The color as last read or set, so a program gets the object it gave.
    @nonobjc final var colorObject: CGColor?

    override init() { super.init() }

    var color: CGColor? {
        get {
            if colorObject == nil { colorObject = CGColor.make(plausible.color) }
            return colorObject
        }
        set {
            guard let value = newValue?.engine else { return }
            plausible.color = value
            colorObject = newValue
        }
    }

    func setColorByTemperature(_ temperature: Float) {
        plausible.setColor(temperature: temperature)
        colorObject = nil
    }

    var lumens: Float { get { plausible.lumens } set { plausible.lumens = newValue } }
    var innerConeAngle: Float { get { plausible.innerConeAngle } set { plausible.innerConeAngle = newValue } }
    var outerConeAngle: Float { get { plausible.outerConeAngle } set { plausible.outerConeAngle = newValue } }
    var attenuationStartDistance: Float { get { plausible.attenuationStartDistance } set { plausible.attenuationStartDistance = newValue } }
    var attenuationEndDistance: Float { get { plausible.attenuationEndDistance } set { plausible.attenuationEndDistance = newValue } }
}

extension MDLPhysicallyPlausibleLight {
    private final var plausible: PhysicallyPlausibleLight { light as! PhysicallyPlausibleLight }
}

@objc @implementation extension MDLAreaLight {
    var areaRadius: Float { get { area.areaRadius } set { area.areaRadius = newValue } }
    var superEllipticPower: vector_float2 { get { area.superEllipticPower } set { area.superEllipticPower = newValue } }
    var aspect: Float { get { area.aspect } set { area.aspect = newValue } }
}

extension MDLAreaLight {
    private final var area: AreaLight { light as! AreaLight }
}

@objc @implementation extension MDLPhotometricLight {
    /// The light of the IES profile at the URL. QUIRK: a URL without a profile makes a light too, with the default values.
    /// Seen on macOS 27.0; pinned by testLights in Tests/main.swift.
    @objc(initWithIESProfile:) init?(iesProfile URL: URL) {
        super.init()
        held = PhotometricLight(iesProfile: URL)
    }

    override init() { super.init() }

    var lightCubeMap: MDLTexture? { photometric.lightCubeMap.map(MDLTexture.peer) }
    var sphericalHarmonicsLevel: UInt { UInt(photometric.sphericalHarmonicsLevel) }
    var sphericalHarmonicsCoefficients: Data? { (photometric.sphericalHarmonicsCoefficients ?? []).data }

    func generateCubemap(fromLight textureSize: UInt) { photometric.generateCubemap(fromLight: Int(textureSize)) }
    func generateSphericalHarmonics(fromLight sphericalHarmonicsLevel: UInt) {
        photometric.generateSphericalHarmonics(fromLight: Int(sphericalHarmonicsLevel))
    }
    func generateTexture(_ textureSize: UInt) -> MDLTexture { MDLTexture.peer(of: photometric.generateTexture(Int(textureSize))) }
}

extension MDLPhotometricLight {
    private final var photometric: PhotometricLight { light as! PhotometricLight }
}

// MARK: - Light probes

@objc @implementation extension MDLLightProbe {
    init(reflectiveTexture: MDLTexture?, irradianceTexture: MDLTexture?) {
        super.init()
        held = LightProbe(reflectiveTexture: reflectiveTexture?.engine, irradianceTexture: irradianceTexture?.engine)
    }

    override init() { super.init() }

    var reflectiveTexture: MDLTexture? { probe.reflectiveTexture.map(MDLTexture.peer) }
    var irradianceTexture: MDLTexture? { probe.irradianceTexture.map(MDLTexture.peer) }
    var sphericalHarmonicsLevel: UInt { UInt(probe.sphericalHarmonicsLevel) }
    var sphericalHarmonicsCoefficients: Data? { (probe.sphericalHarmonicsCoefficients ?? []).data }

    func generateSphericalHarmonics(fromIrradiance sphericalHarmonicsLevel: UInt) {
        probe.generateSphericalHarmonics(fromIrradiance: Int(min(sphericalHarmonicsLevel, 3)))
    }
}

extension MDLLightProbe {
    fileprivate final var probe: LightProbe { light as! LightProbe }
}

// Factory methods that Swift imports as initializers. They are class methods here, as a program calls them.
extension MDLLightProbe {
    @objc(lightProbeWithTextureSize:forLocation:lightsToConsider:objectsToConsider:reflectiveCubemap:irradianceCubemap:)
    class func baked(textureSize: Int, forLocation transform: MDLTransform, lightsToConsider: [MDLLight],
                     objectsToConsider: [MDLObject], reflectiveCubemap: MDLTexture?, irradianceCubemap: MDLTexture?) -> MDLLightProbe? {
        let scene = EngineScene()
        guard let made = LightProbe.lightProbe(textureSize: textureSize, location: ModelTransform(matrix: transform.engine.matrix),
                                               lightsToConsider: lightsToConsider.compactMap { scene.object(for: $0) as? ModelLight },
                                               objectsToConsider: objectsToConsider.map(scene.object),
                                               reflectiveCubemap: reflectiveCubemap?.engine,
                                               irradianceCubemap: irradianceCubemap?.engine) else { return nil }
        // QUIRK: the probe keeps an unnamed copy of the reflective cube map, not the texture it is given. Seen on macOS 27.0;
        // pinned by testLightProbes in Tests/main.swift.
        if let given = made.reflectiveTexture, let texels = given.texelDataWithTopLeftOrigin(), let encoding = given.channelEncoding {
            let copy = ModelTexture(data: texels, topLeftOrigin: true, name: "", dimensions: given.dimensions, rowStride: given.rowStride,
                                    channelCount: given.channelCount, channelEncoding: encoding, isCube: given.isCube)
            made.reflectiveTexture = copy
        }
        let probe = MDLLightProbe().holding(made)
        probe.name = made.name
        if let place = made.transform as? ModelTransform { probe.transform = MDLTransform(engine: place) }
        return probe
    }
}

/// A program's source of irradiance as the engine's.
final class PeerIrradianceSource: LightProbeIrradianceDataSource {
    let object: any MDLLightProbeIrradianceDataSource

    init(_ object: any MDLLightProbeIrradianceDataSource) { self.object = object }

    var boundingBox: BoundingBox {
        get { object.boundingBox.engine }
        set { object.boundingBox = MDLAxisAlignedBoundingBox(newValue) }
    }
    var sphericalHarmonicsLevel: Int { object.sphericalHarmonicsLevel.map { Int($0) } ?? 2 }
    func sphericalHarmonicsCoefficients(at position: SIMD3<Float>) -> [Float] {
        guard let data = object.sphericalHarmonicsCoefficients?(atPosition: position) else { return [] }
        return data.withUnsafeBytes { bytes in
            (0..<(bytes.count / 4)).map { bytes.loadUnaligned(fromByteOffset: $0 * 4, as: Float.self) }
        }
    }
}
