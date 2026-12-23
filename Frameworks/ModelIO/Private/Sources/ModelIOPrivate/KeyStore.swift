import SceneCore
import SceneModel

/// The keys of an animated value, whatever its kind, read and written as doubles, one sample's worth at a time.
public protocol KeyStore {
    /// The times that have a key, in order.
    var times: [Double] { get }
    /// How a value between two keys is found.
    var interpolation: AnimatedValueInterpolation { get set }
    /// Whether the keys were given as floats or doubles.
    var precision: DataPrecision { get set }
    /// The numbers one sample has.
    var width: Int { get }
    /// Every key's numbers, one after the other.
    var allValues: [Double] { get }
    /// The value at a time.
    func values(at time: Double) -> [Double]
    /// Sets the key at a time.
    mutating func set(_ values: [Double], at time: Double)
    /// Replaces every key.
    mutating func reset(_ values: [Double], times: [Double])
    /// Removes every key.
    mutating func clear()
    /// Keys of the same values that no other object holds.
    func detached() -> any KeyStore
}

extension KeyStore {
    /// Sets a key, noting the precision of the first one.
    public mutating func set(_ values: [Double], at time: Double, double: Bool) {
        if precision == .undefined { precision = double ? .double : .float }
        set(values, at: time)
    }

    /// Replaces the keys, noting the precision if none was known.
    public mutating func reset(_ values: [Double], times: [Double], double: Bool) {
        if precision == .undefined { precision = double ? .double : .float }
        reset(values, times: times)
    }
}

/// Where a store keeps its engine value: in itself, or in another engine object that shares it.
public enum KeyPlace<Value> {
    /// In itself.
    case own(Value)
    /// Where another object keeps it.
    case shared(get: () -> Value, set: (Value) -> Void)

    /// The value, read or written where it is kept.
    public var value: Value {
        get {
            switch self {
            case .own(let value): value
            case .shared(let get, _): get()
            }
        }
        set {
            switch self {
            case .own: self = .own(newValue)
            case .shared(_, let set): set(newValue)
            }
        }
    }
}

/// The keys of one value: a number, a vector, a quaternion or a matrix.
public struct ValueKeys<Value: FlatValue>: KeyStore {
    private var place: KeyPlace<AnimatedValue<Value>>
    public let width: Int

    /// No keys, of values of `width` numbers.
    public init(width: Int) {
        place = .own(AnimatedValue())
        self.width = width
    }

    /// Keys another object keeps.
    public init(width: Int, get: @escaping () -> AnimatedValue<Value>, set: @escaping (AnimatedValue<Value>) -> Void) {
        place = .shared(get: get, set: set)
        self.width = width
    }

    public var times: [Double] { place.value.times }
    public var interpolation: AnimatedValueInterpolation {
        get { place.value.interpolation }
        set { place.value.interpolation = newValue }
    }
    public var precision: DataPrecision {
        get { place.value.precision }
        set { place.value.precision = newValue }
    }
    public var allValues: [Double] { place.value.values.flatMap(\.doubles) }
    public func values(at time: Double) -> [Double] { place.value.value(at: time).doubles }
    public mutating func set(_ values: [Double], at time: Double) { place.value.set(Value(doubles: values[...]), at: time) }
    public mutating func reset(_ values: [Double], times: [Double]) {
        place.value.reset(values: values.split(width: width), times: times)
    }
    public mutating func clear() { place.value.clear() }

    public func detached() -> any KeyStore {
        var copy = self
        copy.place = .own(place.value)
        return copy
    }
}

/// The keys of an array of values that are animated together.
public struct ArrayKeys<Element: FlatValue>: KeyStore {
    private var place: KeyPlace<AnimatedArray<Element>>
    /// The numbers one element has.
    public let components: Int

    /// No keys, of arrays of `elementCount`.
    public init(elementCount: Int, components: Int) {
        place = .own(AnimatedArray(elementCount: elementCount))
        self.components = components
    }

    /// Keys another object keeps.
    public init(components: Int, get: @escaping () -> AnimatedArray<Element>, set: @escaping (AnimatedArray<Element>) -> Void) {
        place = .shared(get: get, set: set)
        self.components = components
    }

    /// The elements each sample has.
    public var elementCount: Int { place.value.elementCount }
    public var width: Int { elementCount * components }
    public var times: [Double] { place.value.times }
    public var interpolation: AnimatedValueInterpolation {
        get { place.value.interpolation }
        set { place.value.interpolation = newValue }
    }
    public var precision: DataPrecision {
        get { place.value.precision }
        set { place.value.precision = newValue }
    }
    public var allValues: [Double] { place.value.values.flatMap { $0.flatMap(\.doubles) } }
    public func values(at time: Double) -> [Double] { place.value.value(at: time).flatMap(\.doubles) }

    /// Sets the key at a time; an array of fewer elements is filled out with zeros.
    public mutating func set(_ values: [Double], at time: Double) {
        let full = values.prefix(width) + [Double](repeating: 0, count: max(width - values.count, 0))
        place.value.set(Array(full).split(width: components), at: time)
    }
    public mutating func reset(_ values: [Double], times: [Double]) {
        place.value.reset(elements: values.split(width: components), times: times)
    }
    public mutating func clear() { place.value.clear() }

    public func detached() -> any KeyStore {
        var copy = self
        copy.place = .own(place.value)
        return copy
    }
}
