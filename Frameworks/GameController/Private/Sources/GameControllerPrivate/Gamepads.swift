/// What a gamepad of the machine's reports at one moment.
public struct GamepadReading: Equatable, Sendable {
    /// The buttons, as bits, by where they are.
    public struct Buttons: OptionSet, Sendable {
        public let rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public static let south = Buttons(rawValue: 1 << 0), east = Buttons(rawValue: 1 << 1)
        public static let west = Buttons(rawValue: 1 << 2), north = Buttons(rawValue: 1 << 3)
        public static let leftShoulder = Buttons(rawValue: 1 << 4), rightShoulder = Buttons(rawValue: 1 << 5)
        public static let back = Buttons(rawValue: 1 << 6), start = Buttons(rawValue: 1 << 7)
        public static let leftStick = Buttons(rawValue: 1 << 8), rightStick = Buttons(rawValue: 1 << 9)
        public static let up = Buttons(rawValue: 1 << 10), down = Buttons(rawValue: 1 << 11)
        public static let left = Buttons(rawValue: 1 << 12), right = Buttons(rawValue: 1 << 13)
    }

    public var buttons: Buttons
    /// The sticks, from -1 to 1. Down and right are positive.
    public var leftStick: (x: Double, y: Double)
    public var rightStick: (x: Double, y: Double)
    /// The triggers, from 0 to 1.
    public var triggers: (left: Double, right: Double)

    public init(buttons: Buttons = [], leftStick: (x: Double, y: Double) = (0, 0), rightStick: (x: Double, y: Double) = (0, 0),
                triggers: (left: Double, right: Double) = (0, 0)) {
        self.buttons = buttons
        self.leftStick = leftStick
        self.rightStick = rightStick
        self.triggers = triggers
    }

    public static func == (one: GamepadReading, other: GamepadReading) -> Bool {
        one.buttons == other.buttons && one.leftStick == other.leftStick && one.rightStick == other.rightStick && one.triggers == other.triggers
    }

    private static let names: [(Buttons, String)] = [
        (.south, "Button A"), (.east, "Button B"), (.west, "Button X"), (.north, "Button Y"),
        (.leftShoulder, "Left Shoulder"), (.rightShoulder, "Right Shoulder"), (.back, "Button Options"), (.start, "Button Menu"),
        (.leftStick, "Left Thumbstick Button"), (.rightStick, "Right Thumbstick Button"),
    ]

    /// Gives a controller's elements the values of the reading, and returns what changed.
    public func apply(to model: inout InputModel) -> [InputModel.Change] {
        var changes: [InputModel.Change] = []
        func button(_ name: String, _ value: Double) {
            if let index = model.layout.index(of: name) { changes += model.set(index, to: Float(value)) }
        }
        func pad(_ name: String, _ x: Double, _ y: Double) {
            if let index = model.layout.index(of: name) { changes += model.setPad(index, x: Float(x), y: Float(y)) }
        }
        func side(_ positive: Buttons, _ negative: Buttons) -> Double { (buttons.contains(positive) ? 1 : 0) - (buttons.contains(negative) ? 1 : 0) }
        for (bit, name) in Self.names { button(name, buttons.contains(bit) ? 1 : 0) }
        button("Left Trigger", triggers.left)
        button("Right Trigger", triggers.right)
        pad("Direction Pad", side(.right, .left), side(.up, .down))
        // The framework's sticks are positive when pushed up.
        pad("Left Thumbstick", leftStick.x, -leftStick.y)
        pad("Right Thumbstick", rightStick.x, -rightStick.y)
        return changes
    }
}

/// The controllers that are connected, in the order in which they came, and the one that was used last.
public struct ControllerList: Sendable {
    public private(set) var identifiers: [UInt64] = []
    public private(set) var current: UInt64?

    public init() {}

    /// Returns whether the controller is new.
    public mutating func connect(_ identifier: UInt64) -> Bool {
        guard !identifiers.contains(identifier) else { return false }
        identifiers.append(identifier)
        return true
    }

    /// Returns whether the controller was there. The first of the others becomes the current one.
    public mutating func disconnect(_ identifier: UInt64) -> Bool {
        guard let place = identifiers.firstIndex(of: identifier) else { return false }
        identifiers.remove(at: place)
        if current == identifier { current = identifiers.first }
        return true
    }

    /// Makes a controller the current one, and returns whether another was, or none.
    public mutating func use(_ identifier: UInt64) -> Bool {
        guard identifiers.contains(identifier), current != identifier else { return false }
        current = identifier
        return true
    }
}

/// The product categories that a gamepad's name can tell.
public enum ProductCategory {
    public static func named(_ name: String) -> String {
        let name = name.lowercased()
        func has(_ words: String...) -> Bool { words.contains { name.contains($0) } }
        if has("dualsense", "ps5") { return "DualSense" }
        if has("dualshock", "ps4") { return "DualShock 4" }
        if has("xbox", "x-box") { return "Xbox One" }
        return has("mfi") ? "MFi" : "HID"
    }
}
