import Foundation
import QuartzCore

#if os(macOS) && !targetEnvironment(macCatalyst)
/// The OpenGL layer keeps its settings and draws nothing; it exists on macOS only.
func runOpenGLLayerTests() {
    let layer = CAOpenGLLayer()
    check(!layer.isAsynchronous && !layer.wantsExtendedDynamicRangeContent && layer.colorspace == nil, "OpenGL layer defaults")
    layer.isAsynchronous = true
    layer.wantsExtendedDynamicRangeContent = true
    check(layer.isAsynchronous && layer.wantsExtendedDynamicRangeContent, "settings are kept")
    let format = layer.copyCGLPixelFormat(forDisplayMask: 1)
    check(format == nil, "there is no pixel format")
    check(format.flatMap { layer.copyCGLContext(forPixelFormat: $0) } == nil, "and no context")
}
#else
func runOpenGLLayerTests() {}
#endif
