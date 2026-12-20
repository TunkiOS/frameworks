/// Text forms of addresses and byte strings.
public enum AddressFormat {
    /// Hex digits of a byte string, lower case.
    public static func hex(_ bytes: [UInt8]) -> String {
        let digits = Array("0123456789abcdef")
        var text = ""
        for byte in bytes {
            text.append(digits[Int(byte >> 4)])
            text.append(digits[Int(byte & 15)])
        }
        return text
    }

    /// The six bytes an address like `00:11:22:33:44:55` names, or nil if it is not one.
    public static func bytes(of address: String) -> [UInt8]? {
        let parts = address.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 6 else { return nil }
        var bytes: [UInt8] = []
        for part in parts {
            guard part.count <= 2, let value = UInt8(part, radix: 16) else { return nil }
            bytes.append(value)
        }
        return bytes
    }
}
