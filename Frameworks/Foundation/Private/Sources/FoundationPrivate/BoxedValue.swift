/// A copied C value and the Objective-C encoding that describes its layout.
public struct BoxedValue: Equatable, Hashable, Sendable {
    public let bytes: [UInt8]
    public let type: String

    public init?(bytes: [UInt8], type: String) {
        guard let size = ObjectiveCTypeLayout.size(of: type), size == bytes.count else { return nil }
        self.bytes = bytes
        self.type = type
    }

    public init?<Value>(_ value: Value, type: String) {
        self.init(bytes: withUnsafeBytes(of: value) { Array($0) }, type: type)
    }

    public func value<Value>(as type: Value.Type) -> Value? {
        guard bytes.count == MemoryLayout<Value>.size else { return nil }
        return bytes.withUnsafeBytes { $0.loadUnaligned(as: type) }
    }
}
