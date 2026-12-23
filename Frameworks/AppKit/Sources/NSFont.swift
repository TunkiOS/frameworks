#if os(macOS)
import Foundation
import CoreGraphics
import CoreText
import AppKitPrivate

// Fonts here are values: a name, a size and the metrics of the face. For the
// faces of interfaces the metrics are tables, taken from what the
// system's own fonts report through NSFont's public properties at one size
// and scaled linearly to others (the system's numbers are exactly linear in
// the size). Any other font is Core Text's, held and asked for its metrics,
// and so is a font that was made by Core Text and is an NSFont by bridging.

/// The metrics of one face, as numbers at a reference size.
private struct Face {
    var reference: CGFloat
    var ascender: CGFloat
    var descender: CGFloat
    var leading: CGFloat = 0
    var capHeight: CGFloat
    var xHeight: CGFloat
    var underlinePosition: CGFloat
    var underlineThickness: CGFloat
    var bounds: NSRect
    var advance: CGFloat
    var fixedPitch = false
    var italicAngle: CGFloat = 0

    func scaled(_ size: CGFloat) -> Face {
        let k = size / reference
        return Face(reference: size, ascender: ascender * k, descender: descender * k, leading: leading * k,
                    capHeight: capHeight * k, xHeight: xHeight * k, underlinePosition: underlinePosition * k,
                    underlineThickness: underlineThickness * k,
                    bounds: NSRect(x: bounds.minX * k, y: bounds.minY * k, width: bounds.width * k, height: bounds.height * k),
                    advance: advance * k, fixedPitch: fixedPitch, italicAngle: italicAngle)
    }

    /// The face with other glyph bounds, advance and slant, as a slanted or heavier companion has.
    func with(cap: CGFloat? = nil, x: CGFloat? = nil, bounds: NSRect, advance: CGFloat? = nil, italicAngle: CGFloat = 0) -> Face {
        var face = self
        if let cap { face.capHeight = cap }
        if let x { face.xHeight = x }
        face.bounds = bounds
        if let advance { face.advance = advance }
        face.italicAngle = italicAngle
        return face
    }
}

/// The weights the system font comes in, from lightest to heaviest, with the
/// weight value each is named for and what the metrics that change with the
/// weight (x height, underline position and thickness at 13 points) are.
private let systemWeights: [(name: String, display: String, weight: CGFloat, x: CGFloat, position: CGFloat, thickness: CGFloat)] = [
    ("UltraLight", "Ultralight", -0.8, 6.83642578125, -2.0477545261383057, 0.5977575182914734),
    ("Thin", "Thin", -0.6, 6.83642578125, -2.0477545261383057, 0.5977575182914734),
    ("Light", "Light", -0.4, 6.83642578125, -2.0477545261383057, 0.5977575182914734),
    ("", "Regular", 0, 6.8427734375, -1.9677734375, 0.76171875),
    ("Medium", "Medium", 0.23, 6.8935546875, -1.8979430198669434, 0.9246563911437988),
    ("Demi", "Semibold", 0.3, 6.93798828125, -1.8471741676330566, 1.0431170463562012),
    ("Bold", "Bold", 0.4, 6.98876953125, -1.77734375, 1.2060546875),
    ("Heavy", "Heavy", 0.56, 6.98876953125, -1.77734375, 1.2060546875),
    ("Black", "Black", 0.62, 6.98876953125, -1.77734375, 1.2060546875),
]

/// The weights of the fixed-width system font, which has fewer.
private let monospacedWeights: [(name: String, weight: CGFloat, x: CGFloat)] = [
    ("Light", -0.4, 6.87451171875),
    ("Regular", 0, 6.87451171875),
    ("Medium", 0.23, 6.87451171875),
    ("Semibold", 0.3, 6.982421875),
    ("Bold", 0.4, 6.982421875),
    ("Heavy", 0.56, 6.982421875),
]

private func systemFace(index: Int, italic: Bool = false) -> Face {
    let w = systemWeights[index]
    let face = Face(reference: 13, ascender: 12.568359375, descender: -2.7421875, capHeight: 9.15966796875, xHeight: w.x,
                    underlinePosition: w.position, underlineThickness: w.thickness,
                    bounds: NSRect(x: -8.3916015625, y: -3.580078125, width: 40.447265625, height: 16.021484375), advance: 32.4111328125)
    guard italic else { return face }
    return face.with(bounds: NSRect(x: -5.0400390625, y: -3.1357421875, width: 22.5341796875, height: 17.138671875), advance: 16.986328125, italicAngle: 12.5)
}

private func monospacedFace(index: Int) -> Face {
    Face(reference: 13, ascender: 12.568359375, descender: -2.7421875, capHeight: 9.15966796875, xHeight: monospacedWeights[index].x,
         underlinePosition: -1.26953125, underlineThickness: 0.634765625,
         bounds: NSRect(x: -2.7294921875, y: -5.33203125, width: 11.62890625, height: 19.85546875), advance: 8.0361328125, fixedPitch: true)
}

