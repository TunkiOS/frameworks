import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

extension ImageNode {
    /// The image transformed. Each pixel takes the point its middle came from, mixed from the four pixels around it,
    /// with everything outside the image transparent.
    public func transformed(_ transform: CGAffineTransform) -> ImageNode {
        if transform.isIdentity { return self }
        guard transform.a * transform.d - transform.b * transform.c != 0, !ImageGeometry.isEmpty(extent) else { return .empty }
        let inverse = transform.inverted()
        let source = self, nearest = samplesNearest, bounds = pixelExtent
        // A move by whole pixels only renames them.
        let moves = transform.a == 1 && transform.b == 0 && transform.c == 0 && transform.d == 1
        if moves, abs(transform.tx) < 1e8, abs(transform.ty) < 1e8, transform.tx == transform.tx.rounded(), transform.ty == transform.ty.rounded() {
            let (dx, dy) = (Int(transform.tx), Int(transform.ty))
            return ImageNode(extent: ImageGeometry.transform(extent, by: transform), samplesNearest: nearest) { rect, space in
                let from = PixelRect(x: rect.x - dx, y: rect.y - dy, width: rect.width, height: rect.height)
                return PixelBuffer(rect, data: source.render(from, in: space).data)
            }
        }
        return ImageNode(extent: ImageGeometry.transform(extent, by: transform), samplesNearest: nearest) { rect, space in
            var needed = PixelRect(covering: rect.cgRect.applying(inverse)).outset(2)
            if let bounds { needed = needed.intersection(bounds) }
            var out = PixelBuffer(rect)
            guard !needed.isEmpty else { return out }
            let pixels = source.render(needed, in: space)
            let (a, b, c, d) = (Double(inverse.a), Double(inverse.b), Double(inverse.c), Double(inverse.d))
            let (tx, ty) = (Double(inverse.tx), Double(inverse.ty))
            var i = 0
            for row in 0..<rect.height {
                let y = Double(rect.maxY - 1 - row) + 0.5
                for column in 0..<rect.width {
                    let x = Double(rect.x + column) + 0.5
                    let u = a * x + c * y + tx, v = b * x + d * y + ty
                    if nearest {
                        out.data[i] = pixels.at(Int(floor(u)), Int(floor(v)))
                    } else {
                        let left = floor(u - 0.5), bottom = floor(v - 0.5)
                        let across = Float(u - 0.5 - left), up = Float(v - 0.5 - bottom)
                        let (x0, y0) = (Int(left), Int(bottom))
                        let low = pixels.at(x0, y0) * (1 - across) + pixels.at(x0 + 1, y0) * across
                        let high = pixels.at(x0, y0 + 1) * (1 - across) + pixels.at(x0 + 1, y0 + 1) * across
                        out.data[i] = low * (1 - up) + high * up
                    }
                    i += 1
                }
            }
            return out
        }
    }

    /// The Lanczos window of three lobes at a distance.
    static func lanczos(_ distance: Double) -> Double {
        let x = abs(distance)
        if x < 1e-9 { return 1 }
        if x >= 3 { return 0 }
        let turn = Double.pi * x
        return sin(turn) / turn * sin(turn / 3) / (turn / 3)
    }

    /// For each of `count` output pixels from `start`, the first source pixel it takes from and the weights of it and those after.
    static func lanczosWeights(start: Int, count: Int, scale: Double) -> [(first: Int, weights: [Float])] {
        // Shrinking widens the window, so that every source pixel counts.
        let stretch = max(1, 1 / scale), reach = 3 * stretch
        return (0..<count).map { i in
            let middle = (Double(start + i) + 0.5) / scale
            let first = Int(floor(middle - reach)), last = Int(ceil(middle + reach))
            let raw = (first...last).map { lanczos((Double($0) + 0.5 - middle) / stretch) }
            let sum = raw.reduce(0, +)
            return (first, raw.map { Float($0 / sum) })
        }
    }

    /// The image scaled about the origin with a Lanczos window, across and up by different amounts. Everything outside the
    /// image is transparent.
    public func lanczosScaled(x scaleX: Double, y scaleY: Double) -> ImageNode {
        guard scaleX > 0, scaleY > 0, !ImageGeometry.isEmpty(extent) else { return .empty }
        if scaleX == 1, scaleY == 1 { return self }
        let transform = CGAffineTransform(a: CGFloat(scaleX), b: 0, c: 0, d: CGFloat(scaleY), tx: 0, ty: 0)
        guard let bounds = pixelExtent else { return transformed(transform) }
        let source = self, scaled = ImageGeometry.transform(extent, by: transform), area = PixelRect(covering: scaled)
        return ImageNode(extent: scaled) { rect, space in
            var out = PixelBuffer(rect)
            let inside = rect.intersection(area)
            guard !inside.isEmpty else { return out }
            let across = ImageNode.lanczosWeights(start: inside.x, count: inside.width, scale: scaleX)
            let up = ImageNode.lanczosWeights(start: inside.y, count: inside.height, scale: scaleY)
            let left = across.map(\.first).min()!, right = across.map { $0.first + $0.weights.count }.max()!
            let bottom = up.map(\.first).min()!, top = up.map { $0.first + $0.weights.count }.max()!
            let needed = PixelRect(x: left, y: bottom, width: right - left, height: top - bottom).intersection(bounds)
            guard !needed.isEmpty else { return out }
            let pixels = source.render(needed, in: space)
            // The rows first, then up the columns of what they gave.
            var rows = [PixelColor](repeating: .zero, count: inside.width * needed.height)
            for y in 0..<needed.height {
                for x in 0..<inside.width {
                    var sum = PixelColor.zero
                    for (k, weight) in across[x].weights.enumerated() { sum += pixels.at(across[x].first + k, needed.y + y) * weight }
                    rows[y * inside.width + x] = sum
                }
            }
            for y in 0..<inside.height {
                for x in 0..<inside.width {
                    var sum = PixelColor.zero
                    for (k, weight) in up[y].weights.enumerated() {
                        let row = up[y].first + k - needed.y
                        if row >= 0, row < needed.height { sum += rows[row * inside.width + x] * weight }
                    }
                    out.data[out.index(inside.x + x, inside.y + y)] = sum
                }
            }
            return out
        }
    }
}
