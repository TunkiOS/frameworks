/// The symbolic trait bits of a font descriptor, and what a face name says
/// about them. The values are the ones of the SDK's `NSFontDescriptorSymbolicTraits`.
public enum FontTraits {
    /// Slanted letters.
    public static let italic: UInt32 = 1 << 0
    /// Heavy strokes.
    public static let bold: UInt32 = 1 << 1
    /// Wider than normal letters.
    public static let expanded: UInt32 = 1 << 5
    /// Narrower than normal letters.
    public static let condensed: UInt32 = 1 << 6
    /// Every glyph has the same advance.
    public static let monoSpace: UInt32 = 1 << 10
    /// Vertical glyph forms.
    public static let vertical: UInt32 = 1 << 11
    /// Drawn for small sizes on screen.
    public static let uiOptimized: UInt32 = 1 << 12
    /// Close line spacing.
    public static let tightLeading: UInt32 = 1 << 15
    /// Open line spacing.
    public static let looseLeading: UInt32 = 1 << 16
    /// The bits that name the family class.
    public static let classMask: UInt32 = 0xF000_0000

    /// The traits a face or font name implies: "Italic" and "Oblique" are italic, "Bold", "Black" and "Heavy" are bold, and the width words set the width bits.
    public static func symbolic(fromName name: String) -> UInt32 {
        let lowered = name.lowercased()
        var traits: UInt32 = 0
        if lowered.contains("italic") || lowered.contains("oblique") { traits |= italic }
        if lowered.contains("bold") || lowered.contains("black") || lowered.contains("heavy") { traits |= bold }
        if lowered.contains("condensed") { traits |= condensed }
        if lowered.contains("expanded") { traits |= expanded }
        if lowered.contains("mono") || lowered.contains("courier") || lowered.contains("menlo") { traits |= monoSpace }
        return traits
    }

    /// The face name that goes with the style bits: "Regular", "Bold", "Italic" or "Bold Italic".
    public static func faceName(for traits: UInt32) -> String {
        switch (traits & bold != 0, traits & italic != 0) {
        case (true, true): return "Bold Italic"
        case (true, false): return "Bold"
        case (false, true): return "Italic"
        case (false, false): return "Regular"
        }
    }

    /// The weight, from -1 to 1, that goes with a bold bit.
    public static func weight(for traits: UInt32) -> Double { traits & bold != 0 ? 0.4 : 0 }
}