private let helveticaFace = Face(reference: 12, ascender: 9.240234375, descender: -2.759765625, capHeight: 8.607421875,
                                 xHeight: 6.275390625, underlinePosition: -0.908203125, underlineThickness: 0.591796875,
                                 bounds: NSRect(x: -11.408203125, y: -5.771484375, width: 28.7578125, height: 19.23046875), advance: 18.005859375)
private let menloFace = Face(reference: 11, ascender: 10.21044921875, descender: -2.59423828125, capHeight: 8.01904296875,
                             xHeight: 6.015625, underlinePosition: -0.6982421875, underlineThickness: 0.4833984375,
                             bounds: NSRect(x: -6.13916015625, y: -4.11962890625, width: 14.03466796875, height: 15.576171875), advance: 6.62255859375, fixedPitch: true)

/// The other faces of the known families, by PostScript name: the family, the name shown, and the metrics.
private let familyFaces: [String: (family: String, display: String, face: Face)] = {
    let lightHelvetica = Face(reference: 12, ascender: 9.24005126953125, descender: -2.75994873046875, capHeight: 8.616, xHeight: 6.288,
                              underlinePosition: -0.9, underlineThickness: 0.6,
                              bounds: NSRect(x: -5.436, y: -4.25994873046875, width: 21.576, height: 18.73187255859375), advance: 17.34)
    return [
        "Helvetica-Bold": ("Helvetica", "Helvetica Bold", helveticaFace.with(cap: 8.63671875, x: 6.38671875, bounds: NSRect(x: -12.2109375, y: -5.771484375, width: 28.67578125, height: 17.3203125))),
        "Helvetica-Oblique": ("Helvetica", "Helvetica Oblique", helveticaFace.with(bounds: NSRect(x: -11.19140625, y: -5.771484375, width: 30.046875, height: 19.4296875), italicAngle: -12)),
        "Helvetica-BoldOblique": ("Helvetica", "Helvetica Bold Oblique", helveticaFace.with(cap: 8.63671875, x: 6.474609375, bounds: NSRect(x: -12.01171875, y: -5.771484375, width: 28.998046875, height: 17.3203125), italicAngle: -12)),
        "Helvetica-Light": ("Helvetica", "Helvetica Light", lightHelvetica),
        "Helvetica-LightOblique": ("Helvetica", "Helvetica Light Oblique", lightHelvetica.with(bounds: NSRect(x: -5.6160000000000005, y: -4.5479736328125, width: 23.532, height: 19.0198974609375), italicAngle: -15)),
        "Menlo-Bold": ("Menlo", "Menlo Bold", menloFace.with(cap: 8.02978515625, bounds: NSRect(x: -4.90380859375, y: -4.33447265625, width: 12.94970703125, height: 15.90380859375))),
        "Menlo-Italic": ("Menlo", "Menlo Italic", menloFace.with(bounds: NSRect(x: -4.6298828125, y: -4.11962890625, width: 12.8369140625, height: 15.42578125), italicAngle: -11)),
        "Menlo-BoldItalic": ("Menlo", "Menlo Bold Italic", menloFace.with(cap: 8.02978515625, bounds: NSRect(x: -4.9091796875, y: -4.33447265625, width: 13.79296875, height: 15.919921875), italicAngle: -11)),
    ]
}()

/// The index of the lightest weight at or above the value, or the heaviest if there is none.
private func ceilingIndex(_ weight: CGFloat, in weights: [CGFloat]) -> Int {
    weights.firstIndex { $0 >= weight - 1e-9 } ?? weights.count - 1
}

/// Everything a font holds.
private struct FontSpec {
    var name: String
    var family: String?
    var display: String?
    var size: CGFloat
    var face: Face

    init(name: String, family: String?, display: String?, size: CGFloat, face: Face) {
        (self.name, self.family, self.display, self.size) = (name, family, display, size)
        self.face = face.scaled(size)
    }
}

private func systemSpec(_ size: CGFloat, weight: CGFloat) -> FontSpec {
    let size = size > 0 ? size : 13
    let index = ceilingIndex(weight, in: systemWeights.map(\.weight))
    let w = systemWeights[index]
    return FontSpec(name: ".AppleSystemUIFont" + w.name, family: ".AppleSystemUIFont", display: "System Font " + w.display,
                    size: size, face: systemFace(index: index))
}

/// The font a name stands for at a size, if it is a known face.
private func knownSpec(_ name: String, size fontSize: CGFloat) -> FontSpec? {
    let size = fontSize > 0 ? fontSize : 12
    switch name {
    case "Helvetica":
        return FontSpec(name: name, family: "Helvetica", display: "Helvetica", size: size, face: helveticaFace)
    case "Menlo-Regular":
        return FontSpec(name: name, family: "Menlo", display: "Menlo Regular", size: size, face: menloFace)
    default:
        if let known = familyFaces[name] {
            return FontSpec(name: name, family: known.family, display: known.display, size: size, face: known.face)
        }
        let monoPrefix = ".AppleSystemUIFontMonospaced-"
        if name.hasPrefix(monoPrefix), let index = monospacedWeights.firstIndex(where: { $0.name == name.dropFirst(monoPrefix.count) }) {
            return FontSpec(name: name, family: ".AppleSystemUIFontMonospaced", display: "SF NS Mono Light " + monospacedWeights[index].name,
                            size: size, face: monospacedFace(index: index))
        }
        let prefix = ".AppleSystemUIFont"
        guard name.hasPrefix(prefix) else { return nil }
        var rest = String(name.dropFirst(prefix.count))
        let italic = rest.hasSuffix("Italic")
        if italic { rest.removeLast("Italic".count) }
        guard let index = systemWeights.firstIndex(where: { $0.name == rest }) else { return nil }
        guard italic else { return systemSpec(size, weight: systemWeights[index].weight) }
        let display = systemWeights[index].display == "Regular" ? "System Font Italic" : "System Font \(systemWeights[index].display) Italic"
        return FontSpec(name: name, family: prefix, display: display, size: size, face: systemFace(index: index, italic: true))
    }
}

