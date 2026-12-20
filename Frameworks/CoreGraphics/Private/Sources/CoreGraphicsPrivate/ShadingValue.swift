import Silica

/// A function evaluated along a linear axis or between two circles.
public struct ShadingValue {
    /// The geometry of the shading.
    public enum Geometry {
        /// A straight line from the start to the end point.
        case axial(Point, Point)
        /// A circle at each endpoint, including its radius.
        case radial(Point, Double, Point, Double)
    }

    /// The shading's color interpretation.
    public let space: ColorSpaceDescriptor
    /// The callback retained for sampling.
    public let function: FunctionValue
    /// Where the shading's normalized parameter runs.
    public let geometry: Geometry
    /// Which endpoints extend outside the shading.
    public let options: GradientOptions
    /// The recorded peak brightness.
    public let contentHeadroom: Float

    /// Creates a shading for a one-input function supplying color and alpha.
    public init?(space: ColorSpaceDescriptor, function: FunctionValue, geometry: Geometry,
                 extendStart: Bool, extendEnd: Bool, headroom: Float? = nil) {
        guard space.model != 5, space.model != 6, function.domainDimension == 1,
              function.rangeDimension == space.components + 1,
              let contentHeadroom = GradientValue.contentHeadroom(in: space, explicit: headroom) else { return nil }
        if case let .radial(_, startRadius, _, endRadius) = geometry {
            guard startRadius >= 0, endRadius >= 0 else { return nil }
        }
        self.space = space
        self.function = function
        self.geometry = geometry
        self.contentHeadroom = contentHeadroom
        self.options = GradientOptions(rawValue: (extendStart ? 1 : 0) | (extendEnd ? 2 : 0))
    }

    /// Samples the retained callback when the shading is drawn.
    public func gradient(samples: Int = 64) -> Gradient? {
        guard samples > 0 else { return nil }
        var colors: [ColorValue] = []
        for index in 0...samples {
            let position = Double(index) / Double(samples)
            guard let components = function([position]), let color = ColorValue(space: space, components: components) else { return nil }
            colors.append(color)
        }
        return GradientValue(space: space, colors: colors)?.renderedGradient
    }
}
