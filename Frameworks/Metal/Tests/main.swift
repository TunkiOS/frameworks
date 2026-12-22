import Foundation
import IOSurface
import Metal

func check(_ condition: Bool, _ name: String, line: Int = #line) {
    guard !condition else { return }
    // Against Apple's framework every difference is of interest, not only the first.
    if ProcessInfo.processInfo.environment["REPORT_DIFFERENCES"] != nil { return print("DIFF \(name), line \(line)") }
    preconditionFailure("\(name), line \(line)")
}

// MARK: Descriptors

func textures() {
    var texture = MTLTextureDescriptor()
    check(texture.textureType == .type2D && texture.pixelFormat == .rgba8Unorm && texture.width == 1 && texture.arrayLength == 1, "a texture's defaults")
    check(texture.usage == .shaderRead && texture.allowGPUOptimizedContents, "a texture's use")
    texture = .texture2DDescriptor(pixelFormat: .bgra8Unorm, width: 300, height: 17, mipmapped: true)
    check(texture.mipmapLevelCount == 9 && texture.width == 300 && texture.height == 17, "levels down to one texel")
    texture = .texture2DDescriptor(pixelFormat: .bgra8Unorm, width: 300, height: 17, mipmapped: false)
    check(texture.mipmapLevelCount == 1, "one level")
    texture = .textureCubeDescriptor(pixelFormat: .r8Unorm, size: 64, mipmapped: true)
    check(texture.textureType == .typeCube && texture.height == 64 && texture.mipmapLevelCount == 7, "a cube")
    texture = .textureBufferDescriptor(with: .r32Float, width: 100, resourceOptions: .storageModePrivate, usage: .shaderWrite)
    check(texture.textureType == .typeTextureBuffer && texture.storageMode == .private && texture.usage == .shaderWrite, "a texture's buffer")

    texture.cpuCacheMode = .writeCombined
    check(texture.resourceOptions.contains(.cpuCacheModeWriteCombined) && texture.resourceOptions.contains(.storageModePrivate), "options are made of modes")
    texture.resourceOptions = .storageModeShared
    check(texture.storageMode == .shared && texture.cpuCacheMode == .defaultCache, "modes are parts of options")

    let copy = texture.copy() as! MTLTextureDescriptor
    check(copy == texture && copy.hash == texture.hash && copy !== texture, "a copy is equal")
    copy.width = 5
    check(copy != texture && texture.width == 100, "a copy is its own")
    check(MTLRegionMake2D(1, 2, 3, 4).size.depth == 1 && MTLRegionMake1D(1, 2).size.height == 1, "regions")
}

func pipelines() {
    let pipeline = MTLRenderPipelineDescriptor()
    let color = pipeline.colorAttachments[0]!
    check(color.pixelFormat == .invalid && !color.isBlendingEnabled && color.writeMask == .all, "a color attachment's defaults")
    check(color.sourceRGBBlendFactor == .one && color.destinationRGBBlendFactor == .zero && color.rgbBlendOperation == .add, "blending's defaults")
    color.pixelFormat = .bgra8Unorm
    check(pipeline.colorAttachments[0].pixelFormat == .bgra8Unorm, "elements belong to their array")
    let other = MTLRenderPipelineColorAttachmentDescriptor()
    other.pixelFormat = .r8Unorm
    pipeline.colorAttachments[3] = other
    other.pixelFormat = .r32Float
    check(pipeline.colorAttachments[3].pixelFormat == .r8Unorm, "setting an element copies it")
    pipeline.colorAttachments[3] = nil
    check(pipeline.colorAttachments[3].pixelFormat == .invalid, "and nothing resets it")

    pipeline.rasterSampleCount = 4
    pipeline.label = "Shape"
    let vertices = MTLVertexDescriptor()
    vertices.attributes[1].format = .float3
    vertices.layouts[2].stride = 32
    pipeline.vertexDescriptor = vertices
    vertices.layouts[2].stride = 48
    check(pipeline.vertexDescriptor!.layouts[2].stride == 32 && vertices.layouts[2].stepRate == 1, "the vertex descriptor is copied")
    let copy = pipeline.copy() as! MTLRenderPipelineDescriptor
    check(copy.label == "Shape" && copy.rasterSampleCount == 4 && copy.colorAttachments[0].pixelFormat == .bgra8Unorm, "a pipeline's copy")
    copy.colorAttachments[0].pixelFormat = .invalid
    check(color.pixelFormat == .bgra8Unorm, "its elements are its own")
    pipeline.reset()
    check(pipeline.label == nil && pipeline.rasterSampleCount == 1 && pipeline.colorAttachments[0].pixelFormat == .invalid, "reset")

    let pass = MTLRenderPassDescriptor()
    check(pass.colorAttachments[0].loadAction == .dontCare && pass.colorAttachments[0].storeAction == .store, "a color's actions")
    check(pass.depthAttachment.loadAction == .clear && pass.depthAttachment.storeAction == .dontCare && pass.depthAttachment.clearDepth == 1, "a depth's actions")
    check(pass.colorAttachments[0].clearColor.alpha == 1 && pass.colorAttachments[0].clearColor.red == 0, "the clear color")

    let options = MTLCompileOptions()
    options.languageVersion = .version2_4
    check((options.copy() as! MTLCompileOptions).languageVersion == .version2_4, "compile options")
    let sampler = MTLSamplerDescriptor()
    check(sampler.minFilter == .nearest && sampler.maxAnisotropy == 1 && sampler.normalizedCoordinates && sampler.lodMaxClamp == .greatestFiniteMagnitude, "a sampler's defaults")
    let depth = MTLDepthStencilDescriptor()
    check(depth.depthCompareFunction == .always && !depth.isDepthWriteEnabled && depth.frontFaceStencil.readMask == .max, "a depth state's defaults")
}

