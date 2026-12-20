import CoreGraphics
import Foundation

/// A filter's values: its name, whether it is on, and its inputs by key.
public final class FilterState {
    /// Makes an unnamed filter that is on.
    public init(name: String = "") { self.name = name }
    /// The kind of filter, such as "gaussianBlur" or "colorSaturate".
    public var name: String
    /// Whether the filter applies.
    public var enabled = true
    /// The values set for the filter, by key such as "inputRadius".
    public var inputs: [String: Any] = [:]

    /// An input that is a number.
    public func number(_ key: String) -> Double? { (inputs[key] as? NSNumber)?.doubleValue }

    /// Takes every value from another filter.
    public func copyValues(from other: FilterState) {
        name = other.name; enabled = other.enabled; inputs = other.inputs
    }
}

/// What a backdrop layer's filters do to what is behind it.
public enum BackdropEffect {
    /// The blur radius, in points (0 without a blur), and the saturation (1 without a change) that the filters, in order, ask for.
    public static func of(_ filters: [FilterState]) -> (radius: Double, saturation: Double) {
        var radius = 0.0, saturation = 1.0
        for filter in filters where filter.enabled {
            switch filter.name {
            case "gaussianBlur", "variableBlur": radius = max(radius, filter.number("inputRadius") ?? 0)
            case "colorSaturate": saturation *= filter.number("inputAmount") ?? 1
            default: break
            }
        }
        return (radius, saturation)
    }
}
