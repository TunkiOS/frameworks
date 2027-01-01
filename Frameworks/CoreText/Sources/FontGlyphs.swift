import CoreGraphics
internal import CoreTextPrivate
import Foundation

// MARK: Metrics

/// How far a font's lines go above the baseline.
@c(CTFontGetAscent)
public func fontAscent(_ font: OpaquePointer?) -> CGFloat { NativeFont.number(of: font) { $0.ascent } }

/// How far a font's lines go below the baseline.
@c(CTFontGetDescent)
public func fontDescent(_ font: OpaquePointer?) -> CGFloat { NativeFont.number(of: font) { $0.descent } }

/// The gap between a font's lines.
@c(CTFontGetLeading)
public func fontLeading(_ font: OpaquePointer?) -> CGFloat { NativeFont.number(of: font) { $0.leading } }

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
    var sum = 0.0
    withUnsafeTemporaryAllocation(of: Double.self, capacity: count) { found in
        let glyphs = UnsafeBufferPointer(start: glyphs, count: count)
        found.initialize(repeating: 0)
        if isVertical(font, orientation) {
            for index in glyphs.indices { found[index] = font.font.verticalAdvance(glyphs[index]) }
        } else {
            font.font.getAdvances(glyphs, found.baseAddress!)
        }
        for index in glyphs.indices {
            advances?[index] = CGSize(width: found[index], height: 0)
            sum += found[index]
        }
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
    return union(count, boxes) { GlyphBounds(left: 0, bottom: -font.descent, right: font.isVertical ? font.verticalAdvance(glyphs[$0]) : font.advance(glyphs[$0]), top: font.ascent) }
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
        // Only the C functions of Core Graphics are used: its Swift ones are not in this repository's.
        let path = CGMutablePath()
        var matrix = transform
        for element in outline {
            switch element {
            case .move(let to): path.__moveTo(transform: &matrix, x: to.x, y: to.y)
            case .line(let to): path.__addLineTo(transform: &matrix, x: to.x, y: to.y)
            case .quadCurve(let to, let control): path.__addQuadCurve(transform: &matrix, cpx: control.x, cpy: control.y, endingAtX: to.x, y: to.y)
            case .curve(let to, let first, let second): path.__addCurve(transform: &matrix, cp1x: first.x, cp1y: first.y, cp2x: second.x, cp2y: second.y, endingAtX: to.x, y: to.y)
            case .close: path.closeSubpath()
            }
        }
        return path
    }

    // QUIRK: a context's text matrix turns the glyphs of lines, but not the places they are at; nor does it turn what is behind them,
    // the bounds of lines and runs, or how far a line moves the text position. Glyphs drawn by their font, or as a run by itself, are
    // moved by it too. Observed on macOS 27.0.1 with matrices that scale, turn, slant and flip; checkTextMatrix pins it.
    /// Fills glyphs' outlines, or draws them another way, turned by a context's text matrix, which may move their places too.
    func draw(_ glyphs: [(glyph: UInt16, position: CGPoint)], in context: CGContext, _ mode: CGPathDrawingMode = .fill, movesPlaces: Bool = false, isVertical: Bool = false) {
        guard font.hasColors else { return drawOutlines(glyphs, in: context, mode, movesPlaces: movesPlaces) }
        drawOutlines(glyphs.filter { !drawsInColors($0.glyph) }, in: context, mode, movesPlaces: movesPlaces)
        for (glyph, position) in glyphs { drawColors(glyph, at: position, in: context, movesPlaces: movesPlaces, isVertical: isVertical) }
    }

    private func drawOutlines(_ glyphs: [(glyph: UInt16, position: CGPoint)], in context: CGContext, _ mode: CGPathDrawingMode, movesPlaces: Bool) {
        guard !glyphs.isEmpty, !show(glyphs, in: context, mode, movesPlaces: movesPlaces) else { return }
        let matrix = context.textMatrix, paths = glyphs.compactMap { glyph, position in
            var place = matrix
            if movesPlaces {
                place = CGAffineTransform(translationX: position.x, y: position.y).concatenating(matrix)
            } else {
                (place.tx, place.ty) = (matrix.tx + position.x, matrix.ty + position.y)
            }
            return path(glyph, place)
        }
        guard !paths.isEmpty else { return }
        context.beginPath()
        for path in paths { context.addPath(path) }
        context.drawPath(using: mode)
    }

    /// Has Core Graphics draw glyphs, which it does as the context says text is drawn; false for a font it hasn't as it is here.
    private func show(_ glyphs: [(glyph: UInt16, position: CGPoint)], in context: CGContext, _ mode: CGPathDrawingMode, movesPlaces: Bool) -> Bool {
        let matrix = context.textMatrix, whole = font.matrix.transform.concatenating(matrix)
        guard whole.a * whole.d - whole.b * whole.c != 0, let graphicsFont = font.typeface.drawingFont else { return false }
        let inverse = whole.inverted(), places = glyphs.map { _, position in
            let place = movesPlaces ? position.applying(matrix) : CGPoint(x: matrix.tx + position.x, y: matrix.ty + position.y)
            return place.applying(inverse)
        }
        // Only what the text itself asks for is undone after it.
        if mode != .fill {
            context.saveGState()
            context.setTextDrawingMode(mode == .stroke ? .stroke : .fillStroke)
        }
        context.setFont(graphicsFont)
        context.setFontSize(font.size)
        context.textMatrix = whole
        context.__showGlyphs(glyphs.map { $0.glyph }, atPositions: places, count: glyphs.count)
        context.textMatrix = matrix
        if mode != .fill { context.restoreGState() }
        return true
    }
}

