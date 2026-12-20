import Foundation

final class NativePattern: NSObject {
    let info: UnsafeMutableRawPointer?
    let bounds: CGRect
    let transform: CGAffineTransform
    let xStep: Double
    let yStep: Double
    let tiling: Int32
    let isColored: Bool
    let callbacks: CGPatternCallbacks

    init(info: UnsafeMutableRawPointer?, bounds: CGRect, transform: CGAffineTransform, xStep: Double, yStep: Double,
         tiling: Int32, isColored: Bool, callbacks: CGPatternCallbacks) {
        self.info = info
        self.bounds = bounds
        self.transform = transform
        self.xStep = xStep
        self.yStep = yStep
        self.tiling = tiling
        self.isColored = isColored
        self.callbacks = callbacks
    }

    deinit { callbacks.releaseInfo?(info) }
    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.pattern }
}

func graphicsPattern(_ value: OpaquePointer?) -> NativePattern? {
    value.map { Unmanaged<NativePattern>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

/// Returns the stable pattern type identity.
@c(CGPatternGetTypeID)
public func patternTypeID() -> UInt { NativeGraphicsTypeID.pattern }

/// Stores the cell parameters and takes ownership of the callback context.
@c(CGPatternCreate)
public func createPattern(_ info: UnsafeMutableRawPointer?, _ bounds: CGRect, _ matrix: CGAffineTransform,
                          _ xStep: Double, _ yStep: Double, _ tiling: Int32, _ isColored: Bool,
                          _ callbacks: UnsafePointer<CGPatternCallbacks>?) -> OpaquePointer? {
    guard let callbacks = callbacks?.pointee, callbacks.version == 0, callbacks.drawPattern != nil,
          (0...2).contains(tiling) else { return nil }
    return OpaquePointer(Unmanaged.passRetained(NativePattern(info: info, bounds: bounds, transform: matrix,
        xStep: xStep, yStep: yStep, tiling: tiling, isColored: isColored, callbacks: callbacks)).toOpaque())
}

/// Retains a pattern and its callback state.
@c(CGPatternRetain)
public func retainPattern(_ value: OpaquePointer?) -> OpaquePointer? {
    graphicsPattern(value).map { OpaquePointer(Unmanaged.passRetained($0).toOpaque()) }
}

/// Releases a pattern and, on its last reference, its callback state.
@c(CGPatternRelease)
public func releasePattern(_ value: OpaquePointer?) {
    if let value { Unmanaged<NativePattern>.fromOpaque(UnsafeRawPointer(value)).release() }
}
