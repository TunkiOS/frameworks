import CoreGraphics
import CoreText
import Foundation

private func vertical(_ text: String, _ name: String = "HiraginoSans-W3", _ more: [CFString: Any] = [:], size: CGFloat = 20) -> CTLine {
    line(text, [kCTFontAttributeName: font(name, size), kCTVerticalFormsAttributeName: true].merging(more) { $1 })
}

private func bounds(_ line: CTLine) -> [CGFloat] {
    var ascent = CGFloat(0), descent = CGFloat(0), leading = CGFloat(0)
    let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
    return [width, ascent, descent, leading]
}

private func positions(_ run: CTRun) -> [CGPoint] {
    var positions = [CGPoint](repeating: .zero, count: CTRunGetGlyphCount(run))
    CTRunGetPositions(run, CFRange(), &positions)
    return positions
}

private func isBox(_ bitmap: Bitmap, _ x: ClosedRange<Int>, _ y: ClosedRange<Int>, within: Int = 2) -> Bool {
    guard let box = bitmap.box() else { return false }
    return abs(box.x.lowerBound - x.lowerBound) <= within && abs(box.x.upperBound - x.upperBound) <= within
        && abs(box.y.lowerBound - y.lowerBound) <= within && abs(box.y.upperBound - y.upperBound) <= within
}

/// Text whose glyphs are to be one below the other once its line is turned.
func checkVerticalForms() {
    let two = vertical("漢字"), run = runs(two)[0]
    // It is centered on the baseline, and each glyph goes down by its height.
    check(isNear(bounds(two), [40, 10, 10, 10]), "\(bounds(two))")
    check(CTRunGetStatus(run).rawValue == 4)
    let matrix = CTRunGetTextMatrix(run)
    check(isNear([matrix.a, matrix.b, matrix.c, matrix.d], [0, 1, -1, 0]), "\(matrix)")
    let places = positions(run)
    check(isNear(places.map(\.x), [-10, -10]) && isNear(places.map(\.y), [-17.6, -37.6]), "\(places)")
    let glyphs = CTLineGetBoundsWithOptions(two, .useGlyphPathBounds)
    check(isNear(glyphs, CGRect(x: 0.9, y: -9.14, width: 37.88, height: 18.04), within: 0.05), "\(glyphs)")
    check(isNear(bounds(vertical("Ab漢"))[0], 47.92) && isNear(bounds(vertical("ab 12"))[0], 57.36))

    // What is added after a character is added below it, and a baseline goes to the side.
    let kerned = vertical("漢A", "HiraginoSans-W3", [kCTKernAttributeName: 3])
    check(isNear(bounds(kerned)[0], 41) && isNear((0 ..< 2).map { CTLineGetOffsetForStringIndex(kerned, $0, nil) }, [0, 21.5]), "\(bounds(kerned))")
    check(isNear(Array(bounds(vertical("漢A", "HiraginoSans-W3", [kCTBaselineOffsetAttributeName: 4]))[1 ... 2]), [14, 6]))

    // It is drawn along the line, which a program turns, and doesn't move the text position.
    let bitmap = Bitmap()
    bitmap.context.textPosition = CGPoint(x: 10, y: 30)
    CTLineDraw(two, bitmap.context)
    check(isBox(bitmap, 10 ... 48, 20 ... 39), "\(String(describing: bitmap.box()))")
    check(bitmap.context.textPosition == CGPoint(x: 10, y: 30), "\(bitmap.context.textPosition)")
}

