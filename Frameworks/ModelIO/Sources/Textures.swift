import CoreGraphics
import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel
import simd

// Textures. Each object holds the engine's texture of the matching class, which makes, flips and mips the texels.

private let texturePeers = Peers<MDLTexture>()

@objc @implementation extension MDLTexture {
    @nonobjc final var held: ModelTexture?
    /// Whether the program says it is a cube, once it does.
    @nonobjc final var cube: Bool?
    /// Mip levels made here and not by the engine: a prefiltered cube's, from the top-left.
    @nonobjc final var ownLevels: [[UInt8]] = []

    override init() { super.init() }

    init(data pixelData: Data?, topLeftOrigin: Bool, name: String?, dimensions: vector_int2, rowStride: Int, channelCount: UInt,
         channelEncoding: MDLTextureChannelEncoding, isCube: Bool) {
        super.init()
        hold(ModelTexture(data: [UInt8](pixelData ?? Data()), topLeftOrigin: topLeftOrigin, name: name ?? "", dimensions: dimensions,
                          rowStride: rowStride, channelCount: Int(channelCount), channelEncoding: TextureChannelEncoding(channelEncoding),
                          isCube: isCube))
    }

    @objc(irradianceTextureCubeWithTexture:name:dimensions:) class func irradianceTextureCube(with texture: MDLTexture, name: String?, dimensions: vector_int2) -> Self {
        unsafeDowncast(irradiance(texture, name, dimensions, roughness: nil), to: Self.self)
    }

    @objc(irradianceTextureCubeWithTexture:name:dimensions:roughness:) class func irradianceTextureCube(with texture: MDLTexture, name: String?, dimensions: vector_int2, roughness: Float) -> Self {
        unsafeDowncast(irradiance(texture, name, dimensions, roughness: roughness), to: Self.self)
    }

    var name: String { get { engine.name } set { engine.name = newValue } }
    var dimensions: vector_int2 { engine.dimensions }
    var rowStride: Int { engine.rowStride }
    var channelCount: UInt { UInt(engine.channelCount) }
    var mipLevelCount: UInt { UInt(max(engine.mipLevelCount, ownLevels.count)) }
    var channelEncoding: MDLTextureChannelEncoding {
        engine.channelEncoding.flatMap { MDLTextureChannelEncoding(rawValue: $0.rawValue) } ?? MDLTextureChannelEncoding(rawValue: 0)!
    }
    var isCube: Bool { get { cube ?? engine.isCube } set { cube = newValue } }
    var hasAlphaValues: Bool { get { engine.hasAlphaValues } set { engine.hasAlphaValues = newValue } }

    func texelDataWithTopLeftOrigin() -> Data? { engine.texelDataWithTopLeftOrigin().map { Data($0) } }
    func texelDataWithBottomLeftOrigin() -> Data? { engine.texelDataWithBottomLeftOrigin().map { Data($0) } }
    func texelDataWithTopLeftOrigin(atMipLevel level: Int, create: Bool) -> Data? {
        texels(level, create: create).map { Data($0) }
    }
    func texelDataWithBottomLeftOrigin(atMipLevel level: Int, create: Bool) -> Data? {
        guard ownLevels.indices.contains(level) else {
            return engine.texelDataWithBottomLeftOrigin(atMipLevel: level, create: create).map { Data($0) }
        }
        let texels = ownLevels[level], stride = max(texels.count / max(Int(dimensions.y) >> level, 1), 1)
        return Data(Swift.stride(from: texels.count - stride, through: 0, by: -stride).flatMap { texels[$0..<($0 + stride)] })
    }

    func imageFromTexture() -> Unmanaged<CGImage>? { imageFromTexture(atLevel: 0) }
    func imageFromTexture(atLevel level: UInt) -> Unmanaged<CGImage>? {
        engine.imageFromTexture(atLevel: Int(level))?.image.map { Unmanaged.passRetained($0).autorelease() }
    }

    /// Writes the texture as a PNG file, whatever type is asked for.
    @objc(writeToURL:) func write(to URL: URL) -> Bool { engine.write(to: URL) }
    @objc(writeToURL:level:) func write(to URL: URL, level: UInt) -> Bool { levelTexture(level)?.write(to: URL) ?? false }
    @objc(writeToURL:type:) func write(to nsurl: URL, type: CFString) -> Bool { write(to: nsurl) }
    @objc(writeToURL:type:level:) func write(to nsurl: URL, type: CFString, level: UInt) -> Bool { write(to: nsurl, level: level) }
}

