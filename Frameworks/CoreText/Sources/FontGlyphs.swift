import CoreGraphics
import CoreTextPrivate
import Foundation

// MARK: Metrics

/// How far a font's lines go above the baseline.
@c(CTFontGetAscent)
public func fontAscent(_ font: OpaquePointer?) -> CGFloat { NativeFont.of(font)?.font.ascent ?? 0 }

/// How far a font's lines go below the baseline.
@c(CTFontGetDescent)
public func fontDescent(_ font: OpaquePointer?) -> CGFloat { NativeFont.of(font)?.font.descent ?? 0 }

/// The gap between a font's lines.
@c(CTFontGetLeading)
public func fontLeading(_ font: OpaquePointer?) -> CGFloat { NativeFont.of(font)?.font.leading ?? 0 }

/// How many of the units glyphs are drawn in make a font's size.
@c(CTFontGetUnitsPerEm)
public func fontUnitsPerEm(_ font: OpaquePointer?) -> UInt32 {
    // QUIRK: no font has 1000 of them. Observed by passing NULL on macOS 27.0.1; checkNoFont pins it.
    NativeFont.of(font).map { UInt32($0.font.typeface.tables.unitsPerEm) } ?? 1000
}

/// How many glyphs a font has.
@c(CTFontGetGlyphCount)
public func fontGlyphCount(_ font: OpaquePointer?) -> Int { NativeFont.of(font)?.font.typeface.tables.glyphCount ?? 0 }

/// The box around all of a font's glyphs.
@c(CTFontGetBoundingBox)
public func fontBoundingBox(_ font: OpaquePointer?) -> CGRect { CGRect(NativeFont.of(font)?.font.boundingBox) }

/// Where the middle of a line under a font's text goes.
@c(CTFontGetUnderlinePosition)
public func fontUnderlinePosition(_ font: OpaquePointer?) -> CGFloat { NativeFont.of(font)?.font.underlinePosition ?? 0 }

/// How thick a line under a font's text is.
@c(CTFontGetUnderlineThickness)
public func fontUnderlineThickness(_ font: OpaquePointer?) -> CGFloat { NativeFont.of(font)?.font.underlineThickness ?? 0 }

/// The angle a font's letters lean at, in degrees, negative for those that lean forward.
@c(CTFontGetSlantAngle)
public func fontSlantAngle(_ font: OpaquePointer?) -> CGFloat { NativeFont.of(font)?.font.slantAngle ?? 0 }

/// How tall a font's capital letters are.
@c(CTFontGetCapHeight)
public func fontCapHeight(_ font: OpaquePointer?) -> CGFloat { NativeFont.of(font)?.font.capHeight ?? 0 }

/// How tall a font's x is.
@c(CTFontGetXHeight)
public func fontXHeight(_ font: OpaquePointer?) -> CGFloat { NativeFont.of(font)?.font.xHeight ?? 0 }

// MARK: Glyphs

/// Finds the glyphs of characters, a pair of surrogates' at the first of them; whether the font has them all.
@c(CTFontGetGlyphsForCharacters)
public func fontGlyphs(_ font: OpaquePointer?, _ characters: UnsafePointer<UInt16>?, _ glyphs: UnsafeMutablePointer<UInt16>?, _ count: Int) -> Bool {
    guard let font = NativeFont.of(font), let characters, let glyphs, count >= 0 else { return false }
    let found = font.font.glyphs(for: UnsafeBufferPointer(start: characters, count: count))
    for (index, glyph) in found.glyphs.enumerated() { glyphs[index] = glyph }
    return found.areAllThere
}

/// The glyph a font has a name for; 0 where there is none.
@c(CTFontGetGlyphWithName)
public func fontGlyph(_ font: OpaquePointer?, named name: OpaquePointer?) -> UInt16 {
    guard let name = string(name) else { return 0 }
    return NativeFont.of(font)?.font.typeface.glyph(named: name) ?? 0
}

/// A glyph's name in a font.
@c(CTFontCopyNameForGlyph)
public func fontGlyphName(_ font: OpaquePointer?, _ glyph: UInt16) -> OpaquePointer? { retained(NativeFont.of(font)?.font.typeface.name(of: glyph)) }

/// Whether glyphs asked for in an orientation are set from top to bottom; the font's own is asked for by 0.
private func isVertical(_ font: NativeFont, _ orientation: UInt32) -> Bool {
    orientation == CTFontOrientation.default.rawValue ? font.font.isVertical : orientation == CTFontOrientation.vertical.rawValue
}

