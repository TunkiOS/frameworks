#if os(macOS)
import Foundation
import OpenGL

@objc @implementation
extension NSOpenGLView {
    @nonobjc private var format: NSOpenGLPixelFormat?
    @nonobjc private var context: NSOpenGLContext?

    /// Double buffering and a 16-bit depth buffer.
    @objc class func defaultPixelFormat() -> NSOpenGLPixelFormat {
        let attributes: [NSOpenGLPixelFormatAttribute] = [UInt32(NSOpenGLPFADoubleBuffer), UInt32(NSOpenGLPFADepthSize), 16, 0]
        return NSOpenGLPixelFormat(attributes: attributes) ?? NSOpenGLPixelFormat(attributes: [0])!
    }

    /// A view with no format of its own yet.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }

    /// A view read from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// A view whose context will have the format.
    @objc(initWithFrame:pixelFormat:) convenience init?(frame frameRect: NSRect, pixelFormat format: NSOpenGLPixelFormat?) {
        self.init(frame: frameRect)
        self.format = format
    }

    /// The context, made with the view's format the first time it is asked for, drawing for the view.
    // QUIRK: the context's `view` stays nil, as the system's does for a view's
    // context whether the view is in no window, in one, or displayed (macOS
    // 27.0.1, calling -openGLContext and reading -view); the surface host
    // still learns that the context draws for the view. Pinned by
    // runOpenGLTests.
    @objc var openGLContext: NSOpenGLContext? {
        get {
            if let context { return context }
            guard let made = NSOpenGLContext(format: format ?? NSOpenGLView.defaultPixelFormat(), share: nil) else { return nil }
            made.drawForOpenGLView(self)
            context = made
            return made
        }
        set {
            context = newValue
            newValue?.drawForOpenGLView(self)
        }
    }

    /// Lets go of the context.
    @objc func clearGLContext() {
        context?.clearDrawable()
        context = nil
    }

    /// Tells the context the view changed.
    @objc func update() { context?.update() }

    /// Nothing to do here; subclasses set up their drawing.
    @objc func reshape() {}

    /// The format given.
    @objc var pixelFormat: NSOpenGLPixelFormat? {
        get { format }
        set { format = newValue }
    }

    /// Nothing to do here; subclasses set up their state.
    @objc func prepareOpenGL() {}
}
#endif
