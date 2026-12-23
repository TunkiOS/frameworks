import AppKit
import ImageIO
import Metal
import MetalKit
import ModelIO
import UniformTypeIdentifiers

// The expected values were recorded from Apple's MetalKit on macOS 27.0.

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
/// The error a call ends with.
func failure(_ body: () throws -> Void) -> NSError? {
    do { try body() } catch { return error as NSError }
    return nil
}

func testVertexFormats() {
    check(MTKModelIOVertexFormatFromMetal(.float3) == .float3 && MTKMetalVertexFormatFromModelIO(.float3) == .float3, "float3")
    check(MTKModelIOVertexFormatFromMetal(.uchar4Normalized) == .uChar4Normalized, "normalized")
    check(MTKModelIOVertexFormatFromMetal(.int1010102Normalized) == .int1010102Normalized, "packed")
    check(MTKModelIOVertexFormatFromMetal(.uchar4Normalized_bgra) == .invalid && MTKMetalVertexFormatFromModelIO(.invalid) == .invalid, "none")
}

func testVertexDescriptors() {
    let modelIO = MDLVertexDescriptor()
    modelIO.attributes[0] = MDLVertexAttribute(name: MDLVertexAttributePosition, format: .float3, offset: 0, bufferIndex: 0)
    modelIO.attributes[2] = MDLVertexAttribute(name: MDLVertexAttributeNormal, format: .half3, offset: 12, bufferIndex: 1)
    (modelIO.layouts[1] as! MDLVertexBufferLayout).stride = 24
    let metal = MTKMetalVertexDescriptorFromModelIO(modelIO)!
    check(metal.attributes[0].format == .float3 && metal.attributes[1].format == .invalid, "formats")
    check(metal.attributes[2].format == .half3 && metal.attributes[2].offset == 12 && metal.attributes[2].bufferIndex == 1, "attribute")
    check(metal.layouts[0].stride == 0 && metal.layouts[1].stride == 24 && metal.layouts[1].stepFunction == .perVertex, "layouts")

    metal.layouts[1].stepFunction = .perInstance
    let back = MTKModelIOVertexDescriptorFromMetal(metal)
    check(back.attributes.count == 31 && back.layouts.count == 31, "counts")
    let normal = back.attributes[2] as! MDLVertexAttribute
    check(normal.format == .half3 && normal.offset == 12 && normal.bufferIndex == 1 && normal.name == "", "back")
    check((back.layouts[1] as! MDLVertexBufferLayout).stride == 24, "back's layout")

    metal.attributes[3].format = .uchar4Normalized_bgra
    var error: NSError?
    let empty = __MTKModelIOVertexDescriptorFromMetalWithError(metal, &error)
    check(empty.attributes.count == 0 && empty.layouts.count == 0, "an empty one for a format there isn't")
    check(error?.domain == MTKModelError.domain.rawValue && error?.code == 0, "error")
    check(error?.userInfo[MTKModelError.key.rawValue] is String, "what the error says")
    modelIO.attributes[3] = MDLVertexAttribute(name: "odd", format: MDLVertexFormat(rawValue: 0x81004)!, offset: 0, bufferIndex: 0)
    check(MTKMetalVertexDescriptorFromModelIO(modelIO) == nil, "nil")
    error = nil
    check(__MTKMetalVertexDescriptorFromModelIOWithError(modelIO, &error) == nil && error?.domain == "MTKModelErrorDomain", "nil with an error")
}

