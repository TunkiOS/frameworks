import Foundation

/// The value of an item's attribute, as queries compare it.
public enum AttributeValue: Equatable, Sendable {
    case text(String)
    /// A number, 0 or 1 for a boolean, or a date in seconds since the start of 2001.
    case number(Double)
    /// Each value is compared on its own.
    case list([AttributeValue])

    /// The values to compare.
    var elements: [AttributeValue] {
        if case .list(let values) = self { return values.flatMap(\.elements) }
        return [self]
    }
}
