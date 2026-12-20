import CoreFoundation
import CoreGraphicsPrivate
import Foundation
import Silica

private final class NativeGradient: NSObject {
    let value: GradientValue
    let space: NativeColorSpace

    init(value: GradientValue, space: NativeColorSpace) {
        self.value = value
        self.space = space
    }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.gradient }
}

private func gradient(_ handle: OpaquePointer?) -> NativeGradient? {
    handle.map { Unmanaged<NativeGradient>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func retainedGradient(_ value: NativeGradient) -> OpaquePointer {
    OpaquePointer(Unmanaged.passRetained(value).toOpaque())
}

private func makeGradient(_ space: OpaquePointer?, _ components: UnsafePointer<Double>?,
                          _ locations: UnsafePointer<Double>?, _ count: Int, headroom: Float? = nil) -> OpaquePointer? {
    guard let space = colorSpace(space), let components, count >= 2,
          space.components > 0, count <= Int.max / (space.components + 1) else { return nil }
    let values = Array(UnsafeBufferPointer(start: components, count: count * (space.components + 1)))
    let positions = locations.map { Array(UnsafeBufferPointer(start: $0, count: count)) }
    guard let gradient = GradientValue(space: space.descriptor, components: values, count: count,
                                       locations: positions, headroom: headroom) else { return nil }
    return retainedGradient(NativeGradient(value: gradient, space: space))
}

/// Returns the gradient's Core Foundation type identifier.
@c(CGGradientGetTypeID)
public func gradientTypeID() -> UInt { NativeGraphicsTypeID.gradient }

/// Creates a gradient from a list of color components and opacities.
@c(CGGradientCreateWithColorComponents)
public func createGradient(_ space: OpaquePointer?, _ components: UnsafePointer<Double>?,
                           _ locations: UnsafePointer<Double>?, _ count: Int) -> OpaquePointer? {
    makeGradient(space, components, locations, count)
}

/// Creates a gradient with recorded peak brightness.
@c(CGGradientCreateWithContentHeadroom)
public func createGradientHeadroom(_ headroom: Float, _ space: OpaquePointer?, _ components: UnsafePointer<Double>?,
                                   _ locations: UnsafePointer<Double>?, _ count: Int) -> OpaquePointer? {
    makeGradient(space, components, locations, count, headroom: headroom)
}

/// Creates a gradient from color objects, converting them to the target space.
@c(CGGradientCreateWithColors)
public func createGradientColors(_ space: OpaquePointer?, _ colors: UnsafeRawPointer?,
                                 _ locations: UnsafePointer<Double>?) -> OpaquePointer? {
    guard let colors else { return nil }
    let array = Unmanaged<CFArray>.fromOpaque(colors).takeUnretainedValue()
    let count = CFArrayGetCount(array)
    guard count >= 2 else { return nil }
    let space = colorSpace(space) ?? NativeColorSpace(ColorSpaceDescriptor(named: "kCGColorSpaceGenericRGB")!)
    var values: [ColorValue] = []
    values.reserveCapacity(count)
    for index in 0..<count {
        guard let pointer = CFArrayGetValueAtIndex(array, index),
              CFGetTypeID(Unmanaged<CFTypeRef>.fromOpaque(pointer).takeUnretainedValue()) == NativeGraphicsTypeID.color,
              let color = graphicsColor(OpaquePointer(pointer)), color.pattern == nil,
              let converted = color.value.converted(to: space.descriptor, indexedTable: color.space.table,
                                                    base: color.space.base?.descriptor) else { return nil }
        values.append(converted)
    }
    let positions = locations.map { Array(UnsafeBufferPointer(start: $0, count: count)) }
    guard let value = GradientValue(space: space.descriptor, colors: values, locations: positions) else { return nil }
    return retainedGradient(NativeGradient(value: value, space: space))
}

/// Retains a gradient.
@c(CGGradientRetain)
public func retainGradient(_ handle: OpaquePointer?) -> OpaquePointer? { gradient(handle).map(retainedGradient) }

/// Releases a gradient.
@c(CGGradientRelease)
public func releaseGradient(_ handle: OpaquePointer?) {
    if let handle { Unmanaged<NativeGradient>.fromOpaque(UnsafeRawPointer(handle)).release() }
}

/// Returns the gradient's recorded peak brightness.
@c(CGGradientGetContentHeadroom)
public func gradientHeadroom(_ handle: OpaquePointer?) -> Float { gradient(handle)?.value.contentHeadroom ?? 0 }

/// Paints a linear gradient using the renderer's individual extension options.
@c(CGContextDrawLinearGradient)
public func drawLinearGradient(_ context: OpaquePointer?, _ handle: OpaquePointer?, _ start: CGPoint,
                               _ end: CGPoint, _ options: UInt32) {
    guard let gradient = gradient(handle)?.value.renderedGradient else { return }
    drawBitmapContext(context) {
        $0.drawLinearGradient(gradient, start: Point(x: start.x, y: start.y), end: Point(x: end.x, y: end.y),
                              options: GradientOptions(rawValue: UInt8(truncatingIfNeeded: options)))
    }
}

/// Paints a radial gradient between two circles.
@c(CGContextDrawRadialGradient)
public func drawRadialGradient(_ context: OpaquePointer?, _ handle: OpaquePointer?, _ start: CGPoint,
                               _ startRadius: Double, _ end: CGPoint, _ endRadius: Double, _ options: UInt32) {
    guard startRadius >= 0, endRadius >= 0, let gradient = gradient(handle)?.value.renderedGradient else { return }
    drawBitmapContext(context) {
        $0.drawRadialGradient(gradient, startCenter: Point(x: start.x, y: start.y), startRadius: startRadius,
                              endCenter: Point(x: end.x, y: end.y), endRadius: endRadius,
                              options: GradientOptions(rawValue: UInt8(truncatingIfNeeded: options)))
    }
}
