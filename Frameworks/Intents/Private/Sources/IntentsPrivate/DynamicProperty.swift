/// An Objective-C property that a program declares dynamic, as the intents that Xcode writes do. It is read from the property's
/// attributes, such as `T@"NSString",C,D,N`, which the Objective-C runtime documents.
public struct DynamicProperty: Equatable, Sendable {
    /// How a value is passed.
    @frozen public enum Kind: Int, Sendable {
        case object = 1, integer, boolean, double, float
    }

    public let name: String, getter: String
    /// nil if it can only be read.
    public let setter: String?
    public let kind: Kind

    /// nil if the property isn't dynamic, or is of a type that intents don't have.
    public init?(name: String, attributes: String) {
        var isDynamic = false, isReadOnly = false, getter = name, setter: String?, kind: Kind?
        for attribute in attributes.split(separator: ",") {
            let value = attribute.dropFirst()
            switch attribute.first {
            case "T": kind = Kind(type: value.first)
            case "D": isDynamic = true
            case "R": isReadOnly = true
            case "G": getter = String(value)
            case "S": setter = String(value)
            default: break
            }
        }
        guard isDynamic, let kind else { return nil }
        self.name = name
        self.getter = getter
        self.setter = isReadOnly ? nil : setter ?? "set\(name.prefix(1).uppercased())\(name.dropFirst()):"
        self.kind = kind
    }
}

extension DynamicProperty.Kind {
    fileprivate init?(type: Character?) {
        switch type {
        case "@": self = .object
        case "q", "Q", "l", "L", "i", "I", "s", "S": self = .integer
        case "B", "c", "C": self = .boolean
        case "d": self = .double
        case "f": self = .float
        default: return nil
        }
    }
}
