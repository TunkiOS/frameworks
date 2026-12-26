/// The parts of a locale's name, as the Mac OS locale functions write them: `zh.Ha-T_TW` is a language, a script, a
/// variant of the script, and a region.
public struct LocaleParts: Hashable {
    public var language = "", languageVariant = "", script = "", scriptVariant = "", region = ""

    public init() {}

    /// Two letter codes for scripts, with the variant that some have.
    private static let scripts: [String: (code: String, variant: String)] = [
        "hans": ("Ha", "S"), "hant": ("Ha", "T"), "latg": ("Lg", ""), "mong": ("Mn", ""),
    ]

    /// Reads a language tag (`zh-Hant`) and the rest of a locale identifier (`TW`). `nil` for a region that isn't one.
    public init?(tag: String, region: String?) {
        let pieces = tag.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
        language = pieces.first.map { $0.lowercased() } ?? ""
        for piece in pieces.dropFirst() {
            let lowered = piece.lowercased()
            if piece.count == 4, !piece.allSatisfy(\.isNumber) {
                let known = Self.scripts[lowered]
                script = known?.code ?? String(lowered.prefix(1)).uppercased() + lowered.dropFirst().prefix(1)
                scriptVariant = known?.variant ?? ""
            } else if script.isEmpty, languageVariant.isEmpty {
                languageVariant = piece.allSatisfy(\.isNumber) ? String(lowered.suffix(2)) : lowered
            }
        }
        guard let region, !region.isEmpty else { return }
        let name = region.split(separator: "_").first.map(String.init) ?? ""
        switch name {
        case "001": break
        case "419": self.region = "XL"
        default:
            guard name.count == 2 || name.count == 3, name.allSatisfy({ $0.isLetter || $0.isNumber }) else { return nil }
            self.region = name.uppercased()
        }
        if language == "zh", script.isEmpty, ["TW", "CN"].contains(self.region) {
            script = "Ha"
            scriptVariant = self.region == "TW" ? "T" : "S"
        }
    }

    /// The parts a mask picks, from the language (1) to the region (16), with the marks that come before them.
    public func string(parts mask: UInt32) -> String {
        var result = mask & 1 != 0 ? language : ""
        if mask & 2 != 0, !languageVariant.isEmpty { result += "-" + languageVariant }
        let hasScript = mask & 4 != 0 && !script.isEmpty, hasVariant = mask & 8 != 0 && !scriptVariant.isEmpty
        if hasScript || hasVariant { result += "." }
        if hasScript { result += script }
        if hasVariant { result += "-" + scriptVariant }
        if mask & 16 != 0, !region.isEmpty { result += "_" + region }
        return result
    }
}
