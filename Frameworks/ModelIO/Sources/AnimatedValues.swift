import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel
import simd

// Animated values: samples of a number, vector, quaternion or matrix, or of an array of them, at times. The key stores of
// ModelIOPrivate hold the keys and interpolate; the classes here read and write them as the C types of their methods.

@objc @implementation extension MDLAnimatedValue {
    @nonobjc final var keys: any KeyStore = ValueKeys<Double>(width: 1)

    override init() {
        super.init()
        keys = freshKeys()
    }

    var precision: MDLDataPrecision { MDLDataPrecision(rawValue: keys.precision.rawValue) ?? .undefined }
    var timeSampleCount: UInt { UInt(keys.times.count) }
    var minimumTime: TimeInterval { keys.times.first ?? 0 }
    var maximumTime: TimeInterval { keys.times.last ?? 0 }
    var keyTimes: [NSNumber] { keys.times.map { NSNumber(value: $0) } }
    var interpolation: MDLAnimatedValueInterpolation {
        get { MDLAnimatedValueInterpolation(rawValue: keys.interpolation.rawValue) ?? .linear }
        set { keys.interpolation = AnimatedValueInterpolation(rawValue: newValue.rawValue) ?? .linear }
    }

    func isAnimated() -> Bool { keys.times.count > 1 }
    func clear() { keys.clear() }

    @objc(getTimes:maxCount:)
    func __getTimes(_ timesArray: UnsafeMutablePointer<TimeInterval>, maxCount: UInt) -> UInt {
        let times = keys.times.prefix(Int(maxCount))
        for (index, time) in times.enumerated() { timesArray[index] = time }
        return UInt(times.count)
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy: MDLAnimatedValue
        switch self {
        case let value as MDLAnimatedScalarArray: copy = MDLAnimatedScalarArray(elementCount: value.elementCount)
        case let value as MDLAnimatedVector3Array: copy = MDLAnimatedVector3Array(elementCount: value.elementCount)
        case let value as MDLAnimatedQuaternionArray: copy = MDLAnimatedQuaternionArray(elementCount: value.elementCount)
        default: copy = (type(of: self) as NSObject.Type).init() as! MDLAnimatedValue
        }
        copy.keys = keys.detached()
        return copy
    }
}

extension MDLAnimatedValue {
    /// No keys, of the kind of value the class animates.
    final func freshKeys() -> any KeyStore {
        switch self {
        case is MDLAnimatedVector2: ValueKeys<SIMD2<Double>>(width: 2)
        case is MDLAnimatedVector3: ValueKeys<SIMD3<Double>>(width: 3)
        case is MDLAnimatedVector4: ValueKeys<SIMD4<Double>>(width: 4)
        case is MDLAnimatedQuaternion: ValueKeys<Quaternion>(width: 4)
        case is MDLAnimatedMatrix4x4: ValueKeys<Matrix4x4>(width: 16)
        case is MDLAnimatedScalarArray: ArrayKeys<Double>(elementCount: 0, components: 1)
        case is MDLAnimatedVector3Array: ArrayKeys<SIMD3<Double>>(elementCount: 0, components: 3)
        case is MDLAnimatedQuaternionArray: ArrayKeys<Quaternion>(elementCount: 0, components: 4)
        default: ValueKeys<Double>(width: 1)
        }
    }

    // Single values, and every key's value.

    final func set(_ value: some FlatValue, _ time: Double, double: Bool) { keys.set(value.doubles, at: time, double: double) }
    final func value<Value: FlatValue>(_ time: Double) -> Value { Value(doubles: keys.values(at: time)[...]) }

    final func reset(_ values: UnsafeRawPointer, _ shape: ValueShape, count: UInt, times: UnsafePointer<Double>, timesCount: UInt,
                     double: Bool) {
        keys.reset(shape.read(values, count: Int(count), double: double),
                   times: Array(UnsafeBufferPointer(start: times, count: Int(timesCount))), double: double)
    }

    final func all(_ values: UnsafeMutableRawPointer, _ shape: ValueShape, maxCount: UInt, double: Bool) -> UInt {
        UInt(shape.write(keys.allValues, to: values, maxCount: Int(maxCount), double: double))
    }

