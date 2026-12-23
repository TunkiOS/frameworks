#if !os(macOS)
import GLKit
import OpenGLES.ES3
import UIKit

// OpenGL ES is this repository's, over the engine in MockPlatform.c. What the loader and the view do is also what Apple's GLKit does
// for Mac Catalyst on macOS 27.0, with these tests linked to it. Its controller draws nothing without a window, so that the frames
// follow the documentation.
let isApples = Bundle(for: GLKView.self).bundlePath.hasPrefix("/System/")

/// Draws one color.
final class Painter: NSObject, GLKViewDelegate, GLKViewControllerDelegate {
    var color: [Float] = [1, 0, 0, 1]
    var rects: [CGRect] = []
    var updates = 0
    var pauses: [Bool] = []

    func glkView(_ view: GLKView, drawIn rect: CGRect) {
        check(EAGLContext.current() === view.context, "the view's context is current")
        rects.append(rect)
        glClearColor(color[0], color[1], color[2], color[3])
        glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
    }
    func glkViewControllerUpdate(_ controller: GLKViewController) { updates += 1 }
    func glkViewController(_ controller: GLKViewController, willPause pause: Bool) {
        check(controller.isPaused != pause, "it is told before")
        pauses.append(pause)
    }
}

final class OwnView: GLKView {
    override func draw(_ rect: CGRect) {
        glClearColor(0, 0, 1, 1)
        glClear(GLbitfield(GL_COLOR_BUFFER_BIT))
    }
}

final class OwnController: GLKViewController {
    var updates = 0
    @objc func update() { updates += 1 }
}

func pixel(_ image: UIImage) -> [UInt8] { Array((image.cgImage!.dataProvider!.data! as Data).prefix(4)) }
func number(_ name: Int32) -> GLint {
    var value: GLint = 0
    glGetIntegerv(GLenum(name), &value)
    return value
}
func wait(_ isDone: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 20)
    while !isDone(), Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
}

func testOpenGLES() throws {
    setenv("TKP_EGL_LIBRARY", ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "", 0)
    check(failure { _ = try GLKTextureLoader.texture(withContentsOf: color) }?.code == 17, "no context")
    let context = EAGLContext(api: .openGLES2)!
    try testLoader(context)
    testView(context)
    testController(context)
}

func testLoader(_ context: EAGLContext) throws {
    EAGLContext.setCurrent(context)
    let texture = try GLKTextureLoader.texture(withContentsOf: color)
    check(texture.name != 0 && texture.width == 2 && texture.height == 2 && texture.alphaState == .nonPremultiplied, "texture")
    var framebuffer: GLuint = 0
    glGenFramebuffers(1, &framebuffer)
    glBindFramebuffer(GLenum(GL_FRAMEBUFFER), framebuffer)
    func first() -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: 4)
        glFramebufferTexture2D(GLenum(GL_FRAMEBUFFER), GLenum(GL_COLOR_ATTACHMENT0), GLenum(GL_TEXTURE_2D), texture.name, 0)
        glReadPixels(0, 0, 1, 1, GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), &bytes)
        return bytes
    }
    check(first() == [100, 103, 106, 109], "texels")
    let deep = png(picture(2, 2, bits: 16))
    if isApples {
        check(failure { _ = try GLKTextureLoader.texture(withContentsOf: deep) }?.code == 12, "16 bits")
    } else {
        _ = try GLKTextureLoader.texture(withContentsOf: deep)
        check(first() == [100, 106, 112, 118], "16 bits become 8")
    }
    check(failure { _ = try GLKTextureLoader.texture(withName: "there is no such", scaleFactor: 1, bundle: nil) }?.code == 0, "no name")

    let loader = GLKTextureLoader(sharegroup: context.sharegroup)
    var made: GLKTextureInfo?
    loader.texture(withContentsOf: color, options: nil, queue: nil) { texture, error in
        check(Thread.isMainThread && error == nil, "on the main queue")
        made = texture
    }
    wait { made != nil }
    check(made?.width == 2 && EAGLContext.current() === context, "loaded on another thread")
    EAGLContext.setCurrent(nil)
}

