import CoreGraphics
import Foundation

/// Bitmaps in CoreGraphics' own format for Core Image: sRGB, 8 bits a component, BGRA in memory, premultiplied,
/// rows from the top. Drawing is done by CoreGraphics; the filters' arithmetic is not.
public enum Bitmaps {
    /// The most pixels one bitmap may hold: 8192 by 8192.
    public static let maximumPixels = 1 << 26

    /// The color space bitmaps are made in.
    public static var colorSpace: CGColorSpace { CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB() }

    private static let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue

    /// A cleared bitmap context of the rectangle's pixels, whose user space is Core Image's: drawing at a point
    /// lands on the same pixel. Nil for an empty or too large rectangle.
    public static func context(_ rect: PixelRect) -> CGContext? {
        guard !rect.isEmpty, rect.count <= maximumPixels,
              let context = CGContext(data: nil, width: rect.width, height: rect.height, bitsPerComponent: 8, bytesPerRow: rect.width * 4,
                                      space: colorSpace, bitmapInfo: bitmapInfo)
        else { return nil }
        if let data = context.data { memset(data, 0, rect.count * 4) }
        context.translateBy(x: CGFloat(-rect.x), y: CGFloat(-rect.y))
        return context
    }

    /// The rectangle's pixels as `draw` draws them in Core Image's space.
    public static func drawing(_ rect: PixelRect, _ draw: (CGContext) -> Void) -> PixelBuffer {
        var pixels = PixelBuffer(rect)
        guard let context = context(rect) else { return pixels }
        draw(context)
        guard let data = context.data else { return pixels }
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let scale: Float = 1 / 255
        for i in 0..<rect.count {
            let at = i * 4
            pixels.data[i] = PixelColor(Float(bytes[at + 2]), Float(bytes[at + 1]), Float(bytes[at]), Float(bytes[at + 3])) * scale
        }
        return pixels
    }

    /// A `CGImage` of the pixels; nil for an empty or too large buffer.
    public static func image(_ pixels: PixelBuffer) -> CGImage? {
        let rect = pixels.rect
        guard !rect.isEmpty, rect.count <= maximumPixels,
              let context = CGContext(data: nil, width: rect.width, height: rect.height, bitsPerComponent: 8, bytesPerRow: rect.width * 4,
                                      space: colorSpace, bitmapInfo: bitmapInfo),
              let data = context.data
        else { return nil }
        BitmapFormat.format(code: 266)!.write(pixels, to: data, rowBytes: rect.width * 4)
        return context.makeImage()
    }
}
