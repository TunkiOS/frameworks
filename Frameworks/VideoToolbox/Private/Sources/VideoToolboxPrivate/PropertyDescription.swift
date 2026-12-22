/// What a session says about one of its properties.
public struct PropertyDescription: Equatable, Sendable {
    /// The type of a property's values.
    public enum Kind: Equatable, Sendable {
        case boolean
        case number
        /// One of a list of strings.
        case enumeration([String])
    }

    /// The type of its values, where the session gives one.
    public var kind: Kind?
    public var isReadOnly: Bool
    /// Whether it belongs in what a session saves to set up another one.
    public var isSerialized: Bool

    public init(_ kind: Kind? = nil, isReadOnly: Bool = false, isSerialized: Bool = false) {
        self.kind = kind
        self.isReadOnly = isReadOnly
        self.isSerialized = isSerialized
    }
}
