import Foundation
import Silica
import SwiftTextFont

/// A font at no particular size: its names, measures and outlines, in the font's units.
public final class GraphicsFont: Sendable {
    /// Where the font's tables are.
    public let tables: FontTableDirectory
    private let glyphs: SfntFont
    /// The axes of a variable font.
    public let axes: [FontTableDirectory.Axis]
    /// Where on each axis it is.
    public let location: [Double]
    private let names: [String]
    private let compact: CompactFontNames?
    private let letterHeights: (capital: Int, small: Int)

    /// A face of a font file's bytes; nil if they aren't a font.
    public convenience init?(data: Data, face: Int = 0, variations: [UInt32: Double] = [:]) {
        guard let tables = FontTableDirectory(data, face: face), let glyphs = try? SfntFont(bytes: [UInt8](data), index: face) else { return nil }
        self.init(tables, glyphs, variations)
    }

    private init(_ tables: FontTableDirectory, _ glyphs: SfntFont, _ variations: [UInt32: Double]) {
        (self.tables, self.glyphs) = (tables, glyphs)
        axes = tables.axes
        location = axes.map { variations[$0.tag] ?? $0.defaultValue }
        compact = tables.bytes("CFF ").flatMap(CompactFontNames.init)
        names = GlyphNames.read(tables.bytes("post")) ?? compact?.glyphs ?? []
        // QUIRK: where a font doesn't say how tall its letters are, which takes version 2 of a table, they are halfway between a flat
        // letter and a round one. Observed on macOS 27.0.1 with Skia; TextABI pins it.
        let sizes = tables.bytes("OS/2").flatMap { table in (table.u16(0) ?? 0) >= 2 ? table : nil }
        func height(_ letters: Unicode.Scalar...) -> Int {
            let tops = letters.map { letter -> Double in
                guard let outline = try? glyphs.outline(of: glyphs.glyph(for: letter)), !outline.isEmpty else { return 0 }
                let box = Path(elements: outline.elements.map { $0.path { Point(x: $0, y: $1) } }).boundingRect
                return box.origin.y + box.size.height
            }
            return Int(tops.reduce(0, +) / Double(letters.count))
        }
        letterHeights = (sizes?.i16(88) ?? height("H", "O"), sizes?.i16(86) ?? height("x", "o"))
    }

    /// The font at another place on its axes, which are named as people see them; itself if it has none.
    /// Axes that aren't given stay where they are.
    public func varied(_ values: [String: Double]) -> GraphicsFont {
        guard !axes.isEmpty else { return self }
        let places = zip(axes, location).map { ($0.tag, values[$0.name] ?? $1) }
        return GraphicsFont(tables, glyphs, Dictionary(places) { first, _ in first })
    }

    // MARK: Names

    private static func fixed(_ value: Double) -> Int32 { Int32((value * 65536).rounded(.down).clamped(to: -2147483648 ... 2147483647)) }

    /// The place with a name of its own that the font is at.
    private var instance: FontTableDirectory.Instance? {
        tables.instances.first { instance in zip(axes, location).allSatisfy { abs((instance.values[$0.tag] ?? $0.defaultValue) - $1) < 0.0002 } }
    }

    // QUIRK: a font moved along its axes has the name of the place it is at, or else is named by where it is on all of them. In the
    // PostScript name those are 16.16 fixed-point hexadecimal numbers, left out where nothing changed. Observed on macOS 27.0.1 with
    // Skia at twelve places; TextABI pins it.
    /// The name that says exactly which font it is.
    public var postScriptName: String? {
        guard let name = tables.name(6) else { return nil }
        guard zip(axes, location).contains(where: { Self.fixed($0.defaultValue) != Self.fixed($1) }) else { return name }
        if let instance { return instance.postScriptName ?? FontTableDirectory.instanceName(name, instance.style) }
        return name + zip(axes, location).map { axis, value in
            let tag = [24, 16, 8, 0].map { String(Unicode.Scalar(UInt8(truncatingIfNeeded: axis.tag >> $0))) }.joined(), place = Self.fixed(value)
            return "_" + tag + (place == Self.fixed(axis.defaultValue) ? "" : String(UInt32(bitPattern: place), radix: 16, uppercase: true))
        }.joined()
    }

    /// The name people see, with the style.
    public var fullName: String? {
        guard !axes.isEmpty, let family = tables.family else { return tables.name(4) }
        if let instance { return family + " " + instance.style }
        return family + zip(axes, location).map { axis, value in
            // Six digits are enough for people.
            let size = value == 0 ? 0 : Int(log10(abs(value)).rounded(.down)), scale = pow(10, Double(5 - size)), short = (value * scale).rounded() / scale
            return " \(axis.name) " + (short == short.rounded() && abs(short) < 1e6 ? String(Int(short)) : String(short))
        }.joined()
    }

    // MARK: Measures

