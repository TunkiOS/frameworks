import Silica

extension GraphicsFont {
    /// The outlines of glyphs at places in text space, at a size, moved by a text matrix.
    public func path(of glyphs: [UInt16], at positions: [Point], size: Double, matrix: Silica.AffineTransform) -> Path {
        let scale = size / Double(unitsPerEm)
        var elements: [Path.Element] = []
        for (glyph, position) in zip(glyphs, positions) {
            let place = Silica.AffineTransform(a: scale, b: 0, c: 0, d: scale, tx: position.x, ty: position.y).concatenating(matrix)
            elements += path(of: glyph, place).elements
        }
        return Path(elements: elements)
    }
}

/// How glyphs are painted, by the numbers Core Graphics has for it.
public struct GlyphPainting: Sendable {
    /// Whether they are filled, their outlines are stroked, and what is drawn later stays inside them.
    public var fills: Bool, strokes: Bool, clips: Bool

    /// The painting of a mode; one there isn't paints nothing.
    public init(mode: Int32) {
        fills = [0, 2, 4, 6].contains(mode)
        strokes = [1, 2, 5, 6].contains(mode)
        clips = (4 ... 7).contains(mode)
    }
}

extension BitmapStorage {
    /// Draws glyphs at places in text space, which a matrix of six numbers turns into user space.
    public func show(_ glyphs: [UInt16], at positions: [(Double, Double)], font: GraphicsFont, size: Double, matrix: [Double], mode: Int32) {
        guard matrix.count == 6 else { return }
        let matrix = Silica.AffineTransform(a: matrix[0], b: matrix[1], c: matrix[2], d: matrix[3], tx: matrix[4], ty: matrix[5])
        paint(font.path(of: glyphs, at: positions.map { Point(x: $0.0, y: $0.1) }, size: size, matrix: matrix), GlyphPainting(mode: mode))
    }

    /// Paints the outlines of glyphs. The path being made stays as it was.
    public func paint(_ glyphs: Path, _ painting: GlyphPainting) {
        let graphics = bitmap.graphics, current = graphics.path
        graphics.beginPath()
        if painting.fills || painting.strokes, !glyphs.elements.isEmpty {
            draw {
                $0.addPath(glyphs)
                $0.drawPath(using: painting.fills ? painting.strokes ? .fillStroke : .fill : .stroke)
            }
            graphics.beginPath()
        }
        if painting.clips {
            graphics.addPath(glyphs)
            graphics.clip(using: .winding)
            graphics.beginPath()
        }
        graphics.addPath(current)
    }
}
