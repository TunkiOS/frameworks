import Foundation

/// The text a gesture recognizer prints for itself: `<UITapGestureRecognizer: 0x…; id = 3; state = Possible; view = (nil)>`.
/// Its number, state and view are always written, the rest only where it differs from a new recognizer's, in the order of
/// the fields here, which is the system's on Mac Catalyst 27.0.
public struct RecognizerDescription: Sendable {
    /// An object named by its class and address alone; no class is written as `(null)`.
    public struct Object: Sendable {
        public var name: String?
        public var address: UInt
        public init(name: String?, address: UInt) {
            self.name = name
            self.address = address
        }
    }

    /// The class's name and the object's address.
    public var object: Object
    /// The name a program gave the recognizer.
    public var label: String?
    /// How many recognizers had been made when this one was.
    public var number: Int
    /// The system's class that a program's class is made from.
    public var baseClass: String?
    /// The state's raw value.
    public var state: Int
    public var isEnabled = true
    public var cancelsTouches = true
    public var delaysBegan = false
    public var delaysEnded = true
    public var view: Object?
    public var targets: [(action: String, object: Object)] = []
    /// What a class adds.
    public var details: [(name: String, value: String)] = []
    /// The recognizers that must fail before this one, and those that wait for this one, each as its own line.
    public var mustFail: [String] = []
    public var mustFailFor: [String] = []

    public init(object: Object, number: Int, state: Int) {
        self.object = object
        self.number = number
        self.state = state
    }

    /// The whole line.
    public var line: String {
        var fields = ["id = \(number)"]
        if let baseClass { fields.append("baseClass = \(baseClass)") }
        fields.append("state = \(Self.name(ofState: state))")
        if !isEnabled { fields.append("enabled = NO") }
        if !cancelsTouches { fields.append("cancelsTouchesInView = NO") }
        if delaysBegan { fields.append("delaysTouchesBegan = YES") }
        if !delaysEnded { fields.append("delaysTouchesEnded = NO") }
        fields.append("view = \(view.map { "<\($0.name ?? "(null)"): \(Self.hexadecimal($0.address))>" } ?? "(nil)")")
        let pairs = targets.map { "(action=\($0.action), target=<\($0.object.name ?? "(null)") \(Self.hexadecimal($0.object.address))>)" }
        if pairs.count == 1 {
            fields.append("target= <\(pairs[0])>")
        } else if !pairs.isEmpty {
            fields.append("targets= <(\n\(pairs.map { "    \"\($0)\"" }.joined(separator: ",\n"))\n)>")
        }
        fields += details.map { "\($0.name) = \($0.value)" }
        for (name, others) in [("must-fail", mustFail), ("must-fail-for", mustFailFor)] where !others.isEmpty {
            fields.append("\(name) = {\n\(others.map { "        \($0)" }.joined(separator: ",\n"))\n    }")
        }
        return "<\(object.name ?? "(null)"): \(Self.hexadecimal(object.address))\(label.map { " (\($0))" } ?? ""); \(fields.joined(separator: "; "))>"
    }

    /// The fields of a recognizer that counts taps and fingers, each where it is not one.
    public static func counts(taps: UInt?, touches: UInt) -> [(name: String, value: String)] {
        var fields: [(name: String, value: String)] = []
        if let taps, taps != 1 { fields.append(("numberOfTapsRequired", "\(taps)")) }
        if touches != 1 { fields.append(("numberOfTouchesRequired", "\(touches)")) }
        return fields
    }

    /// The field of how long a press lasts, at least two characters wide; none for no time.
    public static func duration(_ seconds: Double) -> [(name: String, value: String)] {
        seconds == 0 ? [] : [("minimumPressDuration", String(format: "%2g", seconds))]
    }

    /// The field of the ways a swipe may go; none for no way.
    public static func directions(_ mask: UInt) -> [(name: String, value: String)] {
        let names = ["right", "left", "up", "down"].enumerated().filter { mask & (1 << $0.offset) != 0 }.map(\.element)
        return names.isEmpty ? [] : [("direction", names.joined(separator: ","))]
    }

    static func name(ofState state: Int) -> String {
        let names = ["Possible", "Began", "Changed", "Ended", "Cancelled", "Failed"]
        return names.indices.contains(state) ? names[state] : "\(state)"
    }

    private static func hexadecimal(_ address: UInt) -> String { "0x" + String(address, radix: 16) }
}
