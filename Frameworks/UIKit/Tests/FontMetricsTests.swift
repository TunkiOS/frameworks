import Foundation
import UIKit

// How high a line of a font is, and where it puts its text: `UIFont.lineHeight`, text drawn and measured by the
// string drawing methods, the lines of a layout manager, and the views that set a line by one of them. Every value
// below was read from the system's UIKit on Mac Catalyst 27.0 with the calls the test makes; the rows are those of
// a bitmap of one pixel to a point that have ink.
//
// `UIFont.lineHeight` is the font's ascent and descent, each taken to the nearest whole point, added. A line of drawn
// text takes the same, except that a system font of 21 points or less has its descent taken up to a whole point, and
// that some older fonts (Helvetica, Courier and others) get a fifth more above, to the nearest whole point. A line of
// a layout manager is that and the font's leading.
//
// The font of a text style is set otherwise: its line height is its ascent and descent unrounded, its leading is what
// they leave of the style's distance between baselines, and its line in drawn text is as tall as the line height under
// an ascent taken to a whole point, unless the font is of 21 points or less and its ascent rounds upward: then the
// line is the system font's.

private let textStyles: [String: UIFont.TextStyle] = [
    "largeTitle": .largeTitle, "title1": .title1, "title2": .title2, "title3": .title3, "headline": .headline, "subheadline": .subheadline,
    "body": .body, "callout": .callout, "footnote": .footnote, "caption1": .caption1, "caption2": .caption2,
]

/// The font a table names: `system`, `bold` and `mono` are system fonts, the name of a text style is that style's font
/// (taken to the size where the style's own is another), anything else a PostScript name.
private func tableFont(_ name: String, _ size: CGFloat) -> UIFont? {
    if let style = textStyles[name] {
        let font = UIFont.preferredFont(forTextStyle: style, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large))
        return font.pointSize == size ? font : font.withSize(size)
    }
    switch name {
    case "system": return UIFont.systemFont(ofSize: size)
    case "bold": return UIFont.boldSystemFont(ofSize: size)
    case "mono": return UIFont.monospacedSystemFont(ofSize: size, weight: .regular)
    default: return UIFont(name: name, size: size)
    }
}

/// Whether this machine has a font, as Core Text says, so that UIKit's own way to make a font has no say in it. The font
/// is asked for by name, for which Core Text gives another where it has none: its list of names leaves out some fonts
/// it can make, `Courier` among them.
private func isInstalled(_ name: String) -> Bool { CTFontCopyPostScriptName(CTFontCreateWithName(name as CFString, 12, nil)) as String == name }
@MainActor private var missingFonts: Set<String> = []

/// Whether a font this machine should have can be made. One that is not installed is named once in a line that says
/// what is not run; one that is installed and still cannot be made fails.
@MainActor func hasFont(_ name: String, _ font: UIFont?) -> Bool {
    if font != nil { return true }
    if isInstalled(name) {
        check(false, "the font \(name) is installed and can be made")
    } else if missingFonts.insert(name).inserted {
        print("not run: the font metrics of \(name), since the font is not installed")
    }
    return false
}

/// The rows of a table: the fields of each, the first two read as a font. A row whose font is not installed is left out
/// and says so (`hasFont`); one whose font is installed and cannot be made fails, and so does a table that has not the
/// rows it should, those left out counted, so that no table passes with rows lost.
@MainActor private func tableRows(_ table: String, count: Int? = nil) -> [(name: String, size: CGFloat, font: UIFont, fields: [String])] {
    var rows: [(name: String, size: CGFloat, font: UIFont, fields: [String])] = [], leftOut = 0
    for line in table.split(separator: "\n") {
        for row in line.components(separatedBy: "; ") {
            let fields = row.split(separator: " ").map(String.init)
            guard fields.count > 2, let size = Double(fields[1]) else { check(false, "a row of a font table has a font, a size and values: \(row)"); continue }
            let made = tableFont(fields[0], CGFloat(size))
            guard hasFont(fields[0], made), let font = made else { leftOut += 1; continue }
            rows.append((fields[0], CGFloat(size), font, Array(fields.dropFirst(2))))
        }
    }
    check(!rows.isEmpty, "a font table has rows")
    if let count { check(rows.count + leftOut == count, "a font table has its \(count) rows: \(rows.count) and \(leftOut) left out") }
    return rows
}

private func number(_ text: String) -> CGFloat { CGFloat(Double(text) ?? .nan) }
private func close(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.000001 }

/// The rows with ink of a bitmap of a size, after drawing: each band as `first-last`, joined by commas.
private func inkBands(_ size: CGSize, _ draw: () -> Void) -> String {
    let width = Int(size.width.rounded(.up)), height = Int(size.height.rounded(.up))
    var data = [UInt8](repeating: 0, count: width * height * 4)
    data.withUnsafeMutableBytes { buffer in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        UIGraphicsPushContext(context)
        draw()
        UIGraphicsPopContext()
    }
    var bands: [String] = [], start = -1
    for y in 0...height {
        var ink = false
        if y < height { for x in 0..<width where data[(y * width + x) * 4 + 3] > 0 { ink = true; break } }
        if ink && start < 0 { start = y } else if !ink && start >= 0 { bands.append("\(start)-\(y - 1)"); start = -1 }
    }
    return bands.joined(separator: ",")
}

// Font, size, then lineHeight, ascender, descender, capHeight, xHeight and leading.
private let fontMetrics = """
system 6 7 5.80078125 -1.265625 4.227539062 3.158203125 0; bold 6 7 5.80078125 -1.265625 4.227539062 3.225585938 0
mono 6 7 5.80078125 -1.265625 4.227539062 3.172851562 0; Menlo-Regular 6 7 5.569335938 -1.415039062 4.374023438 3.28125 0
Helvetica 6 6 4.620117188 -1.379882812 4.303710938 3.137695312 0; TimesNewRomanPSMT 6 6 5.346679688 -1.297851562 3.97265625 2.68359375 0.2548828125
Courier 6 6 4.5234375 -1.4765625 3.521484375 2.739257812 0; Georgia 6 7 5.501953125 -1.315429688 4.157226562 2.888671875 0
Zapfino 6 20 11.25 -9.015014648 6.66 3.3 0; PingFangSC-Regular 6 8 6.359985352 -2.039978027 5.16 3.6 0
AppleColorEmoji 6 10 7.5 -2.34375 7.5 4.6875 0; Verdana 6 7 6.032226562 -1.259765625 4.362304688 3.272460938 0
Monaco 6 8 6 -1.5 4.546875 3.272460938 0.5009765625; system 12 15 11.6015625 -2.53125 8.455078125 6.31640625 0
bold 12 15 11.6015625 -2.53125 8.455078125 6.451171875 0; mono 12 15 11.6015625 -2.53125 8.455078125 6.345703125 0
Menlo-Regular 12 14 11.13867188 -2.830078125 8.748046875 6.5625 0; Helvetica 12 12 9.240234375 -2.759765625 8.607421875 6.275390625 0
TimesNewRomanPSMT 12 14 10.69335938 -2.595703125 7.9453125 5.3671875 0.509765625; Courier 12 12 9.046875 -2.953125 7.04296875 5.478515625 0
Georgia 12 14 11.00390625 -2.630859375 8.314453125 5.77734375 0; Zapfino 12 41 22.5 -18.0300293 13.32 6.6 0
PingFangSC-Regular 12 17 12.7199707 -4.079956055 10.32 7.2 0; AppleColorEmoji 12 20 15 -4.6875 15 9.375 0
Verdana 12 15 12.06445312 -2.51953125 8.724609375 6.544921875 0; Monaco 12 15 12 -3 9.09375 6.544921875 1.001953125
system 14 17 13.53515625 -2.953125 9.864257812 7.369140625 0; bold 14 17 13.53515625 -2.953125 9.864257812 7.526367188 0
mono 14 17 13.53515625 -2.953125 9.864257812 7.403320312 0; Menlo-Regular 14 16 12.99511719 -3.301757812 10.20605469 7.65625 0
Helvetica 14 14 10.78027344 -3.219726562 10.04199219 7.321289062 0; TimesNewRomanPSMT 14 15 12.47558594 -3.028320312 9.26953125 6.26171875 0.5947265625
Courier 14 14 10.5546875 -3.4453125 8.216796875 6.391601562 0; Georgia 14 16 12.83789062 -3.069335938 9.700195312 6.740234375 0
Zapfino 14 47 26.25 -21.03503418 15.54 7.7 0; PingFangSC-Regular 14 20 14.83996582 -4.75994873 12.04 8.4 0
AppleColorEmoji 14 23 17.5 -5.46875 17.5 10.9375 0; Verdana 14 17 14.07519531 -2.939453125 10.17871094 7.635742188 0
Monaco 14 18 14 -3.5 10.609375 7.635742188 1.168945312; system 16 18 15.46875 -3.375 11.2734375 8.421875 0
bold 16 18 15.46875 -3.375 11.2734375 8.6015625 0; mono 16 18 15.46875 -3.375 11.2734375 8.4609375 0
Menlo-Regular 16 19 14.8515625 -3.7734375 11.6640625 8.75 0; Helvetica 16 16 12.3203125 -3.6796875 11.4765625 8.3671875 0
TimesNewRomanPSMT 16 17 14.2578125 -3.4609375 10.59375 7.15625 0.6796875; Courier 16 16 12.0625 -3.9375 9.390625 7.3046875 0
Georgia 16 19 14.671875 -3.5078125 11.0859375 7.703125 0; Zapfino 16 54 30 -24.04003906 17.76 8.8 0
PingFangSC-Regular 16 22 16.95996094 -5.439941406 13.76 9.6 0; AppleColorEmoji 16 26 20 -6.25 20 12.5 0
Verdana 16 19 16.0859375 -3.359375 11.6328125 8.7265625 0; Monaco 16 20 16 -4 12.125 8.7265625 1.3359375
system 17 20 16.43554688 -3.5859375 11.97802734 8.948242188 0; bold 17 20 16.43554688 -3.5859375 11.97802734 9.139160156 0
mono 17 20 16.43554688 -3.5859375 11.97802734 8.989746094 0; Menlo-Regular 17 20 15.77978516 -4.009277344 12.39306641 9.296875 0
Helvetica 17 17 13.09033203 -3.909667969 12.19384766 8.890136719 0; TimesNewRomanPSMT 17 19 15.14892578 -3.677246094 11.25585938 7.603515625 0.7221679688
Courier 17 17 12.81640625 -4.18359375 9.977539062 7.761230469 0; Georgia 17 20 15.58886719 -3.727050781 11.77880859 8.184570312 0
Zapfino 17 58 31.875 -25.5425415 18.87 9.35 0; PingFangSC-Regular 17 24 18.0199585 -5.779937744 14.62 10.2 0
AppleColorEmoji 17 27 20.5 -6.40625 20.5 12.8125 0; Verdana 17 21 17.09130859 -3.569335938 12.35986328 9.271972656 0
Monaco 17 21 17 -4.25 12.8828125 9.271972656 1.419433594; system 64 76 61.875 -13.5 45.09375 32.5 0
bold 64 76 61.875 -13.5 45.09375 33.5 0; mono 64 76 61.875 -13.5 45.09375 33.84375 0
Menlo-Regular 64 74 59.40625 -15.09375 46.65625 35 0; Helvetica 64 64 49.28125 -14.71875 45.90625 33.46875 0
TimesNewRomanPSMT 64 71 57.03125 -13.84375 42.375 28.625 2.71875; Courier 64 64 48.25 -15.75 37.5625 29.21875 0
Georgia 64 73 58.6875 -14.03125 44.34375 30.8125 0; Zapfino 64 216 120 -96.16015625 71.04 35.2 0
PingFangSC-Regular 64 90 67.83984375 -21.75976562 55.04 38.4 0; AppleColorEmoji 64 84 64.0001 -20.00003125 64.0001 40.0000625 0
Verdana 64 77 64.34375 -13.4375 46.53125 34.90625 0; Monaco 64 80 64 -16 48.5 34.90625 5.34375
system 96 113 92.8125 -20.25 67.640625 48.75 0; bold 96 113 92.8125 -20.25 67.640625 50.25 0
mono 96 113 92.8125 -20.25 67.640625 50.765625 0; Menlo-Regular 96 112 89.109375 -22.640625 69.984375 52.5 0
Helvetica 96 96 73.921875 -22.078125 68.859375 50.203125 0; TimesNewRomanPSMT 96 107 85.546875 -20.765625 63.5625 42.9375 4.078125
Courier 96 96 72.375 -23.625 56.34375 43.828125 0; Georgia 96 109 88.03125 -21.046875 66.515625 46.21875 0
Zapfino 96 324 180 -144.2402344 106.56 52.8 0; PingFangSC-Regular 96 135 101.7597656 -32.63964844 82.56 57.6 0
AppleColorEmoji 96 126 96.0001 -30.00003125 96.0001 60.0000625 0; Verdana 96 117 96.515625 -20.15625 69.796875 52.359375 0
Monaco 96 120 96 -24 72.75 52.359375 8.015625; system 9.75 11 9.426269531 -2.056640625 6.869750977 5.132080078 0
bold 9.75 11 9.426269531 -2.056640625 6.869750977 5.241577148 0; mono 9.75 11 9.426269531 -2.056640625 6.869750977 5.155883789 0
Menlo-Regular 9.75 11 9.050170898 -2.299438477 7.107788086 5.33203125 0; Helvetica 9.75 10 7.50769043 -2.24230957 6.993530273 5.098754883 0
TimesNewRomanPSMT 9.75 11 8.688354492 -2.109008789 6.455566406 4.360839844 0.4141845703; Courier 9.75 9 7.350585938 -2.399414062 5.722412109 4.451293945 0
Georgia 9.75 11 8.940673828 -2.137573242 6.755493164 4.694091797 0; Zapfino 9.75 33 18.28125 -14.6493988 10.8225 5.3625 0
PingFangSC-Regular 9.75 13 10.3349762 -3.314964294 8.385 5.85 0; AppleColorEmoji 9.75 16 12.1875 -3.80859375 12.1875 7.6171875 0
Verdana 9.75 12 9.802368164 -2.047119141 7.088745117 5.317749023 0; Monaco 9.75 12 9.75 -2.4375 7.388671875 5.317749023 0.8140869141
system 20.5 24 19.81933594 -4.32421875 14.4440918 10.67041016 0; bold 20.5 24 19.81933594 -4.32421875 14.4440918 10.93066406 0
mono 20.5 24 19.81933594 -4.32421875 14.4440918 10.84057617 0; Menlo-Regular 20.5 24 19.02856445 -4.834716797 14.94458008 11.2109375 0
Helvetica 20.5 21 15.78540039 -4.714599609 14.7043457 10.72045898 0; TimesNewRomanPSMT 20.5 22 18.26782227 -4.434326172 13.57324219 9.168945312 0.8708496094
Courier 20.5 20 15.45507812 -5.044921875 12.03173828 9.359130859 0; Georgia 20.5 23 18.79833984 -4.494384766 14.20385742 9.869628906 0
Zapfino 20.5 69 38.4375 -30.80130005 22.755 11.275 0; PingFangSC-Regular 20.5 29 21.72994995 -6.969924927 17.63 12.3 0
AppleColorEmoji 20.5 29 22.25 -6.953125 22.25 13.90625 0; Verdana 20.5 25 20.61010742 -4.304199219 14.90454102 11.1809082 0
Monaco 20.5 26 20.5 -5.125 15.53515625 11.1809082 1.711669922; system 33.33 39 32.22333984 -7.030546875 23.48397949 16.92539062 0
bold 33.33 39 32.22333984 -7.030546875 23.48397949 17.44617187 0; mono 33.33 39 32.22333984 -7.030546875 23.48397949 17.62519043 0
Menlo-Regular 33.33 39 30.93766113 -7.860541992 24.2977002 18.22734375 0; Helvetica 33.33 34 25.66475098 -7.665249023 23.90711426 17.42989746 0
TimesNewRomanPSMT 33.33 37 29.70080566 -7.20956543 22.06810547 14.90736328 1.415874023; Courier 33.33 33 25.12769531 -8.202304687 19.5618457 15.21657715 0
Georgia 33.33 38 30.56334961 -7.307211914 23.09339355 16.04657227 0; Zapfino 33.33 112 62.49375 -50.07840637 36.9963 18.3315 0
PingFangSC-Regular 33.33 46 35.32971863 -11.33207794 28.6638 19.998 0; AppleColorEmoji 33.33 43 33.3301 -10.41565625 33.3301 20.8313125 0
Verdana 33.33 41 33.50901855 -6.997998047 24.23260254 18.17852051 0; Monaco 33.33 41 33.33 -8.3325 25.25789062 18.17852051 2.782924805
"""

