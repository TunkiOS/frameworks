import AppKit
import Foundation
import Metal
import MetalKitPrivate
import ModelIO

/// What the options of a load say.
private struct LoadOptions {
    private let given: [MTKTextureLoader.Option: Any]

    init(_ options: [MTKTextureLoader.Option: Any]?) { given = options ?? [:] }

    private func number(_ option: MTKTextureLoader.Option) -> NSNumber? { given[option] as? NSNumber }
    /// A layout or an origin, which a Swift program passes as a value of its own type.
    private func string(_ option: MTKTextureLoader.Option) -> String? { given[option].flatMap { $0 as AnyObject as? String } }

    var generatesMipmaps: Bool { number(.generateMipmaps)?.boolValue ?? false }
    var allocatesMipmaps: Bool { generatesMipmaps || number(.allocateMipmaps)?.boolValue ?? false }
    var sRGB: Bool? { number(.SRGB)?.boolValue }
    var isArray: Bool { number(.loadAsArray)?.boolValue ?? false }
    var isVerticalCube: Bool { string(.cubeLayout) == MTKTextureLoader.CubeLayout.vertical.rawValue }
    var usage: MTLTextureUsage { number(.textureUsage).map { MTLTextureUsage(rawValue: $0.uintValue) } ?? .shaderRead }
    var cacheMode: MTLCPUCacheMode { number(.textureCPUCacheMode).flatMap { MTLCPUCacheMode(rawValue: $0.uintValue) } ?? .defaultCache }

    var storageMode: MTLStorageMode {
        #if os(macOS)
        let usual = MTLStorageMode.managed
        #else
        let usual = MTLStorageMode.shared
        #endif
        return number(.textureStorageMode).flatMap { MTLStorageMode(rawValue: $0.uintValue) } ?? usual
    }

    // QUIRK: every origin that isn't the top left one, known or not, turns the picture around. Seen through the public methods on
    // macOS 27.0; testPicturesInMemory pins it.
    var isFlipped: Bool { given[.origin] != nil && string(.origin) != MTKTextureLoader.Origin.topLeft.rawValue }
}

@objc @implementation extension MTKTextureLoader {
    @nonobjc final let ownDevice: any MTLDevice
    @nonobjc final let queueLock = NSLock()
    /// Where private textures are filled and mipmaps are made, once one needs it.
    @nonobjc final var ownQueue: (any MTLCommandQueue)?

    init(device: any MTLDevice) {
        ownDevice = device
        super.init()
    }

    var device: any MTLDevice { ownDevice }

    // MARK: One texture

    @objc(newTextureWithContentsOfURL:options:error:)
    func newTexture(URL: URL, options: [MTKTextureLoader.Option: Any]? = nil) throws -> any MTLTexture {
        guard let data = try? Data(contentsOf: URL) else {
            throw textureError("There is no \(URL.lastPathComponent) at the given location")
        }
        var source = try TextureSource(file: data)
        source.label = URL.lastPathComponent
        return try texture(source, options)
    }

    @objc(newTextureWithData:options:error:)
    func newTexture(data: Data, options: [MTKTextureLoader.Option: Any]? = nil) throws -> any MTLTexture {
        try texture(TextureSource(file: data), options)
    }

    @objc(newTextureWithCGImage:options:error:)
    func newTexture(cgImage: CGImage, options: [MTKTextureLoader.Option: Any]? = nil) throws -> any MTLTexture {
        try texture(TextureSource(image: cgImage), options, usesFormatOptions: false)
    }

    @objc(newTextureWithMDLTexture:options:error:)
    func newTexture(texture: MDLTexture, options: [MTKTextureLoader.Option: Any]? = nil) throws -> any MTLTexture {
        try self.texture(TextureSource(texture: texture), options, usesFormatOptions: false)
    }

