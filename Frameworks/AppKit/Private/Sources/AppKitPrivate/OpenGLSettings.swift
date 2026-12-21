/// The process-wide options of the OpenGL classes, as the option functions
/// set and read them: the pixel format cache's size (501), whether
/// renderers stay loaded (503) and the build cache (506) keep what they are
/// set to; clearing the format cache (502) and resetting the library (504)
/// are actions, and read 0. Other names are not options.
public struct OpenGLOptions: Sendable {
    private var values: [UInt32: Int32] = [501: 5, 502: 0, 503: 1, 504: 0, 506: 0]

    /// The options as a process starts.
    public init() {}

    /// Keeps the value of an option that keeps values; ignores the rest.
    public mutating func set(_ name: UInt32, to value: Int32) {
        guard [501, 503, 506].contains(name) else { return }
        values[name] = value
    }

    /// The value of an option, or nil for a name that is not one.
    public func value(of name: UInt32) -> Int32? { values[name] }

    /// The version of the OpenGL classes' interface, not of OpenGL: 1.2.
    public static let version: (major: Int32, minor: Int32) = (1, 2)
}

/// Where an OpenGL context draws: a view, a pixel buffer, or nothing.
@frozen
public enum OpenGLDrawable: Equatable {
    /// Nothing to draw to.
    case none
    /// The view with this identity.
    case view(ObjectIdentifier)
    /// The pixel buffer with this identity, and the face and level drawn into.
    case pixelBuffer(ObjectIdentifier, face: UInt32, level: Int32)
}

/// Puts a context's drawing on the screen where its drawable is. The system
/// offers no public way to give a context a window's surface, so the
/// default puts nothing anywhere; a host that can sets its own.
public protocol OpenGLSurfaceHost: AnyObject {
    /// The context (a CGL context) now draws to the drawable.
    func attach(context: OpaquePointer, to drawable: OpenGLDrawable)
}

/// The surface host the OpenGL classes use.
public enum OpenGLSurfaces {
    private final class NoHost: OpenGLSurfaceHost {
        func attach(context: OpaquePointer, to drawable: OpenGLDrawable) {}
    }

    /// The host in use; by default one that attaches nothing.
    nonisolated(unsafe) public static var host: OpenGLSurfaceHost = NoHost()
}