func rates() {
    let layer = MTLRasterizationRateLayerDescriptor(sampleCount: MTLSize(width: 3, height: 2, depth: 0))
    layer.horizontal.__setObject(0.5, atIndexedSubscript: 1)
    check(layer.horizontal.__objectAtIndexedSubscript(1).floatValue == 0.5 && layer.vertical.__objectAtIndexedSubscript(0).floatValue == 0, "rates")
    let map = MTLRasterizationRateMapDescriptor(__screenSize: MTLSize(width: 100, height: 50, depth: 0), layer: layer)
    check(map.layerCount == 1 && map.layers[0]!.horizontal.__objectAtIndexedSubscript(1).floatValue == 0.5, "a map's layer")
    map.layers[1] = layer
    check(map.layerCount == 2, "a layer that is added")
    map.layers[3] = layer
    check(map.layerCount == 2 && map.layers[3] != nil && map.layers[2] == nil, "layers after a gap")
    map.layers[2] = layer
    check(map.layerCount == 4 && (map.copy() as! MTLRasterizationRateMapDescriptor).layerCount == 4, "a gap that is filled")
}

func listeners() {
    if #available(macOS 26.0, *) { check(MTLSharedEventListener.shared() === MTLSharedEventListener.shared(), "the shared listener") }
    let queue = DispatchQueue(label: "Mine")
    check(MTLSharedEventListener(dispatchQueue: queue).dispatchQueue === queue, "a listener's queue")
    check(MTLSharedEventListener().dispatchQueue.label == "MTLSharedEventListener", "a listener's own queue")
}

func certification() {
    guard #available(macOS 14.0, *) else { return }
    check(!ProcessInfo.processInfo.responds(to: Selector(("noSuchMethod"))) && ProcessInfo.processInfo.responds(to: Selector(("isDeviceCertifiedFor:"))), "certification")
}

textures()
certification()
pipelines()
rates()
listeners()
if ProcessInfo.processInfo.environment["REPORT_DIFFERENCES"] != nil { exit(0) }

// MARK: The device, over a platform library that is a mock

