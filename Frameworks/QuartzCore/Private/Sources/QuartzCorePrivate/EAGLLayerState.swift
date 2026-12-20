import Foundation

/// An OpenGL ES layer's own value: the properties of its drawable.
public final class EAGLLayerState {
    /// Makes the state with no properties.
    public init() {}
    /// The drawable's properties, by key.
    public var presentsWithTransaction = false
    public var drawableProperties: [AnyHashable: Any]?
}
