/// How a kind of animated value lies in the C arrays programs pass: its components, and the bytes from one value to the
/// next as floats and as doubles. A three-component vector takes the room of four, and a matrix is four columns of four.
public struct ValueShape: Hashable, Sendable {
    /// The numbers one value has.
    public let components: Int
    /// The bytes from one value to the next in an array of floats.
    public let floatStride: Int
    /// The bytes from one value to the next in an array of doubles.
    public let doubleStride: Int

    /// One number.
    public static let scalar = ValueShape(components: 1, floatStride: 4, doubleStride: 8)
    /// A vector of two.
    public static let vector2 = ValueShape(components: 2, floatStride: 8, doubleStride: 16)
    /// A vector of three.
    public static let vector3 = ValueShape(components: 3, floatStride: 16, doubleStride: 32)
    /// A vector of four, or a quaternion.
    public static let vector4 = ValueShape(components: 4, floatStride: 16, doubleStride: 32)
    /// A four by four matrix.
    public static let matrix = ValueShape(components: 16, floatStride: 64, doubleStride: 128)

    /// `count` values from memory, as doubles, one after the other.
    public func read(_ pointer: UnsafeRawPointer, count: Int, double: Bool) -> [Double] {
        guard count > 0 else { return [] }
        let (stride, width) = double ? (doubleStride, 8) : (floatStride, 4)
        var result: [Double] = []
        result.reserveCapacity(count * components)
        for value in 0..<count {
            for component in 0..<components {
                let offset = value * stride + component * width
                result.append(double ? pointer.loadUnaligned(fromByteOffset: offset, as: Double.self)
                                     : Double(pointer.loadUnaligned(fromByteOffset: offset, as: Float.self)))
            }
        }
        return result
    }

    /// Writes values to memory, at most `maxCount` of them, and returns how many.
    @discardableResult
    public func write(_ values: [Double], to pointer: UnsafeMutableRawPointer, maxCount: Int, double: Bool) -> Int {
        let count = min(values.count / components, max(maxCount, 0))
        let (stride, width) = double ? (doubleStride, 8) : (floatStride, 4)
        for value in 0..<count {
            for component in 0..<components {
                let number = values[value * components + component]
                let offset = value * stride + component * width
                if double {
                    pointer.storeBytes(of: number, toByteOffset: offset, as: Double.self)
                } else {
                    pointer.storeBytes(of: Float(number), toByteOffset: offset, as: Float.self)
                }
            }
        }
        return count
    }
}