@objc @implementation
extension NSFont {
    private var fontNameValue = ""
    private var familyNameValue: String?
    private var displayNameValue: String?
    private var pointSizeValue: CGFloat = 13
    @nonobjc private var faceValue: Face = systemFace(index: 3)
    private var descriptorValue: NSFontDescriptor?
    /// The six numbers of a matrix the font was made with, other than a plain scale.
    private var matrixValue: NSMutableData?
    /// The Core Text font behind this one: what it was made of, or what was found for it when first asked for.
    private var coreTextValue: AnyObject?
    /// Whether it was made of a Core Text font.
    private var isCoreTexts = false
    /// The six numbers of the plain matrix, made when first asked for.
    private var plainMatrix: NSMutableData?

    @nonobjc private static func make(_ spec: FontSpec) -> NSFont {
        let font = NSFont()
        font.fontNameValue = spec.name
        font.familyNameValue = spec.family
        font.displayNameValue = spec.display
        font.pointSizeValue = spec.size
        font.faceValue = spec.face
        return font
    }

    private static func system(_ size: CGFloat, weight: CGFloat) -> NSFont { make(systemSpec(size, weight: weight)) }

    private static func sized(_ size: CGFloat, default fallback: CGFloat) -> CGFloat { size > 0 ? size : fallback }

    // MARK: Standard fonts

    /// The system font; a size of zero or less is the standard size.
    @objc(systemFontOfSize:) class func systemFont(ofSize fontSize: CGFloat) -> NSFont { system(fontSize, weight: 0) }

    /// The system font in the weight at or just above the one asked for.
    /// QUIRK: the face is the lightest named weight that is not lighter than the value (0.1 gives medium, 0.45 gives heavy), not the nearest; observed on macOS 27.0.1 with NSFont.systemFont(ofSize:weight:), pinned by ControlTests.
    @objc(systemFontOfSize:weight:) class func systemFont(ofSize fontSize: CGFloat, weight: NSFont.Weight) -> NSFont { system(fontSize, weight: weight.rawValue) }

    /// The bold system font.
    @objc(boldSystemFontOfSize:) class func boldSystemFont(ofSize fontSize: CGFloat) -> NSFont { system(fontSize, weight: 0.4) }

    /// The fixed-width system font, in the weight at or just above the one asked for.
    @objc(monospacedSystemFontOfSize:weight:) class func monospacedSystemFont(ofSize fontSize: CGFloat, weight: NSFont.Weight) -> NSFont {
        let size = sized(fontSize, default: 13)
        let index = ceilingIndex(weight.rawValue, in: monospacedWeights.map(\.weight))
        let name = monospacedWeights[index].name
        return make(FontSpec(name: ".AppleSystemUIFontMonospaced-" + name, family: ".AppleSystemUIFontMonospaced",
                             display: "SF NS Mono Light " + name, size: size, face: monospacedFace(index: index)))
    }

    /// The system font. The digits are not made equal in width here.
    /// QUIRK: the system names this font ".SFNS-Regular" or ".SFNS-Bold" and gives it the regular system metrics; observed on macOS 27.0.1, pinned by ControlTests.
    @objc(monospacedDigitSystemFontOfSize:weight:) class func monospacedDigitSystemFont(ofSize fontSize: CGFloat, weight: NSFont.Weight) -> NSFont {
        let base = system(fontSize, weight: weight.rawValue)
        let weightName = base.fontNameValue.dropFirst(".AppleSystemUIFont".count)
        base.fontNameValue = ".SFNS-" + (weightName.isEmpty ? "Regular" : String(weightName))
        return base
    }

    /// The label font, ten points by default.
    @objc(labelFontOfSize:) class func labelFont(ofSize fontSize: CGFloat) -> NSFont { system(sized(fontSize, default: 10), weight: 0) }
    /// The message font, the standard size by default.
    @objc(messageFontOfSize:) class func messageFont(ofSize fontSize: CGFloat) -> NSFont { system(fontSize, weight: 0) }
    /// The menu font, the standard size by default.
    @objc(menuFontOfSize:) class func menuFont(ofSize fontSize: CGFloat) -> NSFont { system(fontSize, weight: 0) }
    /// The menu bar font, the standard size by default.
    @objc(menuBarFontOfSize:) class func menuBarFont(ofSize fontSize: CGFloat) -> NSFont { system(fontSize, weight: 0) }

