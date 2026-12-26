import SwiftTextCatalog

/// How a face differs from others in its family, by the name the framework has for it.
public typealias FontTraits = SwiftTextCatalog.FontTraits

extension FontTraits {
    /// The bits of `symbolic`.
    public static let italic: UInt32 = 1 << 0, bold: UInt32 = 1 << 1, expanded: UInt32 = 1 << 5, condensed: UInt32 = 1 << 6
    /// More bits of `symbolic`.
    public static let monoSpace: UInt32 = 1 << 10, vertical: UInt32 = 1 << 11, colorGlyphs: UInt32 = 1 << 13, composite: UInt32 = 1 << 14

    /// Traits with Core Text's bits.
    public init(symbolic: UInt32, weight: Double = 0, width: Double = 0, slant: Double = 0) {
        self.init(weight: weight, width: width, slant: slant)
        self.symbolic = symbolic
    }

    /// The traits as Core Text's bits, with the class of the design in the highest four.
    public var symbolic: UInt32 {
        get { kinds.symbolic | UInt32(designClass & 0xF) << 28 }
        set { (kinds, designClass) = (Kinds(symbolic: newValue), Int(newValue >> 28)) }
    }
}

extension FontTraits.Kinds {
    private static let bits: [(kind: FontTraits.Kinds, bit: UInt32)] = [
        (.italic, FontTraits.italic), (.bold, FontTraits.bold), (.expanded, FontTraits.expanded), (.condensed, FontTraits.condensed),
        (.monospaced, FontTraits.monoSpace), (.colored, FontTraits.colorGlyphs), (.composite, FontTraits.composite),
    ]

    /// Those of some of Core Text's bits.
    init(symbolic: UInt32) { self = Self.bits.reduce(into: []) { if symbolic & $1.bit != 0 { $0.insert($1.kind) } } }

    /// Core Text's bits for them.
    var symbolic: UInt32 { Self.bits.reduce(0) { contains($1.kind) ? $0 | $1.bit : $0 } }
}