/// Kerning and room that fonts have for vertical text, by the settings of the font.
func checkVerticalFeatures() {
    func width(_ text: String, _ tag: String? = nil, _ value: Int = 1, isVertical: Bool = true, _ more: [CFString: Any] = [:]) -> CGFloat {
        let settings = tag.map { [[kCTFontOpenTypeFeatureTag: $0, kCTFontOpenTypeFeatureValue: value] as [CFString: Any]] } ?? []
        let descriptor = CTFontDescriptorCreateWithAttributes([kCTFontFeatureSettingsAttribute: settings] as CFDictionary)
        let set = CTFontCreateCopyWithAttributes(font("HiraginoSans-W3", 100), 100, nil, descriptor)
        let attributes = more.merging([kCTFontAttributeName: set, kCTVerticalFormsAttributeName: isVertical]) { $1 }
        return bounds(CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, text as CFString, attributes as CFDictionary)))[0]
    }
    check(isNear([width("AVAV"), width("AVAV", nil, 1, [kCTKernAttributeName: 0]), width("AVAV", "vhal"), width("AVAV", "kern", 0)], [271.4, 293.4, 293.4, 271.4]))
    let kana = "\u{3057}\u{3066}\u{300C}\u{3042}\u{300D}"
    check(isNear([width(kana), width(kana, "vpal"), width(kana, "vhal"), width(kana, "palt"), width(kana, "vert", 0)], [500, 379.4, 400, 500, 500]))
    check(isNear([width(kana, "vpal", isVertical: false), width(kana, "halt", isVertical: false)], [494, 400]))
}

/// Fonts made for vertical text, which the runs of such text have, and text in them that isn't vertical.
func checkVerticalFonts() {
    let plain = font("HiraMinProN-W3", 20), orientation = [kCTFontOrientationAttribute: CTFontOrientation.vertical.rawValue] as CFDictionary
    let made = CTFontCreateCopyWithAttributes(plain, 20, nil, CTFontDescriptorCreateWithAttributes(orientation))
    func heights(_ font: CTFont) -> [CGFloat] { [CTFontGetAscent(font), CTFontGetDescent(font), CTFontGetLeading(font)] }
    check(isNear(heights(plain), [17.6, 2.4, 10]) && isNear(heights(made), [10, 10, 10]), "\(heights(made))")
    check(CTFontGetSymbolicTraits(made).contains(.traitVertical) && !CTFontGetSymbolicTraits(plain).contains(.traitVertical))
    check(isNear([CTFontGetXHeight(made), CTFontGetCapHeight(made)], [CTFontGetXHeight(plain), CTFontGetCapHeight(plain)]))
    var glyph: CGGlyph = 0, character: UniChar = 0x78
    check(CTFontGetGlyphsForCharacters(made, &character, &glyph, 1))
    check(isNear(CTFontGetOpticalBoundsForGlyphs(made, &glyph, nil, 1, 0), CGRect(x: 0, y: -10, width: 20, height: 20)))

    // The font of vertical text is one of these, and so is what stands in for it.
    func fonts(_ line: CTLine) -> [CTFont] { runs(line).map { (CTRunGetAttributes($0) as NSDictionary)[kCTFontAttributeName] as! CTFont } }
    let down = fonts(line("\u{4E00}x", [kCTFontAttributeName: font("Helvetica", 20), kCTVerticalFormsAttributeName: true]))
    check(down.count == 2 && down.allSatisfy { CTFontGetSymbolicTraits($0).contains(.traitVertical) })
    check(fonts(line("x", [kCTFontAttributeName: plain])).allSatisfy { !CTFontGetSymbolicTraits($0).contains(.traitVertical) })
    check(CTFontGetSymbolicTraits(CTFontCreateForString(made, "\u{E01}" as CFString, CFRange(location: 0, length: 1))).contains(.traitVertical))

    // Without the attribute, glyphs are as far apart as they are high, and aren't turned.
    let across = line("\u{4E00}x\u{3042}", [kCTFontAttributeName: made])
    check(isNear(bounds(across), [60, 10, 10, 10]) && isNear(positions(runs(across)[0]).map(\.x), [0, 20, 40]), "\(bounds(across))")
    check(CTRunGetStatus(runs(across)[0]).rawValue == 0)
}