    /// The title bar font: the bold system face under another name, with a little leading.
    /// QUIRK: named ".AppleSystemUIFaceHeadline", with a leading of about 0.053 of the size; observed on macOS 27.0.1 with NSFont.titleBarFont(ofSize:), pinned by ControlTests.
    @objc(titleBarFontOfSize:) class func titleBarFont(ofSize fontSize: CGFloat) -> NSFont {
        let font = system(fontSize, weight: 0.4)
        font.fontNameValue = ".AppleSystemUIFaceHeadline"
        font.faceValue.leading = 0.6894531250000009 / 13 * font.pointSizeValue
        return font
    }

    /// The palette font, eleven points by default.
    @objc(paletteFontOfSize:) class func paletteFont(ofSize fontSize: CGFloat) -> NSFont { system(sized(fontSize, default: 11), weight: 0) }
    /// The tool tip font, eleven points by default.
    @objc(toolTipsFontOfSize:) class func toolTipsFont(ofSize fontSize: CGFloat) -> NSFont { system(sized(fontSize, default: 11), weight: 0) }
    /// The font of the contents of controls, twelve points by default.
    @objc(controlContentFontOfSize:) class func controlContentFont(ofSize fontSize: CGFloat) -> NSFont { system(sized(fontSize, default: 12), weight: 0) }
    /// The font chosen with setUserFont:, else Helvetica, twelve points by default.
    @objc(userFontOfSize:) class func userFont(ofSize fontSize: CGFloat) -> NSFont? {
        chosenFont(userFontKeys, size: fontSize) ?? NSFont.font(withName: "Helvetica", size: sized(fontSize, default: 12))
    }
    /// The font chosen with setUserFixedPitchFont:, else Menlo, eleven points by default.
    @objc(userFixedPitchFontOfSize:) class func userFixedPitchFont(ofSize fontSize: CGFloat) -> NSFont? {
        chosenFont(userFixedPitchFontKeys, size: fontSize) ?? NSFont.font(withName: "Menlo-Regular", size: sized(fontSize, default: 11))
    }

    /// The defaults keys of the user's chosen font and its size, and of the fixed-width one.
    private static let userFontKeys = (name: "NSFont", size: "NSFontSize")
    private static let userFixedPitchFontKeys = (name: "NSFixedPitchFont", size: "NSFixedPitchFontSize")

    /// The chosen font kept in the defaults under the keys, at the size or the kept one, if it is a known font.
    @nonobjc private static func chosenFont(_ keys: (name: String, size: String), size fontSize: CGFloat) -> NSFont? {
        let defaults = UserDefaults.standard
        guard let name = defaults.string(forKey: keys.name) else { return nil }
        let kept = CGFloat(defaults.double(forKey: keys.size))
        return NSFont.font(withName: name, size: fontSize > 0 ? fontSize : kept)
    }

    /// Keeps the font's name and size in the defaults under the keys, or removes them.
    @nonobjc private static func choose(_ font: NSFont?, _ keys: (name: String, size: String)) {
        let defaults = UserDefaults.standard
        if let font {
            defaults.set(font.fontName, forKey: keys.name)
            defaults.set(Double(font.pointSize), forKey: keys.size)
        } else {
            defaults.removeObject(forKey: keys.name)
            defaults.removeObject(forKey: keys.size)
        }
    }

    /// QUIRK: the font is kept in the application's defaults as NSFont and NSFontSize; observed on macOS 27.0.1, pinned by FontMoreTests.
    @objc(setUserFont:) class func setUser(_ font: NSFont?) { choose(font, userFontKeys) }

    /// QUIRK: the font is kept in the application's defaults as NSFixedPitchFont and NSFixedPitchFontSize; observed on macOS 27.0.1,
    /// pinned by FontMoreTests.
    @objc(setUserFixedPitchFont:) class func setUserFixedPitch(_ font: NSFont?) { choose(font, userFixedPitchFontKeys) }

    @objc(systemFontOfSize:weight:width:) class func systemFont(ofSize fontSize: CGFloat, weight: NSFont.Weight, width: NSFont.Width) -> NSFont {
        system(fontSize, weight: weight.rawValue)
    }

