#if os(macOS) && !targetEnvironment(macCatalyst)
import CoreGraphics
import CoreVideo
import Foundation
import OpenGL
import QuartzCorePrivate

@objc @implementation
extension CAOpenGLLayer {
    @nonobjc private let opengl = OpenGLLayerState()

    /// Makes the layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is.
    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CAOpenGLLayer { opengl.copyValues(from: other.opengl) }
    }

    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// Whether the layer is asked to draw on its own schedule.
    @objc(isAsynchronous) final func asynchronousGetter() -> Bool { opengl.asynchronous }
    /// Whether the layer is asked to draw on its own schedule.
    @objc(asynchronous) var isAsynchronous: Bool {
        get { opengl.asynchronous }
        set { opengl.asynchronous = newValue }
    }

    /// The color space of what is drawn.
    @objc var colorspace: CGColorSpace? {
        get { opengl.colorspace }
        set { opengl.colorspace = newValue }
    }

    /// Whether contents beyond the standard range are wanted.
    @objc public override var wantsExtendedDynamicRangeContent: Bool {
        get { opengl.wantsExtendedDynamicRangeContent }
        set { opengl.wantsExtendedDynamicRangeContent = newValue }
    }

    /// Whether the layer can draw now; yes.
    @objc(canDrawInCGLContext:pixelFormat:forLayerTime:displayTime:)
    func canDraw(inCGLContext ctx: CGLContextObj, pixelFormat pf: CGLPixelFormatObj, forLayerTime t: CFTimeInterval,
                 displayTime ts: UnsafePointer<CVTimeStamp>?) -> Bool { true }

    /// Draws a frame; this one draws nothing.
    @objc(drawInCGLContext:pixelFormat:forLayerTime:displayTime:)
    func draw(inCGLContext ctx: CGLContextObj, pixelFormat pf: CGLPixelFormatObj, forLayerTime t: CFTimeInterval,
              displayTime ts: UnsafePointer<CVTimeStamp>?) {}

    /// The pixel format for the displays in the mask: none, as there is no OpenGL here.
    @objc(copyCGLPixelFormatForDisplayMask:)
    func copyCGLPixelFormat(forDisplayMask mask: UInt32) -> CGLPixelFormatObj? { nil }

    /// Lets go of a pixel format; there is none to release.
    @objc(releaseCGLPixelFormat:) func releaseCGLPixelFormat(_ pf: CGLPixelFormatObj) {}

    /// A context for the pixel format: none.
    @objc(copyCGLContextForPixelFormat:)
    func copyCGLContext(forPixelFormat pf: CGLPixelFormatObj) -> CGLContextObj? { nil }

    /// Lets go of a context; there is none to release.
    @objc(releaseCGLContext:) func releaseCGLContext(_ ctx: CGLContextObj) {}
}
#endif