let mock = dlopen(ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"]!, RTLD_NOW)
let liveObjects = unsafeBitCast(dlsym(mock, "mockLiveObjects"), to: (@convention(c) () -> Int32).self)
let failNextCommit = unsafeBitCast(dlsym(mock, "mockFailNextCommit"), to: (@convention(c) () -> Void).self)
let takeNotes = unsafeBitCast(dlsym(mock, "mockNotes"), to: (@convention(c) () -> UnsafePointer<CChar>).self)
/// What the platform library wrote down since the last time.
func notes() -> String { String(cString: takeNotes()) }

let device = MTLCreateSystemDefaultDevice()!
let queue = device.makeCommandQueue()!

func devices() {
    check(MTLCreateSystemDefaultDevice() === device && MTLCopyAllDevices().count == 1, "one object for a device")
    var observer: NSObjectProtocol?
    check(__MTLCopyAllDevicesWithObserver(&observer) { _, _ in }.count == 1 && observer != nil, "devices with an observer")
    MTLRemoveDeviceObserver(observer!)
    check(device.name == "Mock" && device.registryID == 77 && device.maxThreadsPerThreadgroup.height == 32, "what a device is")
    check(device.hasUnifiedMemory && device.location == .builtIn && !device.isLowPower && device.readWriteTextureSupport == .tier2, "more of it")
    check(device.supportsFamily(.apple3) && !device.supportsFamily(.apple4) && !device.supportsFamily(.mac2), "families")
    check(device.supportsTextureSampleCount(4) && !device.supportsTextureSampleCount(8), "sample counts")
    if #available(macOS 14.0, *) { check(device.architecture.name == "Mock", "the architecture") }
    var positions = [MTLSamplePosition](repeating: MTLSamplePosition(), count: 4)
    device.__getDefaultSamplePositions(&positions, count: 4)
    check(positions[0].x == 0.375 && positions[0].y == 0.125, "sample positions")
    check(MTLCopyAllDevices()[0] === device, "still the same")

    // What there is none of answers so.
    check(!device.supportsRaytracing && device.makeSharedEvent() != nil, "no ray tracing")
    do {
        _ = try device.makeBinaryArchive(descriptor: MTLBinaryArchiveDescriptor())
        check(false, "no archives")
    } catch {
        check((error as NSError).domain == "MTLDeviceErrorDomain", "the error of what is missing")
    }
    check(device.makeIndirectCommandBuffer(descriptor: MTLIndirectCommandBufferDescriptor(), maxCommandCount: 1, options: []) == nil, "no indirect commands")
}

func buffers() {
    let before = liveObjects()
    autoreleasepool {
        check(device.makeBuffer(length: 0, options: []) == nil && device.makeBuffer(length: 1 << 21, options: []) == nil, "lengths that fail")
        let buffer = device.makeBuffer(bytes: [1, 2, 3, 4] as [UInt8], length: 4, options: [])!
        check(buffer.length == 4 && buffer.contents().load(fromByteOffset: 2, as: UInt8.self) == 3, "a buffer's bytes")
        check(buffer.allocatedSize == 4 && buffer.hazardTrackingMode == .tracked && buffer.storageMode == .shared && buffer.resourceOptions.rawValue == 512, "a buffer")
        check(buffer.setPurgeableState(.keepCurrent) == .nonVolatile && buffer.heap == nil && buffer.device === device, "its state")
        check(device.currentAllocatedSize == 4, "what the device has made")
        _ = notes()
        buffer.__didModifyRange(NSRange(location: 1, length: 2))
        check(notes() == "modified 1+2;", "a modified range")

        var freed = 0
        autoreleasepool {
            let bytes = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 16)
            bytes.storeBytes(of: 9, as: UInt8.self)
            let shared = device.makeBuffer(bytesNoCopy: bytes, length: 16, options: []) { pointer, length in
                freed = Int(length)
                pointer.deallocate()
            }!
            check(shared.contents().load(as: UInt8.self) == 9 && freed == 0, "a program's memory")
        }
        check(freed == 16, "is given back")

        let descriptor = MTLHeapDescriptor()
        descriptor.size = 1024
        let heap = device.makeHeap(descriptor: descriptor)!
        autoreleasepool {
            let first = heap.makeBuffer(length: 100, options: .storageModePrivate)!
            check(heap.usedSize == 256 && first.heap === heap && heap.maxAvailableSize(alignment: 1) == 768, "a heap's buffer")
            check(heap.makeBuffer(length: 800, options: .storageModePrivate) == nil, "a full heap")
        }
        check(heap.usedSize == 0, "an empty heap")
    }
    check(liveObjects() == before && device.currentAllocatedSize == 0, "all of it is released")
}

