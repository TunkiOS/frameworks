import UIKit

extension UIColor {
    /// Makes a color from hexadecimal text: an optional `#`, then ASCII
    /// hexadecimal digits. Three or four digits are shorthand for RGB or RGBA,
    /// each digit standing for itself twice; six are an opaque RRGGBB; any
    /// other count is read as one number whose low 32 bits are RRGGBBAA. Text
    /// that is not of that form, or a number past 64 bits, gives a fully
    /// transparent black.
    ///
    /// QUIRK: on macOS 27.0.1 (Mac Catalyst), the system's NewsFeed was called
    /// with chosen strings and the components read back: there is no `0x`
    /// prefix and no trimming of white space (both give the transparent
    /// color), digits beyond ASCII are refused, and counts other than three,
    /// four and six keep the number's low 32 bits ("#12" has alpha 0x12, a
    /// 16-digit string its last eight digits) until it overflows 64 bits.
    /// Pinned by Frameworks/NewsFeed/Tests/main.swift.
    public convenience init(hex: String) {
        var digits = Substring(hex)
        if digits.first == "#" { digits = digits.dropFirst() }
        guard let rgba = UIColor.packedComponents(of: digits) else {
            self.init(white: 0, alpha: 0)
            return
        }
        self.init(packed: rgba)
    }

    /// Makes a color from a number whose low 32 bits are RRGGBBAA; the bits
    /// above them are ignored, so -1 is opaque white.
    ///
    /// QUIRK: observed on macOS 27.0.1 (Mac Catalyst) with the system's
    /// NewsFeed, as the string form above; 0xFFF is an opaque, nearly black
    /// blue and 0x1_0000_0000 is transparent black. Pinned by
    /// Frameworks/NewsFeed/Tests/main.swift.
    public convenience init(hex: Int) {
        self.init(packed: UInt32(truncatingIfNeeded: hex))
    }

    /// The color whose red, green, blue and alpha are the four bytes of
    /// `rgba`, most significant first.
    private convenience init(packed rgba: UInt32) {
        func channel(_ shift: UInt32) -> CGFloat { CGFloat((rgba >> shift) & 0xFF) / 255 }
        self.init(red: channel(24), green: channel(16), blue: channel(8), alpha: channel(0))
    }

    /// The RRGGBBAA value that `digits` spell, or nil if they are not all
    /// ASCII hexadecimal digits or are too many for 64 bits.
    private static func packedComponents(of digits: Substring) -> UInt32? {
        var nibbles: [UInt64] = []
        for scalar in digits.unicodeScalars {
            guard scalar.isASCII, let value = Character(scalar).hexDigitValue else { return nil }
            nibbles.append(UInt64(value))
        }
        guard !nibbles.isEmpty else { return nil }
        // Shorthand: every digit is doubled, and three of them leave the
        // alpha out, like six do.
        if nibbles.count == 3 || nibbles.count == 4 {
            nibbles = nibbles.flatMap { [$0, $0] }
        }
        if nibbles.count == 6 { nibbles += [0xF, 0xF] }
        var value: UInt64 = 0
        for nibble in nibbles {
            guard value >> 60 == 0 else { return nil }
            value = value << 4 | nibble
        }
        return UInt32(truncatingIfNeeded: value)
    }
}
