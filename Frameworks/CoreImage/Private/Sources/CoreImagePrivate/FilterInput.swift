import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// A value given to a filter's input, as the filter reads it.
public enum FilterValue: Sendable {
    /// An image.
    case image(ImageNode)
    /// A number, from an `NSNumber`.
    case number(Double)
    /// A color, not premultiplied: red, green, blue and alpha.
    case color(PixelColor)
    /// The numbers of a `CIVector`.
    case vector([CGFloat])
    /// An affine transform.
    case transform(CGAffineTransform)
}

/// An input a filter takes: its key, the kind of value, its default and its range.
public struct FilterInput: Sendable {
    /// The kind of value an input takes, with its default.
    public enum Kind: Sendable {
        /// An image; there is no default.
        case image
        /// A number with a default.
        case number(Double)
        /// A color with a default: red, green, blue and alpha.
        case color(CGFloat, CGFloat, CGFloat, CGFloat)
        /// A vector with a default.
        case vector([CGFloat])
        /// An affine transform; the default is the identity.
        case transform
    }

    /// The key the input is set by, such as `inputRadius`.
    public let key: String
    /// The kind of value and its default.
    public let kind: Kind
    /// The `CIAttributeType...` name for the input, if it has one.
    public var type: String?
    /// The least value allowed.
    public var minimum: Double?
    /// The greatest value allowed.
    public var maximum: Double?
    /// The least value a slider should offer.
    public var sliderMinimum: Double?
    /// The greatest value a slider should offer.
    public var sliderMaximum: Double?
    /// The value at which the input changes nothing.
    public var identity: Double?
    /// Whether a vector's default is also the value that changes nothing.
    public var defaultIsIdentity = false
    /// What the input does, in a sentence.
    public var summary: String

    /// The class name of the input's value in the attributes: `CIImage`, `NSNumber`, `CIColor`, `CIVector` or a transform class.
    public var className: String {
        switch kind {
        case .image: return "CIImage"
        case .number: return "NSNumber"
        case .color: return "CIColor"
        case .vector: return "CIVector"
        case .transform: return "NSAffineTransform"
        }
    }

    /// The input's name for people: `inputBackgroundImage` as "Background Image".
    public var displayName: String {
        switch key {
        case "inputRVector": return "Red Vector"
        case "inputGVector": return "Green Vector"
        case "inputBVector": return "Blue Vector"
        case "inputAVector": return "Alpha Vector"
        case "inputMaxStriationRadius": return "Maximum Striation Radius"
        default: return FilterCatalog.words(key.hasPrefix("input") ? String(key.dropFirst(5)) : key)
        }
    }

    /// An image input.
    public static func image(_ key: String = "inputImage", _ summary: String = "The image the filter works on.") -> FilterInput {
        FilterInput(key: key, kind: .image, type: "CIAttributeTypeImage", summary: summary)
    }

    /// A number input with its default, type, limits and the value that changes nothing.
    public static func number(_ key: String, _ value: Double, _ summary: String, type: String = "CIAttributeTypeScalar",
                              min: Double? = nil, max: Double? = nil, sliderMin: Double? = nil, sliderMax: Double? = nil,
                              identity: Double? = nil) -> FilterInput {
        FilterInput(key: key, kind: .number(value), type: type, minimum: min, maximum: max, sliderMinimum: sliderMin ?? min,
                    sliderMaximum: sliderMax ?? max, identity: identity, summary: summary)
    }

    /// A color input with its default.
    public static func color(_ key: String, _ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1, _ summary: String,
                             type: String = "CIAttributeTypeColor") -> FilterInput {
        FilterInput(key: key, kind: .color(r, g, b, a), type: type, summary: summary)
    }

    /// A vector input with its default and, if it has one, attribute type.
    public static func vector(_ key: String, _ values: [CGFloat], _ summary: String, type: String? = nil,
                              identity: Bool = false) -> FilterInput {
        FilterInput(key: key, kind: .vector(values), type: type, defaultIsIdentity: identity, summary: summary)
    }

    /// A transform input.
    public static func transform(_ key: String = "inputTransform", _ summary: String = "The transform to apply.") -> FilterInput {
        FilterInput(key: key, kind: .transform, type: "CIAttributeTypeTransform", summary: summary)
    }
}

/// The values a filter was given, read with the defaults of its inputs behind them.
public struct FilterParameters {
    /// The values set by key.
    public var values: [String: FilterValue]
    /// The filter's description, for the defaults; nil for an unknown one.
    public let definition: FilterDefinition?

    /// Makes parameters from values set by key.
    public init(values: [String: FilterValue], definition: FilterDefinition?) {
        self.values = values
        self.definition = definition
    }

    private func input(_ key: String) -> FilterInput? { definition?.inputs.first { $0.key == key } }

    /// The image set for a key; nil when none is.
    public func image(_ key: String = "inputImage") -> ImageNode? {
        if case .image(let node)? = values[key] { return node }
        return nil
    }

    /// The number set for a key, or its default, or 0.
    public func number(_ key: String) -> Double {
        if case .number(let value)? = values[key] { return value }
        if case .number(let value)? = input(key)?.kind { return value }
        return 0
    }

    /// The color set for a key (not premultiplied, encoded as sRGB), or its default, or opaque black.
    public func color(_ key: String) -> PixelColor {
        if case .color(let color)? = values[key] { return color }
        if case .color(let r, let g, let b, let a)? = input(key)?.kind { return PixelColor(Float(r), Float(g), Float(b), Float(a)) }
        return PixelColor(0, 0, 0, 1)
    }

    /// The vector set for a key, or its default, or nothing.
    public func vector(_ key: String) -> [CGFloat] {
        if case .vector(let values)? = values[key] { return values }
        if case .vector(let values)? = input(key)?.kind { return values }
        return []
    }

    /// The first four numbers of the vector for a key, with zeros for those it doesn't have.
    func four(_ key: String) -> PixelColor {
        let v = vector(key)
        return PixelColor((0..<4).map { $0 < v.count ? Float(v[$0]) : 0 })
    }

    /// The transform set for a key, or the identity.
    public func transform(_ key: String = "inputTransform") -> CGAffineTransform {
        if case .transform(let value)? = values[key] { return value }
        return .identity
    }
}