extension TextureChannelEncoding {
    init(_ encoding: MDLTextureChannelEncoding) { self = TextureChannelEncoding(rawValue: encoding.rawValue) ?? .uInt8 }
}

// Factory methods that Swift imports as initializers. They are class methods here, as a program calls them.
extension MDLTexture {
    @objc(textureNamed:) class func image(_ name: String) -> MDLTexture? { named(name, bundle: nil) }
    @objc(textureNamed:bundle:) class func image(_ name: String, bundle: Bundle?) -> MDLTexture? { named(name, bundle: bundle) }
    @objc(textureNamed:assetResolver:) class func image(_ name: String, assetResolver: any MDLAssetResolver) -> MDLTexture? {
        assetResolver.resolved(name).flatMap(ModelTexture.image).map(peer)
    }
    @objc(textureCubeWithImagesNamed:) class func cubeOfImages(_ names: [String]) -> MDLTexture? { cube(names, bundle: nil) }
    @objc(textureCubeWithImagesNamed:bundle:) class func cubeOfImages(_ names: [String], bundle: Bundle?) -> MDLTexture? {
        cube(names, bundle: bundle)
    }
}

extension MDLTexture {
    /// The engine's texture; an empty one until there is another.
    final var engine: ModelTexture {
        if let held { return held }
        let made = ModelTexture()
        hold(made)
        return made
    }

    final func hold(_ texture: ModelTexture) {
        held = texture
        texturePeers.register(self, for: texture)
    }

    /// The object of an engine texture, of the class that matches it.
    static func peer(of engine: ModelTexture) -> MDLTexture {
        if let peer = texturePeers.peer(of: engine, holds: { $0.held === engine }) { return peer }
        let peer = switch engine {
        case is ModelURLTexture: MDLURLTexture()
        case is ModelCheckerboardTexture: MDLCheckerboardTexture()
        case is ModelColorSwatchTexture: MDLColorSwatchTexture()
        case is ModelNoiseTexture: MDLNoiseTexture()
        case is ModelNormalMapTexture: MDLNormalMapTexture()
        case is ModelSkyCubeTexture: MDLSkyCubeTexture()
        default: MDLTexture()
        }
        peer.hold(engine)
        return peer
    }

    /// A mip level's texels from the top-left.
    private final func texels(_ level: Int, create: Bool) -> [UInt8]? {
        ownLevels.indices.contains(level) ? ownLevels[level] : engine.texelDataWithTopLeftOrigin(atMipLevel: level, create: create)
    }

    /// A mip level as a texture of its own.
    private final func levelTexture(_ level: UInt) -> ModelTexture? {
        if level == 0 { return engine }
        guard let texels = texels(Int(level), create: true), let encoding = engine.channelEncoding
        else { return nil }
        let size = SIMD2(max(engine.dimensions.x >> Int32(level), 1), max(engine.dimensions.y >> Int32(level), 1))
        return ModelTexture(data: texels, topLeftOrigin: true, name: name, dimensions: size,
                            rowStride: Int(size.x) * engine.channelCount * encoding.bytesPerChannel, channelCount: engine.channelCount,
                            channelEncoding: encoding, isCube: false)
    }

    /// An image file of a bundle, the main one if none is given, else the one at the path `name`.
    private static func named(_ name: String, bundle: Bundle?) -> MDLTexture? {
        guard !name.isEmpty else { return nil }
        let inBundle = (bundle ?? .main).url(forResource: name, withExtension: nil)
        return (inBundle.flatMap(ModelTexture.image) ?? ModelTexture.image(contentsOf: URL(fileURLWithPath: name))).map(peer)
    }

    // QUIRK: one name is a whole cube in one image, which keeps the name; six are its faces; another count is a range
    // exception; and six images that can't be read make an empty cube. Seen on macOS 27.0; pinned by testTextures in
    // Tests/main.swift.
    private static func cube(_ names: [String], bundle: Bundle?) -> MDLTexture? {
        if names.count == 1 {
            guard let whole = named(names[0], bundle: bundle) else { return nil }
            whole.name = names[0]
            whole.isCube = true
            return whole
        }
        guard names.count >= 6 else {
            NSException(name: .rangeException, reason: "A cube texture needs one image or six, not \(names.count).").raise()
            return nil
        }
        let faces = names.prefix(6).compactMap { named($0, bundle: bundle)?.engine }
        return peer(of: CubeMaps.cube(faces: faces) ?? ModelTexture(data: [], topLeftOrigin: true, name: "", dimensions: .zero, rowStride: 0,
                                                                    channelCount: 4, channelEncoding: .uInt8, isCube: true))
    }