// Font, size, then the height of `H` as `size()` gives it, the top of its bounding rectangle measured without the
// line fragment origin, and the rows of `H` drawn at (10, 20).
private let drawnLines = """
system 6 8 -2 21-25; bold 6 8 -2 21-25; mono 6 8 -2 21-25; Menlo-Regular 6 7 -1 21-25; Helvetica 6 7 -1 21-25
Helvetica-Bold 6 7 -1 21-25; TimesNewRomanPSMT 6 6 -1 20-24; Courier 6 7 -1 22-25; Georgia 6 7 -1 21-25; Zapfino 6 20 -9 23-31
HiraginoSans-W3 6 6 -1 20-24; Monaco 6 8 -2 21-25; Palatino-Roman 6 8 -2 21-25; Didot 6 10 -2 23-27; system 10 13 -3 22-29
bold 10 13 -3 22-29; mono 10 13 -3 22-29; Menlo-Regular 10 11 -2 21-28; Helvetica 10 12 -2 22-29; Helvetica-Bold 10 12 -2 22-29
TimesNewRomanPSMT 10 11 -2 22-28; Courier 10 12 -2 24-29; Georgia 10 11 -2 22-28; Zapfino 10 34 -15 25-39; HiraginoSans-W3 10 10 -1 21-28
Monaco 10 13 -3 22-29; Palatino-Roman 10 13 -3 23-29; Didot 10 14 -3 23-30; system 12 15 -3 23-31; bold 12 15 -3 23-31
mono 12 15 -3 23-31; Menlo-Regular 12 14 -3 22-30; Helvetica 12 14 -3 22-30; Helvetica-Bold 12 14 -3 22-30; TimesNewRomanPSMT 12 14 -3 22-30
Courier 12 14 -3 23-30; Georgia 12 14 -3 22-30; Zapfino 12 41 -18 27-43; HiraginoSans-W3 12 12 -1 21-30; Monaco 12 15 -3 23-31
Palatino-Roman 12 16 -3 24-32; Didot 12 18 -4 25-33; system 13 16 -3 23-32; bold 13 16 -3 23-32; mono 13 16 -3 23-32
Menlo-Regular 13 15 -3 22-31; Helvetica 13 16 -3 23-32; Helvetica-Bold 13 16 -3 23-32; TimesNewRomanPSMT 13 15 -3 23-31; Courier 13 16 -3 25-32
Georgia 13 15 -3 22-31; Zapfino 13 44 -20 27-44; HiraginoSans-W3 13 13 -2 21-30; Monaco 13 16 -3 23-32; Palatino-Roman 13 18 -4 25-33
Didot 13 19 -4 25-34; system 15 19 -4 24-34; bold 15 19 -4 24-34; mono 15 19 -4 24-34; Menlo-Regular 15 18 -4 22-33
Helvetica 15 18 -3 24-34; Helvetica-Bold 15 18 -3 24-34; TimesNewRomanPSMT 15 16 -3 23-32; Courier 15 18 -4 25-33; Georgia 15 17 -3 23-33
Zapfino 15 51 -23 28-48; HiraginoSans-W3 15 15 -2 21-32; Monaco 15 19 -4 23-34; Palatino-Roman 15 19 -4 25-34; Didot 15 22 -4 27-37
system 16 19 -4 23-34; bold 16 19 -4 23-34; mono 16 19 -4 23-34; Menlo-Regular 16 19 -4 23-34; Helvetica 16 19 -4 23-34
Helvetica-Bold 16 19 -4 23-34; TimesNewRomanPSMT 16 17 -3 23-33; Courier 16 19 -4 25-34; Georgia 16 19 -4 23-34; Zapfino 16 54 -24 29-50
HiraginoSans-W3 16 16 -2 21-33; Monaco 16 20 -4 23-35; Palatino-Roman 16 20 -4 24-35; Didot 16 24 -5 27-38; system 17 20 -4 23-35
bold 17 20 -4 23-35; mono 17 20 -4 24-35; Menlo-Regular 17 20 -4 23-35; Helvetica 17 20 -4 23-35; Helvetica-Bold 17 20 -4 23-35
TimesNewRomanPSMT 17 19 -4 23-34; Courier 17 20 -4 26-35; Georgia 17 20 -4 24-35; Zapfino 17 58 -26 30-52; HiraginoSans-W3 17 17 -2 21-34
Monaco 17 21 -4 24-36; Palatino-Roman 17 23 -5 26-37; Didot 17 25 -5 27-39; system 20 24 -5 24-38; bold 20 24 -5 24-38
mono 20 24 -5 24-38; Menlo-Regular 20 24 -5 24-38; Helvetica 20 24 -5 24-38; Helvetica-Bold 20 24 -5 24-38; TimesNewRomanPSMT 20 22 -4 24-37
Courier 20 24 -5 27-38; Georgia 20 22 -4 23-37; Zapfino 20 68 -30 32-58; HiraginoSans-W3 20 20 -2 22-37; Monaco 20 25 -5 24-39
Palatino-Roman 20 26 -6 25-39; Didot 20 30 -6 29-43; system 21 25 -5 24-39; bold 21 25 -5 24-39; mono 21 25 -5 24-39
Menlo-Regular 21 24 -5 23-38; Helvetica 21 25 -5 24-39; Helvetica-Bold 21 25 -5 24-39; TimesNewRomanPSMT 21 24 -5 24-38; Courier 21 25 -5 27-39
Georgia 21 24 -5 24-38; Zapfino 21 71 -32 31-59; HiraginoSans-W3 21 21 -3 21-37; Monaco 21 26 -5 24-40; Palatino-Roman 21 28 -6 27-41
Didot 21 26 -6 24-39; system 22 26 -5 25-40; bold 22 26 -5 25-40; mono 22 26 -5 25-40; Menlo-Regular 22 25 -5 23-39
Helvetica 22 26 -5 24-40; Helvetica-Bold 22 26 -5 24-40; TimesNewRomanPSMT 22 25 -5 25-39; Courier 22 26 -5 28-40; Georgia 22 25 -5 24-39
Zapfino 22 74 -33 32-61; HiraginoSans-W3 22 22 -3 21-38; Monaco 22 28 -6 25-41; Palatino-Roman 22 29 -6 27-42; Didot 22 28 -7 25-40
system 25 29 -5 26-43; bold 25 29 -5 26-43; mono 25 29 -5 26-43; Menlo-Regular 25 29 -6 24-42; Helvetica 25 30 -6 25-43
Helvetica-Bold 25 30 -6 25-43; TimesNewRomanPSMT 25 27 -5 25-41; Courier 25 30 -6 29-43; Georgia 25 28 -5 25-42; Zapfino 25 85 -38 34-67
HiraginoSans-W3 25 25 -3 22-41; Monaco 25 31 -6 25-44; Palatino-Roman 25 34 -7 29-46; Didot 25 31 -7 25-43; system 26 30 -5 26-44
bold 26 30 -5 26-44; mono 26 30 -5 26-44; Menlo-Regular 26 30 -6 24-43; Helvetica 26 31 -6 26-44; Helvetica-Bold 26 31 -6 25-44
TimesNewRomanPSMT 26 29 -6 25-42; Courier 26 31 -6 29-44; Georgia 26 30 -6 25-43; Zapfino 26 88 -39 35-69; HiraginoSans-W3 26 26 -3 22-42
Monaco 26 33 -7 25-45; Palatino-Roman 26 34 -7 28-46; Didot 26 32 -8 25-43; system 30 35 -6 27-48; bold 30 35 -6 27-48
mono 30 35 -6 27-48; Menlo-Regular 30 35 -7 25-47; Helvetica 30 36 -7 27-48; Helvetica-Bold 30 36 -7 27-48; TimesNewRomanPSMT 30 33 -6 26-46
Courier 30 36 -7 31-48; Georgia 30 35 -7 26-47; Zapfino 30 101 -45 37-76; HiraginoSans-W3 30 30 -4 22-45; Monaco 30 38 -8 26-49
Palatino-Roman 30 40 -8 30-51; Didot 30 37 -9 26-47; system 35 41 -7 28-53; bold 35 41 -7 28-53; mono 35 41 -7 28-53
Menlo-Regular 35 40 -8 26-51; Helvetica 35 42 -8 28-53; Helvetica-Bold 35 42 -8 28-53; TimesNewRomanPSMT 35 39 -8 27-50; Courier 35 42 -9 32-52
Georgia 35 40 -8 27-51; Zapfino 35 119 -53 40-86; HiraginoSans-W3 35 35 -4 23-50; Monaco 35 44 -9 28-54; Palatino-Roman 35 47 -10 32-56
Didot 35 43 -10 27-52; system 40 47 -8 30-58; bold 40 47 -8 30-58; mono 40 47 -8 30-58; Menlo-Regular 40 46 -9 27-56
Helvetica 40 48 -9 29-58; Helvetica-Bold 40 48 -9 29-58; TimesNewRomanPSMT 40 45 -9 29-55; Courier 40 48 -10 34-57; Georgia 40 46 -9 28-56
Zapfino 40 135 -60 43-96; HiraginoSans-W3 40 40 -5 23-54; Monaco 40 50 -10 29-59; Palatino-Roman 40 53 -11 33-61; Didot 40 50 -12 29-57
system 45 53 -9 31-63; bold 45 53 -9 31-63; mono 45 53 -9 31-63; Menlo-Regular 45 53 -11 28-61; Helvetica 45 54 -10 31-63
Helvetica-Bold 45 54 -10 31-63; TimesNewRomanPSMT 45 50 -10 29-59; Courier 45 54 -11 36-62; Georgia 45 51 -10 29-60; Zapfino 45 152 -68 45-105
HiraginoSans-W3 45 45 -5 25-59; Monaco 45 56 -11 30-64; Palatino-Roman 45 59 -12 35-66; Didot 45 55 -13 29-61; system 12.5 15 -3 23-31
bold 12.5 15 -3 23-31; mono 12.5 15 -3 23-31; Menlo-Regular 12.5 15 -3 22-31; Helvetica 12.5 16 -3 23-32; Helvetica-Bold 12.5 16 -3 23-32
TimesNewRomanPSMT 12.5 14 -3 22-30; Courier 12.5 14 -3 23-30; Georgia 12.5 14 -3 22-30; Zapfino 12.5 42 -19 26-43; HiraginoSans-W3 12.5 13 -2 21-30
Monaco 12.5 16 -3 23-32; Palatino-Roman 12.5 16 -3 24-32; Didot 12.5 19 -4 25-34; system 20.5 25 -5 25-39; bold 20.5 25 -5 25-39
mono 20.5 25 -5 25-39; Menlo-Regular 20.5 24 -5 23-38; Helvetica 20.5 25 -5 25-39; Helvetica-Bold 20.5 25 -5 25-39; TimesNewRomanPSMT 20.5 22 -4 24-37
Courier 20.5 24 -5 26-38; Georgia 20.5 23 -4 24-38; Zapfino 20.5 69 -31 31-58; HiraginoSans-W3 20.5 20 -2 22-37; Monaco 20.5 26 -5 25-40
Palatino-Roman 20.5 28 -6 27-41; Didot 20.5 30 -6 29-43
"""

