import CoreGraphics
import Foundation
import IOSurface
import OpenGLES
import OpenGLES.ES2
import OpenGLES.ES3

// The engine is the one that TKP_EGL_LIBRARY names, or else the one in MockPlatform.c. macOS 27.0 has Apple's framework for Mac
// Catalyst: testApples also passes there with this program linked to it, and the program ends after it then. The rest needs drawables
// that Apple's doesn't take, and follows the documentation.

func check(_ condition: Bool, _ what: String, line: Int = #line) {
    if !condition { fatalError("\(what) (line \(line))") }
}

let environment = ProcessInfo.processInfo.environment
let hasMock = environment["TKP_EGL_LIBRARY"] == nil
if hasMock { setenv("TKP_EGL_LIBRARY", environment["TKP_PLATFORM_LIBRARY"] ?? "", 1) }

/// A drawable as `CAEAGLLayer` is one.
final class Screen: NSObject, EAGLDrawable {
    var drawableProperties: [String: Any]!
    @objc var bounds = CGRect(x: 0, y: 0, width: 8, height: 4)
    @objc var contentsScale: CGFloat = 2
    @objc var isOpaque = false
    @objc var contents: Any?

    /// The color of a pixel of the picture, from the upper left corner.
    func color(x: Int, y: Int) -> [UInt8] {
        let image = contents as! CGImage, data = image.dataProvider!.data! as Data
        return Array(data[(y * image.bytesPerRow + x * 4)...].prefix(4))
    }
}

var major: UInt32 = 0, minor: UInt32 = 0
EAGLGetVersion(&major, &minor)
check(major == 1 && minor == 0, "the version of EAGL")
check(EAGLContext.current() == nil && glGetString(GLenum(GL_VERSION)) == nil && glGetError() == 0, "calls without a context do nothing")

func testApples() {
    check(kEAGLDrawablePropertyRetainedBacking == "EAGLDrawablePropertyRetained", "retained")
    check(kEAGLDrawablePropertyColorFormat == "EAGLDrawablePropertyColorFormat", "color format")
    check(kEAGLColorFormatRGBA8 == "EAGLColorFormat8888" && kEAGLColorFormatRGB565 == "EAGLColorFormat565", "formats")
    check(kEAGLColorFormatSRGBA8 == "EAGLColorFormatS8888", "sRGB")
    let context = EAGLContext(api: .openGLES2)!
    check(!context.isMultiThreaded && context.debugLabel == nil && context.sharegroup.debugLabel == nil, "a new context")
    check(EAGLContext(api: .openGLES2, sharegroup: context.sharegroup) != nil, "a group for one version")
    check(EAGLContext(api: .openGLES3, sharegroup: context.sharegroup) == nil, "and not for another")
    EAGLContext.setCurrent(context)
    check(String(cString: glGetString(GLenum(GL_VERSION))).hasPrefix("OpenGL ES 2.0 "), "the version")
    var renderbuffer: GLuint = 0
    glGenRenderbuffers(1, &renderbuffer)
    glBindRenderbuffer(GLenum(GL_RENDERBUFFER), renderbuffer)
    check(context.renderbufferStorage(UInt(GL_RENDERBUFFER), from: nil), "nothing to let go of")
    EAGLContext.setCurrent(nil)
}
testApples()
if Bundle(for: EAGLContext.self).bundlePath.hasPrefix("/System/") {
    print("OpenGLES: passed what Apple's has as well")
    exit(0)
}