    @objc(newTextureWithName:scaleFactor:bundle:options:error:)
    func newTexture(name: String, scaleFactor: CGFloat, bundle: Bundle?, options: [MTKTextureLoader.Option: Any]? = nil) throws -> any MTLTexture {
        try newTexture(name: name, scaleFactor: scaleFactor, displayGamut: .sRGB, bundle: bundle, options: options)
    }

    @objc(newTextureWithName:scaleFactor:displayGamut:bundle:options:error:)
    func newTexture(name: String, scaleFactor: CGFloat, displayGamut: NSDisplayGamut, bundle: Bundle?,
                    options: [MTKTextureLoader.Option: Any]? = nil) throws -> any MTLTexture {
        guard let image = (bundle ?? .main).image(forResource: name) else {
            throw textureError("There is no image named \(name) in the bundle")
        }
        // The representation with the pixels a point has at this scale, or the one that is closest to it.
        func distance(_ representation: NSImageRep) -> CGFloat {
            abs(CGFloat(representation.pixelsWide) / max(representation.size.width, 1) - scaleFactor)
        }
        let representation = image.representations.min { distance($0) < distance($1) }
        guard let picture = representation?.cgImage(forProposedRect: nil, context: nil, hints: nil), let layout = PictureLayout(picture),
              let texels = picture.dataProvider?.data.flatMap({ layout.texels([UInt8]($0 as Data)) }) else {
            throw textureError("The image named \(name) can't be decoded")
        }
        var source = TextureSource(levels: [texels])
        source.isSRGB = picture.colorSpace?.isSRGB ?? false
        source.label = name
        return try texture(source, options)
    }

    // MARK: Several textures

    /// Loads each, with NSNull in place of those that fail, and the last failure.
    @nonobjc final func several<Item>(_ items: [Item], _ load: (Item) throws -> any MTLTexture) -> (textures: [any MTLTexture], error: NSError?) {
        var failure: NSError?
        let loaded = items.map { item -> Any in
            do { return try load(item) } catch {
                failure = error as NSError
                return NSNull()
            }
        }
        // QUIRK: the array has an NSNull for each texture that fails. Seen through the public methods on macOS 27.0; testFiles pins
        // it. The elements of an array that comes from Objective-C are checked when they are read, and these aren't here.
        return (NSArray(array: loaded) as! [any MTLTexture], failure)
    }

    @objc(newTexturesWithContentsOfURLs:options:error:)
    func newTextures(URLs: [URL], options: [MTKTextureLoader.Option: Any]? = nil, error: NSErrorPointer) -> [any MTLTexture] {
        let (textures, failure) = several(URLs) { try newTexture(URL: $0, options: options) }
        if let failure { error?.pointee = failure }
        return textures
    }

    // MARK: Without waiting

    /// Loads on another thread, and calls the handler there.
    @nonobjc final func load(_ completionHandler: @escaping MTKTextureLoader.Callback, _ load: @escaping () throws -> any MTLTexture) {
        DispatchQueue.global(qos: .userInitiated).async {
            do { completionHandler(try load(), nil) } catch { completionHandler(nil, error) }
        }
    }

    @objc(newTextureWithContentsOfURL:options:completionHandler:)
    func newTexture(URL: URL, options: [MTKTextureLoader.Option: Any]? = nil, completionHandler: @escaping MTKTextureLoader.Callback) {
        load(completionHandler) { try self.newTexture(URL: URL, options: options) }
    }

    @objc(newTextureWithData:options:completionHandler:)
    func newTexture(data: Data, options: [MTKTextureLoader.Option: Any]? = nil, completionHandler: @escaping MTKTextureLoader.Callback) {
        load(completionHandler) { try self.newTexture(data: data, options: options) }
    }

    @objc(newTextureWithCGImage:options:completionHandler:)
    func newTexture(cgImage: CGImage, options: [MTKTextureLoader.Option: Any]? = nil, completionHandler: @escaping MTKTextureLoader.Callback) {
        load(completionHandler) { try self.newTexture(cgImage: cgImage, options: options) }
    }