    // One time's array.

    final func setArray(_ values: UnsafeRawPointer, _ shape: ValueShape, count: UInt, time: Double, double: Bool) {
        keys.set(shape.read(values, count: min(Int(count), keys.width / shape.components), double: double), at: time, double: double)
    }

    /// The array at a time: none before a key is set.
    final func array(_ values: UnsafeMutableRawPointer, _ shape: ValueShape, maxCount: UInt, time: Double, double: Bool) -> UInt {
        guard !keys.times.isEmpty else { return 0 }
        return UInt(shape.write(keys.values(at: time), to: values, maxCount: Int(maxCount), double: double))
    }
}

@objc @implementation extension MDLAnimatedScalarArray {
    var elementCount: UInt { UInt(keys.width / 1) }

    init(elementCount arrayElementCount: UInt) {
        super.init()
        keys = ArrayKeys<Double>(elementCount: Int(arrayElementCount), components: 1)
    }

    @objc(setFloatArray:count:atTime:)
    func __setFloat(_ array: UnsafePointer<Float>, count: UInt, atTime time: TimeInterval) {
        setArray(array, .scalar, count: count, time: time, double: false)
    }

    @objc(getFloatArray:maxCount:atTime:)
    func __getFloat(_ array: UnsafeMutablePointer<Float>, maxCount: UInt, atTime time: TimeInterval) -> UInt {
        self.array(array, .scalar, maxCount: maxCount, time: time, double: false)
    }

    @objc(resetWithFloatArray:count:atTimes:count:)
    func __reset(with valuesArray: UnsafePointer<Float>, count valuesCount: UInt, atTimes timesArray: UnsafePointer<TimeInterval>,
                 count timesCount: UInt) {
        reset(valuesArray, .scalar, count: valuesCount, times: timesArray, timesCount: timesCount, double: false)
    }

    @objc(getFloatArray:maxCount:)
    func __getFloat(_ valuesArray: UnsafeMutablePointer<Float>, maxCount: UInt) -> UInt {
        all(valuesArray, .scalar, maxCount: maxCount, double: false)
    }

    @objc(setDoubleArray:count:atTime:)
    func __setDouble(_ array: UnsafePointer<Double>, count: UInt, atTime time: TimeInterval) {
        setArray(array, .scalar, count: count, time: time, double: true)
    }

    @objc(getDoubleArray:maxCount:atTime:)
    func __getDouble(_ array: UnsafeMutablePointer<Double>, maxCount: UInt, atTime time: TimeInterval) -> UInt {
        self.array(array, .scalar, maxCount: maxCount, time: time, double: true)
    }

    @objc(resetWithDoubleArray:count:atTimes:count:)
    func __reset(with valuesArray: UnsafePointer<Double>, count valuesCount: UInt, atTimes timesArray: UnsafePointer<TimeInterval>,
                 count timesCount: UInt) {
        reset(valuesArray, .scalar, count: valuesCount, times: timesArray, timesCount: timesCount, double: true)
    }

    @objc(getDoubleArray:maxCount:)
    func __getDouble(_ valuesArray: UnsafeMutablePointer<Double>, maxCount: UInt) -> UInt {
        all(valuesArray, .scalar, maxCount: maxCount, double: true)
    }
}

@objc @implementation extension MDLAnimatedVector3Array {
    var elementCount: UInt { UInt(keys.width / 3) }

    init(elementCount arrayElementCount: UInt) {
        super.init()
        keys = ArrayKeys<SIMD3<Double>>(elementCount: Int(arrayElementCount), components: 3)
    }

    @objc(setFloat3Array:count:atTime:)
    func __setFloat3(_ array: UnsafePointer<vector_float3>, count: UInt, atTime time: TimeInterval) {
        setArray(array, .vector3, count: count, time: time, double: false)
    }

    @objc(getFloat3Array:maxCount:atTime:)
    func __getFloat3Array(_ array: UnsafeMutablePointer<vector_float3>, maxCount: UInt, atTime time: TimeInterval) -> UInt {
        self.array(array, .vector3, maxCount: maxCount, time: time, double: false)
    }

