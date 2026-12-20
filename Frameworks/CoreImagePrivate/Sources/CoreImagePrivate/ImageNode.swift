import CoreGraphics
import Foundation

/// An image's recipe: its extent and how to render any rectangle of it. Pixels are premultiplied floats in
/// Core Image's space: y upwards, a pixel covering the unit square above and right of its coordinates.
/// Operations return new recipes; nothing is computed until a rectangle is rendered.
public final class ImageNode {
    /// The area the image covers; infinite for one without edges, null for one with nothing in it.
    public let extent: CGRect
    private let renderer: (PixelRect) -> PixelBuffer

    /// Makes a recipe from its extent and a function that renders a rectangle of pixels (transparent outside the extent).
    public init(extent: CGRect, _ renderer: @escaping (PixelRect) -> PixelBuffer) {
        self.extent = extent
        self.renderer = renderer
    }

    /// The rectangle's pixels; transparent outside the extent.
    public func render(_ rect: PixelRect) -> PixelBuffer { rect.isEmpty ? PixelBuffer(rect) : renderer(rect) }

    /// The pixels the extent covers; nil for an infinite extent.
    public var pixelExtent: PixelRect? { ImageGeometry.isInfinite(extent) ? nil : PixelRect(covering: extent) }

    /// The whole image as a `CGImage`; nil for an empty, infinite or too large one.
    public func makeCGImage() -> CGImage? {
        guard let rect = pixelExtent, !rect.isEmpty else { return nil }
        return Bitmaps.image(render(rect))
    }

    /// An image with nothing in it: a null extent.
    public static let empty = ImageNode(extent: .null) { PixelBuffer($0) }

    /// A color without edges; `color` is premultiplied.
    public static func color(_ color: PixelColor) -> ImageNode {
        ImageNode(extent: ImageGeometry.infinite) { rect in
            var pixels = PixelBuffer(rect)
            for i in pixels.data.indices { pixels.data[i] = color }
            return pixels
        }
    }

    /// A `CGImage`, with its lower left corner at the origin.
    public static func bitmap(_ image: CGImage) -> ImageNode {
        let bounds = CGRect(x: 0, y: 0, width: CGFloat(image.width), height: CGFloat(image.height))
        return ImageNode(extent: bounds) { rect in
            Bitmaps.drawing(rect) { $0.draw(image, in: bounds) }
        }
    }

    /// Pixels that are already computed, shown at the position of their rectangle.
    public static func pixels(_ pixels: PixelBuffer) -> ImageNode {
        ImageNode(extent: pixels.rect.cgRect) { rect in
            var out = PixelBuffer(rect)
            out.copy(from: pixels)
            return out
        }
    }

    // MARK: Geometry

    /// The image transformed, with CoreGraphics resampling it.
    public func transformed(_ transform: CGAffineTransform) -> ImageNode {
        if transform.isIdentity { return self }
        let determinant = transform.a * transform.d - transform.b * transform.c
        guard determinant != 0 else { return .empty }
        let inverse = transform.inverted()
        let source = self
        return ImageNode(extent: ImageGeometry.transform(extent, by: transform)) { rect in
            // The pixels the rectangle samples, and a margin for the filtering.
            var needed = PixelRect(covering: rect.cgRect.applying(inverse)).outset(2)
            if let bounds = source.pixelExtent { needed = needed.intersection(bounds) }
            guard !needed.isEmpty, let image = Bitmaps.image(source.render(needed)) else { return PixelBuffer(rect) }
            return Bitmaps.drawing(rect) { context in
                context.concatenate(transform)
                context.draw(image, in: needed.cgRect)
            }
        }
    }

    /// The image cut to a rectangle; an infinite rectangle changes nothing.
    public func cropped(to crop: CGRect) -> ImageNode {
        if ImageGeometry.isInfinite(crop) { return self }
        let extent = ImageGeometry.intersection(self.extent, crop)
        let source = self, bounds = PixelRect(covering: extent)
        return ImageNode(extent: extent) { rect in
            var out = PixelBuffer(rect)
            let inside = rect.intersection(bounds)
            if !inside.isEmpty { out.copy(from: source.render(inside)) }
            return out
        }
    }

