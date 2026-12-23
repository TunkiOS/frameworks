/// What a gamepad's controls are at some moment.
public struct GamepadState: Equatable, Sendable {
    /// One bit for each of `GamepadLayout.buttons`.
    public var buttons: UInt32 = 0
    /// From -1 to 1, with the bottom and the right positive.
    public var leftStick: (x: Float, y: Float) = (0, 0), rightStick: (x: Float, y: Float) = (0, 0)
    /// From 0 to 1.
    public var triggers: (left: Float, right: Float) = (0, 0)
    public init() {}

    public static func == (one: GamepadState, other: GamepadState) -> Bool {
        one.buttons == other.buttons && one.leftStick == other.leftStick && one.rightStick == other.rightStick && one.triggers == other.triggers
    }
}

/// The elements of a gamepad and what they hold: a common wired controller, which is what games have mappings for.
public enum GamepadLayout {
    public static let vendor = 0x045E, product = 0x028E, version = 0x0114
    public static let usagePage: UInt32 = 1, usage: UInt32 = 5
    /// In the order of their usages, from 1.
    public static let buttons = ["a", "b", "x", "y", "left shoulder", "right shoulder", "left stick", "right stick",
                                 "start", "back", "guide", "up", "down", "left", "right"]
    private static let sticks: [UInt32] = [0x30, 0x31, 0x33, 0x34], triggers: [UInt32] = [0x32, 0x35]

    /// The collection with the buttons, the two axes of either stick and the triggers.
    public static func makeElements() -> HIDElement {
        let pad = HIDElement(cookie: 1, kind: .collection, usagePage: usagePage, usage: usage)
        var cookie: UInt32 = 1
        func add(_ kind: HIDElement.Kind, _ page: UInt32, _ usage: UInt32, _ range: ClosedRange<Int>, _ size: UInt32) {
            cookie += 1
            pad.add(HIDElement(cookie: cookie, kind: kind, usagePage: page, usage: usage, minimum: range.lowerBound, maximum: range.upperBound, size: size))
        }
        for index in buttons.indices { add(.button, 9, UInt32(index + 1), 0...1, 1) }
        for usage in sticks { add(.miscellaneous, 1, usage, -32768...32767, 16) }
        for usage in triggers { add(.miscellaneous, 1, usage, 0...255, 8) }
        return pad
    }

    /// The value of each element below the collection, in their order.
    public static func values(of state: GamepadState) -> [Int] {
        func stick(_ value: Float) -> Int { Int((max(-1, min(1, value)) * (value < 0 ? 32768 : 32767)).rounded()) }
        func trigger(_ value: Float) -> Int { Int((max(0, min(1, value)) * 255).rounded()) }
        return buttons.indices.map { Int(state.buttons >> UInt32($0) & 1) }
            + [stick(state.leftStick.x), stick(state.leftStick.y), stick(state.rightStick.x), stick(state.rightStick.y)]
            + [trigger(state.triggers.left), trigger(state.triggers.right)]
    }

    public static let reportSize = 12

    /// The values packed one after the other: sixteen bits with the buttons, the sticks and the triggers.
    public static func report(of values: [Int]) -> [UInt8] {
        var bits: UInt16 = 0
        for (index, value) in values.prefix(buttons.count).enumerated() where value != 0 { bits |= 1 << UInt16(index) }
        var report = [UInt8(truncatingIfNeeded: bits), UInt8(truncatingIfNeeded: bits >> 8)]
        for value in values.dropFirst(buttons.count).prefix(4) { report += [UInt8(truncatingIfNeeded: value), UInt8(truncatingIfNeeded: value >> 8)] }
        return report + values.suffix(2).map { UInt8(truncatingIfNeeded: $0) }
    }

    /// The registry's entry for a gamepad, of which the port tells it from others.
    public static func entry(port: Int) -> RegistryEntry {
        let location = 0x1410_0000 + port << 16
        return RegistryEntry(className: "IOHIDDevice", name: "IOHIDDevice", location: String(location, radix: 16), properties: [
            "Transport": .string("USB"), "VendorID": .integer(Int64(vendor)), "ProductID": .integer(Int64(product)), "VersionNumber": .integer(Int64(version)),
            "Manufacturer": .string("Microsoft"), "Product": .string("Xbox 360 Wired Controller"), "LocationID": .integer(Int64(location)),
            "CountryCode": .integer(0), "PrimaryUsagePage": .integer(Int64(usagePage)), "PrimaryUsage": .integer(Int64(usage)),
            "DeviceUsagePairs": .array([.dictionary(["DeviceUsagePage": .integer(Int64(usagePage)), "DeviceUsage": .integer(Int64(usage))])]),
            "MaxInputReportSize": .integer(Int64(reportSize)), "MaxOutputReportSize": .integer(0), "MaxFeatureReportSize": .integer(0),
            "ReportInterval": .integer(8000), "Elements": .array([.dictionary(makeElements().description)]),
        ])
    }
}

/// Which devices a program wants.
public enum HIDDeviceQuery {
    private static let compared: Set<String> = [
        "Transport", "VendorID", "VendorIDSource", "ProductID", "VersionNumber", "Manufacturer", "Product", "SerialNumber", "CountryCode",
        "LocationID", "PrimaryUsagePage", "PrimaryUsage",
    ]

    private static func pairs(of device: [String: RegistryValue]) -> [[String: RegistryValue]] {
        device["DeviceUsagePairs"]?.alternatives.compactMap(\.dictionary) ?? []
    }

    /// Whether a device has a usage, be it the primary one or another.
    public static func device(_ device: [String: RegistryValue], hasUsage usage: UInt32, page: UInt32) -> Bool {
        pairs(of: device).contains { $0["DeviceUsagePage"]?.integer == Int64(page) && $0["DeviceUsage"]?.integer == Int64(usage) }
    }

    /// Whether a matching dictionary describes a device. Keys other than those that tell devices apart don't count.
    ///
    /// QUIRK: a usage without its page doesn't count either. Observed with IOHIDManagerCopyDevices on macOS 27.0; HIDTests pins it.
    public static func device(_ device: [String: RegistryValue], matches query: [String: RegistryValue]) -> Bool {
        let found = pairs(of: device)
        if let page = query["DeviceUsagePage"] {
            let usage = query["DeviceUsage"]
            guard found.contains(where: { $0["DeviceUsagePage"] == page && (usage == nil || $0["DeviceUsage"] == usage) }) else { return false }
        }
        if let wanted = query["DeviceUsagePairs"]?.alternatives.compactMap(\.dictionary), !wanted.isEmpty {
            guard wanted.contains(where: { pair in Self.device(device, matches: pair) }) else { return false }
        }
        return query.allSatisfy { !compared.contains($0.key) || device[$0.key] == $0.value }
    }
}

/// The values a program has still to fetch. A new one is lost while it is full.
public struct HIDValueQueue<Value> {
    public var depth: Int
    public private(set) var values: ArraySlice<Value> = []
    public var isStarted = false
    public init(depth: Int) { self.depth = depth }

    /// Adds a value, and says whether it is the first there is to fetch.
    public mutating func add(_ value: Value) -> Bool {
        guard isStarted, values.count < depth else { return false }
        values.append(value)
        return values.count == 1
    }
    public mutating func next() -> Value? { values.popFirst() }
}
