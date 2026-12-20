import CoreFoundation
import CoreGraphicsPrivate
import Foundation

final class NativeColor: NSObject {
    let space: NativeColorSpace
    let value: ColorValue
    let pattern: NativePattern?
    let componentBuffer: UnsafeMutablePointer<Double>

    init(space: NativeColorSpace, value: ColorValue, pattern: NativePattern? = nil) {
        self.space = space
        self.value = value
        self.pattern = pattern
        componentBuffer = .allocate(capacity: value.components.count)
        componentBuffer.initialize(from: value.components, count: value.components.count)
    }

    deinit { componentBuffer.deallocate() }
    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.color }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NativeColor else { return false }
        return self === other || (space == other.space && value == other.value && pattern === other.pattern)
    }

    override var hash: Int {
        var hasher = Hasher()
        hasher.combine(space.hash)
        hasher.combine(value)
        hasher.combine(pattern.map(ObjectIdentifier.init))
        return hasher.finalize()
    }

    var rgba: (Double, Double, Double, Double)? {
        value.rgba(indexedTable: space.table, base: space.base?.descriptor)
    }
}

func graphicsColor(_ handle: OpaquePointer?) -> NativeColor? {
    handle.map { Unmanaged<NativeColor>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func retained(_ color: NativeColor) -> OpaquePointer {
    OpaquePointer(Unmanaged.passRetained(color).toOpaque())
}

func colorValue(in space: NativeColorSpace, components: [Double], headroom: Float? = nil) -> ColorValue? {
    let count = space.base.map { $0.components > 0 ? space.table.count / $0.components : 0 }
    return ColorValue(space: space.descriptor, components: components, contentHeadroom: headroom,
                      componentSpace: space.descriptor.model == 6 ? space.base?.descriptor : nil, indexedCount: count)
}

private func makeColor(_ space: NativeColorSpace, _ components: [Double], headroom: Float? = nil,
                       pattern: NativePattern? = nil) -> NativeColor? {
    colorValue(in: space, components: components, headroom: headroom).map { NativeColor(space: space, value: $0, pattern: pattern) }
}

private func namedColor(_ name: String, _ components: [Double]) -> NativeColor {
    makeColor(NativeColorSpace(ColorSpaceDescriptor(named: name)!), components)!
}

/// Creates a non-pattern color from its coordinates.
@c(CGColorCreate)
public func createColor(_ space: OpaquePointer?, _ components: UnsafePointer<Double>?) -> OpaquePointer? {
    guard let space = colorSpace(space), space.descriptor.model != 6, let components else { return nil }
    return makeColor(space, Array(UnsafeBufferPointer(start: components, count: space.components + 1))).map(retained)
}

/// Creates a grayscale color.
@c(CGColorCreateGenericGray)
public func createGrayColor(_ gray: Double, _ alpha: Double) -> OpaquePointer {
    retained(namedColor("kCGColorSpaceGenericGray", [gray, alpha]))
}

/// Creates a generic RGB color.
@c(CGColorCreateGenericRGB)
public func createRGBColor(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double) -> OpaquePointer {
    retained(namedColor("kCGColorSpaceGenericRGB", [red, green, blue, alpha]))
}

/// Creates a generic CMYK color.
@c(CGColorCreateGenericCMYK)
public func createCMYKColor(_ cyan: Double, _ magenta: Double, _ yellow: Double, _ black: Double, _ alpha: Double) -> OpaquePointer {
    retained(namedColor("kCGColorSpaceGenericCMYK", [cyan, magenta, yellow, black, alpha]))
}

/// Creates a gamma 2.2 grayscale color.
@c(CGColorCreateGenericGrayGamma2_2)
public func createGammaGrayColor(_ gray: Double, _ alpha: Double) -> OpaquePointer {
    retained(namedColor("kCGColorSpaceGenericGrayGamma2_2", [gray, alpha]))
}

/// Creates an sRGB color.
@c(CGColorCreateSRGB)
public func createSRGBColor(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double) -> OpaquePointer {
    retained(namedColor("kCGColorSpaceSRGB", [red, green, blue, alpha]))
}

/// Creates a color with an explicit content range.
@c(CGColorCreateWithContentHeadroom)
public func createHeadroomColor(_ headroom: Float, _ space: OpaquePointer?, _ red: Double, _ green: Double, _ blue: Double, _ alpha: Double) -> OpaquePointer? {
    guard let space = colorSpace(space) else { return nil }
    return makeColor(space, [red, green, blue, alpha], headroom: headroom).map(retained)
}

/// Returns the color's HDR content range.
@c(CGColorGetContentHeadroom)
public func colorHeadroom(_ color: OpaquePointer?) -> Float { graphicsColor(color)?.value.contentHeadroom ?? 0 }

private enum ConstantColors {
    nonisolated(unsafe) static let values: [String: NativeColor] = [
        "kCGColorWhite": namedColor("kCGColorSpaceGenericGrayGamma2_2", [1, 1]),
        "kCGColorBlack": namedColor("kCGColorSpaceGenericGrayGamma2_2", [0, 1]),
        "kCGColorClear": namedColor("kCGColorSpaceGenericGrayGamma2_2", [0, 0])
    ]
}

/// Returns the shared constant named by the caller.
@c(CGColorGetConstantColor)
public func constantColor(_ name: UnsafeRawPointer?) -> OpaquePointer? {
    guard let name else { return nil }
    let key = Unmanaged<CFString>.fromOpaque(name).takeUnretainedValue() as String
    return ConstantColors.values[key].map { OpaquePointer(Unmanaged.passUnretained($0).toOpaque()) }
}

/// Creates a color retaining its drawing pattern.
@c(CGColorCreateWithPattern)
public func createPatternColor(_ space: OpaquePointer?, _ pattern: OpaquePointer?, _ components: UnsafePointer<Double>?) -> OpaquePointer? {
    guard let space = colorSpace(space), space.descriptor.model == 6, let pattern = graphicsPattern(pattern),
          pattern.isColored == (space.base == nil), let components else { return nil }
    return makeColor(space, Array(UnsafeBufferPointer(start: components, count: space.components + 1)), pattern: pattern).map(retained)
}

/// Retains an immutable color as its copy.
@c(CGColorCreateCopy)
public func copyColor(_ color: OpaquePointer?) -> OpaquePointer? { graphicsColor(color).map(retained) }

/// Copies a color with a new opacity.
@c(CGColorCreateCopyWithAlpha)
public func copyColorWithAlpha(_ color: OpaquePointer?, _ alpha: Double) -> OpaquePointer? {
    guard let color = graphicsColor(color) else { return nil }
    return retained(NativeColor(space: color.space, value: color.value.withAlpha(alpha), pattern: color.pattern))
}

/// Converts a color to the destination's component model.
@c(CGColorCreateCopyByMatchingToColorSpace)
public func matchColor(_ space: OpaquePointer?, _ intent: Int32, _ color: OpaquePointer?, _ options: UnsafeRawPointer?) -> OpaquePointer? {
    guard let space = colorSpace(space), let color = graphicsColor(color), color.pattern == nil else { return nil }
    if space == color.space { return retained(color) }
    guard let value = color.value.converted(to: space.descriptor, indexedTable: color.space.table, base: color.space.base?.descriptor) else { return nil }
    return retained(NativeColor(space: space, value: value))
}

/// Retains a color.
@c(CGColorRetain)
public func retainColor(_ color: OpaquePointer?) -> OpaquePointer? { copyColor(color) }

/// Releases a color.
@c(CGColorRelease)
public func releaseColor(_ color: OpaquePointer?) {
    if let color { Unmanaged<NativeColor>.fromOpaque(UnsafeRawPointer(color)).release() }
}

/// Determines whether two colors have equal components, spaces and patterns.
@c(CGColorEqualToColor)
public func equalColors(_ lhs: OpaquePointer?, _ rhs: OpaquePointer?) -> Bool {
    lhs == rhs || graphicsColor(lhs)?.isEqual(graphicsColor(rhs)) == true
}

/// Returns the number of components including opacity.
@c(CGColorGetNumberOfComponents)
public func colorComponentCount(_ color: OpaquePointer?) -> Int { graphicsColor(color)?.value.components.count ?? 0 }

/// Returns the color's stable component buffer.
@c(CGColorGetComponents)
public func colorComponents(_ color: OpaquePointer?) -> UnsafePointer<Double>? {
    graphicsColor(color).map { UnsafePointer($0.componentBuffer) }
}

/// Returns the opacity component.
@c(CGColorGetAlpha)
public func colorAlpha(_ color: OpaquePointer?) -> Double { graphicsColor(color)?.value.alpha ?? 0 }

/// Returns the color's borrowed space.
@c(CGColorGetColorSpace)
public func getColorSpace(_ color: OpaquePointer?) -> OpaquePointer? {
    graphicsColor(color).map { OpaquePointer(Unmanaged.passUnretained($0.space).toOpaque()) }
}

/// Returns the pattern retained by the color, if present.
@c(CGColorGetPattern)
public func getColorPattern(_ color: OpaquePointer?) -> OpaquePointer? {
    graphicsColor(color)?.pattern.map { OpaquePointer(Unmanaged.passUnretained($0).toOpaque()) }
}

/// Returns the Core Foundation type identifier of colors.
@c(CGColorGetTypeID)
public func colorTypeID() -> UInt { NativeGraphicsTypeID.color }