    private static func irradiance(_ texture: MDLTexture, _ name: String?, _ dimensions: vector_int2, roughness: Float?) -> MDLTexture {
        let empty = ModelTexture(data: [], topLeftOrigin: true, name: name ?? "", dimensions: .zero, rowStride: 0, channelCount: 4,
                                 channelEncoding: .uInt8, isCube: true)
        if let roughness {
            return peer(of: CubeMaps.irradiance(texture.engine, name: name ?? "", dimensions: dimensions, roughness: roughness) ?? empty)
        }
        guard let made = CubeMaps.irradianceLevels(texture.engine, name: name ?? "", dimensions: dimensions) else { return peer(of: empty) }
        let object = peer(of: made.texture)
        object.ownLevels = made.levels
        return object
    }
}

@objc @implementation extension MDLURLTexture {
    @objc(initWithURL:name:) init(url URL: URL, name: String?) {
        super.init()
        hold(ModelURLTexture(url: URL, name: name ?? ""))
    }

    override init() { super.init() }

    /// The file. A new one is read when its texels are next asked for.
    @objc(URL) var url: URL {
        get { (engine as? ModelURLTexture)?.url ?? URL(fileURLWithPath: "") }
        set { hold(ModelURLTexture(url: newValue, name: name)) }
    }
}

@objc @implementation extension MDLCheckerboardTexture {
    init(divisions: Float, name: String?, dimensions: vector_int2, channelCount: Int32, channelEncoding: MDLTextureChannelEncoding,
         color1: CGColor, color2: CGColor) {
        super.init()
        hold(ModelCheckerboardTexture(divisions: divisions, name: name ?? "", dimensions: dimensions, channelCount: Int(channelCount),
                                      channelEncoding: TextureChannelEncoding(channelEncoding),
                                      color1: color1.engine ?? SIMD4(0, 0, 0, 1), color2: color2.engine ?? SIMD4(1, 1, 1, 1)))
    }

    override init() { super.init() }

    var divisions: Float { get { board?.divisions ?? 0 } set { board?.divisions = newValue } }
    var color1: CGColor? {
        get { board.map { CGColor.make($0.color1) } }
        set { if let color = newValue?.engine { board?.color1 = color } }
    }
    var color2: CGColor? {
        get { board.map { CGColor.make($0.color2) } }
        set { if let color = newValue?.engine { board?.color2 = color } }
    }
}

extension MDLCheckerboardTexture {
    private final var board: ModelCheckerboardTexture? { engine as? ModelCheckerboardTexture }
}

@objc @implementation extension MDLColorSwatchTexture {
    init(colorTemperatureGradientFrom colorTemperature1: Float, toColorTemperature colorTemperature2: Float, name: String?,
         textureDimensions: vector_int2) {
        super.init()
        hold(ModelColorSwatchTexture(colorTemperatureGradientFrom: colorTemperature1, toColorTemperature: colorTemperature2, name: name,
                                     textureDimensions: textureDimensions))
    }

    @objc(initWithColorGradientFrom:toColor:name:textureDimensions:) init(colorGradientFrom color1: CGColor, to color2: CGColor, name: String?, textureDimensions: vector_int2) {
        super.init()
        hold(ModelColorSwatchTexture(colorGradientFrom: color1.engine ?? SIMD4(0, 0, 0, 1), to: color2.engine ?? SIMD4(1, 1, 1, 1),
                                     name: name, textureDimensions: textureDimensions))
    }

    override init() { super.init() }
}

@objc @implementation extension MDLNoiseTexture {
    @objc(initVectorNoiseWithSmoothness:name:textureDimensions:channelEncoding:) init(vectorNoiseWithSmoothness smoothness: Float, name: String?, textureDimensions: vector_int2,
         channelEncoding: MDLTextureChannelEncoding) {
        super.init()
        hold(ModelNoiseTexture(vectorNoiseWithSmoothness: smoothness, name: name, textureDimensions: textureDimensions,
                               channelEncoding: TextureChannelEncoding(channelEncoding)))
    }

    @objc(initScalarNoiseWithSmoothness:name:textureDimensions:channelCount:channelEncoding:grayscale:) init(scalarNoiseWithSmoothness smoothness: Float, name: String?, textureDimensions: vector_int2, channelCount: Int32,
         channelEncoding: MDLTextureChannelEncoding, grayscale: Bool) {
        super.init()
        hold(ModelNoiseTexture(scalarNoiseWithSmoothness: smoothness, name: name, textureDimensions: textureDimensions,
                               channelCount: Int(channelCount), channelEncoding: TextureChannelEncoding(channelEncoding),
                               grayscale: grayscale))
    }