/// How far glyphs move the pen, one by one and all together.
@c(CTFontGetAdvancesForGlyphs)
public func fontAdvances(_ font: OpaquePointer?, _ orientation: UInt32, _ glyphs: UnsafePointer<UInt16>?, _ advances: UnsafeMutablePointer<CGSize>?, _ count: Int) -> Double {
    guard let font = NativeFont.of(font), let glyphs, count > 0 else { return 0 }
    let vertical = isVertical(font, orientation)
    var sum = 0.0
    for index in 0 ..< count {
        let advance = vertical ? font.font.verticalAdvance(glyphs[index]) : font.font.advance(glyphs[index])
        advances?[index] = CGSize(width: advance, height: 0)
        sum += advance
    }
    return sum
}

/// The box around some boxes, each stored where there is a place for it.
private func union(_ count: Int, _ boxes: UnsafeMutablePointer<CGRect>?, _ box: (Int) -> GlyphBounds?) -> CGRect {
    var all: GlyphBounds?
    for index in 0 ..< count {
        let own = box(index)
        boxes?[index] = CGRect(own)
        if let own { all = all?.union(own) ?? own }
    }
    return CGRect(all)
}

/// The boxes around what glyphs draw, each from its own origin, and the box around those.
@c(CTFontGetBoundingRectsForGlyphs)
public func fontBounds(_ font: OpaquePointer?, _ orientation: UInt32, _ glyphs: UnsafePointer<UInt16>?, _ boxes: UnsafeMutablePointer<CGRect>?, _ count: Int) -> CGRect {
    guard let font = NativeFont.of(font), let glyphs, count > 0 else { return .zero }
    let vertical = isVertical(font, orientation)
    return union(count, boxes) { vertical ? font.font.verticalBounds(glyphs[$0]) : font.font.bounds(glyphs[$0]) }
}

/// The boxes glyphs seem to fill: as wide as they move the pen, and as tall as a line.
@c(CTFontGetOpticalBoundsForGlyphs)
public func fontOpticalBounds(_ font: OpaquePointer?, _ glyphs: UnsafePointer<UInt16>?, _ boxes: UnsafeMutablePointer<CGRect>?, _ count: Int, _ options: UInt) -> CGRect {
    guard let font = NativeFont.of(font)?.font, let glyphs, count > 0 else { return .zero }
    return union(count, boxes) { GlyphBounds(left: 0, bottom: -font.descent, right: font.advance(glyphs[$0]), top: font.ascent) }
}

/// How far glyphs' origins for text across are from those for text down.
@c(CTFontGetVerticalTranslationsForGlyphs)
public func fontVerticalTranslations(_ font: OpaquePointer?, _ glyphs: UnsafePointer<UInt16>?, _ translations: UnsafeMutablePointer<CGSize>?, _ count: Int) {
    guard let font = NativeFont.of(font)?.font, let glyphs, let translations, count > 0 else { return }
    for index in 0 ..< count {
        let translation = font.verticalTranslation(glyphs[index])
        translations[index] = CGSize(width: translation.x, height: translation.y)
    }
}

/// Where carets go inside a ligature, as many as there is room for; how many the font has.
@c(CTFontGetLigatureCaretPositions)
public func fontLigatureCarets(_ font: OpaquePointer?, _ glyph: UInt16, _ positions: UnsafeMutablePointer<CGFloat>?, _ room: Int) -> Int {
    guard let carets = NativeFont.of(font)?.font.ligatureCarets(glyph) else { return 0 }
    if let positions { for (index, caret) in carets.prefix(max(room, 0)).enumerated() { positions[index] = caret } }
    return carets.count
}

// MARK: Drawing

extension NativeFont {
    /// A glyph's outline as a path; nil for one that draws nothing.
    func path(_ glyph: UInt16, _ transform: CGAffineTransform = .identity) -> CGPath? {
        guard let outline = font.outline(glyph) else { return nil }
        let path = CGMutablePath()
        for element in outline {
            switch element {
            case .move(let to): path.move(to: CGPoint(x: to.x, y: to.y), transform: transform)
            case .line(let to): path.addLine(to: CGPoint(x: to.x, y: to.y), transform: transform)
            case .quadCurve(let to, let control): path.addQuadCurve(to: CGPoint(x: to.x, y: to.y), control: CGPoint(x: control.x, y: control.y), transform: transform)
            case .curve(let to, let first, let second):
                path.addCurve(to: CGPoint(x: to.x, y: to.y), control1: CGPoint(x: first.x, y: first.y), control2: CGPoint(x: second.x, y: second.y), transform: transform)
            case .close: path.closeSubpath()
            }
        }
        return path
    }

