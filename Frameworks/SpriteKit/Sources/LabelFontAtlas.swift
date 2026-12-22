import Foundation
import CoreGraphics
import CoreText
import SpriteKitPrivate
import SpriteCore
import SpriteGraph

/// Draws the glyphs of a font into a sheet the engine's labels read their text from.
///
/// A sheet holds white glyphs drawn at the font size with no scaling, laid out by
/// `GlyphSheet` and kept by `GlyphSheetCache` by font and size.
enum LabelFontAtlas {
    /// The font name labels use before one is chosen.
    static let defaultFontName = "HelveticaNeue-UltraLight"

    private static let sheets = GlyphSheetCache()

    /// A font of the given name and size that can draw every character of `text`.
    static func font(named name: String?, size: CGFloat, covering text: String) -> BitmapFont {
        let name = name ?? defaultFontName
        return sheets.font(named: name, size: Double(size), covering: text) { makeFont(named: name, size: size, characters: $0) }
    }

    private static func makeFont(named name: String, size: CGFloat, characters: Set<Character>) -> BitmapFont {
        let ctFont = CTFontCreateWithName(name as CFString, max(size, 1), nil)
        var glyphs: [CGGlyph] = []
        var metrics: [GlyphSheet.Metrics] = []
        for character in characters.sorted() {
            var units = Array(String(character).utf16)
            var found = [CGGlyph](repeating: 0, count: units.count)
            var glyph = CTFontGetGlyphsForCharacters(ctFont, &units, &found, units.count) ? found[0] : 0
            var advances = CGSize.zero
            var bounds = CGRect.zero
            if glyph != 0 {
                CTFontGetAdvancesForGlyphs(ctFont, .default, &glyph, &advances, 1)
                CTFontGetBoundingRectsForGlyphs(ctFont, .default, &glyph, &bounds, 1)
            }
            glyphs.append(glyph)
            metrics.append(GlyphSheet.Metrics(character: character, advance: Float(advances.width),
                                              bounds: glyph != 0 ? GlyphSheet.Bounds(minX: bounds.minX, minY: bounds.minY, maxX: bounds.maxX, maxY: bounds.maxY) : nil))
        }
        let sheet = GlyphSheet(metrics)
        let width = GlyphSheet.width, height = sheet.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            context.setShouldAntialias(true)
            context.setShouldSmoothFonts(false)
            context.setShouldSubpixelPositionFonts(false)
            context.setShouldSubpixelQuantizeFonts(false)
            context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
            for (cell, glyph) in zip(sheet.cells, glyphs) where cell.hasInk {
                var glyph = glyph
                let origin = sheet.drawingOrigin(of: cell)
                var position = CGPoint(x: CGFloat(origin.x), y: CGFloat(origin.y))
                CTFontDrawGlyphs(ctFont, &glyph, &position, 1, context)
            }
        }
        let texture = TextureStore.shared.register(PixelBuffer(width: width, height: height, pixels: bytes))
        return sheet.font(texture: texture, ascent: Float(CTFontGetAscent(ctFont)), descent: Float(CTFontGetDescent(ctFont)),
                          leading: Float(CTFontGetLeading(ctFont)), size: Float(size))
    }
}