do {
    let context = EAGLContext(api: .openGLES2)!
    check(context.api == .openGLES2 && !context.isMultiThreaded, "a context")
    context.debugLabel = "Main"
    context.sharegroup.debugLabel = "Group"
    check(context.debugLabel == "Main" && context.sharegroup.debugLabel == "Group", "labels")
    check(EAGLContext(api: .openGLES2)!.sharegroup !== context.sharegroup, "a context has its own group")
    check(EAGLContext(api: .openGLES2, sharegroup: context.sharegroup)!.sharegroup === context.sharegroup, "or that of another one")
    check(EAGLContext(api: EAGLRenderingAPI(rawValue: 9)!) == nil, "there is no such version")

    check(EAGLContext.setCurrent(context) && EAGLContext.current() === context, "it is current")
    check(String(cString: glGetString(GLenum(GL_VERSION))).hasPrefix("OpenGL ES 2.0 ("), "the version of OpenGL ES")
    check(String(cString: glGetString(GLenum(GL_SHADING_LANGUAGE_VERSION))) == "OpenGL ES GLSL ES 1.00", "the version of the shaders' language")
    check(String(cString: glGetString(GLenum(GL_EXTENSIONS))).contains("GL_IMG_texture_compression_pvrtc"), "PVRTC is there")
    check(glGetString(GLenum(GL_VERSION)) == glGetString(GLenum(GL_VERSION)), "strings stay")

    // Drawing into a screen.
    let screen = Screen()
    var framebuffer: GLuint = 0, renderbuffer: GLuint = 0
    check(!context.presentRenderbuffer(UInt(GL_RENDERBUFFER)), "there is nothing to show")
    glGenFramebuffers(1, &framebuffer)
    glGenRenderbuffers(1, &renderbuffer)
    glBindFramebuffer(GLenum(GL_FRAMEBUFFER), framebuffer)
    glBindRenderbuffer(GLenum(GL_RENDERBUFFER), renderbuffer)
    check(context.renderbufferStorage(UInt(GL_RENDERBUFFER), from: screen), "room for a picture")
    var width: GLint = 0, height: GLint = 0
    glGetRenderbufferParameteriv(GLenum(GL_RENDERBUFFER), GLenum(GL_RENDERBUFFER_WIDTH), &width)
    glGetRenderbufferParameteriv(GLenum(GL_RENDERBUFFER), GLenum(GL_RENDERBUFFER_HEIGHT), &height)
    check(width == 16 && height == 8, "it has the pixels of the screen")
    glFramebufferRenderbuffer(GLenum(GL_FRAMEBUFFER), GLenum(GL_COLOR_ATTACHMENT0), GLenum(GL_RENDERBUFFER), renderbuffer)
    glClearColor(1, 0, 0.2, 1)
    glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
    if !hasMock {
        // The lower half in green, which comes last in the picture.
        glEnable(GLenum(GL_SCISSOR_TEST))
        glScissor(0, 0, 16, 4)
        glClearColor(0, 1, 0, 1)
        glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
        glDisable(GLenum(GL_SCISSOR_TEST))
    }
    check(context.presentRenderbuffer(UInt(GL_RENDERBUFFER)), "it is shown")
    check((screen.contents as! CGImage).width == 16 && screen.color(x: 3, y: 1) == [255, 0, 51, 255], "the picture")
    if !hasMock { check(screen.color(x: 3, y: 6) == [0, 255, 0, 255], "the first row is the upper one") }
    var bound: GLint = 0
    glGetIntegerv(GLenum(GL_FRAMEBUFFER_BINDING), &bound)
    check(GLuint(bound) == framebuffer && glGetError() == 0, "the program's framebuffer is still bound")

    // Frames aren't faster than a display's.
    let start = Date()
    for _ in 0..<6 { _ = context.presentRenderbuffer(UInt(GL_RENDERBUFFER)) }
    check(Date().timeIntervalSince(start) > 0.07, "frames wait")

    // A picture for later.
    screen.contents = nil
    check(context.presentRenderbuffer(UInt(GL_RENDERBUFFER), atTime: ProcessInfo.processInfo.systemUptime + 0.1) && screen.contents == nil, "not yet")
    let limit = Date(timeIntervalSinceNow: 5)
    while screen.contents == nil, Date() < limit { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02)) }
    check(screen.contents != nil, "but then")

    // The main thread has let go of the context by now, so that another one draws with it.
    let done = DispatchSemaphore(value: 0)
    var isDrawn = false
    Thread {
        check(EAGLContext.current() == nil, "each thread has its own")
        EAGLContext.setCurrent(context)
        glClearColor(0, 0, 1, 1)
        glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
        isDrawn = context.presentRenderbuffer(UInt(GL_RENDERBUFFER))
        done.signal()
        // It stays current here, while the main thread draws again.
        Thread.sleep(forTimeInterval: 0.3)
    }.start()
    done.wait()
    check(isDrawn && screen.color(x: 0, y: 0) == [0, 0, 255, 255], "drawing on another thread")
    glClearColor(0, 1, 1, 1)
    glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
    check(context.presentRenderbuffer(UInt(GL_RENDERBUFFER)) && screen.color(x: 0, y: 0) == [0, 255, 255, 255], "and here again")

    screen.isOpaque = true
    glClearColor(0, 0, 0, 0)
    glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
    check(context.presentRenderbuffer(UInt(GL_RENDERBUFFER)) && (screen.contents as! CGImage).alphaInfo == .noneSkipLast, "an opaque screen")
    check(context.renderbufferStorage(UInt(GL_RENDERBUFFER), from: nil) && !context.presentRenderbuffer(UInt(GL_RENDERBUFFER)), "the screen is let go")

    // A texture in PVRTC, all of whose blocks are red. It is read back through a framebuffer.
    var texture: GLuint = 0
    glGenTextures(1, &texture)
    glBindTexture(GLenum(GL_TEXTURE_2D), texture)
    let words = (0..<8).map { $0 % 2 == 0 ? UInt32(0) : 0xFC00_FC00 }
    glCompressedTexImage2D(GLenum(GL_TEXTURE_2D), 0, GLenum(GL_COMPRESSED_RGBA_PVRTC_4BPPV1_IMG), 8, 8, 0, 32, words)
    glFramebufferTexture2D(GLenum(GL_FRAMEBUFFER), GLenum(GL_COLOR_ATTACHMENT0), GLenum(GL_TEXTURE_2D), texture, 0)
    var pixel: [UInt8] = [0, 0, 0, 0]
    glReadPixels(0, 0, 1, 1, GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), &pixel)
    check(pixel == [255, 0, 0, 255] && glGetError() == 0, "a PVRTC texture")

    // And one from a surface.
    let surface = IOSurface(properties: [.width: 4, .height: 4, .bytesPerElement: 4, .pixelFormat: 0x5247_4241])!
    surface.lock(options: [], seed: nil)
    memset(surface.baseAddress, 0x80, surface.allocationSize)
    surface.unlock(options: [], seed: nil)
    check(context.texImageIOSurface(unsafeBitCast(surface, to: IOSurfaceRef.self), target: UInt(GL_TEXTURE_2D), internalFormat: UInt(GL_RGBA), width: 4, height: 4,
                                    format: UInt(GL_RGBA), type: UInt(GL_UNSIGNED_BYTE), plane: 0), "a texture from a surface")
    glFramebufferTexture2D(GLenum(GL_FRAMEBUFFER), GLenum(GL_COLOR_ATTACHMENT0), GLenum(GL_TEXTURE_2D), texture, 0)
    glReadPixels(0, 0, 1, 1, GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), &pixel)
    check(pixel == [0x80, 0x80, 0x80, 0x80] && glGetError() == 0, "with its pixels")

    // Shaders lose what stricter compilers refuse.
    let shader = hasMock ? 1 : glCreateShader(GLenum(GL_VERTEX_SHADER))
    let source = "#ifdef GL_ES\n#endif]\nvoid main() { gl_Position = vec4(0.0); }"
    source.withCString { text in
        var pointer: UnsafePointer<GLchar>? = text
        glShaderSource(shader, 1, &pointer, nil)
    }
    var text = [GLchar](repeating: 0, count: 200)
    glGetShaderSource(shader, 200, nil, &text)
    check(String(cString: text) == source.replacingOccurrences(of: "]", with: ""), "a shader is fitted")
    if !hasMock {
        glCompileShader(shader)
        var status: GLint = 0
        glGetShaderiv(shader, GLenum(GL_COMPILE_STATUS), &status)
        check(status == GL_TRUE, "and compiles")
    }
    check(EAGLContext.setCurrent(nil) && EAGLContext.current() == nil, "no context is current")
}

