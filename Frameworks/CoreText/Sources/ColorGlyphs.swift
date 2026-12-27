import CoreGraphics
internal import CoreTextPrivate
import Foundation

extension NativeFont {
    /// Whether a glyph is drawn in colors alone, and not as an outline.
    func drawsInColors(_ glyph: UInt16) -> Bool {
        font.layers(glyph) != nil || !font.drawsOutlinesOfPictures && font.picture(glyph, pixelsPerEm: 0) != nil
    }

    // QUIRK: neither the text's color, how text is drawn, nor the font's matrix changes glyphs in colors. A text matrix turns them, but
    // makes them no taller: it is divided by what it makes of a unit up, if that is longer. Observed on macOS 27.0.1 with emoji, with
    // pictures and layers in fonts made for that, and with twenty matrices; checkEmoji and checkColorGlyphs pin it.
    /// Draws a glyph's picture or its layers, if it has either.
    func drawColors(_ glyph: UInt16, at position: CGPoint, in context: CGContext, movesPlaces: Bool, isVertical: Bool) {
        let matrix = context.textMatrix, length = max(hypot(matrix.c, matrix.d), 1)
        let place = movesPlaces ? position.applying(matrix) : CGPoint(x: position.x + matrix.tx, y: position.y + matrix.ty)
        let turned = CGAffineTransform(a: matrix.a / length, b: matrix.b / length, c: matrix.c / length, d: matrix.d / length, tx: place.x, ty: place.y)
        if let layers = font.layers(glyph) {
            for layer in layers {
                guard let path = path(layer.glyph, turned) else { continue }
                context.saveGState()
                if let color = layer.color.flatMap({ CGColor(colorSpace: NativeFont.paletteSpace, components: [$0.red, $0.green, $0.blue, $0.alpha]) }) { context.setFillColor(color) }
                context.beginPath()
                context.addPath(path)
                context.drawPath(using: .fill)
                context.restoreGState()
            }
        } else {
            drawPicture(glyph, turned, matrix, in: context, isCentered: isVertical)
        }
    }

    /// What the colors of palettes are in.
    private static let paletteSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()

    private func drawPicture(_ glyph: UInt16, _ place: CGAffineTransform, _ matrix: CGAffineTransform, in context: CGContext, isCentered: Bool) {
        let toDevice = context.ctm
        var whole = place.concatenating(toDevice), size = font.pictureSize
        let pixels = hypot(whole.c, whole.d) * size
        guard pixels > 0, let (picture, corner, offset) = font.picture(glyph, pixelsPerEm: pixels.rounded(), isCentered: isCentered), let image = picture.image else { return }
        let scale = size / Double(picture.pixelsPerEm), width = Double(image.width) * scale, height = Double(image.height) * scale
        // The corner of the glyph's box is as far as the text matrix says.
        whole.tx = place.tx + corner.x * matrix.a + corner.y * matrix.c
        whole.ty = place.ty + corner.x * matrix.b + corner.y * matrix.d
        (whole.tx, whole.ty) = (whole.tx * toDevice.a + whole.ty * toDevice.c + toDevice.tx, whole.tx * toDevice.b + whole.ty * toDevice.d + toDevice.ty)
        // From a unit's square to where the picture goes.
        var square = CGAffineTransform(a: width, b: 0, c: 0, d: height, tx: offset.x, ty: offset.y).concatenating(whole)
        if square.b == 0 && square.c == 0 || square.a == 0 && square.d == 0 {
            // QUIRK: one that is upright or turned by quarters starts at a pixel and is as large as whole pixels. Observed on macOS 27.0.1, where that and
            // the size chosen give the same pixels at three scales, three sizes and eight places, and turned once; checkEmoji pins it.
            func whole(_ value: Double) -> Double { value < 0 ? -(-value).rounded() : value.rounded() }
            square = CGAffineTransform(a: whole(square.a), b: whole(square.b), c: whole(square.c), d: whole(square.d), tx: (square.tx - 0.5).rounded(.up), ty: (square.ty + 0.5).rounded(.down))
        }
        if picture.isMirrored { square = CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: 1, ty: 0).concatenating(square) }
        context.saveGState()
        context.concatenate(square.concatenating(toDevice.inverted()))
        context.__draw(in: CGRect(x: 0, y: 0, width: 1, height: 1), image: image)
        context.restoreGState()
    }
}

private extension GlyphPicture {
    /// The picture, read from its file.
    var image: CGImage? {
        guard let provider = CGDataProvider(data: data as CFData) else { return nil }
        if data.starts(with: [0xFF, 0xD8]) { return CGImage(jpegDataProviderSource: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent) }
        return CGImage(pngDataProviderSource: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}