    /// Fills glyphs' outlines, or draws them another way, at places that a context's text matrix moves with them.
    func draw(_ glyphs: [(glyph: UInt16, position: CGPoint)], in context: CGContext, _ mode: CGPathDrawingMode = .fill) {
        let matrix = OptionalGraphics.textMatrix(context), paths = glyphs.compactMap { glyph, position in
            path(glyph, CGAffineTransform(translationX: position.x, y: position.y).concatenating(matrix))
        }
        guard !paths.isEmpty else { return }
        context.beginPath()
        for path in paths { context.addPath(path) }
        context.drawPath(using: mode)
    }
}

/// What the system's Core Graphics has and this repository's doesn't, so that a program can be run with either.
enum OptionalGraphics {
    private static func symbol<Function>(_ name: String, as type: Function.Type) -> Function? {
        dlsym(UnsafeMutableRawPointer(bitPattern: -2), name).map { unsafeBitCast($0, to: type) }
    }

    private typealias GetMatrix = @convention(c) (CGContext) -> CGAffineTransform
    private typealias SetPosition = @convention(c) (CGContext, CGFloat, CGFloat) -> Void
    private typealias CopyName = @convention(c) (CFTypeRef) -> Unmanaged<CFString>?
    private typealias CreateNamed = @convention(c) (CFString) -> Unmanaged<CFTypeRef>?
    private typealias CopyTags = @convention(c) (CFTypeRef) -> Unmanaged<CFArray>?
    private typealias CopyTable = @convention(c) (CFTypeRef, UInt32) -> Unmanaged<CFData>?

    private static let getMatrix = symbol("CGContextGetTextMatrix", as: GetMatrix.self)
    private static let setPosition = symbol("CGContextSetTextPosition", as: SetPosition.self)
    private static let copyName = symbol("CGFontCopyPostScriptName", as: CopyName.self)
    private static let createNamed = symbol("CGFontCreateWithFontName", as: CreateNamed.self)
    private static let copyTags = symbol("CGFontCopyTableTags", as: CopyTags.self)
    private static let copyTable = symbol("CGFontCopyTableForTag", as: CopyTable.self)

    /// A context's text matrix, which has where the pen is.
    static func textMatrix(_ context: CGContext) -> CGAffineTransform { getMatrix?(context) ?? .identity }

    /// Moves a context's pen.
    static func setTextPosition(_ context: CGContext, _ position: CGPoint) { setPosition?(context, position.x, position.y) }

    /// The graphics font of a name.
    static func font(named name: String) -> CFTypeRef? { createNamed?(name as CFString)?.takeRetainedValue() }

    /// The face of a graphics font: that of its name, else one with its tables.
    static func typeface(_ font: CFTypeRef) -> Typeface? {
        if let name = copyName?(font)?.takeRetainedValue() as String?, let face = FontCatalog.shared.typeface(named: name) { return face }
        guard let data = data(font) else { return nil }
        return Typeface.faces(data: data).first
    }

    /// A font file of a graphics font's tables.
    private static func data(_ font: CFTypeRef) -> Data? {
        guard let copyTable, let list = copyTags?(font)?.takeRetainedValue() else { return nil }
        let tables = (0 ..< CFArrayGetCount(list)).map { UInt32(UInt(bitPattern: CFArrayGetValueAtIndex(list, $0))) }.sorted().compactMap { tag in
            copyTable(font, tag).map { (tag, $0.takeRetainedValue() as Data) }
        }
        guard !tables.isEmpty else { return nil }
        func bytes(_ value: UInt32) -> [UInt8] { withUnsafeBytes(of: value.bigEndian, Array.init) }
        func isCompact(_ tag: UInt32) -> Bool { tag == FontFile.tag("CFF ") || tag == FontFile.tag("CFF2") }
        var file = Data(bytes(tables.contains { isCompact($0.0) } ? FontFile.tag("OTTO") : 0x10000) + [UInt8(tables.count >> 8), UInt8(tables.count & 0xFF)] + [0, 0, 0, 0, 0, 0])
        var offset = 12 + tables.count * 16
        for (tag, table) in tables {
            file.append(contentsOf: bytes(tag) + bytes(0) + bytes(UInt32(offset)) + bytes(UInt32(table.count)))
            offset += (table.count + 3) & ~3
        }
        for (_, table) in tables {
            file.append(table)
            file.append(contentsOf: [UInt8](repeating: 0, count: -table.count & 3))
        }
        return file
    }
}

