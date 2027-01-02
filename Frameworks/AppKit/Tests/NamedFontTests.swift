import AppKit

/// Fonts by name, as NSFont(name:size:) gave them on macOS 27.0.1.
func runNamedFontTests() {
    let names: [(String, String?)] = [
        ("Helvetica", "Helvetica"), ("helvetica", "Helvetica"), ("HELVETICA-BOLD", nil), ("Helvetica Neue", "HelveticaNeue"), ("HelveticaNeue-bold", nil),
        ("Arial Bold", "Arial-BoldMT"), ("arial bold", "Arial-BoldMT"), ("Arial", "ArialMT"), ("arialmt", nil), ("Times", "Times-Roman"),
        ("Georgia-Italic", "Georgia-Italic"), ("Menlo", "Menlo-Regular"), ("menlo-regular", nil), ("Nope", nil), ("", nil), (" Helvetica", nil), ("Helvetica ", nil),
        // QUIRK: names with a dot have no font, unless they are the system font's faces.
        (".SFNS-Regular", nil), (".SFNS-Bold", nil), (".SFUI-Regular", nil), (".SFNSMono-Regular", nil), (".Nope", nil), (".", nil), (".applesystemuifont", nil),
        (".AppleSystemUIFont", ".AppleSystemUIFont"), (".AppleSystemUIFontMonospaced-Bold", ".AppleSystemUIFontMonospaced-Bold"),
        (".AppleSystemUIFontRounded-Bold", ".AppleSystemUIFontRounded-Bold"), (".AppleSystemUIFontNope", nil),
    ]
    for (asked, given) in names {
        let font = NSFont.font(withName: asked, size: 13)
        check(font?.fontName == given && (font == nil || font?.pointSize == 13), "the font named \(asked): \(font?.fontName ?? "nil")")
    }
    // The system's fonts are archived and read all the same.
    for font in [NSFont.systemFont(ofSize: 13), .boldSystemFont(ofSize: 13), .systemFont(ofSize: 15, weight: .light), .monospacedSystemFont(ofSize: 11, weight: .regular)] {
        let data = try? NSKeyedArchiver.archivedData(withRootObject: font, requiringSecureCoding: true)
        // The system's own class of the same name is loaded as well, so the archive is told which one to read.
        let reader = data.flatMap { try? NSKeyedUnarchiver(forReadingFrom: $0) }
        reader?.setClass(NSFont.self, forClassName: "NSFont")
        let back = reader?.decodeObject(of: NSFont.self, forKey: NSKeyedArchiveRootObjectKey)
        check(back?.fontName == font.fontName && back?.pointSize == font.pointSize, "\(font.fontName) from an archive: \(back?.fontName ?? "nil")")
        let described = NSFont.font(descriptor: font.fontDescriptor, size: 0)
        check(described?.pointSize == font.pointSize, "\(font.fontName) from its descriptor: \(described?.fontName ?? "nil")")
    }
}