    /// The body of fontWithName:matrix: (TextFactories.m).
    @objc(_compatFontWithName:matrix:) private class func font(withName fontName: String, matrix fontMatrix: UnsafePointer<CGFloat>) -> NSFont? {
        let numbers = Array(UnsafeBufferPointer(start: fontMatrix, count: 6))
        let scaleOnly = numbers[0] == numbers[3] && numbers[1] == 0 && numbers[2] == 0 && numbers[4] == 0 && numbers[5] == 0
        let size = abs(numbers[3]) > 0 ? abs(numbers[3]) : abs(numbers[0])
        guard size > 0, let font = NSFont.font(withName: fontName, size: size) else { return nil }
        if !scaleOnly { font.matrixValue = numbers.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress!, length: $0.count) } }
        return font
    }

    /// The matrix of a font made with one other than a plain scale, divided by the size, for CoreText.
    @nonobjc final var unitTextMatrix: CGAffineTransform? {
        guard let matrixValue else { return nil }
        let m = matrixValue.bytes.assumingMemoryBound(to: CGFloat.self)
        let size = pointSizeValue
        return CGAffineTransform(a: m[0] / size, b: m[1] / size, c: m[2] / size, d: m[3] / size, tx: m[4] / size, ty: m[5] / size)
    }

    @objc var matrix: UnsafePointer<CGFloat> {
        if let matrixValue { return UnsafePointer(matrixValue.bytes.assumingMemoryBound(to: CGFloat.self)) }
        if plainMatrix == nil {
            let numbers: [CGFloat] = [pointSizeValue, 0, 0, pointSizeValue, 0, 0]
            plainMatrix = numbers.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress!, length: $0.count) }
        }
        return UnsafePointer(plainMatrix!.bytes.assumingMemoryBound(to: CGFloat.self))
    }

    /// QUIRK: a font made at a size, or with a matrix that only scales, has the identity; observed on macOS 27.0.1, pinned by FontMoreTests.
    @objc var textTransform: AffineTransform {
        guard let matrixValue else { return AffineTransform() }
        let m = matrixValue.bytes.assumingMemoryBound(to: CGFloat.self)
        return AffineTransform(m11: m[0], m12: m[1], m21: m[2], m22: m[3], tX: m[4], tY: m[5])
    }

    @objc var numberOfGlyphs: UInt { UInt(CTFontGetGlyphCount(coreTextFont(self))) }

    @objc var mostCompatibleStringEncoding: UInt {
        UInt(CFStringConvertEncodingToNSStringEncoding(CTFontGetStringEncoding(coreTextFont(self))))
    }

    @objc(boundingRectForCGGlyph:) func boundingRect(forCGGlyph glyph: CGGlyph) -> NSRect {
        var index = glyph
        return CTFontGetBoundingRectsForGlyphs(coreTextFont(self), .default, &index, nil, 1)
    }

    @objc(advancementForCGGlyph:) func advancement(forCGGlyph glyph: CGGlyph) -> NSSize {
        var index = glyph
        var advance = CGSize.zero
        CTFontGetAdvancesForGlyphs(coreTextFont(self), .default, &index, &advance, 1)
        return advance
    }

    @objc(getBoundingRects:forCGGlyphs:count:) func getBoundingRects(_ bounds: NSRectArray, forCGGlyphs glyphs: UnsafePointer<CGGlyph>, count glyphCount: UInt) {
        CTFontGetBoundingRectsForGlyphs(coreTextFont(self), .default, glyphs, bounds, Int(glyphCount))
    }

    @objc(getAdvancements:forCGGlyphs:count:) func getAdvancements(_ advancements: NSSizeArray, forCGGlyphs glyphs: UnsafePointer<CGGlyph>, count glyphCount: UInt) {
        CTFontGetAdvancesForGlyphs(coreTextFont(self), .default, glyphs, advancements, Int(glyphCount))
    }

    /// QUIRK: a horizontal font's vertical font is an equal font, itself not vertical; observed on macOS 27.0.1 with Helvetica,
    /// pinned by FontMoreTests.
    @objc(verticalFont) var vertical: NSFont { self }

    @objc(vertical) var isVertical: Bool { @objc(isVertical) get { false } }

    @objc(glyphWithName:) func glyph(withName name: String) -> NSGlyph {
        NSGlyph(CTFontGetGlyphWithName(coreTextFont(self), name as CFString))
    }

    @objc(getBoundingRects:forGlyphs:count:) func getBoundingRects(_ bounds: NSRectArray, forGlyphs glyphs: UnsafePointer<NSGlyph>, count glyphCount: UInt) {
        let indexes = (0..<Int(glyphCount)).map { CGGlyph(truncatingIfNeeded: glyphs[$0]) }
        getBoundingRects(bounds, forCGGlyphs: indexes, count: glyphCount)
    }

    @objc(getAdvancements:forGlyphs:count:) func getAdvancements(_ advancements: NSSizeArray, forGlyphs glyphs: UnsafePointer<NSGlyph>, count glyphCount: UInt) {
        let indexes = (0..<Int(glyphCount)).map { CGGlyph(truncatingIfNeeded: glyphs[$0]) }
        getAdvancements(advancements, forCGGlyphs: indexes, count: glyphCount)
    }

    @objc(getAdvancements:forPackedGlyphs:length:) func getAdvancements(_ advancements: NSSizeArray, forPackedGlyphs packedGlyphs: UnsafeRawPointer, length: UInt) {
        let count = Int(length) / 2
        let indexes = (0..<count).map { packedGlyphs.loadUnaligned(fromByteOffset: $0 * 2, as: UInt16.self) }
        getAdvancements(advancements, forCGGlyphs: indexes, count: UInt(count))
    }

    /// Makes an empty font for the factories to fill in; not offered in the header.
    @objc override init() { super.init() }

    /// The font with the name, if the name is one of the known faces: the system fonts by their names and those of Helvetica and Menlo, or else an installed font has it. A size of zero or less is twelve points.
    @objc(fontWithName:size:) class func font(withName fontName: String, size fontSize: CGFloat) -> NSFont? {
        guard let spec = knownSpec(fontName, size: fontSize) else {
            return CoreTextBridge.installed(fontName, size: fontSize > 0 ? fontSize : 12).map { bridged($0) }
        }
        let font = NSFont()
        font.fontNameValue = spec.name
        font.familyNameValue = spec.family
        font.displayNameValue = spec.display
        font.pointSizeValue = spec.size
        font.faceValue = spec.face
        return font
    }

    /// 13.
    @objc class var systemFontSize: CGFloat { 13 }
    /// 11.
    @objc class var smallSystemFontSize: CGFloat { 11 }
    /// 10.
    @objc class var labelFontSize: CGFloat { 10 }
    /// 13, 11, 9 and 13 for regular, small, mini and large.
    @objc(systemFontSizeForControlSize:) class func systemFontSize(for controlSize: NSControl.ControlSize) -> CGFloat {
        switch controlSize {
        case .small: return 11
        case .mini: return 9
        default: return 13
        }
    }

    // MARK: Values

    /// The same face at another size.
    @objc(fontWithSize:) func withSize(_ fontSize: CGFloat) -> NSFont {
        let size = fontSize > 0 ? fontSize : pointSizeValue
        if let own = ownCoreTextFont {
            // The matrix goes with the font, so what it adds to the size is taken off first.
            let height = abs(CTFontGetMatrix(own).d)
            return NSFont.bridged(CTFontCreateCopyWithAttributes(own, height > 0 ? size / height : size, nil, nil))
        }
        let font = NSFont()
        font.fontNameValue = fontNameValue
        font.familyNameValue = familyNameValue
        font.displayNameValue = displayNameValue
        font.pointSizeValue = size
        font.faceValue = faceValue.scaled(size)
        return font
    }

    /// The name.
    @objc var fontName: String { fontNameValue }
    /// The size.
    @objc var pointSize: CGFloat { pointSizeValue }
    /// The family name.
    @objc var familyName: String? { familyNameValue }
    /// The display name.
    @objc var displayName: String? { displayNameValue }
    /// The ascender.
    @objc var ascender: CGFloat { faceValue.ascender }
    /// The descender, negative.
    @objc var descender: CGFloat { faceValue.descender }
    /// The leading.
    @objc var leading: CGFloat { faceValue.leading }
    /// The cap height.
    @objc var capHeight: CGFloat { faceValue.capHeight }
    /// The x height.
    @objc var xHeight: CGFloat { faceValue.xHeight }
    /// The slant in degrees: negative for most slanted faces, positive for the system font's italics.
    @objc var italicAngle: CGFloat { faceValue.italicAngle }
    /// The underline position.
    @objc var underlinePosition: CGFloat { faceValue.underlinePosition }
    /// The underline thickness.
    @objc var underlineThickness: CGFloat { faceValue.underlineThickness }
    /// Whether the face is fixed-pitch.
    @objc(fixedPitch) var isFixedPitch: Bool { @objc(isFixedPitch) get { faceValue.fixedPitch } }
    /// The bounding rectangle of all glyphs.
    @objc var boundingRectForFont: NSRect { faceValue.bounds }
    /// The widest advance, with a height of zero.
    @objc var maximumAdvancement: NSSize { NSSize(width: faceValue.advance, height: 0) }

    // MARK: Archiving

    /// The font named in the archive, at its size; the system font for a name that is not known.
    /// Fonts can be archived securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let name = coder.decodeObject(of: NSString.self, forKey: "NSName") as String? ?? ".AppleSystemUIFont"
        let size = CGFloat(coder.decodeDouble(forKey: "NSSize"))
        let found = NSFont.font(withName: name, size: size) ?? NSFont.system(size, weight: 0)
        fontNameValue = found.fontNameValue
        familyNameValue = found.familyNameValue
        displayNameValue = found.displayNameValue
        pointSizeValue = found.pointSizeValue
        faceValue = found.faceValue
        coreTextValue = found.coreTextValue
        isCoreTexts = found.isCoreTexts
    }

    /// The name, the size, and the flags value 16 that the system writes.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(fontNameValue as NSString, forKey: "NSName")
        coder.encode(Double(pointSizeValue), forKey: "NSSize")
        coder.encode(16, forKey: "NSfFlags")
    }

    // MARK: Glyphs and drawing

    /// The characters CoreText finds glyphs for in the font.
    @objc var coveredCharacterSet: CharacterSet { CTFontCopyCharacterSet(coreTextFont(self)) as CharacterSet }

    /// Sets the font in the current context, if there is one.
    @objc func set() {
        if let context = NSGraphicsContext.current { set(in: context) }
    }

    /// Sets the font and its size in the context's CoreGraphics state; a flipped context gets a flipped text matrix.
    @objc(setInContext:) func set(in graphicsContext: NSGraphicsContext) {
        let context = graphicsContext.cgContext
        let font = coreTextFont(self)
        context.setFont(CTFontCopyGraphicsFont(font, nil) as CGFont)
        context.setFontSize(pointSizeValue)
        let position = context.textPosition
        context.textMatrix = CGAffineTransform(a: 1, b: 0, c: 0, d: graphicsContext.isFlipped ? -1 : 1, tx: position.x, ty: position.y)
    }

    /// The glyph's bounds, from CoreText.
    @objc(boundingRectForGlyph:) func boundingRect(forGlyph glyph: NSGlyph) -> NSRect {
        guard var index = CGGlyph(exactly: glyph) else { return .zero }
        return CTFontGetBoundingRectsForGlyphs(coreTextFont(self), .default, &index, nil, 1)
    }

    /// The glyph's advance, from CoreText.
    @objc(advancementForGlyph:) func advancement(forGlyph glyph: NSGlyph) -> NSSize {
        guard var index = CGGlyph(exactly: glyph) else { return .zero }
        var advance = CGSize.zero
        CTFontGetAdvancesForGlyphs(coreTextFont(self), .default, &index, &advance, 1)
        return advance
    }

    /// The font itself.
    @objc(printerFont) var printer: NSFont { self }
    /// The font itself.
    @objc(screenFont) var screen: NSFont { self }
    /// The font itself.
    @objc(screenFontWithRenderingMode:) func screenFont(with renderingMode: NSFontRenderingMode) -> NSFont { self }
    /// Antialiased.
    /// QUIRK: a font's rendering mode is NSFontAntialiasedRenderingMode (1); observed on macOS 27.0.1, pinned by TextKitTests.
    @objc var renderingMode: NSFontRenderingMode { .antialiasedRenderingMode }

    /// The system font for a text style: 26 points for the large title, 22, 17 and 15 for the titles, 13 for the headline (bold) and the body,
    /// 11 for the subheadline, 12 for the callout and 10 for the footnote and captions.
    @objc(preferredFontForTextStyle:options:) class func preferredFont(forTextStyle style: NSFont.TextStyle, options: [NSFont.TextStyleOptionKey: Any] = [:]) -> NSFont {
        let raw = style.rawValue
        guard let prefix = ["UICTFontTextStyle", "NSCTFontUIFontTextStyle"].first(where: { raw.hasPrefix($0) }) else { return system(13, weight: 0) }
        let name = raw.dropFirst(prefix.count)
        let sizes: [Substring: CGFloat] = ["Title0": 26, "LargeTitle": 26, "Title1": 22, "Title2": 17, "Title3": 15, "Headline": 13,
                                          "Subhead": 11, "Body": 13, "Callout": 12, "Footnote": 10, "Caption1": 10, "Caption2": 10]
        return system(sizes[name] ?? 13, weight: name == "Headline" ? 0.4 : 0)
    }

    // MARK: Descriptors

    /// A descriptor of the font: the system fonts by their use, the others by name, with the size.
    /// QUIRK: the regular and bold system fonts are described by the NSCTFontUIUsageAttribute values CTFontRegularUsage and CTFontBoldUsage, other fonts by NSFontNameAttribute; the same descriptor object comes back each time; observed on macOS 27.0.1, pinned by FontManagerTests.
    @objc var fontDescriptor: NSFontDescriptor {
        if let made = descriptorValue { return made }
        if let own = ownCoreTextFont {
            let made = NSFontDescriptor.bridged(CTFontCopyFontDescriptor(own))
            descriptorValue = made
            return made
        }
        let size = NSNumber(value: Double(pointSizeValue))
        let usage: String? = switch fontNameValue {
        case ".AppleSystemUIFont": "CTFontRegularUsage"
        case ".AppleSystemUIFontBold": "CTFontBoldUsage"
        default: nil
        }
        var attributes: [NSFontDescriptor.AttributeName: Any] = [NSFontDescriptor.AttributeName("NSFontSizeAttribute"): size]
        if let usage {
            attributes[NSFontDescriptor.AttributeName("NSCTFontUIUsageAttribute")] = usage
        } else {
            attributes[NSFontDescriptor.AttributeName("NSFontNameAttribute")] = fontNameValue
        }
        let made = NSFontDescriptor(fontAttributes: attributes)
        descriptorValue = made
        return made
    }

    /// The font a descriptor picks out at a size: by use for a system font, by name, or by family with its face or bold and italic traits; Helvetica when it names none. A size of zero or less is the descriptor's, or twelve points. Nil when no known font fits.
    /// QUIRK: an empty descriptor gives Helvetica at twelve points, and an unknown name gives nil; observed on macOS 27.0.1 through NSFont(descriptor:size:), pinned by FontManagerTests.
    @objc(fontWithDescriptor:size:) class func font(descriptor fontDescriptor: NSFontDescriptor, size fontSize: CGFloat) -> NSFont? {
        if let own = fontDescriptor.ownCoreTextDescriptor { return bridged(CTFontCreateWithFontDescriptor(own, fontSize, nil)) }
        let attributes = fontDescriptor.fontAttributes
        let size = fontSize > 0 ? fontSize : (fontDescriptor.pointSize > 0 ? fontDescriptor.pointSize : 12)
        var bits: UInt = 0
        if let traits = attributes[NSFontDescriptor.AttributeName("NSCTFontTraitsAttribute")] as? [String: Any],
           let symbolic = traits["NSCTFontSymbolicTrait"] as? NSNumber {
            bits = UInt(symbolic.uint32Value) & (FontFamilies.bold | FontFamilies.italic)
        }
        if let usage = attributes[NSFontDescriptor.AttributeName("NSCTFontUIUsageAttribute")] as? String {
            let bold = usage == "CTFontBoldUsage" || bits & FontFamilies.bold != 0 || fontDescriptor.symbolicTraits.contains(.bold)
            return system(size, weight: bold ? 0.4 : 0)
        }
        if let name = attributes[NSFontDescriptor.AttributeName("NSFontNameAttribute")] as? String {
            return font(withName: FontFamilies.adding(bits, to: name), size: size)
        }
        let family = attributes[NSFontDescriptor.AttributeName("NSFontFamilyAttribute")] as? String ?? "Helvetica"
        if let face = attributes[NSFontDescriptor.AttributeName("NSFontFaceAttribute")] as? String {
            guard let member = FontFamilies.family(named: family)?.members.first(where: { $0.style.lowercased() == face.lowercased() }) else { return nil }
            return font(withName: member.name, size: size)
        }
        guard let name = FontFamilies.choose(family: family, traits: bits, weight: bits & FontFamilies.bold != 0 ? 9 : 5) else { return nil }
        return font(withName: name, size: size)
    }

    /// The font a descriptor picks out, at the size the transform scales to; the rest of the transform is not kept.
    @objc(fontWithDescriptor:textTransform:) class func font(descriptor fontDescriptor: NSFontDescriptor, textTransform: AffineTransform?) -> NSFont? {
        let size = textTransform.map { CGFloat(abs($0.m22)) } ?? 0
        return font(descriptor: fontDescriptor, size: size)
    }

    /// Fonts are values: a copy is the font itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// Two fonts are equal when the name and the size are; one of Core Text's equals a font whose Core Text font equals it.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSFont else { return false }
        if other === self { return true }
        if isCoreTexts || other.isCoreTexts { return CFEqual(CoreTextBridge.font(_coreTextFont), CoreTextBridge.font(other._coreTextFont)) }
        return (other.fontNameValue == fontNameValue && other.pointSizeValue == pointSizeValue)
    }

    /// A hash of the size: equal fonts may have different names, as the system font has here and in Core Text.
    @objc public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(pointSizeValue)
        return hasher.finalize()
    }
}