func testMeshBuffers(_ device: any MTLDevice) {
    let allocator = MTKMeshBufferAllocator(device: device)
    check(allocator.device === device, "device")
    let buffer = allocator.newBuffer(with: Data([1, 2, 3, 4, 5]), type: .index) as! MTKMeshBuffer
    check(buffer.length == 5 && buffer.offset == 0 && buffer.type == .index && buffer.allocator === allocator && buffer.zone() == nil, "buffer")
    check(buffer.buffer.length == 5 && buffer.buffer.storageMode == .shared, "Metal buffer")
    buffer.fill(Data([9, 8]), offset: 1)
    buffer.fill(Data([7, 7, 7]), offset: 4)
    buffer.fill(Data([7]), offset: 5)
    func bytes(_ buffer: MTKMeshBuffer) -> [UInt8] {
        Array(UnsafeRawBufferPointer(start: buffer.map().bytes, count: numericCast(buffer.length)))
    }
    check(bytes(buffer) == [1, 9, 8, 4, 7], "filled, and no further than the end")
    check(buffer.name == "" && buffer.buffer.label == nil, "no name")
    buffer.name = "indices"
    check(buffer.buffer.label == "indices", "a name is the Metal buffer's label")
    let copy = buffer.copy() as! MTKMeshBuffer
    check(copy.buffer !== buffer.buffer && bytes(copy) == bytes(buffer) && copy.type == .index && copy.name == "", "copy")

    let zone = allocator.newZone(100)
    check(zone.capacity == 100 && zone.allocator === allocator, "zone")
    let first = allocator.newBuffer(from: zone, length: 10, type: .vertex) as! MTKMeshBuffer
    let second = allocator.newBuffer(from: zone, data: Data([1, 2, 3]), type: .index) as! MTKMeshBuffer
    let third = allocator.newBuffer(from: zone, length: 4, type: .vertex) as! MTKMeshBuffer
    check(first.buffer === second.buffer && first.buffer.length == 100 && second.zone() === zone, "one Metal buffer")
    check(first.offset == 0 && second.offset == 10 && third.offset == 16 && bytes(second) == [1, 2, 3], "places")
    withExtendedLifetime([first, second, third]) {
        check(allocator.newBuffer(from: zone, length: 81, type: .vertex) == nil, "no room")
    }
    let other = allocator.newZone(100)
    withExtendedLifetime(allocator.newBuffer(from: other, length: 20, type: .vertex)) {
        for _ in 0..<3 {
            autoreleasepool { check((allocator.newBuffer(from: other, length: 80, type: .vertex) as! MTKMeshBuffer).offset == 20, "room is given back") }
        }
    }
    check(allocator.newZoneForBuffers(withSize: [10, 20, 30], andType: [1, 2, 1]).capacity == 66, "capacity")
}

func testMeshes(_ device: any MTLDevice) throws {
    let allocator = MTKMeshBufferAllocator(device: device)
    func box(_ kind: MDLGeometryType, _ depth: MDLIndexBitDepth, _ allocator: (any MDLMeshBufferAllocator)?) -> MDLMesh {
        let mesh = MDLMesh(boxWithExtent: [1, 1, 1], segments: [1, 1, 1], inwardNormals: false, geometryType: kind == .quads ? .quads : .triangles,
                           allocator: allocator)
        let made = mesh.submeshes![0] as! MDLSubmesh
        mesh.submeshes = [MDLSubmesh(name: "sides", indexBuffer: made.indexBuffer(asIndexType: depth), indexCount: made.indexCount, indexType: depth,
                                     geometryType: kind, material: nil)]
        mesh.name = "box"
        return mesh
    }
    let source = box(.triangles, .uInt16, allocator)
    let mesh = try MTKMesh(mesh: source, device: device)
    check(mesh.name == "box" && mesh.vertexCount == 24 && mesh.vertexBuffers.count == 1, "mesh")
    check(mesh.vertexBuffers[0] === source.vertexBuffers[0] as AnyObject, "the mesh's own buffer")
    check(mesh.vertexDescriptor !== source.vertexDescriptor && mesh.vertexDescriptor.isEqual(source.vertexDescriptor), "descriptor")
    let submesh = mesh.submeshes[0]
    check(submesh.name == "sides" && submesh.primitiveType == .triangle && submesh.indexType == .uint16 && submesh.indexCount == 36, "submesh")
    check(submesh.mesh === mesh && submesh.indexBuffer === (source.submeshes![0] as! MDLSubmesh).indexBuffer, "whose it is")

    let short = try MTKMesh(mesh: box(.lines, .uInt8, allocator), device: device).submeshes[0]
    check(short.primitiveType == .line && short.indexType == .uint16 && short.indexBuffer.length == 72, "8 bits become 16")
    let quads = try MTKMesh(mesh: box(.quads, .uInt32, allocator), device: device).submeshes[0]
    check(quads.primitiveType == .triangle && quads.indexType == .uint32 && quads.indexCount == 36, "quads become triangles")

    let odd = failure { _ = try MTKMesh(mesh: box(.variableTopology, .uInt16, allocator), device: device) }
    check(odd?.domain == "MTKModelErrorDomain" && odd?.userInfo["MTKModelErrorKey"] is String, "what Metal can't draw")
    let other = failure { _ = try MTKMesh(mesh: box(.triangles, .uInt16, nil), device: device) }
    check(other?.domain == "MTKModelErrorDomain" && other?.code == 0, "another allocator's buffers")

    let asset = MDLAsset(bufferAllocator: allocator)
    let parent = MDLObject()
    parent.addChild(box(.triangles, .uInt32, allocator))
    asset.add(source)
    asset.add(parent)
    var sources: NSArray?
    let meshes = try MTKMesh.__newMeshes(from: asset, device: device, sourceMeshes: &sources)
    check(meshes.count == 2 && sources?.count == 2 && sources?[0] as AnyObject === source, "all in an asset")
}

