import CoreGraphics

extension ImageNode {
    /// The image blurred by a Gaussian of standard deviation `sigma`, made of three box blurs; the edges are
    /// transparent, so the extent grows by three standard deviations (at least the blur's reach).
    public func blurred(sigma: Double) -> ImageNode {
        guard sigma >= 0.3 else { return self }
        let boxes = ImageNode.boxRadii(sigma: sigma)
        let reach = boxes.reduce(0, +)
        let margin = max(reach, Int((3 * sigma).rounded(.up)))
        let source = self
        return ImageNode(extent: ImageGeometry.outset(extent, by: CGFloat(margin))) { rect in
            let padded = rect.outset(margin)
            var pixels = source.render(padded)
            var scratch = [PixelColor](repeating: .zero, count: max(padded.width, padded.height))
            for radius in boxes {
                ImageNode.boxBlur(&pixels.data, width: padded.width, height: padded.height, radius: radius, scratch: &scratch)
            }
            var out = PixelBuffer(rect)
            out.copy(from: pixels)
            return out
        }
    }

    /// The radii of three box blurs that together approximate a Gaussian of the standard deviation.
    public static func boxRadii(sigma: Double) -> [Int] {
        let passes = 3.0
        var lower = Int(sqrt(12 * sigma * sigma / passes + 1))
        if lower % 2 == 0 { lower -= 1 }
        let upper = lower + 2
        let l = Double(lower)
        let ideal = (12 * sigma * sigma - passes * l * l - 4 * passes * l - 3 * passes) / (-4 * l - 4)
        let m = Int(ideal.rounded())
        // Each box is an odd number of pixels wide; its radius is half of the rest.
        return (0..<3).map { ($0 < m ? lower : upper) / 2 }
    }

    /// A box blur of `radius` across the rows, then down the columns, in place.
    static func boxBlur(_ data: inout [PixelColor], width: Int, height: Int, radius: Int, scratch: inout [PixelColor]) {
        guard radius > 0 else { return }
        let scale = 1 / Float(2 * radius + 1)
        data.withUnsafeMutableBufferPointer { pixels in
            scratch.withUnsafeMutableBufferPointer { line in
                for row in 0..<height {
                    let base = row * width
                    var sum = PixelColor.zero
                    for x in 0..<min(radius, width) { sum += pixels[base + x] }
                    for x in 0..<width {
                        if x + radius < width { sum += pixels[base + x + radius] }
                        if x - radius - 1 >= 0 { sum -= pixels[base + x - radius - 1] }
                        line[x] = sum * scale
                    }
                    for x in 0..<width { pixels[base + x] = line[x] }
                }
                for column in 0..<width {
                    var sum = PixelColor.zero
                    for y in 0..<min(radius, height) { sum += pixels[y * width + column] }
                    for y in 0..<height {
                        if y + radius < height { sum += pixels[(y + radius) * width + column] }
                        if y - radius - 1 >= 0 { sum -= pixels[(y - radius - 1) * width + column] }
                        line[y] = sum * scale
                    }
                    for y in 0..<height { pixels[y * width + column] = line[y] }
                }
            }
        }
    }
}
