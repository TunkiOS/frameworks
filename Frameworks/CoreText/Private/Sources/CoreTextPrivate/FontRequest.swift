import SwiftTextCatalog

/// What is asked of a font, by the name the framework has for it.
public typealias FontRequest = SwiftTextCatalog.FontRequest

extension FontRequest {
    /// Bits of `FontTraits.symbolic` it must have.
    public var symbolicTraits: UInt32? {
        get { kinds?.symbolic }
        set { kinds = newValue.map(FontTraits.Kinds.init(symbolic:)) }
    }
}

extension FontTraits {
    /// The bits that tell faces of a family apart.
    static let faceBits = Kinds.ofFaces.symbolic
}
