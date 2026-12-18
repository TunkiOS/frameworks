// Element subscripts for GLKit's vector, matrix and quaternion types.
// Swift imports each of them as a struct that is a plain run of Floats, so
// element `i` is the Float stored `i` strides from the start.

/// Reads the `index`-th value of type `T` from the storage `aggregate` points to.
///
/// The caller guarantees the storage holds at least `index + 1` values.
@inlinable @inline(__always)
public func _indexHomogeneousValue<TTT, T>(_ aggregate: UnsafePointer<TTT>, _ index: Int) -> T {
    let offset = MemoryLayout<T>.stride &* index
    return UnsafeRawPointer(aggregate).load(fromByteOffset: offset, as: T.self)
}

extension _GLKMatrix2 {
    /// The `i`-th component of the matrix, in storage order; traps outside `0..<4`.
    @inlinable public subscript(i: Int) -> Float {
        @inline(__always) get {
            precondition(i >= 0, "Negative GLKMatrix2 index out of range")
            precondition(i < 4, "GLKMatrix2 index out of range")
            return withUnsafeBytes(of: self) { raw in
                raw.load(fromByteOffset: i &* MemoryLayout<Float>.stride, as: Float.self)
            }
        }
    }
}

extension _GLKVector2 {
    /// The `i`-th component of the vector, in storage order; traps outside `0..<2`.
    @inlinable public subscript(i: Int) -> Float {
        @inline(__always) get {
            precondition(i >= 0, "Negative GLKVector2 index out of range")
            precondition(i < 2, "GLKVector2 index out of range")
            return withUnsafeBytes(of: self) { raw in
                raw.load(fromByteOffset: i &* MemoryLayout<Float>.stride, as: Float.self)
            }
        }
    }
}

extension _GLKMatrix3 {
    /// The `i`-th component of the matrix, in storage order; traps outside `0..<9`.
    @inlinable public subscript(i: Int) -> Float {
        @inline(__always) get {
            precondition(i >= 0, "Negative GLKMatrix3 index out of range")
            precondition(i < 9, "GLKMatrix3 index out of range")
            return withUnsafeBytes(of: self) { raw in
                raw.load(fromByteOffset: i &* MemoryLayout<Float>.stride, as: Float.self)
            }
        }
    }
}

extension _GLKVector3 {
    /// The `i`-th component of the vector, in storage order; traps outside `0..<3`.
    @inlinable public subscript(i: Int) -> Float {
        @inline(__always) get {
            precondition(i >= 0, "Negative GLKVector3 index out of range")
            precondition(i < 3, "GLKVector3 index out of range")
            return withUnsafeBytes(of: self) { raw in
                raw.load(fromByteOffset: i &* MemoryLayout<Float>.stride, as: Float.self)
            }
        }
    }
}

extension _GLKMatrix4 {
    /// The `i`-th component of the matrix, in storage order; traps outside `0..<16`.
    @inlinable public subscript(i: Int) -> Float {
        @inline(__always) get {
            precondition(i >= 0, "Negative GLKMatrix4 index out of range")
            precondition(i < 16, "GLKMatrix4 index out of range")
            return withUnsafeBytes(of: self) { raw in
                raw.load(fromByteOffset: i &* MemoryLayout<Float>.stride, as: Float.self)
            }
        }
    }
}

extension _GLKVector4 {
    /// The `i`-th component of the vector, in storage order; traps outside `0..<4`.
    @inlinable public subscript(i: Int) -> Float {
        @inline(__always) get {
            precondition(i >= 0, "Negative GLKVector4 index out of range")
            precondition(i < 4, "GLKVector4 index out of range")
            return withUnsafeBytes(of: self) { raw in
                raw.load(fromByteOffset: i &* MemoryLayout<Float>.stride, as: Float.self)
            }
        }
    }
}

extension _GLKQuaternion {
    /// The `i`-th component of the quaternion, in storage order; traps outside `0..<4`.
    @inlinable public subscript(i: Int) -> Float {
        @inline(__always) get {
            precondition(i >= 0, "Negative GLKQuaternion index out of range")
            precondition(i < 4, "GLKQuaternion index out of range")
            return withUnsafeBytes(of: self) { raw in
                raw.load(fromByteOffset: i &* MemoryLayout<Float>.stride, as: Float.self)
            }
        }
    }
}