extension Typeface {
    /// The face of a graphics font: that of its name, else one with its tables.
    static func of(_ font: CGFont) -> Typeface? {
        if let name = font.postScriptName as String?, let face = FontCatalog.shared.typeface(named: name) { return face }
        let tags = font.tableTags.map { tags in (0 ..< CFArrayGetCount(tags)).map { UInt32(UInt(bitPattern: CFArrayGetValueAtIndex(tags, $0))) } } ?? []
        let tables = tags.compactMap { tag in font.table(for: tag).map { (tag, $0 as Data) } }
        return FontFile.data(tables).flatMap { Typeface.faces(data: $0).first }?.moved(to: (font.variations as? [String: Double]) ?? [:])
    }

    /// The graphics fonts found so far, with none for a face there is no such font of.
    private static let drawingFonts = Guarded<[Typeface: CGFont?]>([:])

    /// The face as a graphics font whose glyphs are as they are here; nil if there is none.
    var drawingFont: CGFont? {
        if let known = Typeface.drawingFonts({ $0[self] }) { return known }
        var font = graphicsFont
        // This repository's Core Graphics has glyphs only as they are at the defaults of a font's axes.
        if let found = font, tables.isVaried, !hasGlyphs(of: found) { font = nil }
        Typeface.drawingFonts { $0[self] = .some(font) }
        return font
    }

    /// Whether the boxes of some letters are the same in a graphics font, but for rounding.
    private func hasGlyphs(of font: CGFont) -> Bool {
        let own = SizedFont(self, size: Double(tables.unitsPerEm)), letters: [Unicode.Scalar] = ["H", "a", "8", "ب", "א", "ก", "क", "日", "あ", "Ա", "ა"]
        let glyphs = letters.map(self.glyph).filter { $0 != 0 && own.bounds($0) != nil }
        var boxes = [CGRect](repeating: .zero, count: glyphs.count)
        guard font.getGlyphBBoxes(glyphs: glyphs, count: glyphs.count, bboxes: &boxes) else { return false }
        return zip(glyphs, boxes).allSatisfy { glyph, box in
            own.bounds(glyph).map { abs($0.left - box.minX) < 2.5 && abs($0.right - box.maxX) < 2.5 && abs($0.top - box.maxY) < 2.5 && abs($0.bottom - box.minY) < 2.5 } ?? true
        }
    }

    /// The face as a graphics font: the machine's of its name, else one with its tables.
    var graphicsFont: CGFont? {
        if !tables.isVaried, let font = CGFont(name as CFString), font.postScriptName as String? == name { return font }
        if tables.isVaried, let font = CGFont(name as CFString), let places = font.variationAxes as? [[CFString: Any]] {
            let values = Dictionary(zip(tables.axes, tables.location).compactMap { axis, value in axis.name.map { ($0, value) } }) { first, _ in first }
            if Set(places.compactMap { $0[CGFont.variationAxisName] as? String }) == Set(values.keys) { return font.copy(withVariations: values as CFDictionary) }
        }
        guard let data = FontFile.data(tables.file.tags(face: tables.face).compactMap { tag in tables.table(tag).map { (tag, $0.bytes) } }),
              let provider = CGDataProvider(data: data as CFData), let font = CGFont(provider) else { return nil }
        guard tables.isVaried else { return font }
        let places = zip(tables.axes, tables.location).compactMap { axis, value in axis.name.map { ($0, value) } }
        return font.copy(withVariations: Dictionary(places) { first, _ in first } as CFDictionary)
    }

    /// The face at another place on its axes, by the names people see.
    private func moved(to places: [String: Double]) -> Typeface? {
        guard !tables.axes.isEmpty, !places.isEmpty else { return self }
        var location = self.location
        for axis in tables.axes { if let value = axis.name.flatMap({ places[$0] }) { location.variations[axis.tag] = value } }
        return Typeface.open(location)
    }
}

