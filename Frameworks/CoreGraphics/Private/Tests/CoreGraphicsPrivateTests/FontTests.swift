import CoreGraphicsPrivate
import Foundation
import Silica
import Testing

/// Big-endian bytes of 16-bit numbers.
private func words(_ values: Int...) -> [UInt8] { values.flatMap { [UInt8(truncatingIfNeeded: $0 >> 8), UInt8(truncatingIfNeeded: $0)] } }
private func fixed(_ value: Double) -> [UInt8] { words(Int(value * 65536) >> 16, Int(value * 65536)) }

/// A font made here, so there is one on every machine: 1000 units, with no shape for its missing glyph, one 500 wide and 700
/// tall for H, and one of 500 by 500 named "box" for x. It has a weight from 1 to 3, and a bold place at 2.
private func font(isVariable: Bool = false, sizes: Int = 2) -> Data {
    func square(_ height: Int) -> [UInt8] {
        // A box, the end of its one contour, no instructions, four points on it, and where each is from the last.
        words(1, 100, 0, 600, height, 3, 0) + [1, 1, 1, 1] + words(100, 0, 500, 0, 0, height, 0, -height)
    }
    var tables: [String: [UInt8]] = [:]
    tables["head"] = words(1, 0, 1, 0, 0, 0, 0x5F0F, 0x3CF5, 0, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 100, 0, 600, 700, 0, 8, 2, 1, 0)
    tables["maxp"] = words(1, 0, 3, 4, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0)
    tables["hhea"] = words(1, 0, 800, -200, 90, 700, 0, 0, 600, 1, 0, 0, 0, 0, 0, 0, 0, 3)
    tables["hmtx"] = words(500, 0, 700, 100, 650, 100)
    let shapes = [square(700), square(500)]
    tables["loca"] = words(0, 0, 0, 0, 0, shapes[0].count, 0, shapes[0].count + shapes[1].count)
    tables["glyf"] = shapes[0] + shapes[1]
    // H and x, then the end.
    tables["cmap"] = words(0, 1, 3, 1, 0, 12) + words(4, 40, 0, 6, 4, 1, 2, 72, 120, 0xFFFF, 0, 72, 120, 0xFFFF, 1 - 72, 2 - 120, 1, 0, 0, 0)
    tables["OS/2"] = words(sizes, 0, 400, 5) + [UInt8](repeating: 0, count: 78) + words(510, 710, 0, 0, 0)
    // .notdef and H are names every font may use; the other is its own.
    tables["post"] = words(2, 0) + fixed(-12) + [UInt8](repeating: 0, count: 24) + words(3, 0, 43, 258) + [3] + Array("box".utf8)
    let names = [(1, "Test"), (2, "Regular"), (4, "Test Regular"), (6, "Test-Regular"), (256, "Weight"), (257, "Extra Bold")]
    var strings: [UInt8] = [], records: [UInt8] = []
    for (id, name) in names {
        let text = name.utf16.flatMap { words(Int($0)) }
        records += words(3, 1, 0x409, id, text.count, strings.count)
        strings += text
    }
    tables["name"] = words(0, names.count, 6 + records.count) + records + strings
    if isVariable {
        tables["fvar"] = words(1, 0, 16, 2, 1, 20, 1, 8) + Array("wght".utf8) + fixed(1) + fixed(1) + fixed(3) + words(0, 256) + words(257, 0) + fixed(2)
    }
    var file = words(1, 0, tables.count, 0, 0, 0), offset = 12 + tables.count * 16, bodies: [UInt8] = []
    for (tag, bytes) in tables.sorted(by: { $0.key < $1.key }) {
        file += Array(tag.utf8) + words(0, 0, offset >> 16, offset, bytes.count >> 16, bytes.count)
        let padded = bytes + [UInt8](repeating: 0, count: -bytes.count & 3)
        bodies += padded
        offset += padded.count
    }
    return Data(file + bodies)
}

@Test func fontTables() throws {
    let data = font(), tables = try #require(FontTableDirectory(data))
    #expect(FontTableDirectory.faceCount(data) == 1)
    #expect(tables.tags.count == 10 && tables.tags == tables.tags.sorted())
    #expect(tables.table(FontTableDirectory.tag("hmtx"))?.count == 12)
    #expect(tables.table(FontTableDirectory.tag("none")) == nil)
    #expect(tables.family == "Test" && tables.style == "Regular" && tables.name(6) == "Test-Regular" && tables.name(9) == nil)
    #expect(tables.axes.isEmpty)
    #expect(FontTableDirectory(data, face: 1) == nil)
}

@Test func fontsThatAreNot() {
    #expect(FontTableDirectory.faceCount(Data()) == 0 && FontTableDirectory.faceCount(Data("not a font at all".utf8)) == 0)
    #expect(GraphicsFont(data: Data()) == nil)
    // Cut anywhere, it is refused or read, but nothing stops.
    let data = font(isVariable: true)
    for count in stride(from: 0, to: data.count, by: 7) {
        guard let cut = GraphicsFont(data: data.prefix(count)) else { continue }
        for glyph in 0 ..< 5 { _ = (cut.box(of: UInt16(glyph)), cut.path(of: UInt16(glyph)), cut.name(of: UInt16(glyph))) }
    }
}

