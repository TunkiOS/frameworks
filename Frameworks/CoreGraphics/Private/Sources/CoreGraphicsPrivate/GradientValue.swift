import Silica

/// Immutable gradient colors and locations independent of their object runtime.
public struct GradientValue: Sendable {
    /// The color space in which the gradient is defined.
    public let space: ColorSpaceDescriptor
    /// The colors arranged at their normalized locations.
    public let colors: [ColorValue]
    /// Sorted locations corresponding to the colors.
    public let locations: [Double]
    /// Recorded peak brightness relative to SDR reference white.
    public let contentHeadroom: Float

    /// Creates gradient stops and checks the color and location arrays.
    public init?(space: ColorSpaceDescriptor, colors: [ColorValue], locations: [Double]? = nil, headroom: Float? = nil) {
        guard colors.count >= 2, space.model != 5, space.model != 6,
              colors.allSatisfy({ $0.space == space }),
              let contentHeadroom = Self.contentHeadroom(in: space, explicit: headroom) else { return nil }
        let locations = locations ?? (0..<colors.count).map { Double($0) / Double(colors.count - 1) }
        guard locations.count == colors.count, locations.allSatisfy({ $0.isFinite && $0 >= 0 && $0 <= 1 }) else { return nil }
        let order = locations.indices.sorted {
            locations[$0] == locations[$1] ? $0 < $1 : locations[$0] < locations[$1]
        }
        self.space = space
        self.colors = order.map { colors[$0] }
        self.locations = order.map { locations[$0] }
        self.contentHeadroom = contentHeadroom
    }

    /// Creates stops from interleaved color components followed by opacity.
    public init?(space: ColorSpaceDescriptor, components: [Double], count: Int, locations: [Double]? = nil,
                 headroom: Float? = nil) {
        let width = space.components + 1
        guard count >= 2, width > 0, count <= Int.max / width, components.count == count * width else { return nil }
        var colors: [ColorValue] = []
        colors.reserveCapacity(count)
        for index in 0..<count {
            guard let color = ColorValue(space: space, components: Array(components[index * width..<(index + 1) * width])) else { return nil }
            colors.append(color)
        }
        self.init(space: space, colors: colors, locations: locations, headroom: headroom)
    }

    /// The headroom accepted by gradients and shadings for their color space.
    public static func contentHeadroom(in space: ColorSpaceDescriptor, explicit: Float?) -> Float? {
        if let explicit {
            guard space.usesExtendedRange || space.isHDR else { return nil }
            if explicit < 0 { return 0 }
            if explicit > 0 { return max(1, explicit) }
            return explicit
        }
        if space.isHDR { return 1000 / 203 }
        return space.usesExtendedRange ? 0 : 1
    }

    /// Converts the gradient to the rendering engine's RGB stops.
    public var renderedGradient: Gradient? {
        var stops: [Gradient.Stop] = []
        for (color, location) in zip(colors, locations) {
            guard let (red, green, blue, alpha) = color.rgba() else { return nil }
            stops.append(Gradient.Stop(color: Color(red: red, green: green, blue: blue, alpha: alpha), location: location))
        }
        return Gradient(stops: stops)
    }
}
