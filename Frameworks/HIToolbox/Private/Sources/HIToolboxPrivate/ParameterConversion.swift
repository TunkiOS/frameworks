import GraphiteCore
import GraphiteEvents

/// Coercions for the numeric and byte-string types commonly used by
/// Carbon event consumers.
public enum ParameterConversion {
    public static func convert(_ parameter: EventParameter, to desired: FourCharCode) -> EventParameter? {
        if desired == parameter.type || desired == "****" { return parameter }
        if let geometry = geometry(parameter, to: desired) { return geometry }
        guard let value = integer(parameter) else { return nil }
        let bytes: [UInt8]
        switch desired {
        case "shor":
            guard let result = Int16(exactly: value) else { return nil }
            bytes = withUnsafeBytes(of: result) { Array($0) }
        case "long":
            guard let result = Int32(exactly: value) else { return nil }
            bytes = withUnsafeBytes(of: result) { Array($0) }
        case "magn":
            guard let result = UInt32(exactly: value) else { return nil }
            bytes = withUnsafeBytes(of: result) { Array($0) }
        case "TEXT":
            bytes = Array(String(value).utf8)
        default:
            return nil
        }
        return EventParameter(type: desired, bytes: bytes)
    }

    /// A size of a view's coordinates in memory: CGFloat.
    private static let unit = MemoryLayout<UInt>.size

    /// QuickDraw's points (typeQDPoint) and rectangles (typeQDRectangle) as
    /// HIView's (typeHIPoint, typeHIRect), and the other way. A point goes to
    /// the pixel it is in, and a rectangle loses its fractions.
    private static func geometry(_ parameter: EventParameter, to desired: FourCharCode) -> EventParameter? {
        func shorts(_ count: Int) -> [Double]? {
            guard parameter.bytes.count == count * 2 else { return nil }
            return parameter.bytes.withUnsafeBytes { raw in
                (0 ..< count).map { Double(raw.loadUnaligned(fromByteOffset: $0 * 2, as: Int16.self)) }
            }
        }
        func numbers(_ count: Int) -> [Double]? {
            guard parameter.bytes.count == count * unit else { return nil }
            return parameter.bytes.withUnsafeBytes { raw in
                (0 ..< count).map {
                    unit == 8 ? raw.loadUnaligned(fromByteOffset: $0 * 8, as: Double.self)
                        : Double(raw.loadUnaligned(fromByteOffset: $0 * 4, as: Float.self))
                }
            }
        }
        func bytes(shorts values: [Double]) -> [UInt8] {
            values.flatMap { value in withUnsafeBytes(of: Int16(max(-32768, min(32767, value.isNaN ? 0 : value)))) { Array($0) } }
        }
        func bytes(numbers values: [Double]) -> [UInt8] {
            values.flatMap { value in unit == 8 ? withUnsafeBytes(of: value) { Array($0) } : withUnsafeBytes(of: Float(value)) { Array($0) } }
        }
        let converted: [UInt8]?
        switch (parameter.type, desired) {
        case ("QDpt", "hipt"): converted = shorts(2).map { bytes(numbers: [$0[1], $0[0]]) }
        case ("hipt", "QDpt"): converted = numbers(2).map { bytes(shorts: [$0[1].rounded(.down), $0[0].rounded(.down)]) }
        case ("qdrt", "hirc"): converted = shorts(4).map { bytes(numbers: [$0[1], $0[0], $0[3] - $0[1], $0[2] - $0[0]]) }
        case ("hirc", "qdrt"):
            converted = numbers(4).map { rect in
                let whole = rect.map { $0.rounded(.towardZero) }
                return bytes(shorts: [whole[1], whole[0], whole[1] + whole[3], whole[0] + whole[2]])
            }
        default: converted = nil
        }
        return converted.map { EventParameter(type: desired, bytes: $0) }
    }

    private static func integer(_ parameter: EventParameter) -> Int64? {
        parameter.bytes.withUnsafeBytes { bytes in
            switch parameter.type {
            case "shor" where bytes.count == MemoryLayout<Int16>.size:
                return Int64(bytes.loadUnaligned(as: Int16.self))
            case "long" where bytes.count == MemoryLayout<Int32>.size:
                return Int64(bytes.loadUnaligned(as: Int32.self))
            case "magn" where bytes.count == MemoryLayout<UInt32>.size:
                return Int64(bytes.loadUnaligned(as: UInt32.self))
            default:
                return nil
            }
        }
    }
}