    @objc(resetWithFloat3Array:count:atTimes:count:)
    func __reset(withFloat3Array valuesArray: UnsafePointer<vector_float3>, count valuesCount: UInt, atTimes timesArray: UnsafePointer<TimeInterval>,
                 count timesCount: UInt) {
        reset(valuesArray, .vector3, count: valuesCount, times: timesArray, timesCount: timesCount, double: false)
    }

    @objc(getFloat3Array:maxCount:)
    func __getFloat3Array(_ valuesArray: UnsafeMutablePointer<vector_float3>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector3, maxCount: maxCount, double: false)
    }

    @objc(setDouble3Array:count:atTime:)
    func __setDouble3(_ array: UnsafePointer<vector_double3>, count: UInt, atTime time: TimeInterval) {
        setArray(array, .vector3, count: count, time: time, double: true)
    }

    @objc(getDouble3Array:maxCount:atTime:)
    func __getDouble3Array(_ array: UnsafeMutablePointer<vector_double3>, maxCount: UInt, atTime time: TimeInterval) -> UInt {
        self.array(array, .vector3, maxCount: maxCount, time: time, double: true)
    }

    @objc(resetWithDouble3Array:count:atTimes:count:)
    func __reset(withDouble3Array valuesArray: UnsafePointer<vector_double3>, count valuesCount: UInt, atTimes timesArray: UnsafePointer<TimeInterval>,
                 count timesCount: UInt) {
        reset(valuesArray, .vector3, count: valuesCount, times: timesArray, timesCount: timesCount, double: true)
    }

    @objc(getDouble3Array:maxCount:)
    func __getDouble3Array(_ valuesArray: UnsafeMutablePointer<vector_double3>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector3, maxCount: maxCount, double: true)
    }
}

@objc @implementation extension MDLAnimatedQuaternionArray {
    var elementCount: UInt { UInt(keys.width / 4) }

    init(elementCount arrayElementCount: UInt) {
        super.init()
        keys = ArrayKeys<Quaternion>(elementCount: Int(arrayElementCount), components: 4)
    }

    @objc(setFloatQuaternionArray:count:atTime:)
    func __setFloat(_ array: UnsafePointer<simd_quatf>, count: UInt, atTime time: TimeInterval) {
        setArray(array, .vector4, count: count, time: time, double: false)
    }

    @objc(getFloatQuaternionArray:maxCount:atTime:)
    func __getFloat(_ array: UnsafeMutablePointer<simd_quatf>, maxCount: UInt, atTime time: TimeInterval) -> UInt {
        self.array(array, .vector4, maxCount: maxCount, time: time, double: false)
    }

    @objc(resetWithFloatQuaternionArray:count:atTimes:count:)
    func __reset(withFloat valuesArray: UnsafePointer<simd_quatf>, count valuesCount: UInt, atTimes timesArray: UnsafePointer<TimeInterval>,
                 count timesCount: UInt) {
        reset(valuesArray, .vector4, count: valuesCount, times: timesArray, timesCount: timesCount, double: false)
    }

    @objc(getFloatQuaternionArray:maxCount:)
    func __getFloat(_ valuesArray: UnsafeMutablePointer<simd_quatf>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector4, maxCount: maxCount, double: false)
    }

    @objc(setDoubleQuaternionArray:count:atTime:)
    func __setDouble(_ array: UnsafePointer<simd_quatd>, count: UInt, atTime time: TimeInterval) {
        setArray(array, .vector4, count: count, time: time, double: true)
    }

    @objc(getDoubleQuaternionArray:maxCount:atTime:)
    func __getDouble(_ array: UnsafeMutablePointer<simd_quatd>, maxCount: UInt, atTime time: TimeInterval) -> UInt {
        self.array(array, .vector4, maxCount: maxCount, time: time, double: true)
    }

    @objc(resetWithDoubleQuaternionArray:count:atTimes:count:)
    func __reset(withDouble valuesArray: UnsafePointer<simd_quatd>, count valuesCount: UInt, atTimes timesArray: UnsafePointer<TimeInterval>,
                 count timesCount: UInt) {
        reset(valuesArray, .vector4, count: valuesCount, times: timesArray, timesCount: timesCount, double: true)
    }

    @objc(getDoubleQuaternionArray:maxCount:)
    func __getDouble(_ valuesArray: UnsafeMutablePointer<simd_quatd>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector4, maxCount: maxCount, double: true)
    }
}

