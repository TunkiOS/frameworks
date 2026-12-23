import Foundation

/// How languages and places write.
public enum Writing {
    /// The digits a locale uses, by their Unicode name, such as `latn`. One that its name asks for isn't checked.
    public static func digits(locale: String) -> String { Locale(identifier: locale).numberingSystem.identifier }

    /// All digits a locale uses.
    ///
    /// QUIRK: its own come first, then the Latin ones, then others, but not those in `traditional`. As Apple's on macOS 27.0, for each locale
    /// that Foundation knows; `digits` pins it.
    public static func allDigits(locale: String) -> [String] {
        let locale = Locale(identifier: locale), own = locale.numberingSystem.identifier
        let others = locale.availableNumberingSystems.map(\.identifier).filter { $0 != own && $0 != "latn" && !traditional.contains($0) }
        return (own == "latn" ? [own] : [own, "latn"]) + others.sorted()
    }

    /// Those that are never offered: most write numbers with letters or words, not with ten digits.
    private static let traditional: Set = [
        "armn", "ethi", "geor", "grek", "hanidec", "hans", "hansfin", "hant", "hantfin", "hebr", "jpan", "jpanfin", "taml", "thai",
    ]

    /// Whether a language is written from right to left.
    ///
    /// QUIRK: only these names count, so one with a region doesn't. Observed on macOS 27.0; `directions` pins it.
    public static func isRightToLeft(language: String) -> Bool {
        rightToLeft.contains(language.lowercased().replacingOccurrences(of: "_", with: "-"))
    }
    private static let rightToLeft: Set = [
        "ar", "ar-arab", "ckb", "dv", "fa", "he", "iw", "ks", "ks-aran", "nqo", "pa-aran", "ps", "sd", "syr", "ug", "ur", "ur-aran", "uz-arab", "yi",
    ]
}
