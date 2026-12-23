import CoreGraphics
import CoreText
import Foundation

/// The initializers of `CTFont`, which are inline functions of the header, and so are compiled into this program:
/// from this repository's header when it is built against this repository's Core Text.
func checkInitializers() {
    checkNameInitializers()
    checkDescriptorInitializers()
    checkInterfaceInitializers()
    checkStringInitializers()
}

/// Moves too, which fonts don't.
private let slanted = CGAffineTransform(a: 2, b: 0, c: 0.5, d: 3, tx: 7, ty: 8)

private func isFont(_ font: CTFont, _ expected: String, _ size: CGFloat, _ matrix: CGAffineTransform = .identity) -> Bool {
    let kept = CGAffineTransform(a: matrix.a, b: matrix.b, c: matrix.c, d: matrix.d, tx: 0, ty: 0)
    return name(font) == expected && CTFontGetSize(font) == size && CTFontGetMatrix(font) == kept
}

private func checkNameInitializers() {
    // Without a size a font has 12 points, as documented.
    for (size, expected) in [(0, 12), (-3, 12), (7.5, 7.5), (20, 20)] as [(CGFloat, CGFloat)] {
        check(isFont(CTFont("Menlo-Regular" as CFString, size: size), "Menlo-Regular", expected), "\(size)")
    }
    check(isFont(CTFont("No Such Font" as CFString, size: 9), "Helvetica", 9))
    // QUIRK: with a matrix and no size, a font has 1 point and not the 12 that are documented for no size.
    // Observed on macOS 27.0.1, and pinned here and for descriptors below.
    check(isFont(CTFont("Menlo-Regular" as CFString, transform: slanted), "Menlo-Regular", 1, slanted))
    check(isFont(CTFont("Menlo-Regular" as CFString, transform: .identity), "Menlo-Regular", 1))
    check(isFont(CTFont("No Such Font" as CFString, transform: slanted), "Helvetica", 1, slanted))
}

private func checkDescriptorInitializers() {
    let plain = descriptor([kCTFontNameAttribute: "Menlo-Regular"]), sized = descriptor([kCTFontNameAttribute: "Menlo-Regular", kCTFontSizeAttribute: 17])
    let doubled = CGAffineTransform(scaleX: 4, y: 5), changed = CTFontCopyFontDescriptor(font("Menlo-Regular", 19, doubled))
    // The descriptor's size and matrix are taken where the initializer is given none.
    check(isFont(CTFont(plain, size: 0), "Menlo-Regular", 12) && isFont(CTFont(plain, size: 7.5), "Menlo-Regular", 7.5))
    check(isFont(CTFont(sized, size: 0), "Menlo-Regular", 17) && isFont(CTFont(sized, size: -3), "Menlo-Regular", 17) && isFont(CTFont(sized, size: 7.5), "Menlo-Regular", 7.5))
    check(isFont(CTFont(changed, size: 0), "Menlo-Regular", 19, doubled) && isFont(CTFont(changed, size: 7.5), "Menlo-Regular", 7.5, doubled))
    // But a matrix comes with a size of 1, whatever the descriptor's, and replaces its matrix, even with one that changes nothing.
    for descriptor in [plain, sized, changed] {
        check(isFont(CTFont(descriptor, transform: slanted), "Menlo-Regular", 1, slanted))
        check(isFont(CTFont(descriptor, transform: .identity), "Menlo-Regular", 1))
    }
}

private func checkInterfaceInitializers() {
    // Without a size, each use has its own.
    for (type, face, own) in [(.system, ".SFNS-Regular", 13), (.user, "Helvetica", 12), (.userFixedPitch, "Menlo-Regular", 10), (.label, ".SFNS-Regular", 10), (.toolTip, ".SFNS-Regular", 11)] as [(CTFontUIFontType, String, CGFloat)] {
        check(isFont(CTFont(type, size: 0), face, own) && isFont(CTFont(type, size: 20), face, 20), "\(type.rawValue)")
        for language in [nil, "ja", "ar", "nothing"] as [String?] {
            check(isFont(CTFont(type, size: 0, language: language as CFString?), face, own) && isFont(CTFont(type, size: 20, language: language as CFString?), face, 20), "\(type.rawValue) \(language ?? "-")")
        }
    }
    check(CTFontGetUIFontType(CTFont(.system, size: 0)) == .system && CTFontGetUIFontType(CTFont(.system, size: 0, language: nil)) == .system)
    // The language is seen in the fonts that stand in for the font, here as with the function's own font.
    func fallback(_ font: CTFont?) -> String? { font.map { name(CTFontCreateForString($0, "日" as CFString, CFRange(location: 0, length: 1)))! } }
    check(fallback(CTFont(.user, size: 13)) == fallback(CTFontCreateUIFontForLanguage(.user, 13, nil)))
    for language in [nil, "ja", "zh-Hans", "zh-Hant", "ko"] as [String?] {
        check(fallback(CTFont(.user, size: 13, language: language as CFString?)) == fallback(CTFontCreateUIFontForLanguage(.user, 13, language as CFString?)), language ?? "-")
    }
    // QUIRK: there is no font for a use that isn't one, though the initializers aren't optional: what they return is
    // null. Observed on macOS 27.0.1, and pinned here.
    check(unsafeBitCast(CTFont(.none, size: 12), to: Int.self) == 0 && unsafeBitCast(CTFont(.none, size: 12, language: nil), to: Int.self) == 0)
}

private func checkStringInitializers() {
    let plain = font("Helvetica", 15, slanted), text = "A日😀" as CFString
    func range(_ location: Int, _ length: Int) -> CFRange { CFRange(location: location, length: length) }
    // The font itself where it has the first character, or there is none.
    for part in [range(0, 1), range(0, 4), range(1, 0)] {
        check(CTFont(font: plain, string: text, range: part) === plain && CTFont(font: plain, string: text, range: part, language: "ja" as CFString) === plain)
    }
    // Another where it hasn't, of the same size and matrix, for the range that is asked for.
    check(isFont(CTFont(font: plain, string: text, range: range(2, 2)), "AppleColorEmoji", 15, slanted))
    check(isFont(CTFont(font: plain, string: text, range: range(2, 2), language: nil), "AppleColorEmoji", 15, slanted))
    check(isFont(CTFont(font: plain, string: text, range: range(1, 1), language: "ja" as CFString), "HiraginoSans-W3", 15, slanted))
    // Which one a language has is for the function to say, and the initializer gives the same.
    check(CFEqual(CTFont(font: plain, string: text, range: range(1, 1)), CTFontCreateForString(plain, text, range(1, 1))))
    for language in [nil, "ja", "zh-Hans", "zh-Hant", "ko"] as [String?] {
        check(CFEqual(CTFont(font: plain, string: text, range: range(1, 1), language: language as CFString?), CTFontCreateForStringWithLanguage(plain, text, range(1, 1), language as CFString?)), language ?? "-")
    }
    // A font that is returned is the caller's, and is let go of once.
    let count = CFGetRetainCount(plain)
    autoreleasepool { for _ in 0 ..< 100 { _ = CTFont(font: plain, string: text, range: range(0, 1)) } }
    check(CFGetRetainCount(plain) == count)
}