extension CGContext {
    /// Where the next text goes.
    var textPlace: CGPoint {
        let matrix = textMatrix
        return CGPoint(x: matrix.tx, y: matrix.ty)
    }

    /// Moves where the next text goes.
    func moveText(to place: CGPoint) { __setTextPosition(x: place.x, y: place.y) }
}

/// The context a reference is to.
func graphicsContext(_ reference: OpaquePointer?) -> CGContext? {
    reference.map { Unmanaged<CGContext>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

/// A glyph's outline as a path, moved by a matrix; none for one that draws nothing, or a picture.
@c(CTFontCreatePathForGlyph)
public func fontPath(_ font: OpaquePointer?, _ glyph: UInt16, _ matrix: UnsafePointer<CGAffineTransform>?) -> OpaquePointer? {
    guard let font = NativeFont.of(font) else { return nil }
    if matrix == nil, let path = NativeFont.pathsLock({ _ in font.paths[glyph] }) { return retained(path) }
    guard font.font.picture(glyph, pixelsPerEm: 0) == nil else { return nil }
    guard matrix == nil else { return retained(font.path(glyph, matrix!.pointee)) }
    // It is kept as one that can't be changed, as others get it too.
    guard let path = font.path(glyph)?.copy() else { return nil }
    NativeFont.pathsLock { _ in
        if font.paths.count >= 256 { font.paths = [:] }
        font.paths[glyph] = path
    }
    return retained(path)
}

/// Draws glyphs at places in a context's text space.
@c(CTFontDrawGlyphs)
public func drawGlyphs(_ font: OpaquePointer?, _ glyphs: UnsafePointer<UInt16>?, _ positions: UnsafePointer<CGPoint>?, _ count: Int, _ context: OpaquePointer?) {
    guard let font = NativeFont.of(font), let context = graphicsContext(context), let glyphs, let positions, count > 0 else { return }
    font.draw((0 ..< count).map { (glyphs[$0], positions[$0]) }, in: context, movesPlaces: true)
}

/// The graphics font of a font; what it can't keep would be in the attributes, and there is nothing of that.
@c(CTFontCopyGraphicsFont)
public func graphicsFont(_ font: OpaquePointer?, _ attributes: UnsafeMutablePointer<OpaquePointer?>?) -> OpaquePointer? {
    attributes?.pointee = nil
    return retained(NativeFont.of(font)?.font.typeface.graphicsFont)
}

/// Makes a font of a graphics font.
@c(CTFontCreateWithGraphicsFont)
public func createFont(graphicsFont: OpaquePointer?, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attributes: OpaquePointer?) -> OpaquePointer? {
    guard let graphicsFont: CGFont = object(graphicsFont), let face = Typeface.of(graphicsFont) else { return nil }
    let descriptor = NativeFontDescriptor.of(attributes), font = SizedFont(face, size: size > 0 ? size : descriptor?.size ?? 0, matrix: FontMatrix(matrix) ?? descriptor?.matrix ?? .identity).settingForSize()
    return retained(descriptor.map { NativeFont(font, applying: $0) } ?? NativeFont(font))
}

// MARK: Images in text

/// The room an image takes in a font's text.
@c(CTFontGetTypographicBoundsForAdaptiveImageProvider)
public func fontBounds(_ font: OpaquePointer?, imageProvider: OpaquePointer?) -> CGRect {
    guard let size = NativeFont.of(font)?.font.size else { return .zero }
    let (side, padding) = adaptiveImageSize(inTextOf: size)
    return CGRect(x: 0, y: -0.3125 * side, width: side + 2 * padding, height: 1.3125 * side)
}

/// Draws the image a provider has for a font's size, where and as large as it says.
@c(CTFontDrawImageFromAdaptiveImageProviderAtPoint)
public func drawImage(_ font: OpaquePointer?, _ provider: OpaquePointer?, _ point: CGPoint, _ context: OpaquePointer?) {
    guard let size = NativeFont.of(font)?.font.size, let context = graphicsContext(context), let provider: AnyObject = object(provider),
          let images = provider as? any CTAdaptiveImageProviding else { return }
    let (side, padding) = adaptiveImageSize(inTextOf: size), scale = abs(context.ctm.a)
    var offset = CGPoint.zero, drawn = CGSize(width: side, height: side)
    guard let image = images.image(forProposedSize: drawn, scaleFactor: scale > 0 ? scale : 1, imageOffset: &offset, imageSize: &drawn) else { return }
    context.__draw(in: CGRect(x: point.x + padding + offset.x, y: point.y - side / 8 - padding + offset.y, width: drawn.width, height: drawn.height), image: image)
}