/// A picture whose bytes count up.
func picture(_ width: Int, _ height: Int, alpha: CGImageAlphaInfo = .last, space: CFString = CGColorSpace.sRGB, bytes: [UInt8]? = nil) -> CGImage {
    let bytes = bytes ?? (0..<width * height * 4).map { $0 % 4 == 3 ? 255 : UInt8($0 % 256) }
    return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4, space: CGColorSpace(name: space)!,
                   bitmapInfo: CGBitmapInfo(rawValue: alpha.rawValue), provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                   shouldInterpolate: false, intent: .defaultIntent)!
}
func png(_ image: CGImage) -> Data {
    let data = NSMutableData()
    let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    check(CGImageDestinationFinalize(destination), "a PNG file")
    return data as Data
}
func texels(_ texture: any MTLTexture, level: Int = 0, slice: Int = 0) -> [UInt8] {
    let width = max(texture.width >> level, 1), height = max(texture.height >> level, 1)
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    texture.getBytes(&bytes, bytesPerRow: width * 4, bytesPerImage: bytes.count, from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: level, slice: slice)
    return bytes
}

func testPicturesInMemory(_ loader: MTKTextureLoader) throws {
    let image = picture(2, 2)
    let plain: [UInt8] = [0, 1, 2, 255, 4, 5, 6, 255, 8, 9, 10, 255, 12, 13, 14, 255]
    let turned = Array(plain[8...] + plain[..<8])
    for options in [nil, [:], [.SRGB: true], [.cubeLayout: MTKTextureLoader.CubeLayout.vertical], [.origin: MTKTextureLoader.Origin.topLeft]] as [[MTKTextureLoader.Option: Any]?] {
        let texture = try loader.newTexture(cgImage: image, options: options)
        check(texture.pixelFormat == .rgba8Unorm && texture.textureType == .type2D && texture.width == 2 && texture.height == 2, "texture")
        check(texture.usage == .shaderRead && texture.mipmapLevelCount == 1 && texture.label == nil && texture.cpuCacheMode == .defaultCache, "defaults")
        check(texels(texture) == plain, "texels")
    }
    for origin in [MTKTextureLoader.Origin.bottomLeft, .flippedVertically, MTKTextureLoader.Origin(rawValue: "unknown")] {
        check(texels(try loader.newTexture(cgImage: image, options: [.origin: origin])) == turned, "origin")
        check(texels(try loader.newTexture(cgImage: image, options: [.origin: origin.rawValue])) == turned, "origin as a string")
    }
    check(try loader.newTexture(cgImage: picture(2, 2, alpha: .first)).pixelFormat == .bgra8Unorm, "alpha first")
    let made = try loader.newTexture(cgImage: image, options: [
        .textureUsage: MTLTextureUsage([.shaderRead, .renderTarget]).rawValue, .textureStorageMode: MTLStorageMode.shared.rawValue,
        .textureCPUCacheMode: MTLCPUCacheMode.writeCombined.rawValue, .allocateMipmaps: true])
    check(made.usage == [.shaderRead, .renderTarget] && made.storageMode == .shared && made.cpuCacheMode == .writeCombined, "options")
    check(made.mipmapLevelCount == 2 && texels(made, level: 1) == [0, 0, 0, 0], "levels that nothing fills")
    let mipmaps = try loader.newTexture(cgImage: picture(2, 2, bytes: [10, 20, 30, 255, 10, 20, 30, 255, 10, 20, 30, 255, 10, 20, 30, 255]), options: [.generateMipmaps: true])
    check(texels(mipmaps, level: 1) == [10, 20, 30, 255], "mipmaps")
    let array = try loader.newTexture(cgImage: image, options: [.loadAsArray: true])
    check(array.textureType == .type2DArray && array.arrayLength == 1, "array")

    let gray = CGImage(width: 2, height: 1, bitsPerComponent: 8, bitsPerPixel: 16, bytesPerRow: 4, space: CGColorSpaceCreateDeviceGray(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue), provider: CGDataProvider(data: Data([1, 2, 3, 4]) as CFData)!,
                       decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    let error = failure { _ = try loader.newTexture(cgImage: gray) }
    check(error?.domain == MTKTextureLoader.Error.domain.rawValue && error?.code == 0, "error")
    check(error?.userInfo[MTKTextureLoader.Error.key.rawValue] as? String == error?.localizedDescription, "what the error says")
}

/// What is in a texture the CPU can't reach.
func privateTexels(_ texture: any MTLTexture) -> [UInt8] {
    let device = texture.device, size = texture.width * texture.height * 4
    let buffer = device.makeBuffer(length: size)!, commands = device.makeCommandQueue()!.makeCommandBuffer()!, encoder = commands.makeBlitCommandEncoder()!
    encoder.copy(from: texture, sourceSlice: 0, sourceLevel: 0, sourceOrigin: MTLOrigin(), sourceSize: MTLSize(width: texture.width, height: texture.height, depth: 1),
                 to: buffer, destinationOffset: 0, destinationBytesPerRow: texture.width * 4, destinationBytesPerImage: size)
    encoder.endEncoding()
    commands.commit()
    commands.waitUntilCompleted()
    return Array(UnsafeRawBufferPointer(start: buffer.contents(), count: size))
}

func testFiles(_ loader: MTKTextureLoader) throws {
    let data = png(picture(2, 2))
    let blueFirst: [UInt8] = [2, 1, 0, 255, 6, 5, 4, 255, 10, 9, 8, 255, 14, 13, 12, 255]
    let texture = try loader.newTexture(data: data)
    check(texture.pixelFormat == .bgra8Unorm_srgb && texels(texture) == blueFirst, "sRGB")
    check(try loader.newTexture(data: data, options: [.SRGB: false]).pixelFormat == .bgra8Unorm, "not sRGB")
    check(try loader.newTexture(data: png(picture(2, 2, space: CGColorSpace.linearSRGB))).pixelFormat == .bgra8Unorm, "linear")
    let clear = try loader.newTexture(data: png(picture(1, 1, bytes: [100, 50, 20, 128])))
    check(texels(clear) == [20, 50, 100, 128], "not multiplied by alpha")
    let onGPU = try loader.newTexture(data: data, options: [.textureStorageMode: MTLStorageMode.private.rawValue])
    check(onGPU.storageMode == .private && privateTexels(onGPU) == blueFirst, "private")

    let cube = try loader.newTexture(data: png(picture(2, 12)), options: [.cubeLayout: MTKTextureLoader.CubeLayout.vertical])
    check(cube.textureType == .typeCube && cube.width == 2 && cube.height == 2 && texels(cube, slice: 5)[..<4] == [82, 81, 80, 255], "cube")
    let error = failure { _ = try loader.newTexture(data: png(picture(2, 10)), options: [.cubeLayout: MTKTextureLoader.CubeLayout.vertical]) }
    check(error?.domain == "MTKTextureLoaderErrorDomain", "not a cube")
    check(failure { _ = try loader.newTexture(data: Data([1, 2, 3])) }?.domain == "MTKTextureLoaderErrorDomain", "no picture")

    // A PVR file: its format, color space, and two levels.
    let numbers: [UInt32] = [0x0352_5650, 0, 0x6162_6772, 0x0808_0808, 1, 0, 2, 2, 1, 1, 1, 2, 0]
    let pvr = numbers.withUnsafeBytes { Data($0) } + Data(0..<20)
    let read = try loader.newTexture(data: pvr)
    check(read.pixelFormat == .rgba8Unorm_srgb && read.mipmapLevelCount == 2, "PVR")
    check(texels(read) == Array(0..<16) && texels(read, level: 1) == [16, 17, 18, 19], "PVR's levels")

    let there = FileManager.default.temporaryDirectory.appendingPathComponent("MetalKitTests-\(UUID().uuidString).png")
    let missing = URL(fileURLWithPath: "/there is no such picture.png")
    try data.write(to: there)
    defer { try? FileManager.default.removeItem(at: there) }
    check(try loader.newTexture(URL: there).label == there.lastPathComponent, "label")
    check(failure { _ = try loader.newTexture(URL: missing) }?.domain == "MTKTextureLoaderErrorDomain", "no file")
    var last: NSError?
    let several = loader.newTextures(URLs: [there, missing, there], options: nil, error: &last) as NSArray
    check(several.count == 3 && several[0] is any MTLTexture && several[1] is NSNull && last?.domain == "MTKTextureLoaderErrorDomain", "several")
    check(failure { _ = try loader.newTexture(name: "none", scaleFactor: 1, bundle: nil) }?.domain == "MTKTextureLoaderErrorDomain", "no such name")

    let done = DispatchSemaphore(value: 0)
    loader.newTexture(data: data) { texture, error in
        check(texture != nil && error == nil, "without waiting")
        done.signal()
    }
    loader.newTexture(URL: missing) { texture, error in
        check(texture == nil && (error as NSError?)?.domain == "MTKTextureLoaderErrorDomain", "a failure without waiting")
        done.signal()
    }
    loader.newTextures(URLs: [there, missing]) { textures, error in
        check((textures as NSArray).count == 2 && (textures as NSArray)[1] is NSNull && error != nil, "several without waiting")
        done.signal()
    }
    for _ in 0..<3 { check(done.wait(timeout: .now() + 60) == .success, "the handlers are called") }
}

func testModelIOTextures(_ loader: MTKTextureLoader) throws {
    func texture(_ channels: Int, _ encoding: MDLTextureChannelEncoding, size: Int, height: Int = 2, isCube: Bool = false) -> MDLTexture {
        MDLTexture(data: Data((0..<2 * height * channels * size).map { UInt8($0 % 256) }), topLeftOrigin: true, name: "counting", dimensions: [2, Int32(height)],
                   rowStride: 2 * channels * size, channelCount: numericCast(channels), channelEncoding: encoding, isCube: isCube)
    }
    let kinds: [(Int, MDLTextureChannelEncoding, Int, MTLPixelFormat)] = [
        (1, .uInt8, 1, .r8Unorm), (2, .uInt8, 1, .rg8Unorm), (4, .uInt8, 1, .rgba8Unorm), (1, .uInt16, 2, .r16Unorm), (4, .uInt16, 2, .rgba16Unorm),
        (2, .float16, 2, .rg16Float), (4, .float16, 2, .rgba16Float), (1, .float32, 4, .r32Float), (4, .float32, 4, .rgba32Float)]
    for (channels, encoding, size, format) in kinds {
        check(try loader.newTexture(texture: texture(channels, encoding, size: size)).pixelFormat == format, "\(channels) channels, \(encoding)")
    }
    let colors = texture(4, .uInt8, size: 1)
    check(texels(try loader.newTexture(texture: colors, options: [.SRGB: true])) == Array(0..<16), "texels")
    check(try loader.newTexture(texture: colors, options: [.SRGB: true]).pixelFormat == .rgba8Unorm, "never sRGB")
    check(texels(try loader.newTexture(texture: colors, options: [.origin: MTKTextureLoader.Origin.bottomLeft])) == Array(8..<16) + Array(0..<8), "origin")
    let cube = try loader.newTexture(texture: texture(4, .uInt8, size: 1, height: 12, isCube: true))
    check(cube.textureType == .typeCube && cube.height == 2 && texels(cube, slice: 1) == Array(16..<32), "cube")
    check(failure { _ = try loader.newTexture(texture: texture(3, .uInt8, size: 1)) }?.domain == "MTKTextureLoaderErrorDomain", "three channels")
}

@MainActor final class Artist: NSObject, MTKViewDelegate {
    var frames = 0
    var sizes: [CGSize] = []
    var sizesBefore: [CGSize] = []
    var body: ((MTKView) -> Void)?

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        sizes.append(size)
        sizesBefore.append(view.drawableSize)
    }
    func draw(in view: MTKView) {
        frames += 1
        body?(view)
    }
}
@MainActor final class OwnDrawing: MTKView {
    var drawn: [NSRect] = []
    override func draw(_ dirtyRect: NSRect) { drawn.append(dirtyRect) }
}

