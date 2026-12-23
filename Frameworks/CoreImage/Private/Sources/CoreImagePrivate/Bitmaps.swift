import Foundation

/// Pixels in memory, in and out of a context's working space.
public enum Bitmaps {
    /// The most pixels one bitmap may hold: 16384 by 16384.
    public static let maximumPixels = 1 << 28

    /// The pixels of a block of memory whose corner is the origin; nil for a format that isn't known, an empty size, rows that
    /// are too short, or too little memory. Formats without alpha are opaque.
    public static func pixels(_ bytes: UnsafeRawBufferPointer, rowBytes: Int, width: Int, height: Int, format code: Int32) -> PixelBuffer? {
        guard let format = BitmapFormat.format(code: code), width > 0, height > 0, width <= maximumPixels / height,
              rowBytes >= width * format.pixelBytes, let start = bytes.baseAddress,
              bytes.count >= rowBytes * (height - 1) + width * format.pixelBytes
        else { return nil }
        return format.read(start, rowBytes: rowBytes, width: width, height: height)
    }

    /// The rectangle of an image as sRGB (or the working space's numbers when `managed` is false), premultiplied, ready for a
    /// bitmap. `clamped` keeps the components within 0...1, for formats that hold no others.
    public static func rendered(_ node: ImageNode, _ rect: PixelRect, in space: WorkingSpace, managed: Bool = true, clamped: Bool) -> PixelBuffer {
        var pixels = node.render(rect, in: space)
        for i in pixels.data.indices {
            if managed { pixels.data[i] = space.toSRGB(pixels.data[i]) }
        }
        if clamped { clamp(&pixels) }
        return pixels
    }

    /// Keeps the components within 0...1, and those of the color no greater than the alpha they are multiplied by.
    public static func clamp(_ pixels: inout PixelBuffer) {
        for i in pixels.data.indices {
            let c = PixelBuffer.clamped(pixels.data[i])
            pixels.data[i] = c.replacing(with: c.w, where: c .> c.w)
        }
    }

    /// Writes a rectangle of an image to memory in a format; false for a format that isn't known.
    @discardableResult
    public static func write(_ node: ImageNode, _ rect: PixelRect, in space: WorkingSpace, managed: Bool = true,
                             to bytes: UnsafeMutableRawPointer, rowBytes: Int, format code: Int32) -> Bool {
        guard let format = BitmapFormat.format(code: code) else { return false }
        guard !rect.isEmpty else { return true }
        let whole = format.component == .byte || format.component == .short
        format.write(rendered(node, rect, in: space, managed: managed, clamped: whole), to: bytes, rowBytes: rowBytes)
        return true
    }
}
