import Synchronization
import SpriteCore
import SpriteGraph

/// Where the glyphs of a font go on the sheet labels read their text from.
///
/// Each glyph with ink gets a cell of its bounds rounded out to whole pixels, with a pixel of
/// room on every side, placed on rows of a sheet of fixed width with a pixel between cells. A
/// glyph without ink, such as a space, keeps only its advance.
public struct GlyphSheet: Sendable {
    /// A glyph as the font measures it.
    public struct Metrics: Sendable {
        /// The character drawn.
        public var character: Character
        /// How far the pen moves after the glyph.
        public var advance: Float
        /// The glyph's ink bounds with y up from the baseline, or `nil` when it has none.
        public var bounds: Bounds?

        /// Metrics of one glyph.
        public init(character: Character, advance: Float, bounds: Bounds?) {
            self.character = character
            self.advance = advance
            self.bounds = bounds
        }
    }

    /// Ink bounds in the font's units, with y up from the baseline.
    public struct Bounds: Equatable, Sendable {
        public var minX: Double, minY: Double, maxX: Double, maxY: Double

        /// Bounds from their edges.
        public init(minX: Double, minY: Double, maxX: Double, maxY: Double) {
            self.minX = minX
            self.minY = minY
            self.maxX = maxX
            self.maxY = maxY
        }
    }

    /// A glyph's place on the sheet.
    public struct Cell: Equatable, Sendable {
        /// The character drawn.
        public var character: Character
        /// How far the pen moves after the glyph.
        public var advance: Float
        /// The cell's left edge from the pen, in pixels.
        public var left: Int
        /// The cell's top edge above the baseline, in pixels.
        public var top: Int
        /// The cell's size in pixels; 0 for a glyph without ink.
        public var width: Int, height: Int
        /// The cell's top-left corner on the sheet, rows counted from the top.
        public var x: Int, y: Int

        /// Whether the glyph has ink to draw.
        public var hasInk: Bool { width > 0 }
    }

    /// The pixels of room around each glyph.
    public static let padding = 1
    /// The width of every sheet.
    public static let width = 1024

    /// The cells, in the order the glyphs were given.
    public private(set) var cells: [Cell] = []
    /// The sheet's height, at least one pixel.
    public let height: Int

    /// Lays out the given glyphs.
    public init(_ glyphs: [Metrics]) {
        var packer = ShelfPacker(width: Self.width)
        for glyph in glyphs {
            var cell = Cell(character: glyph.character, advance: glyph.advance, left: 0, top: 0, width: 0, height: 0, x: 0, y: 0)
            if let bounds = glyph.bounds, bounds.maxX > bounds.minX, bounds.maxY > bounds.minY {
                let left = Int(bounds.minX.rounded(.down)) - Self.padding
                let right = Int(bounds.maxX.rounded(.up)) + Self.padding
                let bottom = Int(bounds.minY.rounded(.down)) - Self.padding
                let top = Int(bounds.maxY.rounded(.up)) + Self.padding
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
        height = max(packer.height, 1)
    }

    /// Where the pen goes to draw a cell's glyph on a sheet drawn with y up from its bottom.
    public func drawingOrigin(of cell: Cell) -> Vector2 {
        Vector2(Float(cell.x - cell.left), Float(height - (cell.y + cell.top)))
    }

    /// The engine's font for the sheet once it is drawn into `texture`.
    public func font(texture: Texture, ascent: Float, descent: Float, leading: Float, size: Float) -> BitmapFont {
        var table: [Character: BitmapFont.Glyph] = [:]
        for cell in cells {
            let region = cell.hasInk ? Rect(x: Float(cell.x), y: Float(cell.y), width: Float(cell.width), height: Float(cell.height))
                                     : Rect(x: 0, y: 0, width: 0, height: 0)
            table[cell.character] = BitmapFont.Glyph(region: region, offset: Vector2(Float(cell.left), ascent - Float(cell.top)), advance: cell.advance)
        }
        return BitmapFont(texture: texture, glyphs: table, lineHeight: ascent + descent + leading, baseline: ascent, descent: descent, size: size)
    }
}

/// Font sheets kept by font name and size, each made again with more characters when a text
/// needs one it lacks. Every sheet starts with the printable ASCII characters.
public final class GlyphSheetCache: Sendable {
    private struct Entry {
        var characters: Set<Character>
        var font: BitmapFont
    }

    /// The printable ASCII characters every sheet has.
    public static let basicCharacters: Set<Character> = Set((32...126).compactMap { Unicode.Scalar($0).map(Character.init) })

    private let entries = Mutex<[String: Entry]>([:])

    /// An empty cache.
    public init() {}

    /// A font of the given name and size that covers every character of `text` but line breaks,
    /// made by `make` from the characters it must cover when the kept one does not.
    public func font(named name: String, size: Double, covering text: String,
                     make: (Set<Character>) -> BitmapFont) -> BitmapFont {
        let key = "\(name)@\(size)"
        let needed = Set(text).subtracting(["\n", "\r"])
        return entries.withLock { entries in
            if let entry = entries[key], needed.isSubset(of: entry.characters) { return entry.font }
            let characters = (entries[key]?.characters ?? Self.basicCharacters).union(needed)
            let font = make(characters)
            entries[key] = Entry(characters: characters, font: font)
            return font
        }
    }
}