// Font, size, then the heights of one, two and three lines measured with the line fragment origin, and the rows of
// three lines of `H` drawn in a rectangle from (10, 20).
private let drawnParagraphs = """
system 10 13 26 39 22-29,35-42,48-55; Menlo-Regular 10 11 22 33 21-28,32-39,43-50
Helvetica 10 12 24 36 22-29,34-41,46-53; TimesNewRomanPSMT 10 11 22 33 22-28,33-39,44-50
Courier 10 12 24 36 24-29,36-41,48-53; HiraginoSans-W3 10 10 20 30 21-28,31-38,41-48
system 12 15 30 45 23-31,38-46,53-61; Menlo-Regular 12 14 28 42 22-30,36-44,50-58
Helvetica 12 14 28 42 22-30,36-44,50-58; TimesNewRomanPSMT 12 14 28 42 22-30,36-44,50-58
Courier 12 14 28 42 23-30,37-44,51-58; HiraginoSans-W3 12 12 24 36 21-30,33-42,45-54
system 16 19 38 57 23-34,42-53,61-72; Menlo-Regular 16 19 38 57 23-34,42-53,61-72
Helvetica 16 19 38 57 23-34,42-53,61-72; TimesNewRomanPSMT 16 17 34 51 23-33,40-50,57-67
Courier 16 19 38 57 25-34,44-53,63-72; HiraginoSans-W3 16 16 32 48 21-33,37-49,53-65
system 17 20 40 60 23-35,43-55,63-75; Menlo-Regular 17 20 40 60 23-35,43-55,63-75
Helvetica 17 20 40 60 23-35,43-55,63-75; TimesNewRomanPSMT 17 19 38 57 23-34,42-53,61-72
Courier 17 20 40 60 26-35,46-55,66-75; HiraginoSans-W3 17 17 34 51 21-34,38-51,55-68
system 21 25 50 75 24-39,49-64,74-89; Menlo-Regular 21 24 48 72 23-38,47-62,71-86
Helvetica 21 25 50 75 24-39,49-64,74-89; TimesNewRomanPSMT 21 24 48 72 24-38,48-62,72-86
Courier 21 25 50 75 27-39,52-64,77-89; HiraginoSans-W3 21 21 42 63 21-37,42-58,63-79
system 25 29 58 87 26-43,55-72,84-101; Menlo-Regular 25 29 58 87 24-42,53-71,82-100
Helvetica 25 30 60 90 25-43,55-73,85-103; TimesNewRomanPSMT 25 27 54 81 25-41,52-68,79-95
Courier 25 30 60 90 29-43,59-73,89-103; HiraginoSans-W3 25 25 50 75 22-41,47-66,72-91
system 30 35 70 105 27-48,62-83,97-118; Menlo-Regular 30 35 70 105 25-47,60-82,95-117
Helvetica 30 36 72 108 27-48,63-84,99-120; TimesNewRomanPSMT 30 33 66 99 26-46,59-79,92-112
Courier 30 36 72 108 31-48,67-84,103-120; HiraginoSans-W3 30 30 60 90 22-45,52-75,82-105
system 21.1 24 48 72 24-39,48-63,72-87; Menlo-Regular 21.1 25 50 75 24-39,49-64,74-89
Helvetica 21.1 25 50 75 24-39,49-64,74-89; TimesNewRomanPSMT 21.1 24 48 72 24-38,48-62,72-86
Courier 21.1 25 50 75 27-39,52-64,77-89; HiraginoSans-W3 21.1 22 44 66 22-38,44-60,66-82
"""

// Font, size, then the height of a layout manager's line fragment and how far below its top the glyphs stand.
private let managedLines = """
system 10 13 10; bold 10 13 10; Menlo-Regular 10 11 9; Helvetica 10 12 10; TimesNewRomanPSMT 10 11.42480469 9; Courier 10 12 10
Georgia 10 11 9; HiraginoSans-W3 10 15.00001013 9; Monaco 10 13.83496094 10; system 12 15 12; bold 12 15 12; Menlo-Regular 12 14 11
Helvetica 12 14 11; TimesNewRomanPSMT 12 14.50976562 11; Courier 12 14 11; Georgia 12 14 11; HiraginoSans-W3 12 18.00001216 11; Monaco 12 16.00195312 12
system 16 19 15; bold 16 19 15; Menlo-Regular 16 19 15; Helvetica 16 19 15; TimesNewRomanPSMT 16 17.6796875 14; Courier 16 19 15
Georgia 16 19 15; HiraginoSans-W3 16 24.00001621 14; Monaco 16 21.3359375 16; system 17 20 16; bold 17 20 16; Menlo-Regular 17 20 16
Helvetica 17 20 16; TimesNewRomanPSMT 17 19.72216797 15; Courier 17 20 16; Georgia 17 20 16; HiraginoSans-W3 17 25.50001723 15; Monaco 17 22.41943359 17
system 21 25 20; bold 21 25 20; Menlo-Regular 21 24 19; Helvetica 21 25 20; TimesNewRomanPSMT 21 24.89208984 19; Courier 21 25 20
Georgia 21 24 19; HiraginoSans-W3 21 31.50002128 18; Monaco 21 27.75341797 21; system 25 29 24; bold 25 29 24; Menlo-Regular 25 29 23
Helvetica 25 30 24; TimesNewRomanPSMT 25 28.06201172 22; Courier 25 30 24; Georgia 25 28 23; HiraginoSans-W3 25 37.50002533 22; Monaco 25 33.08740234 25
system 40 47 39; bold 40 47 39; Menlo-Regular 40 46 37; Helvetica 40 48 39; TimesNewRomanPSMT 40 46.69921875 36; Courier 40 48 38
Georgia 40 46 37; HiraginoSans-W3 40 60.00004053 35; Monaco 40 53.33984375 40
"""