    @objc(initCellularNoiseWithFrequency:name:textureDimensions:channelEncoding:) init(cellularNoiseWithFrequency frequency: Float, name: String?, textureDimensions: vector_int2,
         channelEncoding: MDLTextureChannelEncoding) {
        super.init()
        hold(ModelNoiseTexture(cellularNoiseWithFrequency: frequency, name: name, textureDimensions: textureDimensions,
                               channelEncoding: TextureChannelEncoding(channelEncoding)))
    }

    override init() { super.init() }
}

@objc @implementation extension MDLNormalMapTexture {
    @objc(initByGeneratingNormalMapWithTexture:name:smoothness:contrast:) init(byGeneratingNormalMapWith sourceTexture: MDLTexture, name: String?, smoothness: Float, contrast: Float) {
        super.init()
        hold(ModelNormalMapTexture(byGeneratingNormalMapWith: sourceTexture.engine, name: name, smoothness: smoothness,
                                   contrast: contrast))
    }

    override init() { super.init() }
}

@objc @implementation extension MDLSkyCubeTexture {
    convenience init(name: String?, channelEncoding: MDLTextureChannelEncoding, textureDimensions: vector_int2, turbidity: Float,
                     sunElevation: Float, upperAtmosphereScattering: Float, groundAlbedo: Float) {
        self.init(name: name, channelEncoding: channelEncoding, textureDimensions: textureDimensions, turbidity: turbidity,
                  sunElevation: sunElevation, sunAzimuth: 0, upperAtmosphereScattering: upperAtmosphereScattering, groundAlbedo: groundAlbedo)
    }

    init(name: String?, channelEncoding: MDLTextureChannelEncoding, textureDimensions: vector_int2, turbidity: Float, sunElevation: Float,
         sunAzimuth: Float, upperAtmosphereScattering: Float, groundAlbedo: Float) {
        super.init()
        let made = ModelSkyCubeTexture(name: name, channelEncoding: TextureChannelEncoding(channelEncoding),
                                       textureDimensions: textureDimensions, turbidity: turbidity, sunElevation: sunElevation,
                                       upperAtmosphereScattering: upperAtmosphereScattering, groundAlbedo: groundAlbedo)
        if sunAzimuth != 0 {
            made.sunAzimuth = sunAzimuth
            made.updateTexture()
        }
        hold(made)
    }

    override init() { super.init() }

    @objc(updateTexture) func update() { sky?.updateTexture() }

    var turbidity: Float { get { sky?.turbidity ?? 0 } set { sky?.turbidity = newValue } }
    var sunElevation: Float { get { sky?.sunElevation ?? 0 } set { sky?.sunElevation = newValue } }
    var sunAzimuth: Float { get { sky?.sunAzimuth ?? 0 } set { sky?.sunAzimuth = newValue } }
    var upperAtmosphereScattering: Float { get { sky?.upperAtmosphereScattering ?? 0 } set { sky?.upperAtmosphereScattering = newValue } }
    var groundAlbedo: Float { get { sky?.groundAlbedo ?? 0 } set { sky?.groundAlbedo = newValue } }
    var horizonElevation: Float { get { sky?.horizonElevation ?? 0 } set { sky?.horizonElevation = newValue } }
    var gamma: Float { get { sky?.gamma ?? 0 } set { sky?.gamma = newValue } }
    var exposure: Float { get { sky?.exposure ?? 0 } set { sky?.exposure = newValue } }
    var brightness: Float { get { sky?.brightness ?? 0 } set { sky?.brightness = newValue } }
    var contrast: Float { get { sky?.contrast ?? 0 } set { sky?.contrast = newValue } }
    var saturation: Float { get { sky?.saturation ?? 0 } set { sky?.saturation = newValue } }
    var highDynamicRangeCompression: vector_float2 {
        get { sky?.highDynamicRangeCompression ?? .zero }
        set { sky?.highDynamicRangeCompression = newValue }
    }
    var groundColor: CGColor? {
        get { (sky?.groundColor).map { CGColor.make($0) } }
        set { sky?.groundColor = newValue?.engine }
    }
}

extension MDLSkyCubeTexture {
    private final var sky: ModelSkyCubeTexture? { engine as? ModelSkyCubeTexture }
}
