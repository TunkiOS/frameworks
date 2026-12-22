/// The Mac text encoding an application's resources are read in, chosen by
/// the language of the localization it runs in.
public enum ApplicationTextEncoding {
    /// Mac OS Roman, for languages without an encoding of their own.
    public static let macRoman: UInt32 = 0

    // The Mac encodings bundled programs got for each development region and
    // localization, recorded with GetApplicationTextEncoding on macOS 27.0.
    private static let byLanguage: [String: UInt32] = [
        "ja": 1, "zh-hant": 2, "ko": 3, "ar": 4, "he": 5, "el": 6,
        "ru": 7, "uk": 7, "bg": 7, "sr": 7, "mk": 7, "be": 7,
        "hi": 9, "th": 21, "ka": 23, "hy": 24, "zh-hans": 25, "zh": 25,
        "cs": 29, "pl": 29, "hu": 29, "sk": 29, "lt": 29, "lv": 29, "et": 29,
        "vi": 30, "tr": 35, "hr": 36, "sl": 36, "is": 37, "ro": 38, "cy": 39,
        "fa": 140,
    ]

    // English names older bundles use for their localizations.
    private static let legacyNames: [String: String] = [
        "english": "en", "french": "fr", "german": "de", "italian": "it", "dutch": "nl",
        "spanish": "es", "japanese": "ja",
    ]

    /// The encoding for a language tag (BCP 47 or a locale identifier); a
    /// tag that names a script picks the script's encoding, and an unknown
    /// language gets Mac OS Roman.
    public static func encoding(forLanguage tag: String?) -> UInt32 {
        guard let tag else { return macRoman }
        var canonical = tag.lowercased().replacingOccurrences(of: "_", with: "-")
        canonical = legacyNames[canonical] ?? canonical
        let parts = canonical.split(separator: "-").map(String.init)
        guard let base = parts.first else { return macRoman }
        if base == "zh" {
            if parts.contains("hant") || parts.contains("tw") || parts.contains("hk") || parts.contains("mo") {
                return byLanguage["zh-hant"]!
            }
            return byLanguage["zh-hans"]!
        }
        return byLanguage[base] ?? macRoman
    }
}

private extension String {
    func replacingOccurrences(of target: String, with replacement: String) -> String {
        split(separator: Character(target), omittingEmptySubsequences: false).joined(separator: replacement)
    }
}