/// Vertical text under text matrices, by the line and by the run, and the lines beside it.
func checkVerticalDrawing() {
    let text = vertical("漢AB")
    func checkBox(_ matrix: CGAffineTransform, _ place: CGPoint, isRun: Bool, _ x: ClosedRange<Int>, _ y: ClosedRange<Int>, line: UInt = #line) {
        let bitmap = Bitmap()
        bitmap.context.textMatrix = matrix
        bitmap.context.textPosition = place
        if isRun { CTRunDraw(runs(text)[0], bitmap.context, CFRange()) } else { CTLineDraw(text, bitmap.context) }
        check(isBox(bitmap, x, y), "\(String(describing: bitmap.box()))", line: line)
    }
    let turned = CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 0, ty: 0), flipped = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: 0)
    checkBox(.identity, CGPoint(x: 10, y: 30), isRun: false, 10 ... 57, 20 ... 39)
    checkBox(turned, CGPoint(x: 30, y: 5), isRun: false, 21 ... 39, 5 ... 52)
    checkBox(flipped, CGPoint(x: 60, y: 30), isRun: false, 11 ... 58, 20 ... 39)
    // A run by itself is upright.
    checkBox(.identity, CGPoint(x: 30, y: 55), isRun: true, 20 ... 38, 6 ... 53)
    checkBox(turned, CGPoint(x: 10, y: 30), isRun: true, 10 ... 57, 20 ... 39)
    checkBox(flipped, CGPoint(x: 30, y: 5), isRun: true, 20 ... 38, 5 ... 52)

    // Lines are at the text's edge and through its middle; a thick one is no thicker, and two are at both sides of where one is.
    let clear = CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 0), red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
    func rows(_ attributes: [CFString: Any]) -> ClosedRange<Int>? {
        let bitmap = Bitmap(), colors: [CFString: Any] = [kCTForegroundColorAttributeName: clear, kCTUnderlineColorAttributeName: red, "NSStrikethroughColor" as CFString: red]
        bitmap.context.textPosition = CGPoint(x: 4, y: 30)
        CTLineDraw(vertical("II", "HiraginoSans-W3", colors.merging(attributes) { $1 }, size: 40), bitmap.context)
        return bitmap.box()?.y
    }
    for (style, expected) in [(1, 9 ... 10), (2, 9 ... 10), (9, 7 ... 12)] {
        check(rows([kCTUnderlineStyleAttributeName: style]) == expected, "\(style): \(String(describing: rows([kCTUnderlineStyleAttributeName: style])))")
    }
    check(rows(["NSStrikethrough" as CFString: 1]) == 29 ... 30, "\(String(describing: rows(["NSStrikethrough" as CFString: 1])))")
}

/// The font that stands in for the system's is made for the text's size in vertical text, so its kana go as far down as the
/// ideographs beside them, and is the same at every size in text that goes across. Observed on macOS 27.0.1.
func checkVerticalStandIns() {
    let opticalSize: UInt32 = 0x6F70_737A
    func kana(_ size: CGFloat, isVertical: Bool) -> (units: CGFloat, place: CGPoint, isSized: Bool)? {
        let run = runs(line("\u{3042}", [kCTFontAttributeName: CTFontCreateUIFontForLanguage(.system, size, nil)!, kCTVerticalFormsAttributeName: isVertical]))[0]
        let font = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName] as! CTFont, scale = CGFloat(CTFontGetUnitsPerEm(font)) / size
        // Another font has them where another language is preferred.
        guard (CTFontCopyPostScriptName(font) as String).hasPrefix(".CJKSymbolsFallback"), CTFontGetUnitsPerEm(font) == 2179 else { return nil }
        let place = positions(run)[0]
        return (CTRunGetTypographicBounds(run, CFRange(), nil, nil, nil) * scale, CGPoint(x: place.x * scale, y: place.y * scale),
                (CTFontCopyVariation(font) as? [UInt32: Any])?[opticalSize] != nil)
    }
    for (size, units) in [(12, 2120), (19, 2120), (19.25, 2102), (19.5, 2084), (19.75, 2066), (20, 2048), (30, 2048)] as [(CGFloat, CGFloat)] {
        guard let down = kana(size, isVertical: true), let across = kana(size, isVertical: false) else { continue }
        check(abs(down.units - units) < 0.01 && abs(down.place.x + units / 2) < 0.01 && abs(down.place.y + 2074) < 1 && down.isSized == (size < 20), "\(size) \(down)")
        // What the font says of tracking is between 11 and 22 units at these sizes.
        check(10.5 ... 22.5 ~= across.units - 2048 && across.place == .zero && !across.isSized, "\(size) \(across)")
    }
}
