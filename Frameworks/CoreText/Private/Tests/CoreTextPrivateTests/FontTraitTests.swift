import CoreTextPrivate
import Foundation
import Testing
#if canImport(CoreText)
import CoreText
#endif

/// A font file with some bytes of its tables changed.
struct EditedFont {
    var bytes: [UInt8]

    init?(path: String) {
        guard let data = FileManager.default.contents(atPath: path) else { return nil }
        bytes = [UInt8](data)
    }

    private func start(of table: String) -> Int? {
        let count = Int(bytes[4]) << 8 | Int(bytes[5])
        return (0 ..< count).map { 12 + $0 * 16 }.first { bytes[$0 ..< $0 + 4].elementsEqual(table.utf8) }
            .map { record in bytes[record + 8 ..< record + 12].reduce(0) { $0 << 8 | Int($1) } }
    }

    mutating func set(_ value: Int, at offset: Int, of table: String) {
        guard let start = start(of: table) else { return }
        bytes[start + offset] = UInt8(truncatingIfNeeded: value >> 8)
        bytes[start + offset + 1] = UInt8(truncatingIfNeeded: value)
    }

    mutating func remove(_ table: String) {
        let count = Int(bytes[4]) << 8 | Int(bytes[5])
        for record in (0 ..< count).map({ 12 + $0 * 16 }) where bytes[record ..< record + 4].elementsEqual(table.utf8) { bytes[record] = 0x5A }
    }

    func font(size: Double = 1000) throws -> SizedFont { SizedFont(try #require(Typeface.faces(data: Data(bytes)).first), size: size) }
}

private let samplePath = ["/System/Library/Fonts/Supplemental/Verdana.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"].first(where: FileManager.default.fileExists)

@Suite(.enabled(if: samplePath != nil)) struct FontTraitTests {
    private func edited(_ value: Int, at offset: Int, of table: String) throws -> SizedFont {
        var font = try #require(EditedFont(path: samplePath!))
        font.set(value, at: offset, of: table)
        return try font.font()
    }

    /// What Core Text on macOS 27.0.1 gave for a font of each class.
    @Test(arguments: [(0, -0.9), (1, -0.6), (50, -0.75), (100, -0.6), (150, -0.5), (200, -0.4), (250, -0.315), (300, -0.23), (400, 0), (450, 0.1), (500, 0.2),
                      (600, 0.3), (700, 0.4), (750, 0.5), (800, 0.6), (900, 0.8), (1000, 1)])
    func weights(class value: Int, weight: Double) throws {
        let traits = try edited(value, at: 4, of: "OS/2").traits
        #expect(abs(traits.weight - weight) < 0.004)
        #expect((traits.symbolic & FontTraits.bold != 0) == (weight > 0.2))
    }

    @Test(arguments: [(0, 0.0), (1, -0.4), (3, -0.2), (4, -0.1), (5, 0), (6, 0.1), (7, 0.2), (9, 0.4), (10, 0.4)])
    func widths(class value: Int, width: Double) throws {
        let traits = try edited(value, at: 6, of: "OS/2").traits
        #expect(abs(traits.width - width) < 1e-9)
        #expect((traits.symbolic & FontTraits.condensed != 0) == (width <= -0.2))
        #expect((traits.symbolic & FontTraits.expanded != 0) == (width >= 0.2))
    }

    @Test(arguments: [-30, -12, -1, 5]) func slants(angle: Int) throws {
        let font = try edited(angle, at: 4, of: "post")
        #expect(font.slantAngle == Double(angle))
        #expect(abs(font.traits.slant + Double(angle) / 180) < 1e-9)
        #expect(font.traits.symbolic & FontTraits.italic != 0)
    }

    @Test func italicStyleLeans() throws {
        let font = try edited(2, at: 44, of: "head")
        #expect(font.slantAngle == -15)
        #expect(font.traits.symbolic & FontTraits.italic != 0)
        // OS/2's italic bit alone doesn't make a font italic.
        #expect(try edited(0x21, at: 62, of: "OS/2").traits.symbolic & (FontTraits.italic | FontTraits.bold) == 0)
    }

    @Test(arguments: [0, 1, 8, 10, 14]) func familyClassIsInTheHighestBits(value: Int) throws {
        #expect(try edited(value << 8, at: 30, of: "OS/2").traits.symbolic >> 28 == UInt32(value))
    }

    /// Letters are measured where OS/2 doesn't say how tall they are.
    @Test func lettersAreMeasured() throws {
        var font = try #require(EditedFont(path: samplePath!))
        font.remove("OS/2")
        let bare = try font.font()
        func top(_ letter: Unicode.Scalar) throws -> Double { try #require(bare.bounds(bare.typeface.glyph(for: letter))).top }
        // Between a flat letter's top and a round one's, in whole units of the font.
        #expect(abs(bare.capHeight - (try top("H") + top("O")) / 2) <= bare.size / Double(bare.typeface.tables.unitsPerEm))
        #expect(abs(bare.xHeight - (try top("x") + top("o")) / 2) <= bare.size / Double(bare.typeface.tables.unitsPerEm))
        #expect(bare.traits.symbolic == 0)
    }

    @Test func underlineWithoutATable() throws {
        var font = try #require(EditedFont(path: samplePath!))
        font.remove("post")
        let bare = try font.font()
        // As in Core Text on macOS 27.0.1.
        #expect(abs(bare.underlinePosition + bare.descent / 2) < 1e-9)
        #expect(abs(bare.underlineThickness - (bare.descent + bare.leading).rounded(.up) * 0.2361515) < 1e-9)
    }
}