    /// How many units the font's size is.
    public var unitsPerEm: Int { glyphs.unitsPerEm }
    /// How many glyphs there are.
    public var glyphCount: Int { glyphs.glyphCount }
    /// How far lines reach above the baseline.
    public var ascent: Int { glyphs.ascent }
    /// How far lines reach below it, which is negative.
    public var descent: Int { glyphs.descent }
    /// The room between lines.
    public var leading: Int { glyphs.lineGap }
    /// How tall capital letters are.
    public var capHeight: Int { letterHeights.capital }
    /// How tall small letters are.
    public var xHeight: Int { letterHeights.small }
    /// How far upright strokes lean, in degrees counterclockwise.
    public var italicAngle: Double { tables.bytes("post")?.fixed(4) ?? 0 }
    // QUIRK: only a font with PostScript outlines says how thick its stems are; others give 0. Observed on macOS 27.0.1 with
    // five TrueType fonts and STIXGeneral; TextABI pins it.
    /// How thick upright strokes are.
    public var stemWidth: Double { compact?.stemWidth ?? 0 }

    /// A box around glyphs.
    public typealias Box = (x: Double, y: Double, width: Double, height: Double)

    /// A box all glyphs fit in.
    public var box: Box { tables.bytes("head").map { box($0, 36) } ?? Self.noBox }

    private static let noBox: Box = (0, 0, 0, 0)

    private func box(_ table: FontBytes, _ offset: Int) -> Box {
        guard let left = table.i16(offset), let bottom = table.i16(offset + 2), let right = table.i16(offset + 4), let top = table.i16(offset + 6) else { return Self.noBox }
        return (Double(left), Double(bottom), Double(right - left), Double(top - bottom))
    }

    // MARK: Glyphs

    /// The glyph of a character; 0 without one.
    public func glyph(for scalar: Unicode.Scalar) -> UInt16 { glyphs.glyph(for: scalar) }

    // QUIRK: the bytes are those of the encoding PDF has by this name, without the Mac's symbols of mathematics and its apple, and with
    // its currency sign where the euro is; and glyphs are found by their names first. Bytes for nothing are the missing glyph.
    // Observed on macOS 27.0.1 with every byte in four fonts; TextABI pins it.
    /// The glyph of a byte of text in Mac Roman.
    public func glyph(forMacRoman byte: UInt8) -> UInt16 {
        guard byte >= 32, byte != 127, !Self.symbols.contains(byte) else { return 0 }
        let named = glyph(named: GlyphNames.standard[Int(byte) - (byte < 127 ? 29 : 30)])
        return named != 0 ? named : glyph(for: MacRoman.scalar(byte))
    }

    private static let symbols: Set<UInt8> = [0xAD, 0xB0, 0xB2, 0xB3, 0xB6, 0xB7, 0xB8, 0xB9, 0xBA, 0xBD, 0xC3, 0xC5, 0xC6, 0xD7, 0xF0]

    /// The glyph of a name; 0 without one.
    public func glyph(named name: String) -> UInt16 { names.firstIndex(of: name).map(UInt16.init) ?? 0 }

    /// The name of a glyph; nil without one.
    public func name(of glyph: UInt16) -> String? { names.indices.contains(Int(glyph)) ? names[Int(glyph)] : nil }

    /// How far a glyph moves the next one; 0 for one there isn't.
    public func advance(of glyph: UInt16) -> Int { glyphs.advance(of: glyph) ?? 0 }

    /// The box around a glyph; empty for one that draws nothing.
    public func box(of glyph: UInt16) -> Box {
        guard Int(glyph) < glyphCount else { return Self.noBox }
        // A TrueType glyph has its box with it.
        if let places = tables.bytes("loca"), let shapes = tables.bytes("glyf") {
            let isLong = tables.bytes("head")?.i16(50) != 0, index = Int(glyph)
            guard let start = isLong ? places.u32(index * 4) : places.u16(index * 2).map({ $0 * 2 }),
                  let end = isLong ? places.u32(index * 4 + 4) : places.u16(index * 2 + 2).map({ $0 * 2 }), start < end else { return Self.noBox }
            return box(shapes, start + 2)
        }
        let path = self.path(of: glyph)
        guard !path.elements.isEmpty else { return Self.noBox }
        let bounds = path.boundingRect
        return (bounds.origin.x, bounds.origin.y, bounds.size.width, bounds.size.height)
    }

    /// A glyph's outline.
    public func path(of glyph: UInt16, _ transform: Silica.AffineTransform = .identity) -> Path {
        guard let outline = (try? glyphs.outline(of: glyph)) ?? nil else { return Path() }
        return Path(elements: outline.elements.map { $0.path { Point(x: $0, y: $1).applying(transform) } })
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double { Swift.min(Swift.max(self, range.lowerBound), range.upperBound) }
}

private extension GlyphOutline.Element {
    func path(_ place: (Double, Double) -> Point) -> Path.Element {
        switch self {
        case .move(let to): .move(to: place(to.x, to.y))
        case .line(let to): .line(to: place(to.x, to.y))
        case .quadCurve(let to, let control): .quadCurve(to: place(to.x, to.y), control: place(control.x, control.y))
        case .curve(let to, let first, let second): .curve(to: place(to.x, to.y), control1: place(first.x, first.y), control2: place(second.x, second.y))
        case .close: .closeSubpath
        }
    }
}
