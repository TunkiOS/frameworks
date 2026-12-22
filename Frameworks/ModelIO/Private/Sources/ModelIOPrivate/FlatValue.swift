import SceneCore
import SceneModel

/// A value that can be animated, as the doubles its components are.
public protocol FlatValue: AnimatableValue {
    /// The value of the first components of `doubles`.
    init(doubles: ArraySlice<Double>)
    /// The components.
    var doubles: [Double] { get }
}

extension Double: FlatValue {
    public init(doubles: ArraySlice<Double>) { self = doubles.first ?? 0 }
    public var doubles: [Double] { [self] }
}

extension Float: FlatValue {
    public init(doubles: ArraySlice<Double>) { self = Float(doubles.first ?? 0) }
    public var doubles: [Double] { [Double(self)] }
}

/// A number a vector value can have: Float or Double.
public protocol FlatScalar: AnimatableValue, BinaryFloatingPoint, SIMDScalar {}
extension Float: FlatScalar {}
extension Double: FlatScalar {}

extension SIMD2: FlatValue where Scalar: FlatScalar {
    public init(doubles: ArraySlice<Double>) { self.init(doubles.prefix(2).map { Scalar($0) }) }
    public var doubles: [Double] { [Double(x), Double(y)] }
}

extension SIMD3: FlatValue where Scalar: FlatScalar {
    public init(doubles: ArraySlice<Double>) { self.init(doubles.prefix(3).map { Scalar($0) }) }
    public var doubles: [Double] { [Double(x), Double(y), Double(z)] }
}

extension SIMD4: FlatValue where Scalar: FlatScalar {
    public init(doubles: ArraySlice<Double>) { self.init(doubles.prefix(4).map { Scalar($0) }) }
    public var doubles: [Double] { [Double(x), Double(y), Double(z), Double(w)] }
}

extension Quaternion: FlatValue {
    public init(doubles: ArraySlice<Double>) { self.init(vector: SIMD4(doubles: doubles)) }
    public var doubles: [Double] { vector.doubles }
}

extension Matrix4x4: FlatValue {
    /// The matrix of 16 numbers, a column after the other.
    public init(doubles: ArraySlice<Double>) {
        let columns = (0..<4).map { SIMD4<Float>(doubles: doubles.dropFirst($0 * 4)) }
        self.init(columns[0], columns[1], columns[2], columns[3])
    }

    public var doubles: [Double] {
        [columns.0, columns.1, columns.2, columns.3].flatMap(\.doubles)
    }
}

extension Array where Element == Double {
    /// The values of `width` numbers each that the array holds one after the other.
    func split<Value: FlatValue>(width: Int) -> [Value] {
        guard width > 0 else { return [] }
        return stride(from: 0, through: count - width, by: width).map { Value(doubles: self[$0..<($0 + width)]) }
    }
}
