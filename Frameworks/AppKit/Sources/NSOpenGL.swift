#if os(macOS)
import AppKitPrivate
import Foundation
import OpenGL

/// The OpenGL classes' process-wide options.
nonisolated(unsafe) private var openGLOptions = OpenGLOptions()

/// Keeps the option, for the options that keep values.
@c @implementation public func NSOpenGLSetOption(_ pname: NSOpenGLGlobalOption, _ param: GLint) {
    openGLOptions.set(pname.rawValue, to: param)
}

/// The option's value; a name that is not an option leaves the value as it is.
@c @implementation public func NSOpenGLGetOption(_ pname: NSOpenGLGlobalOption, _ param: UnsafeMutablePointer<GLint>) {
    if let value = openGLOptions.value(of: pname.rawValue) { param.pointee = value }
}

/// Version 1.2 of the interface.
@c @implementation public func NSOpenGLGetVersion(_ major: UnsafeMutablePointer<GLint>?, _ minor: UnsafeMutablePointer<GLint>?) {
    major?.pointee = OpenGLOptions.version.major
    minor?.pointee = OpenGLOptions.version.minor
}

@objc @implementation
extension NSOpenGLPixelFormat {
    @nonobjc private var format: CGLPixelFormatObj?
    @nonobjc private var screens: GLint = 0

    /// Keeps the Core OpenGL format.
    @objc(initWithCGLPixelFormatObj:) init?(cglPixelFormatObj format: CGLPixelFormatObj) {
        self.format = CGLRetainPixelFormat(format)
        var count: GLint = 0
        CGLDescribePixelFormat(format, 0, kCGLPFAVirtualScreenCount, &count)
        screens = count
        super.init()
    }

    /// Chooses the Core OpenGL format the attributes ask for.
    @objc(initWithAttributes:) convenience init?(attributes attribs: UnsafePointer<NSOpenGLPixelFormatAttribute>) {
        var chosen: CGLPixelFormatObj?
        var count: GLint = 0
        let result = attribs.withMemoryRebound(to: CGLPixelFormatAttribute.self, capacity: 1) { CGLChoosePixelFormat($0, &chosen, &count) }
        guard result == kCGLNoError, let chosen else { return nil }
        self.init(cglPixelFormatObj: chosen)
        CGLReleasePixelFormat(chosen)
    }

    deinit {
        if let format { CGLReleasePixelFormat(format) }
    }

    /// The attribute's value in the Core OpenGL format, 0 when it has none.
    @objc(getValues:forAttribute:forVirtualScreen:)
    func getValues(_ vals: UnsafeMutablePointer<GLint>, forAttribute attrib: NSOpenGLPixelFormatAttribute, forVirtualScreen screen: GLint) {
        vals.pointee = 0
        guard let format else { return }
        CGLDescribePixelFormat(format, screen, CGLPixelFormatAttribute(rawValue: attrib), vals)
    }

    /// The format's virtual screens.
    @objc var numberOfVirtualScreens: GLint { screens }

    /// The Core OpenGL format.
    @objc(CGLPixelFormatObj) var cglPixelFormatObj: CGLPixelFormatObj? { format }
}

@objc @implementation
extension NSOpenGLPixelBuffer {
    @nonobjc private var width: GLsizei = 0
    @nonobjc private var height: GLsizei = 0
    @nonobjc private var target: GLenum = 0
    @nonobjc private var internalFormat: GLenum = 0
    @nonobjc private var maxLevel: GLint = 0

    /// Keeps the buffer's size and texture description.
    @objc(initWithTextureTarget:textureInternalFormat:textureMaxMipMapLevel:pixelsWide:pixelsHigh:)
    init?(textureTarget target: GLenum, textureInternalFormat format: GLenum, textureMaxMipMapLevel maxLevel: GLint, pixelsWide: GLsizei, pixelsHigh: GLsizei) {
        self.target = target
        internalFormat = format
        self.maxLevel = maxLevel
        width = pixelsWide
        height = pixelsHigh
        super.init()
    }

    /// The width given.
    @objc var pixelsWide: GLsizei { width }
    /// The height given.
    @objc var pixelsHigh: GLsizei { height }
    /// The target given.
    @objc var textureTarget: GLenum { target }
    /// The format given.
    @objc var textureInternalFormat: GLenum { internalFormat }
    /// The level given.
    @objc var textureMaxMipMapLevel: GLint { maxLevel }
}

/// The contexts that exist, by their Core OpenGL context, for the current context.
nonisolated(unsafe) private let openGLContexts = NSMapTable<NSValue, NSOpenGLContext>.strongToWeakObjects()

@objc @implementation
extension NSOpenGLContext {
    @nonobjc private var context: CGLContextObj?
    @nonobjc private var format: NSOpenGLPixelFormat?
    @nonobjc fileprivate var drawable = OpenGLDrawable.none
    @nonobjc fileprivate weak var drawableView: NSView?
    @nonobjc fileprivate var drawableBuffer: NSOpenGLPixelBuffer?