// Font, size, then a label's fitting height for `Hx`, the rows of that text drawn in bounds 120 high, the fitting
// height of three lines and their rows in bounds 300 high.
private let labelLines = """
system 8 10 57-62 30 137-142,147-152,157-162; system 10 13 56-63 39 133-140,146-153,159-166
system 13 16 55-64 48 129-138,145-154,161-170; system 15 19 55-65 57 126-136,145-155,164-174
system 16 19 54-65 57 125-136,144-155,163-174; system 17 20 53-65 60 123-135,143-155,163-175
system 20 24 52-66 72 118-132,142-156,166-180; system 21 25 52-67 75 117-132,142-157,167-182
system 22 26 52-67 78 116-131,142-157,168-183; system 25 29 52-69 87 113-130,142-159,171-188
system 30 35 50-71 105 105-126,140-161,175-196; system 13.5 16 55-64 48 129-138,145-154,161-170
bold 8 10 57-62 30 137-142,147-152,157-162; bold 10 13 56-63 39 133-140,146-153,159-166
bold 13 16 55-64 48 129-138,145-154,161-170; bold 15 19 55-65 57 126-136,145-155,164-174
bold 16 19 54-65 57 125-136,144-155,163-174; bold 17 20 53-65 60 123-135,143-155,163-175
bold 20 24 52-66 72 118-132,142-156,166-180; bold 21 25 52-67 75 117-132,142-157,167-182
bold 22 26 52-67 78 116-131,142-157,168-183; bold 25 29 52-69 87 113-130,142-159,171-188
bold 30 35 50-71 105 105-126,140-161,175-196; bold 13.5 16 55-64 48 129-138,145-154,161-170
Helvetica 8 10 57-62 30 137-142,147-152,157-162; Helvetica 10 12 56-63 36 134-141,146-153,158-165
Helvetica 13 16 55-64 48 129-138,145-154,161-170; Helvetica 15 18 55-65 54 127-137,145-155,163-173
Helvetica 16 19 54-65 57 125-136,144-155,163-174; Helvetica 17 20 53-65 60 123-135,143-155,163-175
Helvetica 20 24 52-66 72 118-132,142-156,166-180; Helvetica 21 25 52-67 75 117-132,142-157,167-182
Helvetica 22 26 51-67 78 115-131,141-157,167-183; Helvetica 25 30 50-68 90 110-128,140-158,170-188
Helvetica 30 36 49-70 108 103-124,139-160,175-196; Helvetica 13.5 16 55-64 48 129-138,145-154,161-170
Menlo-Regular 8 9 56-62 27 137-143,146-152,155-161; Menlo-Regular 10 11 56-63 33 135-142,146-153,157-164
Menlo-Regular 13 15 55-64 45 130-139,145-154,160-169; Menlo-Regular 15 18 53-64 54 125-136,143-154,161-172
Menlo-Regular 16 19 54-65 57 125-136,144-155,163-174; Menlo-Regular 17 20 53-65 60 123-135,143-155,163-175
Menlo-Regular 20 24 52-66 72 118-132,142-156,166-180; Menlo-Regular 21 24 51-66 72 117-132,141-156,165-180
Menlo-Regular 22 25 51-67 75 116-132,141-157,166-182; Menlo-Regular 25 29 50-68 87 111-129,140-158,169-187
Menlo-Regular 30 35 48-70 105 103-125,138-160,173-195; Menlo-Regular 13.5 16 55-64 48 129-138,145-154,161-170
TimesNewRomanPSMT 8 9 57-62 27 138-143,147-152,156-161; TimesNewRomanPSMT 10 11 57-63 33 136-142,147-153,158-164
TimesNewRomanPSMT 13 15 56-64 45 131-139,146-154,161-169; TimesNewRomanPSMT 15 16 55-64 48 129-138,145-154,161-170
TimesNewRomanPSMT 16 17 55-65 51 128-138,145-155,162-172; TimesNewRomanPSMT 17 19 54-65 57 125-136,144-155,163-174
TimesNewRomanPSMT 20 22 53-66 66 121-134,143-156,165-178; TimesNewRomanPSMT 21 24 52-66 72 118-132,142-156,166-180
TimesNewRomanPSMT 22 25 53-67 75 118-132,143-157,168-182; TimesNewRomanPSMT 25 27 52-68 81 115-131,142-158,169-185
TimesNewRomanPSMT 30 33 50-70 99 107-127,140-160,173-193; TimesNewRomanPSMT 13.5 15 55-64 45 130-139,145-154,160-169
Courier 8 10 58-62 30 138-142,148-152,158-162; Courier 10 12 58-63 36 136-141,148-153,160-165
Courier 13 16 57-64 48 131-138,147-154,163-170; Courier 15 18 56-64 54 128-136,146-154,164-172
Courier 16 19 56-65 57 127-136,146-155,165-174; Courier 17 20 56-65 60 126-135,146-155,166-175
Courier 20 24 55-66 72 121-132,145-156,169-180; Courier 21 25 55-67 75 120-132,145-157,170-182
Courier 22 26 55-67 78 119-131,145-157,171-183; Courier 25 30 54-68 90 114-128,144-158,174-188
Courier 30 36 53-70 108 107-124,143-160,179-196; Courier 13.5 16 57-64 48 131-138,147-154,163-170
Georgia 8 9 56-62 27 137-143,146-152,155-161; Georgia 10 11 57-63 33 136-142,147-153,158-164
Georgia 13 15 55-64 45 130-139,145-154,160-169; Georgia 15 17 55-65 51 128-138,145-155,162-172
Georgia 16 19 54-65 57 125-136,144-155,163-174; Georgia 17 20 54-65 60 124-135,144-155,164-175
Georgia 20 22 52-66 66 120-134,142-156,164-178; Georgia 21 24 52-66 72 118-132,142-156,166-180
Georgia 22 25 52-67 75 117-132,142-157,167-182; Georgia 25 28 51-68 84 113-130,141-158,169-186
Georgia 30 35 49-70 105 104-125,139-160,174-195; Georgia 13.5 15 55-64 45 130-139,145-154,160-169
"""

// Font, size, then a field's intrinsic height without a border and with a rounded one, and the rows of its text and
// of its placeholder, `Hx` both, in bounds 60 high.
private let fieldLines = """
system 8 11.5 34 27-32 27-32; system 10 14.5 34 26-33 26-33; system 13 17.5 34 25-34 25-34
system 15 20.5 34 25-35 25-35; system 16 20.5 34 24-35 24-35; system 17 21.5 34 23-35 24-35
system 20 25.5 34 23-37 22-36; system 21 26.5 34.5 22-37 22-37; system 22 27.5 35.5 22-37 22-37
system 25 30.5 38.5 22-39 22-39; system 30 36.5 44.5 20-41 20-41; system 13.5 17.5 34 25-34 25-34
bold 8 11.5 34 27-32 27-32; bold 10 14.5 34 26-33 26-33; bold 13 17.5 34 25-34 26-34
bold 15 20.5 34 25-35 25-35; bold 16 20.5 34 24-35 24-35; bold 17 21.5 34 23-35 23-35
bold 20 25.5 34 23-37 22-36; bold 21 26.5 34.5 22-37 22-37; bold 22 27.5 35.5 22-37 22-37
bold 25 30.5 38.5 22-39 22-39; bold 30 36.5 44.5 20-41 20-41; bold 13.5 17.5 34 25-34 25-34
Helvetica 8 11.5 34 28-33 27-32; Helvetica 10 13.5 34 27-34 26-33; Helvetica 13 17.5 34 27-36 25-34
Helvetica 15 19.5 34 27-37 25-35; Helvetica 16 20.5 34 25-36 24-35; Helvetica 17 21.5 34 25-37 24-35
Helvetica 20 25.5 34 24-38 22-36; Helvetica 21 26.5 34.5 24-39 22-37; Helvetica 22 27.5 35.5 23-39 21-37
Helvetica 25 31.5 39.5 23-41 20-38; Helvetica 30 37.5 45.5 22-43 19-40; Helvetica 13.5 17.5 34 27-36 25-34
Menlo-Regular 8 10.5 34 26-32 26-32; Menlo-Regular 10 12.5 34 26-33 26-33; Menlo-Regular 13 16.5 34 25-34 25-34
Menlo-Regular 15 19.5 34 23-34 23-34; Menlo-Regular 16 20.5 34 24-35 24-35; Menlo-Regular 17 21.5 34 23-35 23-35
Menlo-Regular 20 25.5 34 22-36 22-36; Menlo-Regular 21 25.5 34 21-36 21-36; Menlo-Regular 22 26.5 34.5 21-37 21-37
Menlo-Regular 25 30.5 38.5 20-38 20-38; Menlo-Regular 30 36.5 44.5 18-40 18-40; Menlo-Regular 13.5 17.5 34 25-34 25-34
TimesNewRomanPSMT 8 10.5 34 27-32 27-32; TimesNewRomanPSMT 10 12.5 34 27-33 27-33; TimesNewRomanPSMT 13 16.5 34 26-34 26-34
TimesNewRomanPSMT 15 17.5 34 25-34 25-34; TimesNewRomanPSMT 16 18.5 34 25-35 25-35; TimesNewRomanPSMT 17 20.5 34 24-35 24-35
TimesNewRomanPSMT 20 23.5 34 23-36 23-36; TimesNewRomanPSMT 21 25.5 34 22-36 22-36; TimesNewRomanPSMT 22 26.5 34.5 23-37 23-37
TimesNewRomanPSMT 25 28.5 36.5 22-38 22-38; TimesNewRomanPSMT 30 34.5 42.5 20-40 20-40; TimesNewRomanPSMT 13.5 16.5 34 25-34 25-34
Courier 8 11.5 34 29-33 28-32; Courier 10 13.5 34 29-34 28-33; Courier 13 17.5 34 29-36 27-34
Courier 15 19.5 34 28-36 26-34; Courier 16 20.5 34 27-36 26-35; Courier 17 21.5 34 28-37 26-35
Courier 20 25.5 34 27-38 25-36; Courier 21 26.5 34.5 27-39 25-37; Courier 22 27.5 35.5 27-39 25-37
Courier 25 31.5 39.5 27-41 24-38; Courier 30 37.5 45.5 26-43 23-40; Courier 13.5 17.5 34 29-36 27-34
Georgia 8 10.5 34 26-32 26-32; Georgia 10 12.5 34 27-33 27-33; Georgia 13 16.5 34 25-34 25-34
Georgia 15 18.5 34 25-35 25-35; Georgia 16 20.5 34 24-35 24-35; Georgia 17 21.5 34 24-35 24-35
Georgia 20 23.5 34 22-36 22-36; Georgia 21 25.5 34 22-36 22-36; Georgia 22 26.5 34.5 22-37 22-37
Georgia 25 29.5 37.5 21-38 21-38; Georgia 30 36.5 44.5 19-40 19-40; Georgia 13.5 16.5 34 25-34 25-34
"""

// Font, size, then the height a text view fits one line and two lines in.
private let textViewLines = """
system 8 26 36; system 10 28 40; system 13 32 48; system 15 34 52; system 16 34 52; system 17 36 56; system 20 39 62
system 21 40 64; system 22 42 68; system 25 45 74; system 30 51 86; system 13.5 32 48; bold 8 26 36; bold 10 28 40
bold 13 32 48; bold 15 34 52; bold 16 34 52; bold 17 36 56; bold 20 39 62; bold 21 40 64; bold 22 42 68
bold 25 45 74; bold 30 51 86; bold 13.5 32 48; Helvetica 8 26 36; Helvetica 10 28 40; Helvetica 13 32 48; Helvetica 15 34 52
Helvetica 16 35 54; Helvetica 17 36 56; Helvetica 20 40 64; Helvetica 21 41 66; Helvetica 22 42 68; Helvetica 25 46 76; Helvetica 30 52 88
Helvetica 13.5 32 48; Menlo-Regular 8 25 34; Menlo-Regular 10 27 38; Menlo-Regular 13 31 46; Menlo-Regular 15 34 52; Menlo-Regular 16 35 54; Menlo-Regular 17 36 56
Menlo-Regular 20 40 64; Menlo-Regular 21 40 64; Menlo-Regular 22 41 66; Menlo-Regular 25 45 74; Menlo-Regular 30 51 86; Menlo-Regular 13.5 32 48; TimesNewRomanPSMT 8 25.5 35
TimesNewRomanPSMT 10 27.5 39; TimesNewRomanPSMT 13 32 47.5; TimesNewRomanPSMT 15 33 49.5; TimesNewRomanPSMT 16 34 51.5; TimesNewRomanPSMT 17 36 55.5; TimesNewRomanPSMT 20 39 62; TimesNewRomanPSMT 21 41 66
TimesNewRomanPSMT 22 42 68; TimesNewRomanPSMT 25 44.5 72.5; TimesNewRomanPSMT 30 50.5 85; TimesNewRomanPSMT 13.5 32 47.5; Courier 8 26 36; Courier 10 28 40; Courier 13 32 48
Courier 15 34 52; Courier 16 35 54; Courier 17 36 56; Courier 20 40 64; Courier 21 41 66; Courier 22 42 68; Courier 25 46 76
Courier 30 52 88; Courier 13.5 32 48; Georgia 8 25 34; Georgia 10 27 38; Georgia 13 31 46; Georgia 15 33 50; Georgia 16 35 54
Georgia 17 36 56; Georgia 20 38 60; Georgia 21 40 64; Georgia 22 41 66; Georgia 25 44 72; Georgia 30 51 86; Georgia 13.5 31 46
"""

