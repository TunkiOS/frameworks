import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// An image's recipe: its extent and how to render any rectangle of it. Pixels are premultiplied floats in the
/// working space, y upwards, a pixel covering the unit square above and right of its coordinates. Components may
/// leave 0...1 on the way. Operations return new recipes; nothing is computed until a rectangle is rendered.
public final class ImageNode: @unchecked Sendable {
    /// The area the image covers; infinite for one without edges, null for one with nothing in it.
    public let extent: CGRect
    /// Whether a transform takes the nearest pixel instead of mixing the four around a point.
    public let samplesNearest: Bool
    private let renderer: (PixelRect, WorkingSpace) -> PixelBuffer

    /// Makes a recipe from its extent and a function that renders a rectangle of pixels (transparent outside the extent).
    public init(extent: CGRect, samplesNearest: Bool = false, _ renderer: @escaping (PixelRect, WorkingSpace) -> PixelBuffer) {
        self.extent = extent
        self.samplesNearest = samplesNearest
        self.renderer = renderer
    }

    /// The rectangle's pixels; transparent outside the extent.
    public func render(_ rect: PixelRect, in space: WorkingSpace = .linear) -> PixelBuffer {
        rect.isEmpty ? PixelBuffer(rect) : renderer(rect, space)
    }

    /// The pixels the extent covers; nil for an infinite extent.
    public var pixelExtent: PixelRect? { ImageGeometry.isInfinite(extent) ? nil : PixelRect(covering: extent) }

    /// An image with nothing in it: a null extent.
    public static let empty = ImageNode(extent: .null) { rect, _ in PixelBuffer(rect) }

    /// A color without edges, given as sRGB and not premultiplied.
    public static func color(_ color: PixelColor) -> ImageNode {
        ImageNode(extent: ImageGeometry.infinite) { rect, space in
            var pixels = PixelBuffer(rect)
            let c = space.straightFromSRGB(color)
            let stored = PixelColor(c.x * c.w, c.y * c.w, c.z * c.w, c.w)
            for i in pixels.data.indices { pixels.data[i] = stored }
            return pixels
        }
    }

    /// Pixels that are already computed, shown at the position of their rectangle. `managed` ones are sRGB and go
    /// through the working space's curve; others are taken as numbers of the working space.
    public static func pixels(_ pixels: PixelBuffer, managed: Bool = false) -> ImageNode {
        .pixels(in: pixels.rect, managed: managed) { pixels }
    }

    /// Pixels of a rectangle that `load` gives when they are first needed; it is asked once.
    public static func pixels(in rect: PixelRect, managed: Bool, load: @escaping () -> PixelBuffer) -> ImageNode {
        let stored = LoadedPixels(load)
        return ImageNode(extent: rect.cgRect) { rect, space in
            var out = PixelBuffer(rect)
            out.copy(from: stored.pixels(decoded: managed && space == .linear))
            return out
        }
    }

    /// The image, with the nearest pixel taken by the transform that comes next (or not).
    public func sampling(nearest: Bool) -> ImageNode {
        nearest == samplesNearest ? self : ImageNode(extent: extent, samplesNearest: nearest, renderer)
    }

    // MARK: Areas

    /// The image cut to a rectangle; an infinite rectangle changes nothing. An edge between two pixels leaves the
    /// pixels it crosses in part, by the share of each that is inside.
    public func cropped(to crop: CGRect) -> ImageNode {
        if ImageGeometry.isInfinite(crop) { return self }
        guard !ImageGeometry.isEmpty(crop) else { return .empty }
        let extent = ImageGeometry.integral(ImageGeometry.intersection(self.extent, crop))
        guard !ImageGeometry.isEmpty(extent) else { return .empty }
        let source = self, bounds = PixelRect(covering: extent)
        let (left, right, bottom, top) = (Double(crop.minX), Double(crop.maxX), Double(crop.minY), Double(crop.maxY))
        let whole = [left, right, bottom, top].allSatisfy { $0 == $0.rounded() }
        return ImageNode(extent: extent) { rect, space in
            var out = PixelBuffer(rect)
            let inside = rect.intersection(bounds)
            guard !inside.isEmpty else { return out }
            var pixels = source.render(inside, in: space)
            if !whole {
                func share(_ at: Int, _ low: Double, _ high: Double) -> Float {
                    Float(max(0, min(Double(at) + 1, high) - max(Double(at), low)))
                }
                for y in inside.y..<inside.maxY {
                    let vertical = share(y, bottom, top)
                    for x in inside.x..<inside.maxX { pixels.data[pixels.index(x, y)] *= vertical * share(x, left, right) }
                }
            }
            out.copy(from: pixels)
            return out
        }
    }

    /// The image's edge pixels repeated out to infinity.
    public func clamped() -> ImageNode {
        guard let bounds = pixelExtent else { return self }
        guard !bounds.isEmpty else { return .empty }
        let source = self
        return ImageNode(extent: ImageGeometry.infinite) { rect, space in
            func clampX(_ x: Int) -> Int { min(max(x, bounds.x), bounds.maxX - 1) }
            func clampY(_ y: Int) -> Int { min(max(y, bounds.y), bounds.maxY - 1) }
            // The part of the source the rectangle reaches, its edges included.
            let (left, bottom) = (clampX(rect.x), clampY(rect.y))
            let needed = PixelRect(x: left, y: bottom, width: clampX(rect.maxX - 1) - left + 1, height: clampY(rect.maxY - 1) - bottom + 1)
            let pixels = source.render(needed, in: space)
            var out = PixelBuffer(rect)
            var i = 0
            for row in 0..<rect.height {
                let y = clampY(rect.maxY - 1 - row)
                for column in 0..<rect.width {
                    out.data[i] = pixels.data[pixels.index(clampX(rect.x + column), y)]
                    i += 1
                }
            }
            return out
        }
    }

