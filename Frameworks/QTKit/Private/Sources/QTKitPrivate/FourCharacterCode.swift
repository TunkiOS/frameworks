/// Four-character codes and their text, in the Mac OS Roman encoding.
public enum FourCharacterCode {
    /// The upper half of Mac OS Roman, from 0x80, as Unicode's mapping table gives it.
    private static let upperHalf = Array((
        "ÄÅÇÉÑÖÜáàâäãåçéèêëíìîïñóòôöõúùûü†°¢£§•¶ß®©™´¨≠ÆØ∞±≤≥¥µ∂∑∏π∫ªºΩæø"
            + "¿¡¬√ƒ≈∆«»…\u{A0}ÀÃÕŒœ–—“”‘’÷◊ÿŸ⁄€‹›ﬁﬂ‡·‚„‰ÂÊÁËÈÍÎÏÌÓÔ\u{F8FF}ÒÚÛÙıˆ˜¯˘˙˚¸˝˛ˇ"
    ).unicodeScalars)

    public static func text(_ code: UInt32) -> String {
        var text = String.UnicodeScalarView()
        for shift in [24, 16, 8, 0] {
            let byte = UInt8(truncatingIfNeeded: code >> UInt32(shift))
            text.append(byte < 0x80 ? Unicode.Scalar(byte) : upperHalf[Int(byte) - 0x80])
        }
        return String(text)
    }

    /// The code the first four characters spell. Shorter text fills the low bytes only, and
    /// text the encoding cannot hold has no code.
    public static func code(_ text: String) -> UInt32 {
        var code: UInt32 = 0
        for scalar in text.unicodeScalars.prefix(4) {
            if scalar.value < 0x80 {
                code = code << 8 | scalar.value
            } else if let index = upperHalf.firstIndex(of: scalar) {
                code = code << 8 | UInt32(0x80 + index)
            } else {
                return 0
            }
        }
        return code
    }
}
