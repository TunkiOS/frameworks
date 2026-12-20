import Foundation
import Silica
import SilicaOnyx2D

/// An off-screen Core Graphics drawing destination backed by the pure Swift
/// Onyx2D renderer. Its graphics context uses the Core Graphics coordinate
/// system, and its pixels are premultiplied RGBA in top-to-bottom rows.
public final class BitmapContext {
    /// The width of the bitmap in pixels.
    public let width: Int
    /// The height of the bitmap in pixels.
    public let height: Int
    /// The graphics context shared by native and provider adapters.
    public let graphics: GraphicsContext
    private let renderer: Onyx2DRenderer

    /// Creates a transparent bitmap with the given dimensions and coordinate origin.
    public init?(width: Int, height: Int, origin: GraphicsContext.Origin = .bottomLeft) {
        guard width > 0, height > 0, width <= Int.max / 4 / height,
              let renderer = Onyx2DRenderer(size: Size(width: Double(width), height: Double(height))) else { return nil }
        self.width = width
        self.height = height
        self.renderer = renderer
        graphics = GraphicsContext(renderer, origin: origin)
    }

    /// A snapshot of the bitmap in premultiplied RGBA format.
    public var image: Silica.Image? { renderer.makeImage() }

    /// Copies replacement pixels into the base bitmap without altering the
    /// drawing state or any active transparency layer.
    @discardableResult
    public func replacePixels(_ pixels: Data) -> Bool {
        renderer.replacePixels(pixels)
    }
}
