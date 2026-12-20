import CoreGraphicsPrivate
import Foundation

final class NativeFunction: NSObject {
    let value: FunctionValue

    init(_ value: FunctionValue) { self.value = value }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.function }
}

func graphicsFunction(_ handle: OpaquePointer?) -> NativeFunction? {
    handle.map { Unmanaged<NativeFunction>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func retainedFunction(_ value: NativeFunction) -> OpaquePointer {
    OpaquePointer(Unmanaged.passRetained(value).toOpaque())
}

/// Returns the Core Foundation identity of a function.
@c(CGFunctionGetTypeID)
public func functionTypeID() -> UInt { NativeGraphicsTypeID.function }

/// Creates a callback function, retaining its bounds and callback ownership.
@c(CGFunctionCreate)
public func createFunction(_ info: UnsafeMutableRawPointer?, _ domainDimension: Int, _ domain: UnsafePointer<Double>?,
                           _ rangeDimension: Int, _ range: UnsafePointer<Double>?,
                           _ callbacks: UnsafePointer<CGFunctionCallbacks>?) -> OpaquePointer? {
    guard let callbacks = callbacks?.pointee, let evaluate = callbacks.evaluate,
          domainDimension > 0, domainDimension <= Int.max / 2,
          rangeDimension > 0, rangeDimension <= Int.max / 2 else { return nil }
    let inputs = domain.map { Array(UnsafeBufferPointer(start: $0, count: domainDimension * 2)) }
    let outputs = range.map { Array(UnsafeBufferPointer(start: $0, count: rangeDimension * 2)) }
    guard let value = FunctionValue(domainDimension: domainDimension, domain: inputs, rangeDimension: rangeDimension,
                                    range: outputs, evaluate: { values in
        var result = [CGFloat](repeating: 0, count: rangeDimension)
        let inputs = values.map { CGFloat($0) }
        inputs.withUnsafeBufferPointer { input in
            result.withUnsafeMutableBufferPointer { output in
                evaluate(info, input.baseAddress!, output.baseAddress!)
            }
        }
        return result.map { Double($0) }
    }, release: { callbacks.releaseInfo?(info) }) else { return nil }
    return retainedFunction(NativeFunction(value))
}

/// Retains a function.
@c(CGFunctionRetain)
public func retainFunction(_ handle: OpaquePointer?) -> OpaquePointer? { graphicsFunction(handle).map(retainedFunction) }

/// Releases a function.
@c(CGFunctionRelease)
public func releaseFunction(_ handle: OpaquePointer?) {
    if let handle { Unmanaged<NativeFunction>.fromOpaque(UnsafeRawPointer(handle)).release() }
}
