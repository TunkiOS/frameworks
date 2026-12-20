/// Immutable color components, including opacity, shared by the native and provider runtimes.
public struct ColorValue: Equatable, Hashable, Sendable {
    /// The space in which the components are expressed.
    public let space: ColorSpaceDescriptor
    /// The color coordinates followed by alpha.
    public let components: [Double]
    /// Dynamic range relative to SDR reference white; zero denotes an unspecified range.
    public let contentHeadroom: Float

    /// Forms a color, bounding components to their space's permitted range.
    public init?(space: ColorSpaceDescriptor, components: [Double], contentHeadroom: Float? = nil,
                 componentSpace: ColorSpaceDescriptor? = nil, indexedCount: Int? = nil) {
        guard components.count == space.components + 1 else { return nil }
        self.space = space
        let boundedSpace = componentSpace ?? space
        let values = components.dropLast().enumerated().map { index, value in
            if boundedSpace.usesExtendedRange { return value }
            if boundedSpace.model == 3 { return index == 0 ? Self.clamp(value, 0, 100) : Self.clamp(value, -128, 128) }
            if boundedSpace.model == 5 { return Self.clamp(value, 0, Double(max(0, (indexedCount ?? 256) - 1))) }
            return Self.clamp(value, 0, 1)
        }
        self.components = values + [Self.clamp(components.last!, 0, 1)]
        let headroom = contentHeadroom ?? 0
        if contentHeadroom != nil {
            guard space.model == 1, space.isHDR || space.usesExtendedRange || headroom <= 1 else { return nil }
        }
        if headroom > 0 {
            self.contentHeadroom = max(1, headroom)
        } else if space.isHDR {
            self.contentHeadroom = 1000 / 203
        } else {
            self.contentHeadroom = space.usesExtendedRange ? 0 : 1
        }
    }

    private init(space: ColorSpaceDescriptor, components: [Double], preservedHeadroom: Float) {
        self.space = space
        self.components = components
        contentHeadroom = preservedHeadroom
    }

    /// Returns the opacity component.
    public var alpha: Double { components.last! }

    /// Makes an independent value using a new opacity.
    public func withAlpha(_ alpha: Double) -> Self {
        // QUIRK: CGColorCreateCopyWithAlpha preserves even an out-of-range alpha.
        // Observed on macOS 27.0.1 with a negative alpha in ColorValueABI.c.
        Self(space: space, components: Array(components.dropLast()) + [alpha], preservedHeadroom: contentHeadroom)
    }

    private static func clamp(_ value: Double, _ minimum: Double, _ maximum: Double) -> Double {
        // Ordinary comparisons also preserve NaN, as the SDK's creation APIs do.
        if value < minimum { return minimum }
        if value > maximum { return maximum }
        return value
    }

    /// The color in an RGB rendering destination using basic model conversion.
    /// Indexed colors can supply their palette and its component space.
    public func rgba(indexedTable: [UInt8] = [], base: ColorSpaceDescriptor? = nil) -> (Double, Double, Double, Double)? {
        switch space.model {
        case 0: return (components[0], components[0], components[0], alpha)
        case 1: return (components[0], components[1], components[2], alpha)
        case 2:
            let k = components[3]
            return ((1 - components[0]) * (1 - k), (1 - components[1]) * (1 - k), (1 - components[2]) * (1 - k), alpha)
        case 5:
            guard let base, base.components > 0, components[0].isFinite, components[0] >= 0,
                  components[0] < Double(indexedTable.count / base.components) else { return nil }
            let start = Int(components[0]) * base.components
            let colors = indexedTable[start..<start + base.components].map { Double($0) / 255 }
            return Self(space: base, components: colors + [alpha])?.rgba()
        default: return nil
        }
    }

    /// Converts between the basic gray, RGB, and CMYK models without ICC matching.
    public func converted(to target: ColorSpaceDescriptor, indexedTable: [UInt8] = [], base: ColorSpaceDescriptor? = nil) -> Self? {
        if target == space { return self }
        guard let (red, green, blue, alpha) = rgba(indexedTable: indexedTable, base: base) else { return nil }
        let coordinates: [Double]
        switch target.model {
        case 0: coordinates = [0.2126 * red + 0.7152 * green + 0.0722 * blue]
        case 1: coordinates = [red, green, blue]
        case 2:
            let black = 1 - max(red, green, blue)
            coordinates = black >= 1 ? [0, 0, 0, 1] : [red, green, blue].map { (1 - $0 - black) / (1 - black) } + [black]
        default: return nil
        }
        return Self(space: target, components: coordinates + [alpha])
    }
}