extension NSFont {
    // MARK: Bridging with Core Text

    /// A font that is one of Core Text's.
    /// QUIRK: the point size is Core Text's times the height the matrix gives, and the matrix is given without the size; observed on macOS 27.0.1 with a font of 10 points and a matrix of (1, 0, 0.3, 2), pinned by FontBridgingABI.m.
    @nonobjc class func _font(coreText object: AnyObject) -> NSFont {
        let held = CoreTextBridge.held(object, by: "_coreTextFont"), source = CoreTextBridge.font(held)
        let matrix = CTFontGetMatrix(source), font = NSFont(), own = CTFontGetSize(source)
        font.coreTextValue = held
        font.isCoreTexts = true
        font.fontNameValue = CTFontCopyPostScriptName(source) as String
        font.familyNameValue = CTFontCopyFamilyName(source) as String
        font.displayNameValue = CTFontCopyDisplayName(source) as String
        font.pointSizeValue = own * abs(matrix.d)
        if !matrix.isIdentity {
            let numbers = [matrix.a, matrix.b, matrix.c, matrix.d, matrix.tx, matrix.ty]
            font.matrixValue = numbers.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress!, length: $0.count) }
        }
        font.faceValue = Face(reference: font.pointSizeValue, ascender: CTFontGetAscent(source), descender: -CTFontGetDescent(source), leading: CTFontGetLeading(source),
                              capHeight: CTFontGetCapHeight(source), xHeight: CTFontGetXHeight(source), underlinePosition: CTFontGetUnderlinePosition(source),
                              underlineThickness: CTFontGetUnderlineThickness(source), bounds: CTFontGetBoundingBox(source),
                              advance: CoreTextBridge.widestAdvance(source) * matrix.a,
                              fixedPitch: CTFontGetSymbolicTraits(source).contains(.traitMonoSpace), italicAngle: CTFontGetSlantAngle(source))
        return font
    }

    /// The font as an object of Core Text's: the one it was made of, or one of its name and size.
    @objc(_coreTextFont) var _coreTextFont: AnyObject {
        if let known = CoreTextBridge.lock.withLock({ coreTextValue }) { return known }
        let made = CoreTextBridge.held(namedCoreTextFont(self), by: "_coreTextFont")
        return CoreTextBridge.lock.withLock {
            if let known = coreTextValue { return known }
            coreTextValue = made
            return made
        }
    }

    /// The Core Text font this one was made of, if it was.
    @nonobjc var ownCoreTextFont: CTFont? { isCoreTexts ? CoreTextBridge.font(_coreTextFont) : nil }

    /// The font of a Core Text font, which is one already where the two are bridged.
    @nonobjc class func bridged(_ font: CTFont) -> NSFont { (font as AnyObject) as? NSFont ?? _font(coreText: font) }
}
#endif