// Font, size, then the intrinsic height of a system button titled `Hx`, and the top and height of the title rectangle
// of a custom button 50 points high.
private let buttonLines = """
system 8 22 20 10; system 10 25 18.5 13; system 13 28 17 16; system 15 31 15.5 19; system 16 31 15.5 19
system 17 32 15 20; system 20 36 13 24; system 21 37 12.5 25; system 22 38 12 26; system 25 41 10.5 29
system 30 47 7.5 35; system 13.5 28 17 16; bold 8 22 20 10; bold 10 25 18.5 13; bold 13 28 17 16
bold 15 31 15.5 19; bold 16 31 15.5 19; bold 17 32 15 20; bold 20 36 13 24; bold 21 37 12.5 25
bold 22 38 12 26; bold 25 41 10.5 29; bold 30 47 7.5 35; bold 13.5 28 17 16; Helvetica 8 22 20 10
Helvetica 10 24 19 12; Helvetica 13 28 17 16; Helvetica 15 30 16 18; Helvetica 16 31 15.5 19; Helvetica 17 32 15 20
Helvetica 20 36 13 24; Helvetica 21 37 12.5 25; Helvetica 22 38 12 26; Helvetica 25 42 10 30; Helvetica 30 48 7 36
Helvetica 13.5 28 17 16; Menlo-Regular 8 21 20.5 9; Menlo-Regular 10 23 19.5 11; Menlo-Regular 13 27 17.5 15; Menlo-Regular 15 30 16 18
Menlo-Regular 16 31 15.5 19; Menlo-Regular 17 32 15 20; Menlo-Regular 20 36 13 24; Menlo-Regular 21 36 13 24; Menlo-Regular 22 37 12.5 25
Menlo-Regular 25 41 10.5 29; Menlo-Regular 30 47 7.5 35; Menlo-Regular 13.5 28 17 16; TimesNewRomanPSMT 8 21 20.5 9; TimesNewRomanPSMT 10 23 19.5 11
TimesNewRomanPSMT 13 27 17.5 15; TimesNewRomanPSMT 15 28 17 16; TimesNewRomanPSMT 16 29 16.5 17; TimesNewRomanPSMT 17 31 15.5 19; TimesNewRomanPSMT 20 34 14 22
TimesNewRomanPSMT 21 36 13 24; TimesNewRomanPSMT 22 37 12.5 25; TimesNewRomanPSMT 25 39 11.5 27; TimesNewRomanPSMT 30 45 8.5 33; TimesNewRomanPSMT 13.5 27 17.5 15
Courier 8 22 20 10; Courier 10 24 19 12; Courier 13 28 17 16; Courier 15 30 16 18; Courier 16 31 15.5 19
Courier 17 32 15 20; Courier 20 36 13 24; Courier 21 37 12.5 25; Courier 22 38 12 26; Courier 25 42 10 30
Courier 30 48 7 36; Courier 13.5 28 17 16; Georgia 8 21 20.5 9; Georgia 10 23 19.5 11; Georgia 13 27 17.5 15
Georgia 15 29 16.5 17; Georgia 16 31 15.5 19; Georgia 17 32 15 20; Georgia 20 34 14 22; Georgia 21 36 13 24
Georgia 22 37 12.5 25; Georgia 25 40 11 28; Georgia 30 47 7.5 35; Georgia 13.5 27 17.5 15
"""

// Font, size, then the height of the text label of a subtitle cell.
private let cellLines = """
system 8 10; system 10 13; system 13 16; system 15 19; system 16 19; system 17 20; system 20 24; system 21 25
system 22 26; system 25 29; system 30 35; system 13.5 16; bold 8 10; bold 10 13; bold 13 16; bold 15 19
bold 16 19; bold 17 20; bold 20 24; bold 21 25; bold 22 26; bold 25 29; bold 30 35; bold 13.5 16
Helvetica 8 10; Helvetica 10 12; Helvetica 13 16; Helvetica 15 18; Helvetica 16 19; Helvetica 17 20; Helvetica 20 24; Helvetica 21 25
Helvetica 22 26; Helvetica 25 30; Helvetica 30 36; Helvetica 13.5 16; Menlo-Regular 8 9; Menlo-Regular 10 11; Menlo-Regular 13 15; Menlo-Regular 15 18
Menlo-Regular 16 19; Menlo-Regular 17 20; Menlo-Regular 20 24; Menlo-Regular 21 24; Menlo-Regular 22 25; Menlo-Regular 25 29; Menlo-Regular 30 35; Menlo-Regular 13.5 16
TimesNewRomanPSMT 8 9; TimesNewRomanPSMT 10 11; TimesNewRomanPSMT 13 15; TimesNewRomanPSMT 15 16; TimesNewRomanPSMT 16 17; TimesNewRomanPSMT 17 19; TimesNewRomanPSMT 20 22; TimesNewRomanPSMT 21 24
TimesNewRomanPSMT 22 25; TimesNewRomanPSMT 25 27; TimesNewRomanPSMT 30 33; TimesNewRomanPSMT 13.5 15; Courier 8 10; Courier 10 12; Courier 13 16; Courier 15 18
Courier 16 19; Courier 17 20; Courier 20 24; Courier 21 25; Courier 22 26; Courier 25 30; Courier 30 36; Courier 13.5 16
Georgia 8 9; Georgia 10 11; Georgia 13 15; Georgia 15 17; Georgia 16 19; Georgia 17 20; Georgia 20 22; Georgia 21 24
Georgia 22 25; Georgia 25 28; Georgia 30 35; Georgia 13.5 15
"""

@MainActor func runFontMetricsTests() {
    runFontLineHeightTests()
    runDrawnLineTests()
    runManagedLineTests()
    runViewLineTests()
    runTextRoomTests()
    runPlaceholderLineTests()
    runTextStyleLineTests()
    runUntitledButtonTests()
    runEmptyTextViewTests()
    runPixelEdgeTests()
    runSecurePlaceholderTests()
    runStandInFontTests()
}

@MainActor private func runFontLineHeightTests() {
    let rows = tableRows(fontMetrics, count: 130)
    for (name, size, font, fields) in rows {
        let got = [font.lineHeight, font.ascender, font.descender, font.capHeight, font.xHeight, font.leading]
        for (index, what) in ["lineHeight", "ascender", "descender", "capHeight", "xHeight", "leading"].enumerated() {
            check(close(got[index], number(fields[index])), "\(what) of \(name) at \(size) points is \(fields[index]): \(got[index])")
        }
        // The rule: the ascent and the descent, each to the nearest whole point.
        check(font.lineHeight == font.ascender.rounded() + (-font.descender).rounded(), "the line height of \(name) at \(size) points is its rounded ascent and descent: \(font.lineHeight)")
    }
}

@MainActor private func runDrawnLineTests() {
    for (name, size, font, fields) in tableRows(drawnLines) {
        let text = NSAttributedString(string: "H", attributes: [.font: font])
        check(text.size().height == number(fields[0]), "a line of \(name) at \(size) points is \(fields[0]) high: \(text.size().height)")
        let box = text.boundingRect(with: CGSize(width: 1000, height: 1000), options: [], context: nil)
        check(box.minY == number(fields[1]) && box.height == number(fields[0]), "measured from its baseline it starts at \(fields[1]) (\(name), \(size)): \(box)")
        let rows = inkBands(CGSize(width: 40 + size * 2, height: 40 + size * 3)) { text.draw(at: CGPoint(x: 10, y: 20)) }
        check(rows == fields[2], "H of \(name) at \(size) points drawn at 20 is on rows \(fields[2]): \(rows)")
    }
    for (name, size, font, fields) in tableRows(drawnParagraphs) {
        func height(_ string: String) -> CGFloat {
            NSAttributedString(string: string, attributes: [.font: font]).boundingRect(with: CGSize(width: 1000, height: 10000), options: [.usesLineFragmentOrigin], context: nil).height
        }
        let got = [height("H"), height("H\nH"), height("H\nH\nH")]
        check(got == fields[0...2].map(number), "one, two and three lines of \(name) at \(size) points are \(fields[0...2]) high: \(got)")
        let rows = inkBands(CGSize(width: 40 + size * 2, height: 40 + size * 8)) {
            NSAttributedString(string: "H\nH\nH", attributes: [.font: font]).draw(in: CGRect(x: 10, y: 20, width: 1000, height: 10000))
        }
        check(rows == fields[3], "three lines of \(name) at \(size) points are drawn on rows \(fields[3]): \(rows)")
    }
}

@MainActor private func runManagedLineTests() {
    for (name, size, font, fields) in tableRows(managedLines) {
        let storage = NSTextStorage(string: "H", attributes: [.font: font])
        let manager = NSLayoutManager()
        let container = NSTextContainer(size: CGSize(width: 1000, height: 10000))
        container.lineFragmentPadding = 0
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)
        manager.ensureLayout(for: container)
        let line = manager.lineFragmentRect(forGlyphAt: 0, effectiveRange: nil)
        check(close(line.height, number(fields[0])), "a layout manager's line of \(name) at \(size) points is \(fields[0]) high: \(line.height)")
        check(close(manager.usedRect(for: container).height, number(fields[0])), "and so is what it uses: \(manager.usedRect(for: container).height)")
        check(close(manager.location(forGlyphAt: 0).y, number(fields[1])), "its glyphs stand \(fields[1]) below the top (\(name), \(size)): \(manager.location(forGlyphAt: 0).y)")
    }
}

@MainActor private func runViewLineTests() {
    for (name, size, font, fields) in tableRows(labelLines) {
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: 200, height: 120))
        label.font = font
        label.text = "Hx"
        check(label.sizeThatFits(.zero).height == number(fields[0]) && label.intrinsicContentSize.height == number(fields[0]),
              "a label of \(name) at \(size) points is \(fields[0]) high: \(label.sizeThatFits(.zero).height), \(label.intrinsicContentSize.height)")
        var rows = inkBands(label.bounds.size) { label.drawText(in: label.bounds) }
        check(rows == fields[1], "and draws its text on rows \(fields[1]): \(rows)")
        let lines = UILabel(frame: CGRect(x: 0, y: 0, width: 200, height: 300))
        lines.font = font
        lines.text = "H\nH\nH"
        lines.numberOfLines = 0
        check(lines.sizeThatFits(CGSize(width: 200, height: 1000)).height == number(fields[2]), "three lines of \(name) at \(size) points are \(fields[2]) high: \(lines.sizeThatFits(CGSize(width: 200, height: 1000)).height)")
        rows = inkBands(lines.bounds.size) { lines.drawText(in: lines.bounds) }
        check(rows == fields[3], "and are drawn on rows \(fields[3]): \(rows)")
    }
    for (name, size, font, fields) in tableRows(fieldLines) {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 60))
        field.font = font
        field.text = "Hx"
        field.layoutIfNeeded()
        check(field.intrinsicContentSize.height == number(fields[0]) && field.sizeThatFits(.zero).height == number(fields[0]),
              "a field of \(name) at \(size) points is \(fields[0]) high: \(field.intrinsicContentSize.height), \(field.sizeThatFits(.zero).height)")
        var rows = inkBands(field.bounds.size) { field.drawText(in: field.textRect(forBounds: field.bounds)) }
        check(rows == fields[2], "and draws its text on rows \(fields[2]): \(rows)")
        let bordered = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 60))
        bordered.font = font
        bordered.text = "Hx"
        bordered.borderStyle = .roundedRect
        check(bordered.intrinsicContentSize.height == number(fields[1]), "with a rounded border it is \(fields[1]) high: \(bordered.intrinsicContentSize.height)")
        let prompt = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 60))
        prompt.font = font
        prompt.placeholder = "Hx"
        prompt.layoutIfNeeded()
        rows = inkBands(prompt.bounds.size) { prompt.drawPlaceholder(in: prompt.placeholderRect(forBounds: prompt.bounds)) }
        check(rows == fields[3], "a placeholder of \(name) at \(size) points is drawn on rows \(fields[3]): \(rows)")
    }
    for (name, size, font, fields) in tableRows(textViewLines) {
        func fitting(_ text: String) -> CGFloat {
            let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
            view.font = font
            view.text = text
            return view.sizeThatFits(CGSize(width: 200, height: 1000)).height
        }
        check(fitting("H") == number(fields[0]) && fitting("H\nH") == number(fields[1]), "a text view of \(name) at \(size) points fits one line in \(fields[0]) and two in \(fields[1]): \(fitting("H")), \(fitting("H\nH"))")
    }
    // QUIRK: once a text view's TextKit 1 layout manager has been asked for, a line of a system font of 21 points or
    // less is as high as a layout manager's own: a point more at 10 and at 16 points.
    for (size, before, after) in [(10, [28, 40], [29, 42]), (16, [34, 52], [35, 54]), (17, [36, 56], [36, 56]), (25, [45, 74], [45, 74])] as [(CGFloat, [CGFloat], [CGFloat])] {
        let views = ["H", "H\nH"].map { text -> UITextView in
            let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
            view.font = UIFont.systemFont(ofSize: size)
            view.text = text
            return view
        }
        var got = views.map { $0.sizeThatFits(CGSize(width: 200, height: 1000)).height }
        check(got == before, "a text view of the system font at \(size) points fits its lines in \(before): \(got)")
        check(views.map { $0.layoutManager.usedRect(for: $0.textContainer).height } == after.map { $0 - 16 }, "its layout manager uses \(after.map { $0 - 16 })")
        got = views.map { $0.sizeThatFits(CGSize(width: 200, height: 1000)).height }
        check(got == after, "and after its layout manager was asked for in \(after): \(got)")
    }
    // The height a text view fits goes up to a whole pixel, not to a whole point.
    let times = UIFont(name: "TimesNewRomanPSMT", size: 12)
    if hasFont("TimesNewRomanPSMT", times), let times {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        view.font = times
        view.text = "H\nH"
        check(view.sizeThatFits(CGSize(width: 200, height: 1000)).height == 45.5, "two lines of Times New Roman at 12 points fit in 45.5: \(view.sizeThatFits(CGSize(width: 200, height: 1000)).height)")
    }
    for (name, size, font, fields) in tableRows(buttonLines) {
        let button = UIButton(type: .system)
        button.setTitle("Hx", for: .normal)
        button.titleLabel?.font = font
        check(button.intrinsicContentSize.height == number(fields[0]), "a button of \(name) at \(size) points is \(fields[0]) high: \(button.intrinsicContentSize.height)")
        let custom = UIButton(type: .custom)
        custom.setTitle("Hx", for: .normal)
        custom.titleLabel?.font = font
        custom.frame = CGRect(x: 0, y: 0, width: 120, height: 50)
        custom.layoutIfNeeded()
        let title = custom.titleRect(forContentRect: custom.bounds)
        check(title.minY == number(fields[1]) && title.height == number(fields[2]), "its title in 50 points is \(fields[2]) high from \(fields[1]): \(title)")
    }
    for (name, size, font, fields) in tableRows(cellLines) {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        cell.frame = CGRect(x: 0, y: 0, width: 320, height: 60)
        cell.textLabel?.font = font
        cell.textLabel?.text = "Hx"
        cell.detailTextLabel?.text = "detail"
        cell.layoutIfNeeded()
        check(cell.textLabel?.frame.height == number(fields[0]), "a cell's text label of \(name) at \(size) points is \(fields[0]) high: \(String(describing: cell.textLabel?.frame.height))")
    }
}