func texturesOfDevice() {
    let before = liveObjects()
    autoreleasepool {
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 8, height: 4, mipmapped: false)
        let texture = device.makeTexture(descriptor: descriptor)!
        check(texture.width == 8 && texture.pixelFormat == .rgba8Unorm && texture.allocatedSize == 128 && texture.usage == .shaderRead, "a texture")
        _ = notes()
        texture.replace(region: MTLRegionMake2D(1, 1, 2, 2), mipmapLevel: 0, withBytes: [UInt32](1...8), bytesPerRow: 16)
        check(notes() == "replace 32;", "the length of what is replaced")
        var read = [UInt32](repeating: 0, count: 4)
        texture.getBytes(&read, bytesPerRow: 8, from: MTLRegionMake2D(1, 1, 2, 2), mipmapLevel: 0)
        check(read == [1, 2, 5, 6], "a texture's bytes")
        let view = texture.makeTextureView(pixelFormat: .bgra8Unorm)!
        check(view.parent === texture && view.pixelFormat == .bgra8Unorm && view.allocatedSize == 0 && view.rootResource === texture, "a view")
        descriptor.pixelFormat = .invalid
        check(device.makeTexture(descriptor: descriptor) == nil, "a texture that fails")

        descriptor.pixelFormat = .bgra8Unorm
        descriptor.storageMode = .private
        let shared = device.makeSharedTexture(descriptor: descriptor)!
        check(shared.isShareable && device.makeSharedTexture(handle: shared.makeSharedTextureHandle()!) === shared && !texture.isShareable, "a shared texture")

        // A surface gets what is drawn into its texture.
        let surface = IOSurfaceCreate([kIOSurfaceWidth: 8, kIOSurfaceHeight: 4, kIOSurfaceBytesPerElement: 4, kIOSurfacePixelFormat: 0x4247_5241] as CFDictionary)!
        IOSurfaceGetBaseAddress(surface).storeBytes(of: 0x0102_0304, as: UInt32.self)
        let shown = device.makeTexture(descriptor: .texture2DDescriptor(pixelFormat: .bgra8Unorm, width: 8, height: 4, mipmapped: false), iosurface: surface, plane: 0)!
        shown.getBytes(&read, bytesPerRow: 32, from: MTLRegionMake2D(0, 0, 1, 1), mipmapLevel: 0)
        check(read[0] == 0x0102_0304 && shown.iosurface == surface, "a surface's pixels")
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = shown
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].clearColor = MTLClearColorMake(1, 0, 1, 1)
        let commands = queue.makeCommandBuffer()!
        commands.makeRenderCommandEncoder(descriptor: pass)!.endEncoding()
        commands.commit()
        commands.waitUntilCompleted()
        check(IOSurfaceGetBaseAddress(surface).load(as: UInt32.self) == 0xFFFF_00FF, "what is drawn is in the surface")

        _ = notes()
        let sampler = MTLSamplerDescriptor()
        sampler.minFilter = .linear
        sampler.sAddressMode = .repeat
        sampler.label = "Smooth"
        check(device.makeSamplerState(descriptor: sampler)!.label == "Smooth" && notes() == "sampler 1 2 -1;", "a sampler")
        let depth = MTLDepthStencilDescriptor()
        depth.isDepthWriteEnabled = true
        depth.backFaceStencil.writeMask = 0xF0
        check(device.makeDepthStencilState(descriptor: depth) != nil && notes() == "depth 7 1 f0;", "a depth state")
    }
    check(liveObjects() == before, "textures are released")
}

