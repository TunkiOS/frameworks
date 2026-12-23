#if os(macOS)
import Darwin
import SceneCore
import SceneGL
import SceneSCN

/// OpenGL as the system's framework has it, found when it's first needed: the module doesn't link against it.
struct OpenGLLibrary: @unchecked Sendable {

    typealias Context = OpaquePointer

    private let handle: UnsafeMutableRawPointer
    let setCurrent: @convention(c) (Context?) -> Int32
    let current: @convention(c) () -> Context?
    private let choose: @convention(c) (UnsafePointer<Int32>, UnsafeMutablePointer<OpaquePointer?>, UnsafeMutablePointer<Int32>) -> Int32
    private let create: @convention(c) (OpaquePointer, Context?, UnsafeMutablePointer<Context?>) -> Int32
    private let destroyFormat: @convention(c) (OpaquePointer) -> Int32
    let destroy: @convention(c) (Context) -> Int32

    static let shared = OpenGLLibrary()

    private init?() {
        guard let handle = dlopen("/System/Library/Frameworks/OpenGL.framework/OpenGL", RTLD_LAZY) else { return nil }
        func find<T>(_ name: String, as type: T.Type) -> T? { dlsym(handle, name).map { unsafeBitCast($0, to: type) } }
        guard let setCurrent = find("CGLSetCurrentContext", as: (@convention(c) (Context?) -> Int32).self),
              let current = find("CGLGetCurrentContext", as: (@convention(c) () -> Context?).self),
              let choose = find("CGLChoosePixelFormat", as: (@convention(c) (UnsafePointer<Int32>, UnsafeMutablePointer<OpaquePointer?>, UnsafeMutablePointer<Int32>) -> Int32).self),
              let create = find("CGLCreateContext", as: (@convention(c) (OpaquePointer, Context?, UnsafeMutablePointer<Context?>) -> Int32).self),
              let destroyFormat = find("CGLDestroyPixelFormat", as: (@convention(c) (OpaquePointer) -> Int32).self),
              let destroy = find("CGLDestroyContext", as: (@convention(c) (Context) -> Int32).self) else { return nil }
        self.handle = handle
        self.setCurrent = setCurrent
        self.current = current
        self.choose = choose
        self.create = create
        self.destroyFormat = destroyFormat
        self.destroy = destroy
    }

    func function(_ name: String) -> UnsafeRawPointer? { dlsym(handle, name).map { UnsafeRawPointer($0) } }

    /// A context of the core profile that draws into no window.
    func makeContext() -> Context? {
        // The core profile (99, 0x3200), 24 bits of color (8) and depth (12), with a renderer that isn't on a screen allowed (96).
        for attributes: [Int32] in [[99, 0x3200, 8, 24, 11, 8, 12, 24, 13, 8, 73, 96, 0], [99, 0x3200, 8, 24, 12, 24, 0]] {
            var format: OpaquePointer?
            var count: Int32 = 0
            guard choose(attributes, &format, &count) == 0, let format else { continue }
            defer { _ = destroyFormat(format) }
            var context: Context?
            if create(format, nil, &context) == 0, let context { return context }
        }
        return nil
    }
}

/// Draws frames into a framebuffer of its own, for snapshots.
final class OffscreenGL: SnapshotRenderBackend {

    private let library: OpenGLLibrary
    private let context: OpenGLLibrary.Context
    private let renderer: OpenGLRenderer
    private var framebuffer: OpenGLFramebuffer?
    private var samples = 0

    init?() {
        guard let library = OpenGLLibrary.shared, let context = library.makeContext() else { return nil }
        let before = library.current()
        defer { _ = library.setCurrent(before) }
        _ = library.setCurrent(context)
        guard let renderer = try? OpenGLRenderer(loader: library.function, dialect: .openGL33) else {
            _ = library.destroy(context)
            return nil
        }
        self.library = library
        self.context = context
        self.renderer = renderer
    }

    deinit {
        let before = library.current()
        _ = library.setCurrent(context)
        framebuffer?.releaseResources()
        renderer.releaseResources()
        _ = library.setCurrent(before)
        _ = library.destroy(context)
    }

    func beginFrame(target: RenderTargetDescriptor) throws(RenderError) -> RecordedCommandBuffer {
        guard target.width > 0, target.height > 0 else { throw .targetUnavailable }
        return RecordedCommandBuffer(target: target)
    }

    func endFrame(_ commands: consuming RecordedCommandBuffer) throws(RenderError) { _ = try snapshot(commands) }

    func snapshot(_ commands: RecordedCommandBuffer) throws(RenderError) -> ImageBuffer {
        let target = commands.target
        let before = library.current()
        defer { _ = library.setCurrent(before) }
        _ = library.setCurrent(context)
        if framebuffer == nil || framebuffer!.width != target.width || framebuffer!.height != target.height || samples != target.sampleCount {
            framebuffer?.releaseResources()
            framebuffer = nil
            do {
                framebuffer = try renderer.makeFramebuffer(width: target.width, height: target.height, sampleCount: target.sampleCount)
                samples = target.sampleCount
            } catch {
                throw .backendFailure("\(error)")
            }
        }
        return renderer.drawAndRead(commands, into: framebuffer!)
    }
}

/// Draws frames into the context that's current, which is the program's.
final class CurrentGL: RenderBackend {

    private let renderer: OpenGLRenderer

    init?() {
        guard let library = OpenGLLibrary.shared, library.current() != nil,
              let renderer = try? OpenGLRenderer(loader: library.function, dialect: .openGL33) else { return nil }
        self.renderer = renderer
    }

    func beginFrame(target: RenderTargetDescriptor) throws(RenderError) -> RecordedCommandBuffer { RecordedCommandBuffer(target: target) }

    func endFrame(_ commands: consuming RecordedCommandBuffer) throws(RenderError) { renderer.draw(commands) }
}

extension EngineRenderer {

    /// A renderer whose frames are images; nil without OpenGL.
    public static func offscreen() -> EngineRenderer? { OffscreenGL().map { EngineRenderer(backend: $0) } }

    /// A renderer that draws into the program's current context; nil when that has no core profile.
    public static func inCurrentContext() -> EngineRenderer? { CurrentGL().map { EngineRenderer(backend: $0) } }

    /// Tells the program's contexts apart.
    public static var currentContext: OpaquePointer? { OpenGLLibrary.shared?.current() }
}
#endif