@MainActor func testViewDefaults(_ device: any MTLDevice) throws {
    let view = MTKView(frame: CGRect(x: 0, y: 0, width: 20, height: 10), device: device)
    check(view.device === device && view.layer is CAMetalLayer && view.wantsUpdateLayer && !view.isOpaque, "layer")
    check(view.framebufferOnly && !view.presentsWithTransaction && view.colorPixelFormat == .bgra8Unorm && view.colorspace?.name == CGColorSpace.sRGB, "color")
    check(view.depthStencilPixelFormat == .invalid && view.depthStencilStorageMode == .private && view.sampleCount == 1, "depth")
    check(view.depthStencilAttachmentTextureUsage == .renderTarget && view.multisampleColorAttachmentTextureUsage == .renderTarget, "usages")
    check(view.clearColor.red == 0 && view.clearColor.alpha == 1 && view.clearDepth == 1 && view.clearStencil == 0, "clear values")
    check(view.preferredFramesPerSecond == 60 && !view.isPaused && !view.enableSetNeedsDisplay && view.autoResizeDrawable, "frames")
    check(view.drawableSize == view.preferredDrawableSize && view.preferredDevice != nil, "size")
    check(view.responds(to: Selector(("isPaused"))) && view.responds(to: Selector(("setPaused:"))), "selectors")
    check(view.depthStencilTexture == nil && view.multisampleColorTexture == nil, "no textures")
    let without = MTKView(frame: .zero)
    check(without.device == nil && without.currentDrawable == nil && without.currentRenderPassDescriptor == nil, "without a device")

    view.clearColor = MTLClearColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 0.4)
    view.depthStencilPixelFormat = .depth32Float
    view.colorPixelFormat = .bgra8Unorm_srgb
    view.isPaused = true
    view.sampleCount = 4
    let archive = try NSKeyedArchiver.archivedData(withRootObject: view, requiringSecureCoding: false)
    let unarchiver = try NSKeyedUnarchiver(forReadingFrom: archive)
    unarchiver.requiresSecureCoding = false
    // The system's MetalKit can be in the process too, with a class of the same name.
    unarchiver.setClass(MTKView.self, forClassName: "MTKView")
    let copy = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as! MTKView
    check(copy.clearColor.blue == 0.3 && copy.clearColor.alpha == 0.4 && copy.depthStencilPixelFormat == .depth32Float, "archived clear color and depth")
    check(copy.colorPixelFormat == .bgra8Unorm_srgb && copy.isPaused && copy.sampleCount == 4 && copy.device == nil, "archived")
}