@objc @implementation extension MDLAnimatedScalar {
    func setFloat(_ value: Float, atTime time: TimeInterval) { set(value, time, double: false) }
    @objc(floatAtTime:) func floatValue(atTime time: TimeInterval) -> Float { value(time) }

    @objc(resetWithFloatArray:atTimes:count:)
    func __reset(withFloatArray valuesArray: UnsafePointer<Float>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .scalar, count: count, times: timesArray, timesCount: count, double: false)
    }

    @objc(getFloatArray:maxCount:)
    func __getFloatArray(_ valuesArray: UnsafeMutablePointer<Float>, maxCount: UInt) -> UInt {
        all(valuesArray, .scalar, maxCount: maxCount, double: false)
    }

    func setDouble(_ value: Double, atTime time: TimeInterval) { set(value, time, double: true) }
    @objc(doubleAtTime:) func doubleValue(atTime time: TimeInterval) -> Double { value(time) }

    @objc(resetWithDoubleArray:atTimes:count:)
    func __reset(withDoubleArray valuesArray: UnsafePointer<Double>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .scalar, count: count, times: timesArray, timesCount: count, double: true)
    }

    @objc(getDoubleArray:maxCount:)
    func __getDoubleArray(_ valuesArray: UnsafeMutablePointer<Double>, maxCount: UInt) -> UInt {
        all(valuesArray, .scalar, maxCount: maxCount, double: true)
    }
}

@objc @implementation extension MDLAnimatedVector2 {
    func setFloat2(_ value: vector_float2, atTime time: TimeInterval) { set(value, time, double: false) }
    @objc(float2AtTime:) func float2Value(atTime time: TimeInterval) -> vector_float2 { value(time) }

    @objc(resetWithFloat2Array:atTimes:count:)
    func __reset(withFloat2Array valuesArray: UnsafePointer<vector_float2>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .vector2, count: count, times: timesArray, timesCount: count, double: false)
    }

    @objc(getFloat2Array:maxCount:)
    func __getFloat2Array(_ valuesArray: UnsafeMutablePointer<vector_float2>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector2, maxCount: maxCount, double: false)
    }

    func setDouble2(_ value: vector_double2, atTime time: TimeInterval) { set(value, time, double: true) }
    @objc(double2AtTime:) func double2Value(atTime time: TimeInterval) -> vector_double2 { value(time) }

    @objc(resetWithDouble2Array:atTimes:count:)
    func __reset(withDouble2Array valuesArray: UnsafePointer<vector_double2>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .vector2, count: count, times: timesArray, timesCount: count, double: true)
    }

    @objc(getDouble2Array:maxCount:)
    func __getDouble2Array(_ valuesArray: UnsafeMutablePointer<vector_double2>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector2, maxCount: maxCount, double: true)
    }
}

@objc @implementation extension MDLAnimatedVector3 {
    func setFloat3(_ value: vector_float3, atTime time: TimeInterval) { set(value, time, double: false) }
    @objc(float3AtTime:) func float3Value(atTime time: TimeInterval) -> vector_float3 { value(time) }