/// The context a reference is to.
func graphicsContext(_ reference: OpaquePointer?) -> CGContext? {
    reference.map { Unmanaged<CGContext>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

/// A glyph's outline as a path, moved by a matrix; none for one that draws nothing.
@c(CTFontCreatePathForGlyph)
public func fontPath(_ font: OpaquePointer?, _ glyph: UInt16, _ matrix: UnsafePointer<CGAffineTransform>?) -> OpaquePointer? {
    retained(NativeFont.of(font)?.path(glyph, matrix?.pointee ?? .identity))
}

/// Draws glyphs at places in a context's text space.
@c(CTFontDrawGlyphs)
public func drawGlyphs(_ font: OpaquePointer?, _ glyphs: UnsafePointer<UInt16>?, _ positions: UnsafePointer<CGPoint>?, _ count: Int, _ context: OpaquePointer?) {
    guard let font = NativeFont.of(font), let context = graphicsContext(context), let glyphs, let positions, count > 0 else { return }
    font.draw((0 ..< count).map { (glyphs[$0], positions[$0]) }, in: context)
}

/// The graphics font of a font, where Core Graphics has those; what it can't keep would be in the attributes,
/// and there is nothing of that.
@c(CTFontCopyGraphicsFont)
public func graphicsFont(_ font: OpaquePointer?, _ attributes: UnsafeMutablePointer<OpaquePointer?>?) -> OpaquePointer? {
    attributes?.pointee = nil
    return retained(NativeFont.of(font).flatMap { OptionalGraphics.font(named: $0.font.name) })
}

/// Makes a font of a graphics font.
@c(CTFontCreateWithGraphicsFont)
public func createFont(graphicsFont: OpaquePointer?, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attributes: OpaquePointer?) -> OpaquePointer? {
    guard let graphicsFont: AnyObject = object(graphicsFont), let face = OptionalGraphics.typeface(graphicsFont) else { return nil }
    let descriptor = NativeFontDescriptor.of(attributes), font = SizedFont(face, size: size > 0 ? size : descriptor?.size ?? 0, matrix: FontMatrix(matrix) ?? descriptor?.matrix ?? .identity)
    return retained(descriptor.map { NativeFont(font, applying: $0) } ?? NativeFont(font))
}

// MARK: Images in text

/// How large an image is in text of a size, and the room at each side of it.
private func imageSize(_ size: Double) -> (side: Double, padding: Double) {
    // QUIRK: both depend on the font's size alone, and are larger for small text. Observed on macOS 27.0.1 with
    // every size from 1 to 30, 40 and 100, and with three fonts; checkAdaptiveImages pins it.
    let side = size <= 16 ? size * 1.25 : size < 24 ? 12 + size / 2 : size
    let room = side < 20 ? min(max((side - 5) / 10, 0), 1.25) : max(1.25 - (side - 20) * 0.15, 0)
    return (side, ((side + room).rounded() - side) / 2)
}

/// The room an image takes in a font's text.
@c(CTFontGetTypographicBoundsForAdaptiveImageProvider)
public func fontBounds(_ font: OpaquePointer?, imageProvider: OpaquePointer?) -> CGRect {
    guard let size = NativeFont.of(font)?.font.size else { return .zero }
    let (side, padding) = imageSize(size)
    return CGRect(x: 0, y: -0.3125 * side, width: side + 2 * padding, height: 1.3125 * side)
}

/// Draws the image a provider has for a font's size, where and as large as it says.
@c(CTFontDrawImageFromAdaptiveImageProviderAtPoint)
public func drawImage(_ font: OpaquePointer?, _ provider: OpaquePointer?, _ point: CGPoint, _ context: OpaquePointer?) {
    guard let size = NativeFont.of(font)?.font.size, let context = graphicsContext(context), let provider: AnyObject = object(provider),
          let images = provider as? any CTAdaptiveImageProviding else { return }
    let (side, padding) = imageSize(size), scale = abs(context.ctm.a)
    var offset = CGPoint.zero, drawn = CGSize(width: side, height: side)
    guard let image = images.image(forProposedSize: drawn, scaleFactor: scale > 0 ? scale : 1, imageOffset: &offset, imageSize: &drawn) else { return }
    context.draw(image, in: CGRect(x: point.x + padding + offset.x, y: point.y - side / 8 - padding + offset.y, width: drawn.width, height: drawn.height))
}
