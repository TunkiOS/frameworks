import GraphiteCore
import GraphiteEvents

/// Coercions for the numeric and byte-string types commonly used by
/// Carbon event consumers.
public enum ParameterConversion {
    public static func convert(_ parameter: EventParameter, to desired: FourCharCode) -> EventParameter? {
        if desired == parameter.type || desired == "****" { return parameter }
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
