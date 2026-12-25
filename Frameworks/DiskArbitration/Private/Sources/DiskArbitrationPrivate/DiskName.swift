// The names the BSD layer gives disks: "disk3" for a whole disk, "disk3s1" for a slice of it, "disk3s1s1" for a
// slice of that.

/// A disk's BSD name, taken apart.
public struct DiskName: Sendable, Hashable {
    /// The name without "/dev/" or the "r" of a raw device, such as "disk3s1".
    public let text: String
    /// The number of the whole disk, or nil for a name that isn't of that form.
    public let unit: Int?
    /// Whether the name is a whole disk's: "disk" and a number, with no slice.
    public let isWhole: Bool

    /// Reads a name, with or without "/dev/" before it.
    public init(_ name: String) {
        var rest = Substring(name)
        if rest.hasPrefix("/dev/") { rest = rest.dropFirst(5) }
        text = String(rest)
        guard rest.hasPrefix("disk") else {
            unit = nil
            isWhole = false
            return
        }
        let digits = rest.dropFirst(4).prefix { $0.isASCII && $0.isNumber }
        let slices = rest.dropFirst(4 + digits.count)
        guard let number = Int(digits), Self.areSlices(slices) else {
            unit = nil
            isWhole = false
            return
        }
        unit = number
        isWhole = slices.isEmpty
    }

    /// Whether text is nothing, or one or more of "s" and a number.
    private static func areSlices(_ text: Substring) -> Bool {
        var rest = text
        while !rest.isEmpty {
            guard rest.first == "s" else { return false }
            let digits = rest.dropFirst().prefix { $0.isASCII && $0.isNumber }
            guard !digits.isEmpty else { return false }
            rest = rest.dropFirst(1 + digits.count)
        }
        return true
    }

    /// The whole disk a slice is on; itself for a whole disk, nil for a name of another form.
    public var whole: DiskName? {
        guard let unit else { return nil }
        return DiskName("disk\(unit)")
    }

    /// The device file of the disk.
    public var devicePath: String { "/dev/" + text }
}