// QUIRK: a field's text rectangle has its edges moved out to whole pixels of the screen, and a font that shrinks is
// fitted to that width; observed on Mac Catalyst 27.0, two pixels to a point.
@MainActor private func runTextRoomTests() {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 100.25, height: 30))
    guard field.traitCollection.displayScale == 2 else { print("not run: text rectangles on whole pixels, since the screen has not two pixels to a point"); return }
    check(field.textRect(forBounds: field.bounds) == CGRect(x: 0, y: 0, width: 100.5, height: 30), "a field 100.25 wide has a text rectangle 100.5 wide: \(field.textRect(forBounds: field.bounds))")
    check(field.editingRect(forBounds: field.bounds) == CGRect(x: 0, y: 0, width: 100.5, height: 30), "and an editing rectangle: \(field.editingRect(forBounds: field.bounds))")
    for (bounds, expected) in [(CGRect(x: 0.25, y: 0.25, width: 100.25, height: 30.25), CGRect(x: 0, y: 0, width: 100.5, height: 30.5)),
                               (CGRect(x: 0.1, y: 0.6, width: 50.3, height: 20.1), CGRect(x: 0, y: 0.5, width: 50.5, height: 20.5)),
                               (CGRect(x: -3.3, y: 0, width: 10.2, height: 5), CGRect(x: -3.5, y: 0, width: 10.5, height: 5))] {
        check(field.textRect(forBounds: bounds) == expected, "the text rectangle of \(bounds) is \(expected): \(field.textRect(forBounds: bounds))")
    }
    let bezeled = UITextField(frame: CGRect(x: 0, y: 0, width: 99.9, height: 29.9))
    bezeled.borderStyle = .bezel
    check(bezeled.textRect(forBounds: bezeled.bounds) == CGRect(x: 7, y: 4, width: 86, height: 25), "inside a bezel of 99.9 by 29.9 it is 86 by 25: \(bezeled.textRect(forBounds: bezeled.bounds))")
    field.clearButtonMode = .always
    field.text = "x"
    check(field.textRect(forBounds: field.bounds) == CGRect(x: 0, y: 0, width: 73.5, height: 30), "beside a clear button it is 73.5 wide: \(field.textRect(forBounds: field.bounds))")

    /// The size a font of 14 points shrinks to in a field of a width.
    func shrunk(_ width: CGFloat, _ name: String, _ count: Int, attributed: Bool) -> CGFloat {
        guard let font = UIFont(name: name, size: 14) else { return -1 }
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: width, height: 30))
        field.font = font
        field.adjustsFontSizeToFitWidth = true
        field.minimumFontSize = 4
        let text = String(repeating: "h", count: count)
        if attributed { field.attributedText = NSAttributedString(string: text, attributes: [.font: font]) } else { field.text = text }
        field.layoutIfNeeded()
        return field.font?.pointSize ?? -1
    }
    guard hasFont("Menlo-Regular", UIFont(name: "Menlo-Regular", size: 14)), hasFont("Helvetica", UIFont(name: "Helvetica", size: 14)) else { return }
    // Eighteen letters of Menlo are 86.6953 points wide at 8 points and want 13 more: they fit from 99.5 points, which
    // a field 99.0625 wide does not reach and one of 99.5625, taken to 100, does.
    check(shrunk(99.5, "Menlo-Regular", 18, attributed: true) == 7, "18 letters of Menlo in 99.5 points are at 7 points: \(shrunk(99.5, "Menlo-Regular", 18, attributed: true))")
    check(shrunk(99.5625, "Menlo-Regular", 18, attributed: true) == 8, "and in 99.5625 at 8: \(shrunk(99.5625, "Menlo-Regular", 18, attributed: true))")
    check(shrunk(121, "Menlo-Regular", 18, attributed: true) == 9, "in 121 points at 9: \(shrunk(121, "Menlo-Regular", 18, attributed: true))")
    check(shrunk(121.0625, "Menlo-Regular", 18, attributed: true) == 10, "and in 121.0625, their 121.3691 fitting 121.5, at 10: \(shrunk(121.0625, "Menlo-Regular", 18, attributed: true))")
    check(shrunk(121.0625, "Menlo-Regular", 18, attributed: false) == 9, "plain text, its width taken up to a whole point, stays at 9: \(shrunk(121.0625, "Menlo-Regular", 18, attributed: false))")
    check(shrunk(121.5625, "Menlo-Regular", 18, attributed: false) == 10, "until the room is 122: \(shrunk(121.5625, "Menlo-Regular", 18, attributed: false))")
    // Seventeen letters of Helvetica at 11 points are 104.0005 wide: with their 13 they do not fit in 117.
    check(shrunk(117, "Helvetica", 17, attributed: true) == 10, "17 letters of Helvetica in 117 points are at 10 points: \(shrunk(117, "Helvetica", 17, attributed: true))")
    check(shrunk(117.0625, "Helvetica", 17, attributed: true) == 11, "and in 117.0625 at 11: \(shrunk(117.0625, "Helvetica", 17, attributed: true))")
    check(shrunk(117.0625, "Helvetica", 17, attributed: false) == 10, "plain in 117.0625 at 10: \(shrunk(117.0625, "Helvetica", 17, attributed: false))")
    check(shrunk(117.5625, "Helvetica", 17, attributed: false) == 11, "and in 117.5625 at 11: \(shrunk(117.5625, "Helvetica", 17, attributed: false))")
}

// QUIRK: the placeholder's rectangle is as high as its line is in drawn text and centered on the text rectangle, its
// top moved down to a whole pixel; observed on Mac Catalyst 27.0, two pixels to a point.
@MainActor private func runPlaceholderLineTests() {
    func field(_ height: CGFloat, font: UIFont? = nil, placeholder: String? = "p", border: UITextField.BorderStyle = .none, width: CGFloat = 200) -> UITextField {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: width, height: height))
        if let font { field.font = font }
        field.borderStyle = border
        field.placeholder = placeholder
        return field
    }
    func place(_ field: UITextField) -> CGRect { field.placeholderRect(forBounds: field.bounds) }
    guard field(60).traitCollection.displayScale == 2 else { print("not run: placeholder rectangles, since the screen has not two pixels to a point"); return }
    check(place(field(60, placeholder: nil)) == CGRect(x: 0, y: 30, width: 200, height: 0), "without a placeholder it has no height: \(place(field(60, placeholder: nil)))")
    check(place(field(60, placeholder: "")) == CGRect(x: 0, y: 30, width: 200, height: 0), "nor with an empty one: \(place(field(60, placeholder: "")))")
    check(place(field(60)) == CGRect(x: 0, y: 20, width: 200, height: 20), "the system font at 17 points has 20 from 20: \(place(field(60)))")
    // Without a placeholder the rectangle lies on the text rectangle's middle, moved down to a whole pixel.
    check(place(field(30.2, placeholder: nil)) == CGRect(x: 0, y: 15.5, width: 200, height: 0), "without a placeholder in a field 30.2 high it lies at 15.5: \(place(field(30.2, placeholder: nil)))")
    check(place(field(30.2, placeholder: nil, border: .bezel)) == CGRect(x: 7, y: 17, width: 186, height: 0), "and in a bezeled one at 17: \(place(field(30.2, placeholder: nil, border: .bezel)))")
    let bare = field(60, placeholder: nil)
    for (bounds, expected) in [(CGRect(x: 0.25, y: 0.75, width: 10, height: 10), CGRect(x: 0, y: 6, width: 10.5, height: 0)),
                               (CGRect(x: 0, y: 0, width: 100.001, height: 30.001), CGRect(x: 0, y: 15.5, width: 100.5, height: 0)),
                               (CGRect(x: 0, y: 0, width: 100, height: 31), CGRect(x: 0, y: 15.5, width: 100, height: 0))] {
        check(bare.placeholderRect(forBounds: bounds) == expected, "without a placeholder the rectangle for \(bounds) is \(expected): \(bare.placeholderRect(forBounds: bounds))")
    }
    let expected: [(String, CGFloat, [CGRect])] = [
        ("system", 14, [CGRect(x: 0, y: 21.5, width: 200, height: 17), CGRect(x: 0, y: 22, width: 200, height: 17), CGRect(x: 0, y: 7, width: 200, height: 17), CGRect(x: 0, y: 0, width: 200, height: 10), CGRect(x: 7, y: 21.5, width: 186, height: 17)]),
        ("system", 20, [CGRect(x: 0, y: 18, width: 200, height: 24), CGRect(x: 0, y: 18.5, width: 200, height: 24), CGRect(x: 0, y: 3.5, width: 200, height: 24), CGRect(x: 0, y: 0, width: 200, height: 10), CGRect(x: 7, y: 18, width: 186, height: 24)]),
        ("system", 40, [CGRect(x: 0, y: 6.5, width: 200, height: 47), CGRect(x: 0, y: 7, width: 200, height: 47), CGRect(x: 0, y: 0, width: 200, height: 30.5), CGRect(x: 0, y: 0, width: 200, height: 10), CGRect(x: 7, y: 6.5, width: 186, height: 47)]),
        ("Helvetica", 14, [CGRect(x: 0, y: 21.5, width: 200, height: 17), CGRect(x: 0, y: 22, width: 200, height: 17), CGRect(x: 0, y: 7, width: 200, height: 17), CGRect(x: 0, y: 0, width: 200, height: 10), CGRect(x: 7, y: 21.5, width: 186, height: 17)]),
        ("Helvetica", 40, [CGRect(x: 0, y: 6, width: 200, height: 48), CGRect(x: 0, y: 6.5, width: 200, height: 48), CGRect(x: 0, y: 0, width: 200, height: 30.5), CGRect(x: 0, y: 0, width: 200, height: 10), CGRect(x: 7, y: 6, width: 186, height: 48)]),
        ("Zapfino", 17, [CGRect(x: 0, y: 1, width: 200, height: 58), CGRect(x: 0, y: 1.5, width: 200, height: 58), CGRect(x: 0, y: 0, width: 200, height: 30.5), CGRect(x: 0, y: 0, width: 200, height: 10), CGRect(x: 7, y: 1, width: 186, height: 58)]),
        ("Zapfino", 20, [CGRect(x: 0, y: 0, width: 200, height: 60), CGRect(x: 0, y: 0, width: 200, height: 61), CGRect(x: 0, y: 0, width: 200, height: 30.5), CGRect(x: 0, y: 0, width: 200, height: 10), CGRect(x: 7, y: 0, width: 186, height: 60)]),
    ]
    for (name, size, rects) in expected {
        let made = tableFont(name, size)
        guard hasFont(name, made), let font = made else { continue }
        let got = [place(field(60, font: font)), place(field(61, font: font)), place(field(30.2, font: font)), place(field(10, font: font)), place(field(60, font: font, border: .roundedRect))]
        check(got == rects, "the placeholder of \(name) at \(size) points in fields 60, 61, 30.2 and 10 high and in a rounded one: \(got)")
    }
    // The line may reach out of the text rectangle, and out of the bounds.
    check(place(field(21.7, border: .roundedRect, width: 33.3)) == CGRect(x: 7, y: 1, width: 19.5, height: 20), "20 points from 1 in a rounded field 21.7 high: \(place(field(21.7, border: .roundedRect, width: 33.3)))")
    check(place(field(21.7, border: .bezel, width: 33.3)) == CGRect(x: 7, y: 2.5, width: 19.5, height: 20), "and from 2.5 in a bezeled one: \(place(field(21.7, border: .bezel, width: 33.3)))")
    // An attributed placeholder's own fonts say how high the line is; the field's font stands in where it names none.
    let largeFont = UIFont(name: "Helvetica", size: 30), menloFont = UIFont(name: "Menlo-Regular", size: 12)
    guard hasFont("Helvetica", largeFont), hasFont("Menlo-Regular", menloFont), let large = largeFont, let menlo = menloFont else { return }
    let big = NSAttributedString(string: "p", attributes: [.font: large])
    var styled = field(60, placeholder: nil)
    styled.attributedPlaceholder = big
    check(place(styled) == CGRect(x: 0, y: 12, width: 200, height: 36), "Helvetica at 30 points in a placeholder has 36 from 12: \(place(styled))")
    styled = field(60, font: menlo, placeholder: nil)
    styled.attributedPlaceholder = big
    check(place(styled) == CGRect(x: 0, y: 12, width: 200, height: 36), "whatever the field's font: \(place(styled))")
    styled.attributedPlaceholder = NSAttributedString(string: "p", attributes: [.foregroundColor: UIColor.red])
    check(place(styled) == CGRect(x: 0, y: 23, width: 200, height: 14), "one without a font takes the field's, Menlo at 12 points: \(place(styled))")
    let mixed = NSMutableAttributedString(string: "a", attributes: [.font: menlo])
    mixed.append(big)
    styled.attributedPlaceholder = mixed
    check(place(styled) == CGRect(x: 0, y: 12, width: 200, height: 36), "and of two fonts the taller says: \(place(styled))")
    // drawPlaceholder(in:) centers the line the same way in the rectangle it is given.
    let helveticaFont = UIFont(name: "Helvetica", size: 14)
    guard hasFont("Helvetica", helveticaFont), let helvetica = helveticaFont else { return }
    let drawn = field(60, font: helvetica, placeholder: "Hx")
    for (rect, rows) in [(CGRect(x: 0, y: 0, width: 200, height: 60), "25-35"), (CGRect(x: 0, y: 21.5, width: 200, height: 17), "25-35"), (CGRect(x: 0, y: 10, width: 200, height: 17), "13-23"),
                         (CGRect(x: 0, y: 30, width: 200, height: 0), "25-35"), (CGRect(x: 0, y: 10, width: 200, height: 40), "25-35"), (CGRect(x: 0, y: 10.3, width: 200, height: 17), "14-24")] {
        let got = inkBands(drawn.bounds.size) { drawn.drawPlaceholder(in: rect) }
        check(got == rows, "a placeholder of Helvetica at 14 points drawn in \(rect) is on rows \(rows): \(got)")
    }
}

