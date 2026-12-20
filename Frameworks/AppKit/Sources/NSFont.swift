#if os(macOS)
import Foundation
import CoreGraphics

// Fonts here are values: a name, a size and the metrics of the face. There is
// no font engine behind them, so the metrics are tables, taken from what the
// system's own fonts report through NSFont's public properties at one size
// and scaled linearly to others (the system's numbers are exactly linear in
// the size). Only faces that have a table are known by name.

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

    func scaled(_ size: CGFloat) -> Face {
        let k = size / reference
        return Face(reference: size, ascender: ascender * k, descender: descender * k, leading: leading * k,
                    capHeight: capHeight * k, xHeight: xHeight * k, underlinePosition: underlinePosition * k,
                    underlineThickness: underlineThickness * k,
                    bounds: NSRect(x: bounds.minX * k, y: bounds.minY * k, width: bounds.width * k, height: bounds.height * k),
                    advance: advance * k, fixedPitch: fixedPitch)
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

private func systemFace(index: Int) -> Face {
    let w = systemWeights[index]
    return Face(reference: 13, ascender: 12.568359375, descender: -2.7421875, capHeight: 9.15966796875, xHeight: w.x,
                underlinePosition: w.position, underlineThickness: w.thickness,
                bounds: NSRect(x: -8.3916015625, y: -3.580078125, width: 40.447265625, height: 16.021484375), advance: 32.4111328125)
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
    case "Menlo-Bold":
        return FontSpec(name: name, family: "Menlo", display: "Menlo Bold", size: size, face: menloFace)
    default:
        let prefix = ".AppleSystemUIFont"
        guard name.hasPrefix(prefix) else { return nil }
        let rest = String(name.dropFirst(prefix.count))
        guard let index = systemWeights.firstIndex(where: { $0.name == rest }) else { return nil }
        return systemSpec(size, weight: systemWeights[index].weight)
    }
}

@objc @implementation
extension NSFont {
    private var fontNameValue = ""
    private var familyNameValue: String?
    private var displayNameValue: String?
    private var pointSizeValue: CGFloat = 13
    @nonobjc private var faceValue: Face = systemFace(index: 3)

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
    /// Helvetica, twelve points by default.
    @objc(userFontOfSize:) class func userFont(ofSize fontSize: CGFloat) -> NSFont? { NSFont.font(withName: "Helvetica", size: sized(fontSize, default: 12)) }
    /// Menlo, eleven points by default.
    @objc(userFixedPitchFontOfSize:) class func userFixedPitchFont(ofSize fontSize: CGFloat) -> NSFont? { NSFont.font(withName: "Menlo-Regular", size: sized(fontSize, default: 11)) }

    /// Makes an empty font for the factories to fill in; not offered in the header.
    @objc override init() { super.init() }

    /// The font with the name, if the name is one of the known faces: the system fonts by their names, Helvetica, Menlo-Regular and Menlo-Bold. A size of zero or less is twelve points.
    @objc(fontWithName:size:) class func font(withName fontName: String, size fontSize: CGFloat) -> NSFont? {
        guard let spec = knownSpec(fontName, size: fontSize) else { return nil }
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
    /// Zero: none of the known faces is slanted.
    @objc var italicAngle: CGFloat { 0 }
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

    /// Fonts are values: a copy is the font itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// Two fonts are equal when the name and the size are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSFont else { return false }
        return other === self || (other.fontNameValue == fontNameValue && other.pointSizeValue == pointSizeValue)
    }

    /// A hash of the name and the size.
    @objc public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(fontNameValue)
        hasher.combine(pointSizeValue)
        return hasher.finalize()
    }
}
#endif