    @objc(resetWithFloat3Array:atTimes:count:)
    func __reset(withFloat3Array valuesArray: UnsafePointer<vector_float3>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .vector3, count: count, times: timesArray, timesCount: count, double: false)
    }

    @objc(getFloat3Array:maxCount:)
    func __getFloat3Array(_ valuesArray: UnsafeMutablePointer<vector_float3>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector3, maxCount: maxCount, double: false)
    }

    func setDouble3(_ value: vector_double3, atTime time: TimeInterval) { set(value, time, double: true) }
    @objc(double3AtTime:) func double3Value(atTime time: TimeInterval) -> vector_double3 { value(time) }

    @objc(resetWithDouble3Array:atTimes:count:)
    func __reset(withDouble3Array valuesArray: UnsafePointer<vector_double3>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .vector3, count: count, times: timesArray, timesCount: count, double: true)
    }

    @objc(getDouble3Array:maxCount:)
    func __getDouble3Array(_ valuesArray: UnsafeMutablePointer<vector_double3>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector3, maxCount: maxCount, double: true)
    }
}

@objc @implementation extension MDLAnimatedVector4 {
    func setFloat4(_ value: vector_float4, atTime time: TimeInterval) { set(value, time, double: false) }
    @objc(float4AtTime:) func float4Value(atTime time: TimeInterval) -> vector_float4 { value(time) }

    @objc(resetWithFloat4Array:atTimes:count:)
    func __reset(withFloat4Array valuesArray: UnsafePointer<vector_float4>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .vector4, count: count, times: timesArray, timesCount: count, double: false)
    }

    @objc(getFloat4Array:maxCount:)
    func __getFloat4Array(_ valuesArray: UnsafeMutablePointer<vector_float4>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector4, maxCount: maxCount, double: false)
    }

    func setDouble4(_ value: vector_double4, atTime time: TimeInterval) { set(value, time, double: true) }
    @objc(double4AtTime:) func double4Value(atTime time: TimeInterval) -> vector_double4 { value(time) }

    @objc(resetWithDouble4Array:atTimes:count:)
    func __reset(withDouble4Array valuesArray: UnsafePointer<vector_double4>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .vector4, count: count, times: timesArray, timesCount: count, double: true)
    }

    @objc(getDouble4Array:maxCount:)
    func __getDouble4Array(_ valuesArray: UnsafeMutablePointer<vector_double4>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector4, maxCount: maxCount, double: true)
    }
}

@objc @implementation extension MDLAnimatedQuaternion {
    func setFloatQuaternion(_ value: simd_quatf, atTime time: TimeInterval) { set(value.vector, time, double: false) }
    @objc(floatQuaternionAtTime:) func floatQuaternionValue(atTime time: TimeInterval) -> simd_quatf { simd_quatf(vector: value(time)) }

    @objc(resetWithFloatQuaternionArray:atTimes:count:)
    func __reset(withFloatArray valuesArray: UnsafePointer<simd_quatf>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .vector4, count: count, times: timesArray, timesCount: count, double: false)
    }

    @objc(getFloatQuaternionArray:maxCount:)
    func __getFloatArray(_ valuesArray: UnsafeMutablePointer<simd_quatf>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector4, maxCount: maxCount, double: false)
    }

    func setDoubleQuaternion(_ value: simd_quatd, atTime time: TimeInterval) { set(value.vector, time, double: true) }
    @objc(doubleQuaternionAtTime:) func doubleQuaternionValue(atTime time: TimeInterval) -> simd_quatd { simd_quatd(vector: value(time)) }

    @objc(resetWithDoubleQuaternionArray:atTimes:count:)
    func __reset(withDoubleArray valuesArray: UnsafePointer<simd_quatd>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .vector4, count: count, times: timesArray, timesCount: count, double: true)
    }

    @objc(getDoubleQuaternionArray:maxCount:)
    func __getDoubleArray(_ valuesArray: UnsafeMutablePointer<simd_quatd>, maxCount: UInt) -> UInt {
        all(valuesArray, .vector4, maxCount: maxCount, double: true)
    }
}

@objc @implementation extension MDLAnimatedMatrix4x4 {
    func setFloat4x4(_ value: matrix_float4x4, atTime time: TimeInterval) { set(value, time, double: false) }
    @objc(float4x4AtTime:) func float4x4Value(atTime time: TimeInterval) -> matrix_float4x4 { Matrix4x4(doubles: keys.values(at: time)[...]) }

