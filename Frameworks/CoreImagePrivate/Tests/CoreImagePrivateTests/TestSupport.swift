import CoreGraphics
import CoreImagePrivate

/// A small image of the given pixels, premultiplied, rows from the top, with its lower left corner at the origin.
func makeImage(width: Int, height: Int, _ colors: [PixelColor]) -> ImageNode {
    var buffer = PixelBuffer(PixelRect(x: 0, y: 0, width: width, height: height))
    buffer.data = colors
    return ImageNode.pixels(buffer)
}

/// The pixels of a rectangle of an image, rows from the top.
func render(_ node: ImageNode, _ x: Int, _ y: Int, _ width: Int, _ height: Int) -> [PixelColor] {
    node.render(PixelRect(x: x, y: y, width: width, height: height)).data
}

/// The 8-bit values a color writes as in BGRA, premultiplied.
func bytes(_ color: PixelColor) -> [UInt8] {
    var out = [UInt8](repeating: 0, count: 4)
    out.withUnsafeMutableBytes { BitmapFormat.format(code: 264)!.write(color, to: $0.baseAddress!) }
    return out
}

func close(_ a: PixelColor, _ b: PixelColor, _ tolerance: Float = 1.0 / 512) -> Bool {
    abs(a.x - b.x) <= tolerance && abs(a.y - b.y) <= tolerance && abs(a.z - b.z) <= tolerance && abs(a.w - b.w) <= tolerance
}
