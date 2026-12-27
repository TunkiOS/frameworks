// A context's device space. What each function gives was observed with bitmap contexts on macOS 27.0.1
// (Tests/DeviceSpaceABI.c).

/// Returns what takes user space to the pixels.
///
/// QUIRK: a bitmap's device space has its origin at the top left, as its rows are stored, and so isn't what the
/// current transformation matrix alone leads to. Observed on macOS 27.0.1; Tests/DeviceSpaceABI.c pins it.
@c(CGContextGetUserSpaceToDeviceSpaceTransform)
public func contextDeviceTransform(_ value: OpaquePointer?) -> CGAffineTransform {
    guard let bitmap = bitmap(value) else { return affineMake(1, 0, 0, 1, 0, 0) }
    return affineConcat(contextGetCTM(value), affineMake(1, 0, 0, -1, 0, Double(bitmap.storage.height)))
}

/// Takes device space to user space; nil where nothing does.
private func userTransform(_ value: OpaquePointer?) -> CGAffineTransform? {
    let forward = contextDeviceTransform(value)
    return forward.a * forward.d - forward.b * forward.c == 0 ? nil : affineInvert(forward)
}

/// Converts a point to device space.
@c(CGContextConvertPointToDeviceSpace)
public func contextPointToDevice(_ value: OpaquePointer?, _ point: CGPoint) -> CGPoint {
    affinePoint(point, contextDeviceTransform(value))
}

/// Converts a point from device space.
///
/// QUIRK: where the matrix flattens the plane, points and rectangles are given back as they are, but a size is
/// taken to device space once more. Observed on macOS 27.0.1; Tests/DeviceSpaceABI.c pins it.
@c(CGContextConvertPointToUserSpace)
public func contextPointToUser(_ value: OpaquePointer?, _ point: CGPoint) -> CGPoint {
    userTransform(value).map { affinePoint(point, $0) } ?? point
}

/// Converts a size to device space, without the translation.
@c(CGContextConvertSizeToDeviceSpace)
public func contextSizeToDevice(_ value: OpaquePointer?, _ size: CGSize) -> CGSize {
    affineSize(size, contextDeviceTransform(value))
}

/// Converts a size from device space, without the translation.
@c(CGContextConvertSizeToUserSpace)
public func contextSizeToUser(_ value: OpaquePointer?, _ size: CGSize) -> CGSize {
    affineSize(size, userTransform(value) ?? contextDeviceTransform(value))
}

/// Finds the bounds of a rectangle in device space.
@c(CGContextConvertRectToDeviceSpace)
public func contextRectToDevice(_ value: OpaquePointer?, _ rect: CGRect) -> CGRect {
    value == nil ? rect : affineRect(rect, contextDeviceTransform(value))
}

/// Finds the bounds of a device rectangle in user space.
@c(CGContextConvertRectToUserSpace)
public func contextRectToUser(_ value: OpaquePointer?, _ rect: CGRect) -> CGRect {
    guard value != nil, let transform = userTransform(value) else { return rect }
    return affineRect(rect, transform)
}