if !hasMock {
    // Apple's multisampling, over OpenGL ES 3's.
    let context = EAGLContext(api: .openGLES3)!
    EAGLContext.setCurrent(context)
    check(String(cString: glGetString(GLenum(GL_VERSION))).hasPrefix("OpenGL ES 3.0 ("), "OpenGL ES 3")
    var framebuffers: [GLuint] = [0, 0], renderbuffers: [GLuint] = [0, 0]
    glGenFramebuffers(2, &framebuffers)
    glGenRenderbuffers(2, &renderbuffers)
    for index in 0..<2 {
        glBindFramebuffer(GLenum(GL_FRAMEBUFFER), framebuffers[index])
        glBindRenderbuffer(GLenum(GL_RENDERBUFFER), renderbuffers[index])
        if index == 0 {
            glRenderbufferStorageMultisampleAPPLE(GLenum(GL_RENDERBUFFER), 64, GLenum(GL_RGBA8), 4, 4)
        } else {
            glRenderbufferStorage(GLenum(GL_RENDERBUFFER), GLenum(GL_RGBA8), 4, 4)
        }
        glFramebufferRenderbuffer(GLenum(GL_FRAMEBUFFER), GLenum(GL_COLOR_ATTACHMENT0), GLenum(GL_RENDERBUFFER), renderbuffers[index])
    }
    glBindFramebuffer(GLenum(GL_FRAMEBUFFER), framebuffers[0])
    glClearColor(1, 1, 0, 1)
    glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
    glBindFramebuffer(GLenum(GL_READ_FRAMEBUFFER), framebuffers[0])
    glBindFramebuffer(GLenum(GL_DRAW_FRAMEBUFFER), framebuffers[1])
    glResolveMultisampleFramebufferAPPLE()
    glBindFramebuffer(GLenum(GL_FRAMEBUFFER), framebuffers[1])
    var pixel: [UInt8] = [0, 0, 0, 0]
    glReadPixels(0, 0, 1, 1, GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), &pixel)
    check(pixel == [255, 255, 0, 255] && glGetError() == 0, "samples are resolved")
    EAGLContext.setCurrent(nil)
} else {
    // Everything that was made is gone.
    let library = dlopen(environment["TKP_PLATFORM_LIBRARY"], RTLD_NOW)
    let count = unsafeBitCast(dlsym(library, "MockContextCount"), to: (@convention(c) () -> Int32).self)
    let limit = Date(timeIntervalSinceNow: 5)
    while count() > 0, Date() < limit { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05)) }
    check(count() == 0, "no context is left over")
}
print("OpenGLES: passed")
