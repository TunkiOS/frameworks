import Foundation

private let baseSuffix: [UInt8] = [0x00, 0x00, 0x10, 0x00, 0x80, 0x00, 0x00, 0x80, 0x5F, 0x9B, 0x34, 0xFB]

private func raise(_ reason: String) -> Never {
    NSException(name: .invalidArgumentException, reason: reason, userInfo: nil).raise()
    fatalError(reason)
}

/// Shortens a 128-bit UUID built on the Bluetooth base UUID to its 16-bit or 32-bit form.
private func shortened(_ bytes: [UInt8]) -> [UInt8] {
    guard bytes.count == 16, Array(bytes[4...]) == baseSuffix else { return bytes }
    if bytes[0] == 0 && bytes[1] == 0 { return Array(bytes[2..<4]) }
    return Array(bytes[0..<4])
}

@objc @implementation
extension CBUUID {
    fileprivate var bytes: [UInt8] = [0, 0]

    var data: Data { Data(bytes) }

    @objc(UUIDString)
    var uuidString: String {
        switch bytes.count {
        case 2, 4: return hexText(bytes)
        default:
            let text = hexText(bytes)
            let chars = Array(text)
            func part(_ range: Range<Int>) -> String { String(chars[range]) }
            return [part(0..<8), part(8..<12), part(12..<16), part(16..<20), part(20..<32)].joined(separator: "-")
        }
    }

    @nonobjc convenience init(bytes: [UInt8]) {
        self.init()
        self.bytes = shortened(bytes)
    }

    @objc(UUIDWithString:)
    class func uuid(string: String) -> CBUUID {
        let compact = string.replacingOccurrences(of: "-", with: "")
        guard let parsed = hexBytes(compact), [2, 4, 16].contains(parsed.count),
              parsed.count == 16 ? string.count == 36 || string.count == 32 : string.count == compact.count else {
            raise("String \(string) does not specify a valid UUID")
        }
        return CBUUID(bytes: parsed)
    }

    @objc(UUIDWithData:)
    class func uuid(data: Data) -> CBUUID {
        guard [2, 4, 16].contains(data.count) else { raise("Data of \(data.count) bytes is not a valid UUID") }
        return CBUUID(bytes: Array(data))
    }

    @objc(UUIDWithNSUUID:)
    class func uuid(nsuuid: UUID) -> CBUUID {
        let raw = nsuuid.uuid
        return CBUUID(bytes: [raw.0, raw.1, raw.2, raw.3, raw.4, raw.5, raw.6, raw.7,
                              raw.8, raw.9, raw.10, raw.11, raw.12, raw.13, raw.14, raw.15])
    }

    @objc(UUID)
    var uuid: UUID {
        var full: [UInt8]
        switch bytes.count {
        case 2: full = [0, 0] + bytes + baseSuffix
        case 4: full = bytes + baseSuffix
        default: full = bytes
        }
        return UUID(uuid: (full[0], full[1], full[2], full[3], full[4], full[5], full[6], full[7],
                           full[8], full[9], full[10], full[11], full[12], full[13], full[14], full[15]))
    }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any { self }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CBUUID else { return false }
        return other.bytes == bytes
    }

    public override var hash: Int { bytes.reduce(into: Hasher()) { $0.combine($1) }.finalize() }

    public override var description: String { uuidString }
}

extension CBUUID {
    /// Makes a UUID from text of four, eight or 36 characters; raises an exception for anything else.
    public convenience init(string: String) {
        self.init(bytes: CBUUID.uuid(string: string).bytes)
    }

    /// Makes a UUID from two, four or sixteen bytes; raises an exception for any other length.
    public convenience init(data: Data) {
        self.init(bytes: CBUUID.uuid(data: data).bytes)
    }

    /// Makes a 128-bit UUID from a system UUID.
    public convenience init(nsuuid: UUID) {
        self.init(bytes: CBUUID.uuid(nsuuid: nsuuid).bytes)
    }
}

extension CBUUID {
    /// The UUID's text in the form the platform layer takes: short for 16 and 32-bit UUIDs, dashed for 128-bit ones.
    @nonobjc var platformText: String { uuidString }

    /// Reads UUID text the platform layer gave, in any of its forms; nil if it is not one.
    @nonobjc static func fromPlatform(_ text: String) -> CBUUID? {
        let compact = text.replacingOccurrences(of: "-", with: "")
        guard let parsed = hexBytes(compact), [2, 4, 16].contains(parsed.count) else { return nil }
        return CBUUID(bytes: parsed)
    }
}