@MainActor func testDrawableSize(_ device: any MTLDevice) {
    let view = MTKView(frame: CGRect(x: 0, y: 0, width: 20, height: 10), device: device), artist = Artist()
    let scale = view.drawableSize.width / 20
    view.delegate = artist
    check(artist.sizes.isEmpty, "a delegate isn't told of the size there is")
    view.setFrameSize(NSSize(width: 30, height: 10))
    check(artist.sizes == [CGSize(width: 30 * scale, height: 10 * scale)] && artist.sizesBefore == [CGSize(width: 20 * scale, height: 10 * scale)], "before it changes")
    view.drawableSize = CGSize(width: 7, height: 9)
    view.drawableSize = CGSize(width: 7, height: 9)
    check(artist.sizes.count == 2 && view.autoResizeDrawable && view.drawableSize == CGSize(width: 7, height: 9), "a size of the program's")
    view.autoResizeDrawable = false
    view.setFrameSize(NSSize(width: 40, height: 20))
    check(view.drawableSize == CGSize(width: 7, height: 9), "not resized")
    view.autoResizeDrawable = true
    view.setFrameSize(NSSize(width: 41, height: 20))
    check(view.drawableSize == CGSize(width: 10, height: 18) && artist.sizes.last == view.drawableSize, "resized in proportion")
}

