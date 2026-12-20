import CoreGraphicsPrivate
import Foundation
import Silica

private final class NativeShading: NSObject {
    let value: ShadingValue
    let function: NativeFunction
    let space: NativeColorSpace

    init(value: ShadingValue, function: NativeFunction, space: NativeColorSpace) {
        self.value = value
        self.function = function
        self.space = space
    }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.shading }
}

private func shading(_ handle: OpaquePointer?) -> NativeShading? {
    handle.map { Unmanaged<NativeShading>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func retainedShading(_ value: NativeShading) -> OpaquePointer {
    OpaquePointer(Unmanaged.passRetained(value).toOpaque())
}

private func makeShading(_ space: OpaquePointer?, _ function: OpaquePointer?, geometry: ShadingValue.Geometry,
                         extendStart: Bool, extendEnd: Bool, headroom: Float? = nil) -> OpaquePointer? {
    guard let space = colorSpace(space), let function = graphicsFunction(function),
          let value = ShadingValue(space: space.descriptor, function: function.value, geometry: geometry,
                                   extendStart: extendStart, extendEnd: extendEnd, headroom: headroom) else { return nil }
    return retainedShading(NativeShading(value: value, function: function, space: space))
}

private func axial(_ start: CGPoint, _ end: CGPoint) -> ShadingValue.Geometry {
    .axial(Point(x: start.x, y: start.y), Point(x: end.x, y: end.y))
}

private func radial(_ start: CGPoint, _ startRadius: Double, _ end: CGPoint, _ endRadius: Double) -> ShadingValue.Geometry {
    .radial(Point(x: start.x, y: start.y), startRadius, Point(x: end.x, y: end.y), endRadius)
}

/// Returns the Core Foundation identity of a shading.
@c(CGShadingGetTypeID)
public func shadingTypeID() -> UInt { NativeGraphicsTypeID.shading }

/// Creates an axial shading.
@c(CGShadingCreateAxial)
public func createAxialShading(_ space: OpaquePointer?, _ start: CGPoint, _ end: CGPoint, _ function: OpaquePointer?,
                               _ extendStart: Bool, _ extendEnd: Bool) -> OpaquePointer? {
    makeShading(space, function, geometry: axial(start, end), extendStart: extendStart, extendEnd: extendEnd)
}

/// Creates an axial shading with explicit peak brightness.
@c(CGShadingCreateAxialWithContentHeadroom)
public func createAxialShadingHeadroom(_ headroom: Float, _ space: OpaquePointer?, _ start: CGPoint, _ end: CGPoint,
                                       _ function: OpaquePointer?, _ extendStart: Bool, _ extendEnd: Bool) -> OpaquePointer? {
    makeShading(space, function, geometry: axial(start, end), extendStart: extendStart, extendEnd: extendEnd, headroom: headroom)
}

/// Creates a radial shading.
@c(CGShadingCreateRadial)
public func createRadialShading(_ space: OpaquePointer?, _ start: CGPoint, _ startRadius: Double, _ end: CGPoint,
                                _ endRadius: Double, _ function: OpaquePointer?, _ extendStart: Bool, _ extendEnd: Bool) -> OpaquePointer? {
    makeShading(space, function, geometry: radial(start, startRadius, end, endRadius),
                extendStart: extendStart, extendEnd: extendEnd)
}

/// Creates a radial shading with explicit peak brightness.
@c(CGShadingCreateRadialWithContentHeadroom)
public func createRadialShadingHeadroom(_ headroom: Float, _ space: OpaquePointer?, _ start: CGPoint,
                                        _ startRadius: Double, _ end: CGPoint, _ endRadius: Double, _ function: OpaquePointer?,
                                        _ extendStart: Bool, _ extendEnd: Bool) -> OpaquePointer? {
    makeShading(space, function, geometry: radial(start, startRadius, end, endRadius),
                extendStart: extendStart, extendEnd: extendEnd, headroom: headroom)
}

/// Retains a shading.
@c(CGShadingRetain)
public func retainShading(_ handle: OpaquePointer?) -> OpaquePointer? { shading(handle).map(retainedShading) }

/// Releases a shading.
@c(CGShadingRelease)
public func releaseShading(_ handle: OpaquePointer?) {
    if let handle { Unmanaged<NativeShading>.fromOpaque(UnsafeRawPointer(handle)).release() }
}

/// Returns the shading's recorded peak brightness.
@c(CGShadingGetContentHeadroom)
public func shadingHeadroom(_ handle: OpaquePointer?) -> Float { shading(handle)?.value.contentHeadroom ?? 0 }

/// Evaluates a shading's function and draws its colors over the clipping area.
@c(CGContextDrawShading)
public func drawShading(_ context: OpaquePointer?, _ handle: OpaquePointer?) {
    guard let shading = shading(handle)?.value else { return }
    drawBitmapContext(context) { graphics in
        guard let gradient = shading.gradient() else { return }
        switch shading.geometry {
        case let .axial(start, end):
            graphics.drawLinearGradient(gradient, start: start, end: end, options: shading.options)
        case let .radial(start, startRadius, end, endRadius):
            graphics.drawRadialGradient(gradient, startCenter: start, startRadius: startRadius,
                                        endCenter: end, endRadius: endRadius, options: shading.options)
        }
    }
}
