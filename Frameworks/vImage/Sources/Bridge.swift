import vImagePrivate

/// A buffer as the private module takes it. Nil for no buffer, which C callers can pass whatever the header says.
@inline(__always) func plane(_ buffer: UnsafePointer<vImage_Buffer>?) -> Plane? {
    guard let buffer, Int(bitPattern: buffer) != 0 else { return nil }
    return Plane(data: buffer.pointee.data, height: Int(bitPattern: buffer.pointee.height),
                 width: Int(bitPattern: buffer.pointee.width), rowBytes: buffer.pointee.rowBytes)
}

/// The same for a buffer the header says is there.
@inline(__always) func plane(_ buffer: UnsafePointer<vImage_Buffer>) -> Plane? {
    plane(unsafeBitCast(buffer, to: UnsafePointer<vImage_Buffer>?.self))
}

/// A pointer the header says is there, as one that may not be: C callers can pass none all the same.
@inline(__always) func optional<T>(_ pointer: UnsafePointer<T>) -> UnsafePointer<T>? {
    unsafeBitCast(pointer, to: UnsafePointer<T>?.self)
}

/// The same for a pointer to write through.
@inline(__always) func optional<T>(_ pointer: UnsafeMutablePointer<T>) -> UnsafeMutablePointer<T>? {
    unsafeBitCast(pointer, to: UnsafeMutablePointer<T>?.self)
}

/// An affine transform of six doubles, as the private module takes it.
@inline(__always) func affine(_ transform: UnsafeRawPointer) -> Geometry.Affine {
    let m = transform.assumingMemoryBound(to: Double.self)
    return Geometry.Affine(a: m[0], b: m[1], c: m[2], d: m[3], tx: m[4], ty: m[5])
}

/// An array of pointers to buffers, as planes. Nil when there is no array.
@inline(__always) func planes(_ buffers: UnsafeMutablePointer<UnsafePointer<vImage_Buffer>?>, _ count: UInt32) -> [Plane?]? {
    guard let buffers = optional(buffers) else { return nil }
    return (0..<Int(count)).map { plane(buffers[$0]) }
}

/// The gamma curve behind a GammaFunction.
@inline(__always) func curve(_ function: UnsafeMutableRawPointer?) -> Transform.Gamma? {
    function.map { Unmanaged<Transform.Gamma>.fromOpaque($0).takeUnretainedValue() }
}

/// An object the header says is there, as one that may not be.
@inline(__always) func optional<T: AnyObject>(_ object: T) -> T? {
    unsafeBitCast(object, to: T?.self)
}
