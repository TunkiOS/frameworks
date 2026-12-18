// _CFObject: the protocol that makes Core Foundation's imported types
// compare and hash with CFEqual and CFHash.

/// Marks a Core Foundation class so that it is Hashable through `CFEqual` and `CFHash`.
public protocol _CFObject: AnyObject, Hashable {}

extension _CFObject {
    /// The hash value, taken from `CFHash`.
    public var hashValue: Int {
        Int(bitPattern: CFHash(self))
    }

    /// Feeds `CFHash` of the object into the hasher.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(CFHash(self))
    }

    /// Whether `CFEqual` reports the two objects equal.
    public static func == (left: Self, right: Self) -> Bool {
        CFEqual(left, right)
    }
}