func libraries() throws -> (render: MTLRenderPipelineState, compute: MTLComputePipelineState) {
    let data = Data("MOCK vshape ffill ksum".utf8)
    let library = try device.makeLibrary(data: data.withUnsafeBytes { DispatchData(bytes: $0) } as __DispatchData)
    check(library.functionNames == ["shape", "fill", "sum"] && library.makeFunction(name: "none") == nil, "a library's functions")
    func problem(_ body: () throws -> Any) -> NSError? {
        do { _ = try body() } catch { return error as NSError }
        return nil
    }
    check(problem { try device.makeLibrary(URL: URL(fileURLWithPath: "/no/such.metallib")) }?.code == 6, "a file that is missing")
    check(problem { try device.makeLibrary(source: "kernel void f() {}", options: nil) }?.domain == "MTLLibraryErrorDomain", "source")
    check(device.makeDefaultLibrary() == nil && problem { try device.makeDefaultLibrary(bundle: .main) }?.code == 6, "no default library")

    let shape = library.makeFunction(name: "shape")!, fill = library.makeFunction(name: "fill")!, sum = library.makeFunction(name: "sum")!
    check(shape.functionType == .vertex && sum.functionType == .kernel && shape.name == "shape" && shape.patchControlPointCount == -1, "functions")
    let attribute = shape.vertexAttributes![0]
    check(attribute.name == "position" && attribute.attributeIndex == 2 && attribute.attributeType == .float3 && attribute.isActive, "a vertex attribute")
    check(fill.vertexAttributes == nil && fill.functionConstantsDictionary.isEmpty, "no attributes")

    _ = notes()
    let constants = MTLFunctionConstantValues()
    constants.setConstantValue([Float(1), 2], type: .float2, index: 3)
    constants.setConstantValue([true], type: .bool, withName: "bright")
    _ = try library.makeFunction(name: "fill", constantValues: constants)
    let written = Set(notes().split(separator: ";"))
check(written == ["constant - 3 4:0000803f00000040", "constant bright 0 53:01"], "constants")
    check(problem { try library.makeFunction(name: "g", constantValues: constants) }?.code == 5, "a function that is missing")

    let descriptor = MTLRenderPipelineDescriptor()
    check(problem { try device.makeRenderPipelineState(descriptor: descriptor) } != nil, "a pipeline of nothing")
    descriptor.vertexFunction = shape
    check(problem { try device.makeRenderPipelineState(descriptor: descriptor) }?.localizedDescription == "there is no fragment function", "a pipeline's error")
    descriptor.fragmentFunction = fill
    descriptor.label = "Shape"
    descriptor.rasterSampleCount = 4
    descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
    descriptor.colorAttachments[0].isBlendingEnabled = true
    descriptor.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
    _ = notes()
    _ = try device.makeRenderPipelineState(descriptor: descriptor)
    check(notes() == "pipeline 80 1 4 f 4;", "a pipeline without vertices")
    descriptor.vertexDescriptor!.attributes[1].format = .float3
    descriptor.vertexDescriptor!.attributes[1].offset = 12
    descriptor.vertexDescriptor!.attributes[1].bufferIndex = 3
    descriptor.vertexDescriptor!.layouts[3].stride = 32
    var reflection: MTLRenderPipelineReflection?
    let render = try device.makeRenderPipelineState(descriptor: descriptor, options: .bindingInfo, reflection: &reflection)
    check(notes() == "pipeline 80 1 4 f 4;vertex 30 12 3 32 1 1;" && render.label == "Shape", "a pipeline")

    let uniforms = reflection!.vertexBindings[0] as! MTLBufferBinding
    check(uniforms.name == "uniforms" && uniforms.index == 4 && uniforms.type == .buffer && uniforms.bufferDataSize == 112, "a buffer's binding")
    // A system framework may have loaded Apple's Metal beside this one, and then Swift would not find these to be of the class:
    // it is not asked to check them.
    let members = uniforms.bufferStructType!.value(forKey: "members") as! NSArray as! [NSObject]
    check(members.count == 2 && members.map { $0.value(forKey: "name") as! String } == ["matrix", "lights"] && (members[0].value(forKey: "dataType") as! UInt) == MTLDataType.float4x4.rawValue && (members[1].value(forKey: "offset") as! Int) == 64, "a struct's members")
    let lights = uniforms.bufferStructType!.memberByName("lights")!.arrayType()!
    check(lights.arrayLength == 3 && lights.stride == 16 && lights.elementStructType()!.memberByName("power")!.offset == 0, "an array of structs")
    check(uniforms.bufferStructType!.memberByName("matrix")!.structType() == nil && uniforms.bufferStructType!.memberByName("matrix")!.arrayType() == nil, "a plain member")
    let picture = reflection!.fragmentBindings[0] as! MTLTextureBinding
    check(picture.textureType == .type2D && picture.textureDataType == .float && picture.type == .texture, "a texture's binding")

    check(problem { try device.makeComputePipelineState(function: fill) }?.localizedDescription == "the function is not a kernel", "a compute pipeline's error")
    let compute = try device.makeComputePipelineState(function: sum)
    check(compute.maxTotalThreadsPerThreadgroup == 512 && compute.threadExecutionWidth == 32 && compute.staticThreadgroupMemoryLength == 48, "a compute pipeline")

    let done = DispatchSemaphore(value: 0)
    device.makeComputePipelineState(function: sum) { state, error in
        check(state != nil && error == nil, "a pipeline made later")
        done.signal()
    }
    check(done.wait(timeout: .now() + 5) == .success, "is made")
    return (render, compute)
}