    @objc(resetWithFloat4x4Array:atTimes:count:)
    func __reset(withFloat4x4Array valuesArray: UnsafePointer<matrix_float4x4>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .matrix, count: count, times: timesArray, timesCount: count, double: false)
    }

    @objc(getFloat4x4Array:maxCount:)
    func __getFloat4x4Array(_ valuesArray: UnsafeMutablePointer<matrix_float4x4>, maxCount: UInt) -> UInt {
        all(valuesArray, .matrix, maxCount: maxCount, double: false)
    }

    func setDouble4x4(_ value: matrix_double4x4, atTime time: TimeInterval) { keys.set(value.doubles, at: time, double: true) }
    @objc(double4x4AtTime:) func double4x4Value(atTime time: TimeInterval) -> matrix_double4x4 { matrix_double4x4(doubles: keys.values(at: time)) }

    @objc(resetWithDouble4x4Array:atTimes:count:)
    func __reset(withDouble4x4Array valuesArray: UnsafePointer<matrix_double4x4>, atTimes timesArray: UnsafePointer<TimeInterval>, count: UInt) {
        reset(valuesArray, .matrix, count: count, times: timesArray, timesCount: count, double: true)
    }

    @objc(getDouble4x4Array:maxCount:)
    func __getDouble4x4Array(_ valuesArray: UnsafeMutablePointer<matrix_double4x4>, maxCount: UInt) -> UInt {
        all(valuesArray, .matrix, maxCount: maxCount, double: true)
    }
}

// MARK: - Matrix arrays

@objc @implementation extension MDLMatrix4x4Array {
    /// The array's matrices, or where a skeleton keeps them.
    @nonobjc final var place: KeyPlace<Matrix4x4Array>

    init(elementCount arrayElementCount: UInt) {
        place = .own(Matrix4x4Array(elementCount: Int(arrayElementCount)))
        super.init()
    }

    override init() {
        place = .own(Matrix4x4Array(elementCount: 0))
        super.init()
    }

    var elementCount: UInt { UInt(place.value.elementCount) }
    var precision: MDLDataPrecision { MDLDataPrecision(rawValue: place.value.precision.rawValue) ?? .undefined }

    func clear() { place.value.clear() }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = MDLMatrix4x4Array(elementCount: 0)
        copy.place = .own(place.value)
        return copy
    }

    @objc(setFloat4x4Array:count:)
    func __setFloat4x4(_ valuesArray: UnsafePointer<matrix_float4x4>, count: UInt) {
        guard Int(count) == place.value.elementCount else { return }
        place.value.float4x4Array = (0..<Int(count)).map { valuesArray[$0] }
    }

    @objc(setDouble4x4Array:count:)
    func __setDouble4x4(_ valuesArray: UnsafePointer<matrix_double4x4>, count: UInt) {
        guard Int(count) == place.value.elementCount else { return }
        place.value.double4x4Array = (0..<Int(count)).map { valuesArray[$0].doubles }
    }

    @objc(getFloat4x4Array:maxCount:)
    func __getFloat4x4Array(_ valuesArray: UnsafeMutablePointer<matrix_float4x4>, maxCount: UInt) -> UInt {
        write(to: valuesArray, maxCount: maxCount, double: false)
    }

    @objc(getDouble4x4Array:maxCount:)
    func __getDouble4x4Array(_ valuesArray: UnsafeMutablePointer<matrix_double4x4>, maxCount: UInt) -> UInt {
        write(to: valuesArray, maxCount: maxCount, double: true)
    }
}

extension MDLMatrix4x4Array {
    /// An array over matrices an engine object keeps.
    convenience init(get: @escaping () -> Matrix4x4Array, set: @escaping (Matrix4x4Array) -> Void) {
        self.init(elementCount: 0)
        place = .shared(get: get, set: set)
    }

    /// Copies the matrices out; none before they are set.
    final func write(to pointer: UnsafeMutableRawPointer, maxCount: UInt, double: Bool) -> UInt {
        let array = place.value
        guard array.precision != .undefined else { return 0 }
        return UInt(ValueShape.matrix.write(array.elements, to: pointer, maxCount: Int(maxCount), double: double))
    }
}
