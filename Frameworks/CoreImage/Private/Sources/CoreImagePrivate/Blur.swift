import Foundation

extension ImageNode {
    /// Half of a Gaussian's kernel, the middle first: what each pixel gets of the curve over its own width, up to three
    /// standard deviations, adding up to one with the other half.
    static func gaussianWeights(sigma: Double) -> [Float] {
        let reach = max(1, Int((3 * sigma - 1e-6).rounded(.up)))
        func below(_ x: Double) -> Double { 0.5 * erfc(-x / (sigma * 2.0.squareRoot())) }
        let raw = (0...reach).map { below(Double($0) + 0.5) - below(Double($0) - 0.5) }
        let sum = raw[0] + 2 * raw.dropFirst().reduce(0, +)
        return raw.map { Float($0 / sum) }
    }

    /// The image blurred by a Gaussian of a standard deviation. The surroundings are transparent, and the extent grows by three
    /// standard deviations in whole pixels.
    public func blurred(sigma: Double) -> ImageNode {
        guard sigma > 0, sigma.isFinite, !ImageGeometry.isEmpty(extent) else { return self }
        let weights = ImageNode.gaussianWeights(sigma: sigma), margin = weights.count - 1
        let source = self
        return ImageNode(extent: ImageGeometry.outset(extent, by: CGFloat(margin))) { rect, space in
            let padded = rect.outset(margin)
            // Only the part that has pixels is worked.
            let filled = source.pixelExtent.map { padded.intersection($0) } ?? padded
            var out = PixelBuffer(rect)
            guard !filled.isEmpty else { return out }
            let pixels = source.render(filled, in: space)
            var rows = [PixelColor](repeating: .zero, count: rect.width * filled.height)
            for y in 0..<filled.height {
                for x in 0..<rect.width {
                    let column = rect.x + x - filled.x
                    let low = max(0, column - margin), high = min(filled.width - 1, column + margin)
                    guard low <= high else { continue }
                    var sum = PixelColor.zero
                    for k in low...high { sum += pixels.data[y * filled.width + k] * weights[abs(k - column)] }
                    rows[y * rect.width + x] = sum
                }
            }
            // Rows run from the top in both.
            let offset = filled.maxY - rect.maxY
            for y in 0..<rect.height {
                let middle = y + offset
                let low = max(0, middle - margin), high = min(filled.height - 1, middle + margin)
                guard low <= high else { continue }
                for k in low...high {
                    let weight = weights[abs(k - middle)]
                    for x in 0..<rect.width { out.data[y * rect.width + x] += rows[k * rect.width + x] * weight }
                }
            }
            return out
        }
    }

    /// The image with the difference from its blur added, `amount` times; the pixels at the edges are taken to go on
    /// outside, and the extent stays.
    public func sharpened(amount: Float, sigma: Double) -> ImageNode {
        guard sigma > 0, amount != 0, !ImageGeometry.isEmpty(extent) else { return self }
        return .combined(self, clamped().blurred(sigma: sigma), extent: extent) { _ in
            { c, soft, _, _ in
                let out = c + (c - soft) * amount
                return PixelColor(out.x, out.y, out.z, c.w)
            }
        }
    }
}