final class Drawable: NSObject, MTLDrawable {
    var count = 0
    func present() { count += 1 }
    func present(at presentationTime: CFTimeInterval) {}
    func present(afterMinimumDuration duration: CFTimeInterval) {}
    func addPresentedHandler(_ block: @escaping MTLDrawablePresentedHandler) {}
    var presentedTime: CFTimeInterval { 0 }
    var drawableID: UInt { 0 }
}

/// Values that handlers add to.
final class Order: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String] = []
    func add(_ value: String) { lock.withLock { values.append(value) } }
    var all: [String] { lock.withLock { values } }
}

func commands() {
    let before = liveObjects()
    autoreleasepool {
        let order = Order()
        let buffer = queue.makeCommandBuffer()!
        check(buffer.status == .notEnqueued && buffer.retainedReferences && buffer.label == nil && buffer.error == nil, "a new command buffer")
        check(!queue.makeCommandBufferWithUnretainedReferences()!.retainedReferences, "references that are not kept")
        buffer.enqueue()
        check(buffer.status == .enqueued, "in the queue")
        buffer.addScheduledHandler { _ in order.add("scheduled") }
        buffer.addCompletedHandler { finished in
            // A handler may wait for its own buffer.
            finished.waitUntilCompleted()
            Thread.sleep(forTimeInterval: 0.05)
            order.add(finished.status == .completed ? "completed" : "not completed")
        }
        let drawable = Drawable()
        buffer.present(drawable)
        buffer.commit()
        check(buffer.status == .committed && drawable.count == 0, "committed")
        buffer.waitUntilCompleted()
        check(order.all == ["scheduled", "completed"] && buffer.status == .completed && drawable.count == 1, "waiting")

        failNextCommit()
        let failed = queue.makeCommandBuffer()!
        failed.addCompletedHandler { order.add($0.error!.localizedDescription) }
        failed.present(drawable)
        failed.commit()
        failed.waitUntilCompleted()
        check(failed.status == .error && order.all.last == "the device was lost" && drawable.count == 1, "work that fails")
        check((failed.error! as NSError).domain == MTLCommandBufferErrorDomain, "its error")
    }
    check(liveObjects() == before, "command buffers are released")
}

func events() {
    let event = device.makeSharedEvent()!
    check(event.signaledValue == 0 && event.device === device, "a new event")
    let order = Order()
    let done = DispatchSemaphore(value: 0)
    event.notify(MTLSharedEventListener(dispatchQueue: DispatchQueue(label: "Mine")), atValue: 3) { _, value in
        order.add("\(value)")
        done.signal()
    }
    event.signaledValue = 2
    check(done.wait(timeout: .now() + 0.02) == .timedOut, "not yet")
    event.signaledValue = 5
    check(done.wait(timeout: .now() + 5) == .success && order.all == ["5"], "the value is reached")
    event.signaledValue = 2
    check(event.signaledValue == 5, "a value only rises")
    if #available(macOS 12.0, *) { check(!event.wait(untilSignaledValue: 9, timeoutMS: 10) && event.wait(untilSignaledValue: 5, timeoutMS: 10), "waiting for a value") }
    let other = device.makeSharedEvent(handle: event.makeSharedEventHandle())!
    other.signaledValue = 7
    check(other !== event && event.signaledValue == 7, "an event from a handle")

    let buffer = queue.makeCommandBuffer()!
    buffer.encodeSignalEvent(event, value: 8)
    check(event.signaledValue == 7, "encoded only")
    buffer.commit()
    buffer.waitUntilCompleted()
    check(event.signaledValue == 8, "signalled by the work")
}