@Test func fontMeasures() throws {
    let font = try #require(GraphicsFont(data: font()))
    #expect(font.unitsPerEm == 1000 && font.glyphCount == 3)
    #expect(font.ascent == 800 && font.descent == -200 && font.leading == 90)
    #expect(font.capHeight == 710 && font.xHeight == 510 && font.italicAngle == -12 && font.stemWidth == 0)
    #expect(font.box == (100, 0, 500, 700))
    // One that doesn't say how tall its letters are has them measured: there is no o or O here.
    let old = try #require(GraphicsFont(data: CoreGraphicsPrivateTests.font(sizes: 1)))
    #expect(old.capHeight == 350 && old.xHeight == 250)
}

@Test func fontGlyphs() throws {
    let font = try #require(GraphicsFont(data: font()))
    #expect(font.glyph(for: "H") == 1 && font.glyph(for: "x") == 2 && font.glyph(for: "y") == 0)
    #expect(font.name(of: 0) == ".notdef" && font.name(of: 1) == "H" && font.name(of: 2) == "box" && font.name(of: 3) == nil)
    #expect(font.glyph(named: "H") == 1 && font.glyph(named: "box") == 2 && font.glyph(named: "x") == 0)
    #expect(font.advance(of: 1) == 700 && font.advance(of: 2) == 650 && font.advance(of: 9) == 0)
    #expect(font.box(of: 1) == (100, 0, 500, 700) && font.box(of: 0) == (0, 0, 0, 0) && font.box(of: 9) == (0, 0, 0, 0))
    #expect(font.path(of: 2).boundingRect == Rect(x: 100, y: 0, width: 500, height: 500) && font.path(of: 0).elements.isEmpty)
    // By a name, or by a character without one; bytes for nothing have no glyph.
    #expect(font.glyph(forMacRoman: 0x48) == 1 && font.glyph(forMacRoman: 0x78) == 2)
    for byte in [0, 9, 0x20, 0x7F, 0xB2, 0xF0, 0xFF] as [UInt8] { #expect(font.glyph(forMacRoman: byte) == 0) }
}

@Test func fontVariations() throws {
    let font = try #require(GraphicsFont(data: font(isVariable: true)))
    let axis = try #require(font.axes.first)
    #expect(font.axes.count == 1 && axis.tag == FontTableDirectory.tag("wght") && axis.name == "Weight")
    #expect(axis.minimum == 1 && axis.defaultValue == 1 && axis.maximum == 3)
    #expect(font.location == [1] && font.postScriptName == "Test-Regular")
    let bold = font.varied(["Weight": 2, "Width": 5])
    #expect(bold.location == [2] && bold.postScriptName == "Test-Regular_ExtraBold" && bold.fullName == "Test Extra Bold")
    let between = bold.varied(["Weight": 1.5])
    #expect(between.postScriptName == "Test-Regular_wght18000" && between.fullName == "Test Weight 1.5")
    #expect(bold.varied([:]).location == [2])
}

@Test func fontsByName() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    try font(isVariable: true).write(to: folder.appendingPathComponent("Test.ttf"))
    try Data("nothing".utf8).write(to: folder.appendingPathComponent("Broken.otf"))
    let index = FontIndex(folders: [folder.path, folder.path + "/none"])
    for name in ["Test-Regular", "test regular", "Test"] { #expect(index.font(named: name)?.location == [1], "\(name)") }
    for name in ["Test-Regular_ExtraBold", "Test Extra Bold"] { #expect(index.font(named: name)?.location == [2], "\(name)") }
    #expect(index.font(named: "Other") == nil && index.font(named: "") == nil)
}

@Test func glyphPainting() throws {
    let font = try #require(GraphicsFont(data: font()))
    /// The alpha of a pixel, counted from the bottom, of a bitmap that two glyphs are shown in.
    func alphas(mode: Int32, _ pixels: [(x: Int, y: Int)], after: (Silica.GraphicsContext) -> Void = { _ in }) throws -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: 40 * 20 * 4)
        return try bytes.withUnsafeMutableBytes { buffer in
            let storage = try #require(BitmapStorage(data: buffer.baseAddress!, width: 40, height: 20, bytesPerRow: 160, bitmapInfo: 1))
            // Of 10 units, they are at 1 to 6 and 21 to 26, and moved up by 5.
            storage.show([1, 2], at: [(0, 0), (20, 0)], font: font, size: 10, matrix: [1, 0, 0, 1, 0, 5], mode: mode)
            storage.draw(after)
            return pixels.map { buffer[((19 - $0.y) * 40 + $0.x) * 4 + 3] }
        }
    }
    #expect(try alphas(mode: 0, [(3, 8), (3, 11), (23, 8), (23, 11), (3, 3), (10, 8)]) == [255, 255, 255, 0, 0, 0])
    #expect(try alphas(mode: 1, [(3, 8), (23, 7)]) == [0, 0])
    #expect(try alphas(mode: 3, [(3, 8), (23, 7)]) == [0, 0])
    // What is drawn after a mode that clips stays inside them.
    func fill(_ context: Silica.GraphicsContext) { context.fill(Rect(x: 0, y: 0, width: 40, height: 20)) }
    #expect(try alphas(mode: 7, [(3, 8), (23, 8), (10, 8), (23, 11)], after: fill) == [255, 255, 0, 0])
    #expect(try alphas(mode: 3, [(3, 8), (10, 8)], after: fill) == [255, 255])

    let modes = (0 ... 8).map { GlyphPainting(mode: Int32($0)) }
    #expect(modes.map(\.fills) == [true, false, true, false, true, false, true, false, false])
    #expect(modes.map(\.strokes) == [false, true, true, false, false, true, true, false, false])
    #expect(modes.map(\.clips) == [false, false, false, false, true, true, true, true, false])
}