    /// The image's edge pixels repeated out to infinity.
    public func clamped() -> ImageNode {
        guard let bounds = pixelExtent else { return self }
        guard !bounds.isEmpty else { return .empty }
        let source = self
        return ImageNode(extent: ImageGeometry.infinite) { rect in
            func clampX(_ x: Int) -> Int { min(max(x, bounds.x), bounds.maxX - 1) }
            func clampY(_ y: Int) -> Int { min(max(y, bounds.y), bounds.maxY - 1) }
            // The part of the source the rectangle reaches, its edges included.
            let (left, bottom) = (clampX(rect.x), clampY(rect.y))
            let needed = PixelRect(x: left, y: bottom, width: clampX(rect.maxX - 1) - left + 1, height: clampY(rect.maxY - 1) - bottom + 1)
            let pixels = source.render(needed)
            var out = PixelBuffer(rect)
            var i = 0
            for row in 0..<rect.height {
                let y = min(max(rect.maxY - 1 - row, needed.y), needed.maxY - 1)
                for column in 0..<rect.width {
                    let x = min(max(rect.x + column, needed.x), needed.maxX - 1)
                    out.data[i] = pixels.data[pixels.index(x, y)]
                    i += 1
                }
            }
            return out
        }
    }

    // MARK: Pixel arithmetic

    /// Each pixel's color worked by `body` unpremultiplied, the result clamped and premultiplied again; transparent pixels stay so.
    public func mapped(_ body: @escaping (PixelColor) -> PixelColor) -> ImageNode {
        let source = self
        return ImageNode(extent: extent) { rect in
            var pixels = source.render(rect)
            for i in pixels.data.indices {
                let c = pixels.data[i]
                guard c.w > 0 else { continue }
                let out = PixelBuffer.clamped(body(PixelColor(c.x / c.w, c.y / c.w, c.z / c.w, c.w)))
                pixels.data[i] = PixelColor(out.x * out.w, out.y * out.w, out.z * out.w, out.w)
            }
            return pixels
        }
    }

    /// Each stored (premultiplied) pixel worked by `body`, the result clamped; the extent can change.
    public func mappedRaw(extent newExtent: CGRect? = nil, _ body: @escaping (PixelColor) -> PixelColor) -> ImageNode {
        let source = self
        return ImageNode(extent: newExtent ?? extent) { rect in
            var pixels = source.render(rect)
            for i in pixels.data.indices { pixels.data[i] = PixelBuffer.clamped(body(pixels.data[i])) }
            return pixels
        }
    }

    /// Two images' premultiplied pixels combined by `body`, which also gets the pixel's column and row.
    public static func combined(_ a: ImageNode, _ b: ImageNode, extent: CGRect,
                                _ body: @escaping (PixelColor, PixelColor, Int, Int) -> PixelColor) -> ImageNode {
        ImageNode(extent: extent) { rect in
            let first = a.render(rect), second = b.render(rect)
            var out = PixelBuffer(rect)
            var i = 0
            for row in 0..<rect.height {
                let y = rect.maxY - 1 - row
                for column in 0..<rect.width {
                    out.data[i] = PixelBuffer.clamped(body(first.data[i], second.data[i], rect.x + column, y))
                    i += 1
                }
            }
            return out
        }
    }

    /// The image with its alpha set to one inside a rectangle; the extent becomes the union of the two.
    public func settingAlphaOne(in rect: CGRect) -> ImageNode {
        let source = self
        let area = PixelRect(covering: rect)
        return ImageNode(extent: ImageGeometry.union(extent, rect)) { pixelRect in
            var pixels = source.render(pixelRect)
            for row in 0..<pixelRect.height {
                let y = pixelRect.maxY - 1 - row
                guard y >= area.y, y < area.maxY else { continue }
                for column in 0..<pixelRect.width {
                    let x = pixelRect.x + column
                    guard x >= area.x, x < area.maxX else { continue }
                    pixels.data[row * pixelRect.width + column].w = 1
                }
            }
            return pixels
        }
    }

    // MARK: Orientation

    /// The transform that turns an image of the given size upright, for an EXIF orientation 1...8 (anything else
    /// is the identity). It does not move the origin of the extent.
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
