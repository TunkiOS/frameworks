#if canImport(CoreGraphics)
import CoreGraphics

/// What a symbol image configuration sets. A value of zero, or nil, is one
/// the configuration leaves unset, so that laying one configuration over
/// another keeps the other's value there. Colors are of the caller's type.
public struct SymbolConfigurationValues<Color: Hashable>: Hashable {
    /// The point size; 0 when unset.
    public var pointSize: CGFloat = 0
    /// The weight, read only when `weightIsSet`.
    public var weight: CGFloat = 0
    /// Whether the weight is set: a weight of 0 is the regular one.
    public var weightIsSet = false
    /// The text style whose size is taken, in place of a point size and weight.
    public var textStyle: String?
    /// The scale (small 1, medium 2, large 3); 0 when unset.
    public var scale = 0
    /// The rendering mode preferred.
    public var renderingMode: SymbolRenderingMode?
    /// The colors of the rendering: one for a hierarchical rendering, several for a palette.
    public var colors: [Color]?
    /// Whether the multicolor variant is preferred where a symbol has one; the rendering mode applies elsewhere.
    public var prefersMulticolor = false
    /// How a variable value is shown; 0 when automatic.
    public var variableValueMode = 0
    /// How colors are rendered; 0 when automatic.
    public var colorRenderingMode = 0

    /// A configuration that sets nothing.
    public init() {}

    /// Whether a size is set: a text style, or a point size or weight.
    public var setsSize: Bool { textStyle != nil || pointSize != 0 || weightIsSet }

    /// These values with what `other` sets laid over them. A text style and a
    /// point size with its weight replace each other whole; a rendering mode
    /// and the colors each replace their own; a preference for multicolor
    /// adds to what is there.
    public func applying(_ other: SymbolConfigurationValues) -> SymbolConfigurationValues {
        var made = self
        if other.setsSize {
            (made.pointSize, made.weight, made.weightIsSet, made.textStyle) = (other.pointSize, other.weight, other.weightIsSet, other.textStyle)
        }
        if other.scale != 0 { made.scale = other.scale }
        if let mode = other.renderingMode { made.renderingMode = mode }
        if let colors = other.colors { made.colors = colors }
        made.prefersMulticolor = prefersMulticolor || other.prefersMulticolor
        if other.variableValueMode != 0 { made.variableValueMode = other.variableValueMode }
        if other.colorRenderingMode != 0 { made.colorRenderingMode = other.colorRenderingMode }
        return made
    }
}

/// The rendering modes a configuration may prefer.
public enum SymbolRenderingMode: String, Hashable, CaseIterable {
    case monochrome, hierarchical, palette
}
#endif
