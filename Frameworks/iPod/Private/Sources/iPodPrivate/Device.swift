/// What tells iPods from other disks, and from each other.
public enum DeviceIdentity {
    /// Whether a disk is an iPod in disk mode, by what it says of itself over USB or FireWire.
    public static func isPod(vendor: String?, model: String?) -> Bool {
        guard let vendor, let model else { return false }
        return trimmed(vendor) == "Apple" && trimmed(model) == "iPod"
    }

    /// The number for a serial number. An iPod reports its FireWire GUID as one, in hexadecimal digits. Others get a number
    /// that is made from the text, and is the same each time.
    public static func number(serial: String) -> UInt64 {
        let serial = trimmed(serial)
        if let number = UInt64(serial, radix: 16), number != 0, !serial.hasPrefix("+") { return number }
        // FNV-1a.
        return serial.utf8.reduce(14_695_981_039_346_656_037) { ($0 ^ UInt64($1)) &* 1_099_511_628_211 }
    }

    /// Devices fill the fields of a fixed length with spaces.
    private static func trimmed(_ text: String) -> String {
        let characters = text.drop { $0 == " " }
        guard let last = characters.lastIndex(where: { $0 != " " }) else { return "" }
        return String(characters[...last])
    }
}

/// The three switches of an iPod.
public struct PodPreferences: Equatable, Sendable {
    private var values: [UInt8] = [0, 0, 0]
    public init() {}

    /// The value for a key from 1 to 3. There are no others.
    public subscript(key: Int) -> UInt8? {
        get { (1...3).contains(key) ? values[key - 1] : nil }
        set { if let newValue, (1...3).contains(key) { values[key - 1] = newValue } }
    }
}

/// The switches of all iPods, for as long as the program runs.
public struct PreferenceStore: Sendable {
    private var kept: [UInt64: PodPreferences] = [:]
    public init() {}
    public subscript(identifier: UInt64) -> PodPreferences {
        get { kept[identifier] ?? PodPreferences() }
        set { kept[identifier] = newValue }
    }
}