@MainActor func testDrawing(_ device: any MTLDevice) {
    func wait(_ seconds: Double, until isDone: () -> Bool = { false }) {
        let end = Date(timeIntervalSinceNow: seconds)
        while !isDone(), Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    }
    let window = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 100, height: 100), styleMask: .borderless, backing: .buffered, defer: false)
    let view = MTKView(frame: CGRect(x: 0, y: 0, width: 20, height: 10), device: device), artist = Artist()
    view.delegate = artist
    view.draw()
    check(artist.frames == 0, "nothing without a window")
    view.enableSetNeedsDisplay = true
    view.draw()
    view.enableSetNeedsDisplay = false
    view.isPaused = true
    view.draw()
    check(artist.frames == 2, "unless the view has no timed frames")
    artist.frames = 0
    window.contentView!.addSubview(view)
    view.draw()
    check(artist.frames == 1, "in a window that isn't shown")

    let own = OwnDrawing(frame: view.frame, device: device), other = Artist()
    own.isPaused = true
    own.delegate = other
    window.contentView!.addSubview(own)
    own.draw()
    check(own.drawn == [own.bounds] && other.frames == 0, "a subclass draws in place of the delegate")

    var drawable: (any CAMetalDrawable)?
    artist.body = { view in
        drawable = view.currentDrawable
        check(drawable != nil && view.currentDrawable === drawable, "one drawable for a frame")
        let pass = view.currentRenderPassDescriptor!
        check(pass !== view.currentRenderPassDescriptor && pass.colorAttachments[0].texture === drawable?.texture, "pass")
        check(pass.colorAttachments[0].loadAction == .clear && pass.colorAttachments[0].storeAction == .store, "actions")
        check(pass.depthAttachment.texture == nil && pass.stencilAttachment.texture == nil && pass.colorAttachments[0].resolveTexture == nil, "nothing else")
        view.clearColor.red = 1
        check(pass.colorAttachments[0].clearColor.red == 0 && view.currentRenderPassDescriptor!.colorAttachments[0].clearColor.red == 1, "clear color")
    }
    view.draw()
    let before = drawable
    artist.body = { drawable = $0.currentDrawable }
    view.draw()
    check(drawable != nil && drawable !== before, "another frame, another drawable")

    view.depthStencilPixelFormat = .depth32Float_stencil8
    view.sampleCount = 4
    view.clearDepth = 0.5
    view.clearStencil = 3
    artist.body = { view in
        let pass = view.currentRenderPassDescriptor!, color = pass.colorAttachments[0]!
        check(color.texture === view.multisampleColorTexture && color.texture?.sampleCount == 4 && color.texture?.textureType == .type2DMultisample, "samples")
        check(color.resolveTexture === view.currentDrawable?.texture && color.storeAction == .multisampleResolve, "resolved")
        check(pass.depthAttachment.texture === view.depthStencilTexture && pass.stencilAttachment.texture === view.depthStencilTexture, "depth and stencil")
        check(pass.depthAttachment.clearDepth == 0.5 && pass.stencilAttachment.clearStencil == 3 && pass.depthAttachment.storeAction == .dontCare, "clear")
        check(CGSize(width: view.depthStencilTexture!.width, height: view.depthStencilTexture!.height) == view.drawableSize, "as large")
    }
    view.draw()
    let depth = view.depthStencilTexture
    view.releaseDrawables()
    check(view.depthStencilTexture != nil && view.depthStencilTexture !== depth, "made again")
    artist.body = nil

    artist.frames = 0
    view.needsDisplay = true
    wait(0.1)
    check(artist.frames == 0, "paused")
    view.enableSetNeedsDisplay = true
    view.needsDisplay = true
    view.setNeedsDisplay(view.bounds)
    check(artist.frames == 0, "not at once")
    wait(10) { artist.frames > 0 }
    wait(0.1)
    check(artist.frames == 1, "one frame for what needs display")
    view.enableSetNeedsDisplay = false
    view.isPaused = false
    wait(10) { artist.frames > 3 }
    check(artist.frames > 3, "frames")
    view.isPaused = true
    let drawn = artist.frames
    wait(0.1)
    check(artist.frames == drawn, "paused again")
    view.isPaused = false
    view.removeFromSuperview()
    let left = artist.frames
    wait(0.1)
    check(artist.frames == left, "no frames without a window")

    weak var gone: MTKView?
    autoreleasepool {
        let short = MTKView(frame: view.frame, device: device)
        window.contentView!.addSubview(short)
        gone = short
        short.removeFromSuperview()
    }
    wait(10) { gone == nil }
    check(gone == nil, "frames don't keep the view")
}

testVertexFormats()
testVertexDescriptors()
if let device = MTLCreateSystemDefaultDevice() {
    NSApplication.shared.setActivationPolicy(.prohibited)
    testMeshBuffers(device)
    try testMeshes(device)
    let loader = MTKTextureLoader(device: device)
    check(loader.device === device, "the loader's device")
    try testPicturesInMemory(loader)
    try testFiles(loader)
    try testModelIOTextures(loader)
    try MainActor.assumeIsolated {
        try testViewDefaults(device)
        testDrawableSize(device)
        testDrawing(device)
    }
    print("MetalKit tests passed")
} else {
    print("MetalKit tests passed, without those that need a GPU")
}