// Text styles' fonts. Font and size, then lineHeight, leading, the height `size()` gives `Hx`, the top of its
// `boundingRect`, the rows of `Hx` drawn at (10, 20), a label's height, a layout manager's line and baseline, the
// heights a text view fits with no text, one line and two, the same with no text and with two lines after its
// TextKit 1 layout manager was asked for, a button's height without a title, and the top and height of a
// placeholder's rectangle in a field 60 points high.
private let textStyleLines = """
largeTitle 34 40.04296875 0.95703125 40.04296875 -7.04296875 28-52 40.5 41 33 57 57 98 57 98 53 10 40.5
title1 28 32.9765625 1.0234375 32.9765625 -5.9765625 26-46 33 34 27 50 50 84 50 84 45 13.5 33
title2 22 25.91015625 2.08984375 25.91015625 -4.91015625 25-40 26 28 21 44 44 72 44 72 38 17 26
title3 20 23.5546875 1.4453125 23.5546875 -4.5546875 24-38 24 25 19 41 41 66 41 66 36 18 24
headline 17 20.021484375 1.978515625 20.021484375 -4.021484375 23-35 20.5 22 16 38 38 60 38 60 33 20 20.5
subheadline 15 17.666015625 2.333984375 19 -4 24-34 19 21.333984375 15 36 36 56 37.5 59 31 20.5 19
body 17 20.021484375 1.978515625 20.021484375 -4.021484375 23-35 20.5 22 16 38 38 60 38 60 33 20 20.5
callout 16 18.84375 2.15625 18.84375 -3.84375 23-34 19 21 15 37 37 58 37 58 31 20.5 19
footnote 13 15.310546875 2.689453125 16 -3 23-32 16 18.689453125 13 34 34 52 35 53.5 28 22 16
caption1 12 14.1328125 1.8671875 15 -3 23-31 15 16.8671875 12 32 32 48 33 50 27 22.5 15
caption2 11 12.955078125 0.044921875 14 -3 23-30 14 14.044921875 11 29 29 42 30.5 44.5 26 23 14
body 6.5 7.6552734375 0.756491268382 7.6552734375 -1.6552734375 21-25 8 8.41176470588 6 24.5 24.5 33 24.5 33 20 26 8
body 9 10.599609375 1.04744944853 11 -2 22-28 11 12.0474494485 9 28 28 39.5 28.5 40.5 23 24.5 11
body 15.5 18.2548828125 1.80394071691 19 -4 23-34 19 20.8039407169 15 36.5 36.5 56.5 37 58 31 20.5 19
body 16 18.84375 1.86213235294 18.84375 -3.84375 23-34 19 20.7058823529 15 37 37 57.5 37 57.5 31 20.5 19
body 19 22.376953125 2.21128216912 22.376953125 -4.376953125 24-37 22.5 24.5882352941 18 41 41 65.5 41 65.5 35 19 22.5
body 20.5 24.1435546875 2.38585707721 25 -5 25-39 25 27.3858570772 20 43 43 69.5 43.5 71 37 17.5 25
body 21 24.732421875 2.44404871324 24.732421875 -4.732421875 24-39 25 27.1764705882 20 43.5 43.5 70.5 43.5 70.5 37 17.5 25
body 21.5 25.3212890625 2.50224034926 25.3212890625 -4.3212890625 25-40 25.5 27.8235294118 21 44 44 72 44 72 38 17.5 25.5
body 30.5 35.9208984375 3.54968979779 35.9208984375 -6.9208984375 27-48 36 39.4705882353 29 55.5 55.5 95 55.5 95 48 12 36
caption2 23 27.087890625 0.0939275568182 27.087890625 -5.087890625 25-41 27.5 27.1818181818 22 43.5 43.5 70.5 43.5 70.5 40 16.5 27.5
"""

// QUIRK: the font of a text style reports its line height unrounded and the style's leading, and its lines are set
// by those; observed with the calls below on Mac Catalyst 27.0 (two pixels to a point), where a text style has one
// size whatever the text size asked for.
@MainActor private func runTextStyleLineTests() {
    let rows = tableRows(textStyleLines, count: 21)
    for (name, size, font, fields) in rows {
        let what = "the \(name) style's font at \(size) points"
        check(font.pointSize == size, "\(what) has that size: \(font.pointSize)")
        check(font.lineHeight == number(fields[0]) && font.lineHeight == font.ascender - font.descender, "\(what) has a line height of \(fields[0]): \(font.lineHeight)")
        check(close(font.leading, number(fields[1])), "\(what) has a leading of \(fields[1]): \(font.leading)")
        let text = NSAttributedString(string: "Hx", attributes: [.font: font])
        let bounds = text.boundingRect(with: CGSize(width: 1000, height: 1000), options: [], context: nil)
        check(text.size().height == number(fields[2]) && bounds.height == number(fields[2]) && bounds.minY == number(fields[3])
              && ("Hx" as NSString).size(withAttributes: [.font: font]).height == number(fields[2]),
              "a line of \(what) is \(fields[2]) high from \(fields[3]): \(text.size().height), \(bounds)")
        let drawn = inkBands(CGSize(width: 100, height: 150)) { text.draw(at: CGPoint(x: 10, y: 20)) }
        check(drawn == fields[4], "and is drawn on rows \(fields[4]): \(drawn)")
        let label = UILabel()
        label.font = font
        label.text = "Hx"
        check(label.sizeThatFits(.zero).height == number(fields[5]), "a label of \(what) is \(fields[5]) high: \(label.sizeThatFits(.zero).height)")
        let manager = NSLayoutManager(), storage = NSTextStorage(attributedString: text), container = NSTextContainer(size: CGSize(width: 500, height: 500))
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)
        let fragment = manager.lineFragmentRect(forGlyphAt: 0, effectiveRange: nil)
        check(close(fragment.height, number(fields[6])) && close(manager.usedRect(for: container).height, number(fields[6])) && manager.location(forGlyphAt: 0).y == number(fields[7]),
              "a layout manager's line of \(what) is \(fields[6]) high with its baseline \(fields[7]) down: \(fragment.height), \(manager.location(forGlyphAt: 0).y)")
        func fitting(_ string: String, textKit1: Bool) -> CGFloat {
            let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
            view.font = font
            view.text = string
            if textKit1 { _ = view.layoutManager }
            return view.sizeThatFits(CGSize(width: 200, height: 1000)).height
        }
        var got = [fitting("", textKit1: false), fitting("H", textKit1: false), fitting("H\nH", textKit1: false)]
        check(got == fields[8...10].map(number), "a text view of \(what) fits no text, one line and two in \(fields[8...10]): \(got)")
        got = [fitting("", textKit1: true), fitting("H\nH", textKit1: true)]
        check(got == fields[11...12].map(number), "and after its layout manager was asked for, no text and two lines in \(fields[11...12]): \(got)")
        let button = UIButton(type: .system)
        button.titleLabel?.font = font
        check(button.intrinsicContentSize.height == number(fields[13]), "a button without a title of \(what) is \(fields[13]) high: \(button.intrinsicContentSize.height)")
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 60))
        field.font = font
        field.placeholder = "Hx"
        let place = field.placeholderRect(forBounds: field.bounds)
        if field.traitCollection.displayScale == 2 {
            check(place.minY == number(fields[14]) && place.height == number(fields[15]), "a placeholder of \(what) has \(fields[15]) from \(fields[14]) in a field 60 high: \(place)")
        }
    }
    // The system font of the same size is another font in this: its line height is whole and it has no leading.
    let plain = UIFont.systemFont(ofSize: 17)
    check(plain.lineHeight == 20 && plain.leading == 0 && NSAttributedString(string: "Hx", attributes: [.font: plain]).size().height == 20,
          "the system font at 17 points has a line height of 20 and no leading: \(plain.lineHeight), \(plain.leading)")
    // A font made from a text style's descriptor is the style's too, at the descriptor's size or another.
    let large = UIFont(descriptor: UIFont.preferredFont(forTextStyle: .largeTitle, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)).fontDescriptor, size: 19)
    check(large.lineHeight == 22.376953125 && close(large.leading, 0.534811580882), "the large title's descriptor at 19 points makes a font with a line height of 22.376953125 and a leading of 0.5348: \(large.lineHeight), \(large.leading)")
    let body = UIFont(descriptor: UIFont.preferredFont(forTextStyle: .body, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)).fontDescriptor, size: 0)
    check(body.pointSize == 17 && body.lineHeight == 20.021484375 && close(body.leading, 1.978515625), "the body style's descriptor makes a font of 17 points with a line height of 20.021484375: \(body.pointSize), \(body.lineHeight), \(body.leading)")
}

