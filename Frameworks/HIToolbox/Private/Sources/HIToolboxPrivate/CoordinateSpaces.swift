import Foundation

// HIGeometry's coordinate spaces. Each space is placed by where its origin
// falls in 72-dpi global coordinates and by how many of its units make one
// global point. The screen spaces are always known; a window's or a view's is
// known only to whoever keeps windows and views, which supplies it through a
// resolver. A value in a space nothing can place is left as it is.

/// A coordinate space of HIGeometry.
public enum CoordinateSpaceKind: UInt32, Sendable {
    /// kHICoordSpace72DPIGlobal: global points, from the top left of the main screen.
    case global72DPI = 1
    /// kHICoordSpaceScreenPixel: global pixels.
    case screenPixel = 2
    /// kHICoordSpaceWindow: from the top left of a window's structure.
    case window = 3
    /// kHICoordSpaceView: a view's own coordinates.
    case view = 4
}

/// Where a space sits relative to 72-dpi global coordinates.
public struct CoordinateSpaceFrame: Equatable, Sendable {
    /// The space's origin, in global points.
    public var origin: (x: Double, y: Double)
    /// The space's units per global point.
    public var scale: Double

    public init(origin: (x: Double, y: Double) = (0, 0), scale: Double = 1) {
        self.origin = origin
        self.scale = scale
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.origin == rhs.origin && lhs.scale == rhs.scale
    }
}

/// Places coordinate spaces and converts between them.
public final class CoordinateSpaces: @unchecked Sendable {
    public typealias Resolver = (UInt) -> CoordinateSpaceFrame?

    public static let shared = CoordinateSpaces()

    private let lock = NSLock()
    private var resolvers: [CoordinateSpaceKind: Resolver] = [:]
    private var pixelScale = 1.0

    public init() {}

    /// Device pixels per point for kHICoordSpaceScreenPixel. With no display
    /// attached it stays 1.
    public var screenScale: Double {
        get { lock.lock(); defer { lock.unlock() }; return pixelScale }
        set { lock.lock(); pixelScale = newValue > 0 ? newValue : 1; lock.unlock() }
    }

    /// Lets the owner of windows or views place their spaces. The resolver
    /// is given the object passed with the space and returns nil for one it
    /// does not know.
    public func setResolver(_ resolver: Resolver?, for kind: CoordinateSpaceKind) {
        lock.lock()
        resolvers[kind] = resolver
        lock.unlock()
    }

    /// The frame of a space, if it can be placed.
    public func frame(of space: UInt32, object: UInt) -> CoordinateSpaceFrame? {
        guard let kind = CoordinateSpaceKind(rawValue: space) else { return nil }
        lock.lock()
        let resolver = resolvers[kind]
        let scale = pixelScale
        lock.unlock()
        switch kind {
        case .global72DPI: return CoordinateSpaceFrame()
        case .screenPixel: return CoordinateSpaceFrame(scale: scale)
        case .window, .view: return resolver?(object)
        }
    }

    /// HIPointConvert. Nil when either space cannot be placed.
    public func convert(point: (x: Double, y: Double), from source: (UInt32, UInt),
                        to destination: (UInt32, UInt)) -> (x: Double, y: Double)? {
        guard let from = frame(of: source.0, object: source.1), let to = frame(of: destination.0, object: destination.1) else { return nil }
        let globalX = from.origin.x + point.x / from.scale
        let globalY = from.origin.y + point.y / from.scale
        return ((globalX - to.origin.x) * to.scale, (globalY - to.origin.y) * to.scale)
    }

    /// HISizeConvert: only the scale applies.
    public func convert(size: (width: Double, height: Double), from source: (UInt32, UInt),
                        to destination: (UInt32, UInt)) -> (width: Double, height: Double)? {
        guard let from = frame(of: source.0, object: source.1), let to = frame(of: destination.0, object: destination.1) else { return nil }
        let factor = to.scale / from.scale
        return (size.width * factor, size.height * factor)
    }
}
