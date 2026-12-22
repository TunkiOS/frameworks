import CoreTextPrivate
import Foundation
import Testing
#if canImport(CoreText)
import CoreText
#endif

@Suite struct FontFileTests {
    @Test func refusesWhatIsNotAFont() {
        #expect(FontFile(bytes: Data()) == nil)
        #expect(FontFile(bytes: Data("not a font at all".utf8)) == nil)
        // A directory with a table past the file's end.
        #expect(FontFile(bytes: Data([0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0] + Array("head".utf8) + [0, 0, 0, 0, 0, 0, 0, 28, 0, 0, 1, 0])) == nil)
    }

    @Test func tagsAreFourCharacters() {
        #expect(FontFile.tag("head") == 0x6865_6164)
        #expect(FontFile.name(0x4F53_2F32) == "OS/2")
    }
}

#if canImport(CoreText)
/// The system's Core Text and these tables, asked about the same font files.
@Suite struct SystemFontTests {
    static let files = ["/System/Library/Fonts/Helvetica.ttc", "/System/Library/Fonts/Menlo.ttc", "/System/Library/Fonts/Times.ttc",
                        "/System/Library/Fonts/Supplemental/Arial.ttf", "/System/Library/Fonts/Supplemental/Georgia Bold Italic.ttf",
                        "/System/Library/Fonts/Supplemental/Verdana.ttf"]
        .filter(FileManager.default.fileExists)

    @Test(arguments: files) func agreesWithCoreText(path: String) throws {
        let descriptors = CTFontManagerCreateFontDescriptorsFromURL(URL(fileURLWithPath: path) as CFURL) as? [CTFontDescriptor] ?? []
        let file = try #require(FontFile(path: path))
        #expect(file.faceCount == descriptors.count)
        let faces = Typeface.faces(.file(path)).map(\.tables)
        for descriptor in descriptors {
            let size = 1000.0, font = CTFontCreateWithFontDescriptor(descriptor, size, nil)
            let name = CTFontCopyPostScriptName(font) as String
            let tables = try #require(faces.first { $0.postScriptName == name }, "\(name)")
            let scale = size / Double(tables.unitsPerEm)
            #expect(tables.unitsPerEm == Int(CTFontGetUnitsPerEm(font)), "\(name)")
            #expect(tables.glyphCount == CTFontGetGlyphCount(font), "\(name)")
            #expect(tables.family == CTFontCopyFamilyName(font) as String, "\(name)")
            #expect(tables.fullName == CTFontCopyFullName(font) as String, "\(name)")
            #expect(abs(tables.metrics.capHeight * scale - CTFontGetCapHeight(font)) < 1, "\(name)")
            #expect(abs(tables.metrics.xHeight * scale - CTFontGetXHeight(font)) < 1, "\(name)")
            #expect(Set(file.tags(face: tables.face)) == Set(availableTables(font)), "\(name)")
            let symbolic = CTFontGetSymbolicTraits(font).rawValue
            for bit in [FontTraits.italic, FontTraits.bold, FontTraits.monoSpace] {
                #expect(tables.traits.symbolic & bit == symbolic & bit, "\(name) \(bit)")
            }
        }
    }

    private func availableTables(_ font: CTFont) -> [UInt32] {
        guard let tags = CTFontCopyAvailableTables(font, []) else { return [] }
        return (0 ..< CFArrayGetCount(tags)).map { UInt32(UInt(bitPattern: CFArrayGetValueAtIndex(tags, $0))) }
    }
}
#endif