// Font and size, then the height of a button without a title.
private let untitledButtons = """
system 9 23; system 15 31; system 17 32; system 21 37; system 22 38; system 28 45; Helvetica 12 26; Helvetica 28 46
Didot 9 25; Didot 12 30; Didot 17 37; Didot 21 38; Monaco 14 30; TimesNewRomanPSMT 14 27; HelveticaNeue 28 45; Zapfino 9 43
PingFangSC-Regular 17 36; Courier 18 34; Menlo-Regular 22 37
"""

// QUIRK: a button without a title is as high as the line its font has in drawn text, with 6 points above and below,
// and not as high as the font's line height; observed with `intrinsicContentSize` on Mac Catalyst 27.0.
@MainActor private func runUntitledButtonTests() {
    let rows = tableRows(untitledButtons, count: 19)
    for (name, size, font, fields) in rows {
        let system = UIButton(type: .system), custom = UIButton(type: .custom)
        system.titleLabel?.font = font
        custom.titleLabel?.font = font
        check(system.intrinsicContentSize.height == number(fields[0]) && custom.intrinsicContentSize.height == number(fields[0]),
              "a button without a title of \(name) at \(size) points is \(fields[0]) high: \(system.intrinsicContentSize.height), \(custom.intrinsicContentSize.height)")
    }
}

// Font and size, then the height a text view without text fits, and the same after its TextKit 1 layout manager was
// asked for.
private let emptyTextViews = """
system 9 27 27; system 15 34 35; system 21 40 41; system 28 49 49; TimesNewRomanPSMT 9 26.5 26; TimesNewRomanPSMT 28 48.5 48
HelveticaNeue 9 27.5 27; HelveticaNeue 12 30.5 30; HelveticaNeue 17 36.5 36; Monaco 9 28 28; Monaco 12 32.5 32; Monaco 17 38.5 38
Monaco 18 41 41; Monaco 28 53.5 53; Didot 12 34.5 34; Didot 17 41.5 41; Helvetica 14 33 33; Zapfino 14 63 63
"""

// QUIRK: a text view without text fits the height of one line, taken up to a whole pixel as with text; with its
// TextKit 1 layout manager the font's leading counts rounded to a whole point; observed with `sizeThatFits(_:)` on
// Mac Catalyst 27.0 (two pixels to a point).
@MainActor private func runEmptyTextViewTests() {
    let rows = tableRows(emptyTextViews, count: 18)
    for (name, size, font, fields) in rows {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        view.font = font
        guard view.traitCollection.displayScale == 2 else { print("not run: empty text views, since the screen has not two pixels to a point"); return }
        var got = view.sizeThatFits(CGSize(width: 200, height: 1000))
        check(got == CGSize(width: 0, height: number(fields[0])), "an empty text view of \(name) at \(size) points fits in \(fields[0]): \(got)")
        view.text = "H"
        check(view.sizeThatFits(CGSize(width: 200, height: 1000)).height == number(fields[0]), "as one with a line does: \(view.sizeThatFits(CGSize(width: 200, height: 1000)).height)")
        view.text = ""
        _ = view.layoutManager
        got = view.sizeThatFits(CGSize(width: 200, height: 1000))
        check(got.height == number(fields[1]), "and after its layout manager was asked for in \(fields[1]): \(got)")
    }
}

// QUIRK: an edge of a field's text rectangle that lies less than 0.00005 points past a whole pixel stays on it;
// observed with `textRect(forBounds:)` on Mac Catalyst 27.0, two pixels to a point.
@MainActor private func runPixelEdgeTests() {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 30))
    guard field.traitCollection.displayScale == 2 else { print("not run: text rectangles near a pixel, since the screen has not two pixels to a point"); return }
    let cases: [(CGRect, CGRect)] = [
        (CGRect(x: 0, y: 0, width: 100.00001, height: 30.00001), CGRect(x: 0, y: 0, width: 100, height: 30)),
        (CGRect(x: 0, y: 0, width: 100.0000001, height: 30.0000001), CGRect(x: 0, y: 0, width: 100, height: 30)),
        (CGRect(x: 0, y: 0, width: 100.00004, height: 30.00004), CGRect(x: 0, y: 0, width: 100, height: 30)),
        (CGRect(x: 0, y: 0, width: 100.00006, height: 30.00006), CGRect(x: 0, y: 0, width: 100.5, height: 30.5)),
        (CGRect(x: 0, y: 0, width: 100.001, height: 30.001), CGRect(x: 0, y: 0, width: 100.5, height: 30.5)),
        (CGRect(x: 0, y: 0, width: 100.50004, height: 30), CGRect(x: 0, y: 0, width: 100.5, height: 30)),
        (CGRect(x: 0.1, y: 0, width: 1.4000000000000001, height: 10), CGRect(x: 0, y: 0, width: 1.5, height: 10)),
        (CGRect(x: 0.2, y: 0, width: 2.3000000000000003, height: 10), CGRect(x: 0, y: 0, width: 2.5, height: 10)),
        (CGRect(x: 0.35, y: 0, width: 2.6500000000000004, height: 10), CGRect(x: 0, y: 0, width: 3, height: 10)),
        (CGRect(x: 0.15000000000000002, y: 0, width: 4.3500000000000005, height: 10), CGRect(x: 0, y: 0, width: 4.5, height: 10)),
        (CGRect(x: -0.00004, y: -0.00001, width: 100.00004, height: 30.00001), CGRect(x: 0, y: 0, width: 100, height: 30)),
        (CGRect(x: -0.00006, y: 0, width: 100.00006, height: 30), CGRect(x: -0.5, y: 0, width: 100.5, height: 30)),
        (CGRect(x: 0.49996, y: 999.99996, width: 10, height: 30), CGRect(x: 0.5, y: 1000, width: 10, height: 30)),
        (CGRect(x: 0.49991, y: 0, width: 10, height: 30), CGRect(x: 0, y: 0, width: 10.5, height: 30)),
        (CGRect(x: 0.2, y: 0, width: 10.30002, height: 10), CGRect(x: 0, y: 0, width: 10.5, height: 10)),
        (CGRect(x: 0.2, y: 0, width: 10.30006, height: 10), CGRect(x: 0, y: 0, width: 11, height: 10)),
    ]
    for (bounds, expected) in cases {
        let got = field.textRect(forBounds: bounds)
        check((0.1 + 1.4000000000000001) * 2 > 3, "a sum of tenths lies past the pixel")
        check(close(got.minX, expected.minX) && close(got.minY, expected.minY) && close(got.maxX, expected.maxX) && close(got.maxY, expected.maxY),
              "the text rectangle for \(bounds.minX), \(bounds.minY), \(bounds.width), \(bounds.height) is \(expected): \(got)")
    }
    let bezeled = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 30))
    bezeled.borderStyle = .bezel
    check(bezeled.textRect(forBounds: CGRect(x: 0, y: 0, width: 100.00004, height: 30.00004)) == CGRect(x: 7, y: 4, width: 86, height: 25),
          "inside a bezel of 100.00004 by 30.00004 it is 86 by 25: \(bezeled.textRect(forBounds: CGRect(x: 0, y: 0, width: 100.00004, height: 30.00004)))")
    check(bezeled.textRect(forBounds: CGRect(x: 0, y: 0, width: 100.00006, height: 30.00006)) == CGRect(x: 7, y: 4, width: 86.5, height: 25.5),
          "and of 100.00006 by 30.00006 it is 86.5 by 25.5: \(bezeled.textRect(forBounds: CGRect(x: 0, y: 0, width: 100.00006, height: 30.00006)))")
}

// Font and size, then the top and the height of the placeholder's rectangle in a secure field 60 points high and
// the rows `Hx` is drawn on as its placeholder.
private let securePlaceholders = """
system 9 24.5 11 27-33; system 17 20 20 24-35; Zapfino 9 14.5 31 20-37; TimesNewRomanPSMT 12 23 14 25-33; Didot 12 21 18 26-34
Helvetica 14 21.5 17 25-35; Monaco 17 19.5 21 24-36; body 17 20 20.5 24-35; footnote 13 22 16 25-34; largeTitle 34 10 40.5 18-42
"""

// QUIRK: a secure field's placeholder is drawn in its letters, on the line any field's placeholder has, and not as
// discs; observed by drawing `drawPlaceholder(in:)` into a bitmap on Mac Catalyst 27.0 (two pixels to a point).
@MainActor private func runSecurePlaceholderTests() {
    let rows = tableRows(securePlaceholders, count: 10)
    for (name, size, font, fields) in rows {
        func field(secure: Bool) -> UITextField {
            let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 60))
            field.font = font
            field.placeholder = "Hx"
            field.isSecureTextEntry = secure
            field.layoutIfNeeded()
            return field
        }
        let secure = field(secure: true), open = field(secure: false)
        guard secure.traitCollection.displayScale == 2 else { print("not run: secure placeholders, since the screen has not two pixels to a point"); return }
        let place = secure.placeholderRect(forBounds: secure.bounds)
        check(place == CGRect(x: 0, y: number(fields[0]), width: 200, height: number(fields[1])), "a secure field's placeholder of \(name) at \(size) points has \(fields[1]) from \(fields[0]): \(place)")
        let rows = inkBands(secure.bounds.size) { secure.drawPlaceholder(in: place) }
        check(rows == fields[2], "and is drawn on rows \(fields[2]): \(rows)")
        let plain = inkBands(open.bounds.size) { open.drawPlaceholder(in: open.placeholderRect(forBounds: open.bounds)) }
        check(plain == rows, "as in a field that is not secure: \(plain)")
    }
    // The text itself is still hidden.
    let hidden = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 60))
    hidden.isSecureTextEntry = true
    hidden.text = "Hx"
    hidden.layoutIfNeeded()
    let shown = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 60))
    shown.text = "Hx"
    shown.layoutIfNeeded()
    let discs = inkBands(hidden.bounds.size) { hidden.drawText(in: hidden.textRect(forBounds: hidden.bounds)) }
    let letters = inkBands(shown.bounds.size) { shown.drawText(in: shown.textRect(forBounds: shown.bounds)) }
    check(!discs.isEmpty && discs != letters, "a secure field's text is drawn as discs, on rows other than its letters': \(discs), \(letters)")
}

// QUIRK: a font that stands in for a character the text's font lacks takes no part in the line's height: a Han
// character or an emoji after `H` in the system font leaves the line as `H` alone has it; observed with `size()`,
// `boundingRect(with:options:context:)` and the rows of `draw(at:)` on Mac Catalyst 27.0.
@MainActor private func runStandInFontTests() {
    for (size, height, top, rows) in [(12, 15, -3, "22-33"), (17, 20, -4, "22-37"), (28, 33, -6, "25-49")] as [(CGFloat, CGFloat, CGFloat, String)] {
        let font = UIFont.systemFont(ofSize: size)
        let alone = NSAttributedString(string: "H", attributes: [.font: font])
        check(alone.size().height == height, "`H` in the system font at \(size) points is \(height) high: \(alone.size().height)")
        for string in ["H\u{6f22}", "\u{6f22}", "H\u{1F600}", "\u{1F600}"] {
            let text = NSAttributedString(string: string, attributes: [.font: font])
            let bounds = text.boundingRect(with: CGSize(width: 1000, height: 1000), options: [], context: nil)
            check(text.size().height == height && bounds.height == height && bounds.minY == top,
                  "\(string) in the system font at \(size) points is \(height) high from \(top): \(text.size().height), \(bounds)")
        }
        let han = NSAttributedString(string: "H\u{6f22}", attributes: [.font: font])
        let drawn = inkBands(CGSize(width: 150, height: 150)) { han.draw(at: CGPoint(x: 10, y: 20)) }
        check(drawn == rows, "`H` and a Han character at \(size) points drawn at 20 are on rows \(rows): \(drawn)")
    }
    let helvetica = UIFont(name: "Helvetica", size: 14)
    if hasFont("Helvetica", helvetica), let helvetica {
        let text = NSAttributedString(string: "H\u{6f22}", attributes: [.font: helvetica])
        check(text.size().height == 17, "`H` and a Han character in Helvetica at 14 points are 17 high: \(text.size().height)")
    }
}