func testView(_ context: EAGLContext) {
    let view = GLKView(frame: CGRect(x: 0, y: 0, width: 8, height: 4), context: context), painter = Painter()
    check(view.context === context && view.delegate == nil && view.enableSetNeedsDisplay, "a new view")
    check(view.drawableColorFormat == .RGBA8888 && view.drawableDepthFormat == .formatNone && view.drawableStencilFormat == .formatNone
          && view.drawableMultisample == .multisampleNone, "formats at first")
    view.contentScaleFactor = 2
    view.delegate = painter
    check(view.drawableWidth == 0 && view.drawableHeight == 0, "no drawable yet")

    let image = view.snapshot
    check(painter.rects == [view.bounds] && pixel(image) == [0, 0, 255, 255] && image.cgImage!.alphaInfo == .premultipliedFirst, "the delegate draws")
    check(view.drawableWidth == 16 && view.drawableHeight == 8, "the size in pixels")
    check(image.size == CGSize(width: 8, height: 4) && image.scale == 2, "the picture's size")

    let framebuffer = number(GL_FRAMEBUFFER_BINDING)
    glBindFramebuffer(GLenum(GL_FRAMEBUFFER), 0)
    view.bindDrawable()
    check(framebuffer != 0 && number(GL_FRAMEBUFFER_BINDING) == framebuffer, "bound again")
    view.frame.size.width = 10
    view.deleteDrawable()
    check(view.drawableWidth == 16, "the last size stays")
    view.bindDrawable()
    check(view.drawableWidth == 20, "another size")
    var width: GLint = 0
    glGetRenderbufferParameteriv(GLenum(GL_RENDERBUFFER), GLenum(GL_RENDERBUFFER_WIDTH), &width)
    check(width == 20, "the renderbuffer is bound")

    view.drawableMultisample = .multisample4X
    view.drawableDepthFormat = .format24
    view.drawableStencilFormat = .format8
    painter.color = [0, 1, 0, 1]
    check(pixel(view.snapshot) == [0, 255, 0, 255], "samples are put together")

    let count = painter.rects.count
    view.display()
    check(painter.rects.count == count + 1, "display draws")
    view.enableSetNeedsDisplay = false
    view.setNeedsDisplay()
    view.layer.displayIfNeeded()
    check(painter.rects.count == count + 1, "and nothing else when it is off")
    view.enableSetNeedsDisplay = true
    view.setNeedsDisplay()
    view.layer.displayIfNeeded()
    check(painter.rects.count == count + 2, "needing display draws")

    let own = OwnView(frame: view.frame, context: context)
    own.delegate = painter
    check(pixel(own.snapshot) == [255, 0, 0, 255] && painter.rects.count == count + 2, "a subclass draws in place of the delegate")
    let empty = GLKView(frame: .zero)
    empty.display()
    check(empty.drawableWidth == 0, "a view without a context")
}

func testController(_ context: EAGLContext) {
    let controller = GLKViewController(), painter = Painter()
    check(controller.preferredFramesPerSecond == 30 && controller.framesPerSecond == 30 && !controller.isPaused, "a new controller")
    for (preferred, expected) in [(50, 50), (100, 100), (0, 1), (-1, 1), (60, 60)] {
        controller.preferredFramesPerSecond = preferred
        check(controller.preferredFramesPerSecond == expected && controller.framesPerSecond == expected, "\(preferred) frames a second")
    }
    check(controller.pauseOnWillResignActive && controller.resumeOnDidBecomeActive, "it follows the app")
    check(controller.framesDisplayed == 0 && controller.timeSinceFirstResume == 0 && controller.timeSinceLastDraw == 0, "no frames yet")
    let view = controller.view as! GLKView
    check(view.delegate === controller && view.enableSetNeedsDisplay, "its view")
    guard !isApples else { return }
    view.context = context
    view.frame = CGRect(x: 0, y: 0, width: 8, height: 4)
    view.delegate = painter
    controller.delegate = painter

    controller.viewDidAppear(false)
    wait { controller.framesDisplayed >= 3 }
    check(controller.framesDisplayed >= 3 && painter.updates == controller.framesDisplayed && painter.rects.count == painter.updates, "frames")
    check(controller.timeSinceLastUpdate > 0 && controller.timeSinceFirstResume > 0 && controller.timeSinceLastResume > 0, "times")

    controller.isPaused = true
    let frames = controller.framesDisplayed
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
    check(controller.framesDisplayed == frames && painter.pauses == [true], "paused")
    NotificationCenter.default.post(name: UIApplication.didBecomeActiveNotification, object: nil)
    check(!controller.isPaused && painter.pauses == [true, false], "active again")
    NotificationCenter.default.post(name: UIApplication.willResignActiveNotification, object: nil)
    check(controller.isPaused, "no longer active")
    controller.resumeOnDidBecomeActive = false
    NotificationCenter.default.post(name: UIApplication.didBecomeActiveNotification, object: nil)
    check(controller.isPaused, "not on its own")
    controller.isPaused = false
    controller.viewWillDisappear(false)
    let last = controller.framesDisplayed
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
    check(controller.framesDisplayed == last, "nothing is drawn off the screen")

    let own = OwnController()
    (own.view as! GLKView).context = context
    own.delegate = painter
    let updates = painter.updates
    own.viewDidAppear(false)
    wait { own.updates > 0 }
    own.viewWillDisappear(false)
    check(own.updates > 0 && painter.updates == updates, "a subclass updates in place of the delegate")

    weak var gone: GLKViewController?
    autoreleasepool {
        let other = GLKViewController()
        other.viewDidAppear(false)
        gone = other
    }
    wait { gone == nil }
    check(gone == nil, "drawing doesn't keep a controller")
}
#endif
