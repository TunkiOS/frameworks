import CoreGraphics
import Foundation

/// An OpenGL layer's own values.
public final class OpenGLLayerState {
    /// Makes the state with its defaults.
    public init() {}
    /// Whether the layer draws on its own schedule.
    public var asynchronous = false
    /// The color space of what is drawn.
    public var colorspace: CGColorSpace?
    /// Whether contents beyond the standard range are wanted.
    public var wantsExtendedDynamicRangeContent = false

    /// Takes every value from another state.
    public func copyValues(from o: OpenGLLayerState) {
        asynchronous = o.asynchronous; colorspace = o.colorspace
        wantsExtendedDynamicRangeContent = o.wantsExtendedDynamicRangeContent
    }
}