    @objc(newTextureWithMDLTexture:options:completionHandler:)
    func newTexture(texture: MDLTexture, options: [MTKTextureLoader.Option: Any]? = nil, completionHandler: @escaping MTKTextureLoader.Callback) {
        load(completionHandler) { try self.newTexture(texture: texture, options: options) }
    }

    @objc(newTextureWithName:scaleFactor:bundle:options:completionHandler:)
    func newTexture(name: String, scaleFactor: CGFloat, bundle: Bundle?, options: [MTKTextureLoader.Option: Any]? = nil,
                    completionHandler: @escaping MTKTextureLoader.Callback) {
        load(completionHandler) { try self.newTexture(name: name, scaleFactor: scaleFactor, bundle: bundle, options: options) }
    }

    @objc(newTextureWithName:scaleFactor:displayGamut:bundle:options:completionHandler:)
    func newTexture(name: String, scaleFactor: CGFloat, displayGamut: NSDisplayGamut, bundle: Bundle?,
                    options: [MTKTextureLoader.Option: Any]? = nil, completionHandler: @escaping MTKTextureLoader.Callback) {
        load(completionHandler) {
            try self.newTexture(name: name, scaleFactor: scaleFactor, displayGamut: displayGamut, bundle: bundle, options: options)
        }
    }

    @objc(newTexturesWithContentsOfURLs:options:completionHandler:)
    func newTextures(URLs: [URL], options: [MTKTextureLoader.Option: Any]? = nil, completionHandler: @escaping MTKTextureLoader.ArrayCallback) {
        DispatchQueue.global(qos: .userInitiated).async {
            let (textures, failure) = self.several(URLs) { try self.newTexture(URL: $0, options: options) }
            completionHandler(textures, failure)
        }
    }

    @objc(newTexturesWithNames:scaleFactor:bundle:options:completionHandler:)
    func newTextures(names: [String], scaleFactor: CGFloat, bundle: Bundle?, options: [MTKTextureLoader.Option: Any]? = nil,
                     completionHandler: @escaping MTKTextureLoader.ArrayCallback) {
        newTextures(names: names, scaleFactor: scaleFactor, displayGamut: .sRGB, bundle: bundle, options: options, completionHandler: completionHandler)
    }

    @objc(newTexturesWithNames:scaleFactor:displayGamut:bundle:options:completionHandler:)
    func newTextures(names: [String], scaleFactor: CGFloat, displayGamut: NSDisplayGamut, bundle: Bundle?,
                     options: [MTKTextureLoader.Option: Any]? = nil, completionHandler: @escaping MTKTextureLoader.ArrayCallback) {
        DispatchQueue.global(qos: .userInitiated).async {
            let (textures, failure) = self.several(names) {
                try self.newTexture(name: $0, scaleFactor: scaleFactor, displayGamut: displayGamut, bundle: bundle, options: options)
            }
            completionHandler(textures, failure)
        }
    }

    // MARK: Making a texture

