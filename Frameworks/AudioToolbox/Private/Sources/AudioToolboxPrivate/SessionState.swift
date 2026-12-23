/// What the audio session of a program is set to, and what it tells of the devices.
public struct SessionState: Sendable {
    public enum Failure {
        public static let isInitialized = AudioError("init"), isNotInitialized = AudioError("!ini"), property = AudioError("pty?"), size = AudioError("!siz")
        public static let category = AudioError("!cat")
    }
    /// The devices: the rate and channels of the one that plays, the channels of the one that records, and the seconds in a buffer.
    public struct Devices: Sendable {
        public var sampleRate: Double, outputs: UInt32, inputs: UInt32, buffer: Float
        public init(sampleRate: Double, outputs: UInt32, inputs: UInt32, buffer: Float) { (self.sampleRate, self.outputs, self.inputs, self.buffer) = (sampleRate, outputs, inputs, buffer) }
    }
    public private(set) var isInitialized = false
    public var isActive = false
    private var chosen: [UInt32: [UInt8]] = [:]
    public init() {}

    private static func bytes<Value: BitwiseCopyable>(_ value: Value) -> [UInt8] { withUnsafeBytes(of: value) { Array($0) } }
    public mutating func initialize() throws {
        guard !isInitialized else { throw Failure.isInitialized }
        isInitialized = true
    }
    /// What a program can set, and what that is before it does.
    private static func preset(_ property: UInt32, _ devices: Devices) -> [UInt8]? {
        switch property {
        case code("acat"): bytes(code("solo"))
        case code("mode"): bytes(code("dflt"))
        case code("hwsr"): bytes(devices.sampleRate)
        case code("iobd"): bytes(devices.buffer)
        case code("ovrd"), code("cmix"), code("cspk"), code("cblu"), code("duck"): bytes(UInt32(0))
        default: nil
        }
    }
    public func value(_ property: UInt32, _ devices: Devices) throws -> [UInt8] {
        if let preset = Self.preset(property, devices) { return chosen[property] ?? preset }
        return switch property {
        case code("chsr"): Self.bytes(devices.sampleRate)
        case code("chbd"): Self.bytes(devices.buffer)
        case code("chic"): Self.bytes(devices.inputs)
        case code("choc"): Self.bytes(devices.outputs)
        case code("chov"): Self.bytes(Float(1))
        case code("cilt"), code("colt"): Self.bytes(Float(0))
        case code("othr"), code("igav"): Self.bytes(UInt32(0))
        case code("aiav"): Self.bytes(UInt32(devices.inputs > 0 ? 1 : 0))
        default: throw Failure.property
        }
    }
    /// Sets something, and says whether that changed it.
    public mutating func set(_ property: UInt32, _ bytes: [UInt8], _ devices: Devices) throws -> Bool {
        guard let preset = Self.preset(property, devices) else { throw Failure.property }
        guard bytes.count == preset.count else { throw Failure.size }
        if property == code("acat") {
            guard ["ambi", "solo", "medi", "reca", "plar", "proc", "uifx", "live"].map({ code($0) }).contains(AudioToolboxPrivate.value(bytes, at: 0)) else { throw Failure.category }
        }
        let positive = property == code("hwsr") ? AudioToolboxPrivate.value(bytes, at: 0) as Double : property == code("iobd") ? Double(AudioToolboxPrivate.value(bytes, at: 0) as Float) : 1
        guard positive > 0, positive.isFinite else { throw AudioError.parameter }
        defer { chosen[property] = bytes }
        return (chosen[property] ?? preset) != bytes
    }
}
