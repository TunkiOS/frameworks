import Foundation
import CoreGraphics
import CoreText
import SpriteKitPrivate
import SpriteCore
import SpriteGraph

/// Draws the glyphs of a font into a sheet the engine's labels read their text from.
///
/// A sheet holds white glyphs, one cell each with a pixel of room around them, drawn at
/// the font size with no scaling. Sheets are kept by font and size and grow when text
/// needs a character they do not have yet.
final class LabelFontAtlas: @unchecked Sendable {
    /// The font name labels use before one is chosen.
    static let defaultFontName = "HelveticaNeue-UltraLight"

    static let shared = LabelFontAtlas()

    private struct Entry {
        var characters: Set<Character>
        var font: BitmapFont
    }

    private let lock = NSLock()
    private var entries: [String: Entry] = [:]
    private static let basicCharacters: Set<Character> = Set((32...126).compactMap { Unicode.Scalar($0).map(Character.init) })

    /// A font of the given name and size that can draw every character of `text`.
    func font(named name: String?, size: CGFloat, covering text: String) -> BitmapFont {
        let key = "\(name ?? Self.defaultFontName)@\(size)"
        let needed = Set(text).subtracting(["\n", "\r"])
        lock.lock()
        defer { lock.unlock() }
        if let entry = entries[key], needed.isSubset(of: entry.characters) { return entry.font }
        let characters = (entries[key]?.characters ?? Self.basicCharacters).union(needed)
        let font = Self.makeFont(named: name ?? Self.defaultFontName, size: size, characters: characters)
        entries[key] = Entry(characters: characters, font: font)
        return font
    }

    private static let padding = 1
    private static let sheetWidth = 1024

    private static func makeFont(named name: String, size: CGFloat, characters: Set<Character>) -> BitmapFont {
        let ctFont = CTFontCreateWithName(name as CFString, max(size, 1), nil)
        let ascent = Float(CTFontGetAscent(ctFont)), descent = Float(CTFontGetDescent(ctFont))
        let leading = Float(CTFontGetLeading(ctFont))
        struct Cell {
            var character: Character
            var glyph: CGGlyph
            var advance: Float
            var left: Int, top: Int, width: Int, height: Int
            var x = 0, y = 0
        }
        var cells: [Cell] = []
        var packer = ShelfPacker(width: sheetWidth)
        for character in characters.sorted() {
            var units = Array(String(character).utf16)
            var glyphs = [CGGlyph](repeating: 0, count: units.count)
            let found = CTFontGetGlyphsForCharacters(ctFont, &units, &glyphs, units.count)
            var glyph = found ? glyphs[0] : 0
            var advances = CGSize.zero
            if glyph != 0 { CTFontGetAdvancesForGlyphs(ctFont, .default, &glyph, &advances, 1) }
            var bounds = CGRect.zero
            if glyph != 0 { CTFontGetBoundingRectsForGlyphs(ctFont, .default, &glyph, &bounds, 1) }
            var cell = Cell(character: character, glyph: glyph, advance: Float(advances.width), left: 0, top: 0, width: 0, height: 0)
            if glyph != 0, bounds.width > 0, bounds.height > 0 {
                let left = Int(bounds.minX.rounded(.down)) - padding
                let top = Int(bounds.maxY.rounded(.up)) + padding
                let bottom = Int(bounds.minY.rounded(.down)) - padding
                let right = Int(bounds.maxX.rounded(.up)) + padding
                cell.left = left
                cell.top = top
                cell.width = right - left
                cell.height = top - bottom
                let corner = packer.place(width: cell.width + 1, height: cell.height + 1)
                cell.x = corner.x
                cell.y = corner.y
            }
            cells.append(cell)
        }
        let width = sheetWidth, height = max(packer.height, 1)
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            context.setShouldAntialias(true)
            context.setShouldSmoothFonts(false)
            context.setShouldSubpixelPositionFonts(false)
            context.setShouldSubpixelQuantizeFonts(false)
            context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
            for cell in cells where cell.width > 0 {
                var glyph = cell.glyph
                var position = CGPoint(x: cell.x - cell.left, y: height - (cell.y + cell.top))
                CTFontDrawGlyphs(ctFont, &glyph, &position, 1, context)
            }
        }
        let texture = TextureStore.shared.register(PixelBuffer(width: width, height: height, pixels: bytes))
        var table: [Character: BitmapFont.Glyph] = [:]
        for cell in cells {
            let region = cell.width > 0 ? Rect(x: Float(cell.x), y: Float(cell.y), width: Float(cell.width), height: Float(cell.height))
                                        : Rect(x: 0, y: 0, width: 0, height: 0)
            table[cell.character] = BitmapFont.Glyph(region: region, offset: Vector2(Float(cell.left), ascent - Float(cell.top)), advance: cell.advance)
        }
        return BitmapFont(texture: texture, glyphs: table, lineHeight: ascent + descent + leading, baseline: ascent, descent: descent, size: Float(size))
    }
}