    /// A Core OpenGL context of the format, sharing with the other context.
    @objc(initWithFormat:shareContext:) init?(format: NSOpenGLPixelFormat, share: NSOpenGLContext?) {
        guard let pixelFormat = format.cglPixelFormatObj else { return nil }
        var made: CGLContextObj?
        guard CGLCreateContext(pixelFormat, share?.cglContextObj, &made) == kCGLNoError, let made else { return nil }
        context = made
        self.format = format
        super.init()
        openGLContexts.setObject(self, forKey: NSValue(pointer: UnsafeRawPointer(made)))
    }

    deinit {
        if let context {
            openGLContexts.removeObject(forKey: NSValue(pointer: UnsafeRawPointer(context)))
            if CGLGetCurrentContext() == context { CGLSetCurrentContext(nil) }
            CGLReleaseContext(context)
        }
    }

    /// The format given.
    @objc var pixelFormat: NSOpenGLPixelFormat { format! }

    /// The view drawn to.
    @objc weak var view: NSView? {
        get { drawableView }
        set {
            drawableView = newValue
            drawableBuffer = nil
            attach(newValue.map { .view(ObjectIdentifier($0)) } ?? .none)
        }
    }

    /// Draws for the view through the surface host, leaving `view` as it is.
    @nonobjc final func drawForOpenGLView(_ openGLView: NSView) {
        drawableBuffer = nil
        attach(.view(ObjectIdentifier(openGLView)))
    }

    @nonobjc fileprivate final func attach(_ target: OpenGLDrawable) {
        drawable = target
        if let context { OpenGLSurfaces.host.attach(context: OpaquePointer(context), to: target) }
    }

    /// Draws to nothing.
    @objc func clearDrawable() {
        drawableView = nil
        drawableBuffer = nil
        attach(.none)
        if let context { CGLClearDrawable(context) }
    }

    /// Tells Core OpenGL the drawable changed, and the host where it is now.
    @objc func update() {
        guard let context else { return }
        CGLUpdateContext(context)
        OpenGLSurfaces.host.attach(context: OpaquePointer(context), to: drawable)
    }

    /// Swaps or flushes the drawable.
    @objc func flushBuffer() {
        if let context { CGLFlushDrawable(context) }
    }

    /// Makes the context current on this thread.
    @objc func makeCurrentContext() {
        CGLSetCurrentContext(context)
    }

    /// No context is current on this thread.
    @objc class func clearCurrentContext() {
        CGLSetCurrentContext(nil)
    }

    /// The context whose Core OpenGL context is current on this thread.
    @objc(currentContext) class var current: NSOpenGLContext? {
        get {
            guard let current = CGLGetCurrentContext() else { return nil }
            return openGLContexts.object(forKey: NSValue(pointer: UnsafeRawPointer(current)))
        }
    }

    /// Sets the Core OpenGL parameter of the same number.
    @objc(setValues:forParameter:) func setValues(_ vals: UnsafePointer<GLint>, for param: NSOpenGLContext.Parameter) {
        guard let context else { return }
        CGLSetParameter(context, CGLContextParameter(rawValue: UInt32(truncatingIfNeeded: param.rawValue)), vals)
    }

    /// Reads the Core OpenGL parameter of the same number.
    @objc(getValues:forParameter:) func getValues(_ vals: UnsafeMutablePointer<GLint>, for param: NSOpenGLContext.Parameter) {
        guard let context else { return }
        CGLGetParameter(context, CGLContextParameter(rawValue: UInt32(truncatingIfNeeded: param.rawValue)), vals)
    }

    /// The Core OpenGL context's virtual screen.
    @objc var currentVirtualScreen: GLint {
        get {
            var screen: GLint = 0
            if let context { CGLGetVirtualScreen(context, &screen) }
            return screen
        }
        set {
            if let context { CGLSetVirtualScreen(context, newValue) }
        }
    }

    /// The Core OpenGL context.
    @objc(CGLContextObj) var cglContextObj: CGLContextObj? { context }
}

@objc(NSOpenGLPixelBuffer) @implementation
extension NSOpenGLContext {
    /// Draws into the buffer from now on.
    @objc(setPixelBuffer:cubeMapFace:mipMapLevel:currentVirtualScreen:)
    func setPixelBuffer(_ pixelBuffer: NSOpenGLPixelBuffer, cubeMapFace face: GLenum, mipMapLevel level: GLint, currentVirtualScreen screen: GLint) {
        drawableView = nil
        drawableBuffer = pixelBuffer
        attach(.pixelBuffer(ObjectIdentifier(pixelBuffer), face: face, level: level))
        currentVirtualScreen = screen
    }
}
#endif