    /// The image with its alpha set to one inside a rectangle; the extent becomes the union of the two.
    public func settingAlphaOne(in rect: CGRect) -> ImageNode {
        let source = self
        let everywhere = ImageGeometry.isInfinite(rect), area = PixelRect(covering: rect)
        return ImageNode(extent: ImageGeometry.union(extent, rect)) { target, space in
            var pixels = source.render(target, in: space)
            let inside = everywhere ? target : target.intersection(area)
            guard !inside.isEmpty else { return pixels }
            for y in inside.y..<inside.maxY {
                for x in inside.x..<inside.maxX { pixels.data[pixels.index(x, y)].w = 1 }
            }
            return pixels
        }
    }

    // MARK: Pixel arithmetic

    /// Each pixel's color worked before its alpha is multiplied in; transparent pixels stay so. `body` is asked for
    /// once a render, with the space the colors are in.
    public func mapped(in body: @escaping (WorkingSpace) -> (PixelColor) -> PixelColor) -> ImageNode {
        let source = self
        return ImageNode(extent: extent) { rect, space in
            var pixels = source.render(rect, in: space)
            let work = body(space)
            for i in pixels.data.indices {
                let c = pixels.data[i]
                guard c.w > 0 else { continue }
                let out = work(PixelColor(c.x / c.w, c.y / c.w, c.z / c.w, c.w))
                pixels.data[i] = PixelColor(out.x * out.w, out.y * out.w, out.z * out.w, out.w)
            }
            return pixels
        }
    }

    /// Each pixel's color worked before its alpha is multiplied in, the same way in any space.
    public func mapped(_ body: @escaping (PixelColor) -> PixelColor) -> ImageNode { mapped(in: { _ in body }) }

    /// Each stored (premultiplied) pixel worked by `body`.
    public func mappedRaw(_ body: @escaping (PixelColor) -> PixelColor) -> ImageNode {
        let source = self
        return ImageNode(extent: extent) { rect, space in
            var pixels = source.render(rect, in: space)
            for i in pixels.data.indices { pixels.data[i] = body(pixels.data[i]) }
            return pixels
        }
    }

    /// Two images' premultiplied pixels combined by `body`, which also gets the middle of the pixel.
    public static func combined(_ a: ImageNode, _ b: ImageNode, extent: CGRect,
                                _ body: @escaping (WorkingSpace) -> (PixelColor, PixelColor, Double, Double) -> PixelColor) -> ImageNode {
        let bounds = ImageGeometry.isInfinite(extent) ? nil : PixelRect(covering: extent)
        return ImageNode(extent: extent) { rect, space in
            var out = PixelBuffer(rect)
            let inside = bounds.map { rect.intersection($0) } ?? rect
            guard !inside.isEmpty else { return out }
            let first = a.render(inside, in: space), second = b.render(inside, in: space)
            let work = body(space)
            for y in inside.y..<inside.maxY {
                for x in inside.x..<inside.maxX {
                    let from = first.index(x, y)
                    out.data[out.index(x, y)] = work(first.data[from], second.data[from], Double(x) + 0.5, Double(y) + 0.5)
                }
            }
            return out
        }
    }

    // MARK: Orientation

    /// The transform that turns an image of the given size upright, for an EXIF orientation 1...8 (anything else
    /// is the identity). It supposes an image whose corner is the origin.
    public static func orientationTransform(_ orientation: Int32, size: CGSize) -> CGAffineTransform {
        let w = size.width, h = size.height
        switch orientation {
        case 2: return CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: w, ty: 0)
        case 3: return CGAffineTransform(a: -1, b: 0, c: 0, d: -1, tx: w, ty: h)
        case 4: return CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: h)
        case 5: return CGAffineTransform(a: 0, b: -1, c: -1, d: 0, tx: h, ty: w)
        case 6: return CGAffineTransform(a: 0, b: -1, c: 1, d: 0, tx: 0, ty: w)
        case 7: return CGAffineTransform(a: 0, b: 1, c: 1, d: 0, tx: 0, ty: 0)
        case 8: return CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: h, ty: 0)
        default: return .identity
        }
    }
}

/// Pixels loaded when first asked for, and the light their sRGB components stand for.
private final class LoadedPixels: @unchecked Sendable {
    private let load: () -> PixelBuffer
    private let lock = NSLock()
    private var stored: PixelBuffer?
    private var light: PixelBuffer?

    init(_ load: @escaping () -> PixelBuffer) { self.load = load }

    func pixels(decoded: Bool) -> PixelBuffer {
        lock.lock()
        defer { lock.unlock() }
        if decoded, let light { return light }
        let pixels = stored ?? load()
        stored = pixels
        guard decoded else { return pixels }
        var decoded = pixels
        for i in decoded.data.indices { decoded.data[i] = WorkingSpace.linear.fromSRGB(decoded.data[i]) }
        light = decoded
        return decoded
    }
}