func encoders(_ render: MTLRenderPipelineState, _ compute: MTLComputePipelineState) {
    let before = liveObjects()
    autoreleasepool {
        let buffer = queue.makeCommandBuffer()!
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 4, height: 2, mipmapped: true)
        let texture = device.makeTexture(descriptor: descriptor)!, bytes = device.makeBuffer(length: 64, options: [])!
        _ = notes()

        let computing = buffer.makeComputeCommandEncoder(dispatchType: .concurrent)!
        check(computing.dispatchType == .concurrent, "how it is dispatched")
        computing.setComputePipelineState(compute)
        computing.__setBuffers([bytes, nil], offsets: [16, 0], with: NSRange(location: 1, length: 2))
        computing.setBufferOffset(32, index: 1)
        computing.setBytes([1, 2, 3] as [Int32], length: 12, index: 4)
        computing.setTexture(texture, index: 0)
        computing.setThreadgroupMemoryLength(256, index: 0)
        computing.__memoryBarrier(resources: [bytes, texture], count: 2)
        computing.dispatchThreadgroups(MTLSize(width: 2, height: 3, depth: 1), threadsPerThreadgroup: MTLSize(width: 8, height: 1, depth: 1))
        computing.endEncoding()
        check(notes() == "pipeline c;buffer b 16 1;buffer - 0 2;offset 32 1;bytes 12 4;texture t 0;memory 256 0;barrier 3;dispatch 2 3 1 of 8 1 1;end;", "computing")
        computing.setBufferOffset(0, index: 0)
        computing.endEncoding()
        check(notes() == "", "nothing after the end")

        let pass = MTLRenderPassDescriptor()
        check(buffer.makeRenderCommandEncoder(descriptor: pass) == nil, "a pass without a texture")
        pass.colorAttachments[0].texture = texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].clearColor = MTLClearColorMake(0, 1, 0, 1)
        let drawing = buffer.makeRenderCommandEncoder(descriptor: pass)!
        drawing.setRenderPipelineState(render)
        drawing.__setViewports([MTLViewport(originX: 0, originY: 0, width: 4, height: 2, znear: 0, zfar: 1)], count: 1)
        drawing.setScissorRect(MTLScissorRect(x: 1, y: 0, width: 2, height: 2))
        drawing.setCullMode(.back)
        drawing.setStencilReferenceValue(3)
        drawing.setVertexBuffer(bytes, offset: 0, index: 3)
        drawing.setFragmentTexture(texture, index: 1)
        drawing.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        drawing.drawIndexedPrimitives(type: .triangleStrip, indexCount: 4, indexType: .uint16, indexBuffer: bytes, indexBufferOffset: 8, instanceCount: 2, baseVertex: -1, baseInstance: 5)
        drawing.endEncoding()
        check(notes() == "pass 2 1 1;pipeline p;viewport 4 1;scissor 1 0 2 2;cull 2;stencil 3 3;buffer b 0 3;texture t 1;draw 3 0 3 1 0;indexed 4 4 0 8 2 -1 5;end;", "drawing")

        let copying = buffer.makeBlitCommandEncoder()!
        copying.__fill(bytes, range: NSRange(location: 32, length: 4), value: 7)
        copying.copy(from: texture, sourceSlice: 0, sourceLevel: 0, sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0), sourceSize: MTLSize(width: 4, height: 2, depth: 1),
                     to: bytes, destinationOffset: 0, destinationBytesPerRow: 16, destinationBytesPerImage: 32)
        copying.copy(from: bytes, sourceOffset: 32, to: bytes, destinationOffset: 40, size: 4)
        copying.copy(from: texture, to: texture)
        copying.synchronize(resource: bytes)
        copying.endEncoding()
        check(notes() == "copy 0.0 to 0.0 4x2;copy 0.1 to 0.1 2x1;copy 0.2 to 0.2 1x1;synchronize b -;end;", "copying")
        buffer.commit()
        buffer.waitUntilCompleted()
        let result = bytes.contents()
        check(result.load(as: UInt32.self) == 0xFF00_FF00 && result.load(fromByteOffset: 40, as: UInt32.self) == 0x0707_0707, "the bytes")
    }
    // An encoder and a command buffer that a program drops are released too.
    autoreleasepool { _ = queue.makeCommandBuffer()!.makeBlitCommandEncoder() }
    check(liveObjects() == before, "encoders are released")
}

func capturing() {
    let manager = MTLCaptureManager.shared()
    check(!manager.isCapturing && !manager.supportsDestination(.gpuTraceDocument), "no capturing")
    let descriptor = MTLCaptureDescriptor()
    descriptor.captureObject = device
    do {
        try manager.startCapture(with: descriptor)
        check(false, "capturing starts")
    } catch {
        check((error as NSError).domain == MTLCaptureErrorDomain, "the error of capturing")
    }
    let scope = manager.makeCaptureScope(commandQueue: queue)
    scope.label = "Frame"
    scope.begin()
    scope.end()
    check(scope.label == "Frame" && scope.commandQueue === queue && scope.device === device, "a scope")
}

devices()
buffers()
texturesOfDevice()
let made = try libraries()
commands()
events()
encoders(made.render, made.compute)
capturing()
print("passed")