    /// The texture of what was read, as the options say.
    @nonobjc final func texture(_ source: TextureSource, _ given: [MTKTextureLoader.Option: Any]?, usesFormatOptions: Bool = true) throws -> any MTLTexture {
        let options = LoadOptions(given)
        var levels = source.levels, isCube = source.isCube
        if usesFormatOptions, options.isVerticalCube, !isCube {
            guard let cube = levels[0].cube() else { throw textureError("A vertical cube is six times as high as it is wide") }
            levels = [cube]
            isCube = true
        }
        let isCompressed = PVRFile.isCompressed(levels[0].format)
        if options.isFlipped, !isCompressed {
            for index in levels.indices { levels[index].flip() }
        }
        let largest = levels[0]
        let isSRGB = usesFormatOptions ? options.sRGB ?? source.isSRGB ?? false : false
        guard let format = MTLPixelFormat(rawValue: isSRGB ? TextureFormat.sRGB(largest.format) : largest.format) else {
            throw textureError("Metal has no pixel format \(largest.format)")
        }
        let descriptor = MTLTextureDescriptor()
        switch (isCube, source.layers > 1 || options.isArray) {
        case (true, true): descriptor.textureType = .typeCubeArray
        case (true, false): descriptor.textureType = .typeCube
        case (false, true): descriptor.textureType = .type2DArray
        case (false, false): descriptor.textureType = .type2D
        }
        descriptor.pixelFormat = format
        descriptor.width = largest.width
        descriptor.height = largest.height
        descriptor.arrayLength = source.layers
        // The GPU doesn't make the levels of a compressed texture.
        let generates = options.generatesMipmaps && !isCompressed && levels.count == 1
        let all = TextureSize.levels(width: largest.width, height: largest.height)
        descriptor.mipmapLevelCount = options.allocatesMipmaps ? all : levels.count
        descriptor.usage = options.usage
        descriptor.storageMode = options.storageMode
        descriptor.cpuCacheMode = options.cacheMode
        guard let texture = ownDevice.makeTexture(descriptor: descriptor) else {
            throw textureError("Metal can't make a texture of \(largest.width) by \(largest.height)")
        }
        texture.label = source.label
        try fill(texture, levels, generates: generates && all > 1)
        return texture
    }

    /// Copies the levels into the texture, on the GPU when nothing else reaches it, and has it make the others.
    @nonobjc final func fill(_ texture: any MTLTexture, _ levels: [Texels], generates: Bool) throws {
        let isPrivate = texture.storageMode == .private
        // Metal wants no row length for PVRTC, whose blocks aren't in rows.
        let hasRows = !(160...167).contains(texture.pixelFormat.rawValue)
        if !isPrivate {
            for (level, texels) in levels.enumerated() {
                texels.bytes.withUnsafeBytes { bytes in
                    for slice in 0..<bytes.count / texels.bytesPerFace {
                        texture.replace(region: MTLRegionMake2D(0, 0, texels.width, texels.height), mipmapLevel: level, slice: slice,
                                        withBytes: bytes.baseAddress! + slice * texels.bytesPerFace,
                                        bytesPerRow: hasRows ? texels.bytesPerRow : 0, bytesPerImage: 0)
                    }
                }
            }
        }
        guard isPrivate || generates else { return }
        let failure = textureError("The GPU can't fill the texture")
        guard let commands = queue()?.makeCommandBuffer(), let encoder = commands.makeBlitCommandEncoder() else { throw failure }
        if isPrivate {
            for (level, texels) in levels.enumerated() {
                guard let staging = ownDevice.makeBuffer(bytes: texels.bytes, length: texels.bytes.count) else {
                    encoder.endEncoding()
                    throw failure
                }
                for slice in 0..<texels.bytes.count / texels.bytesPerFace {
                    encoder.copy(from: staging, sourceOffset: slice * texels.bytesPerFace, sourceBytesPerRow: hasRows ? texels.bytesPerRow : 0,
                                 sourceBytesPerImage: hasRows ? texels.bytesPerFace : 0,
                                 sourceSize: MTLSize(width: texels.width, height: texels.height, depth: 1),
                                 to: texture, destinationSlice: slice, destinationLevel: level, destinationOrigin: MTLOrigin())
                }
            }
        }
        if generates { encoder.generateMipmaps(for: texture) }
        #if os(macOS)
        if texture.storageMode == .managed { encoder.synchronize(resource: texture) }
        #endif
        encoder.endEncoding()
        commands.commit()
        commands.waitUntilCompleted()
        if commands.status == .error { throw commands.error ?? failure }
    }

    @nonobjc final func queue() -> (any MTLCommandQueue)? {
        queueLock.withLock {
            if ownQueue == nil { ownQueue = ownDevice.makeCommandQueue() }
            return ownQueue
        }
    }
}
