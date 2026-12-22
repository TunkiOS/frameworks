/// One element of a controller: a button, an axis, or a pad of two axes and four buttons.
public struct ElementDescription: Equatable, Sendable {
    @frozen public enum Kind: Int, Sendable { case button, axis, pad }

    public var name: String
    public var kind: Kind
    /// The pad that a button or an axis is part of, by its place in the layout.
    public var parent: Int?
    /// What the element is called on screen.
    public var label: String
    /// The name of the SF Symbol for it.
    public var symbol: String?
    /// Every name that the element is found under.
    public var aliases: [String]
    /// Whether the system does something of its own when the button is held.
    public var hasSystemGesture = false
    /// Whether it has values between its ends.
    public var isAnalog: Bool
}

/// The elements of a kind of controller. A pad is followed by its axes, x and y, and its buttons, up, down, left and right.
public struct ProfileLayout: Sendable {
    /// The kinds of controller, for the framework's classes.
    @frozen public enum Kind: Int, Sendable {
        /// A gamepad of the machine's: what every gamepad has.
        case gamepad
        /// A controller that a program makes, with everything that an extended gamepad may have.
        case extended
        /// The elements that archived extended gamepads have.
        case extendedSnapshot
        /// The standard gamepad, without sticks and triggers.
        case standard
        /// A small remote.
        case micro
        /// Nothing at all.
        case empty
    }

    public private(set) var elements: [ElementDescription] = []

    public init(_ kind: Kind) {
        let isAnalog = kind != .gamepad
        switch kind {
        case .empty: break
        case .micro:
            addPad("Direction Pad", symbol: "dpad", tilt: "dpad", filled: true, isAnalog: isAnalog)
            addLetters("AX", isAnalog: isAnalog)
            addMenu(isAnalog: isAnalog)
        case .standard:
            addPad("Direction Pad", symbol: "dpad", tilt: "dpad", filled: true, isAnalog: isAnalog)
            addLetters("ABXY", isAnalog: isAnalog)
            addShoulders(isAnalog: isAnalog)
            addMenu(isAnalog: isAnalog)
        case .gamepad, .extended, .extendedSnapshot:
            addPad("Direction Pad", symbol: "dpad", tilt: "dpad", filled: true, isAnalog: isAnalog)
            addPad("Left Thumbstick", symbol: "l.joystick", tilt: "l.joystick.tilt", filled: false, isAnalog: true)
            addPad("Right Thumbstick", symbol: "r.joystick", tilt: "r.joystick.tilt", filled: false, isAnalog: true)
            addLetters("ABXY", isAnalog: isAnalog)
            addShoulders(isAnalog: isAnalog)
            addButton("Left Trigger", label: "L2 Button", symbol: "l2.rectangle.roundedtop", isAnalog: true)
            addButton("Right Trigger", label: "R2 Button", symbol: "r2.rectangle.roundedtop", isAnalog: true)
            addButton("Left Thumbstick Button", symbol: "l.joystick.down", isAnalog: isAnalog)
            addButton("Right Thumbstick Button", symbol: "r.joystick.press.down", isAnalog: isAnalog)
            addMenu(isAnalog: isAnalog)
            addButton("Button Options", label: "Options Button", symbol: "ellipsis.circle", gesture: kind == .extended, isAnalog: isAnalog)
            guard kind != .gamepad else { break }
            addButton("Button Home", label: "Home Button", symbol: "house.circle", gesture: kind == .extended, isAnalog: true)
            guard kind == .extended else { break }
            addButton("Left Bumper", label: "L4 Button", symbol: "l4.button.horizontal", isAnalog: true)
            addButton("Right Bumper", label: "R4 Button", symbol: "r4.button.horizontal", isAnalog: true)
            for (paddle, name, number) in [(1, "Back Right Button 0", 1), (2, "Back Right Button 1", 3), (3, "Back Left Button 0", 2), (4, "Back Left Button 1", 4)] {
                addButton("Paddle \(paddle)", label: "M\(number) Button", symbol: "m\(number).button.horizontal", other: name, isAnalog: true)
            }
        }
    }

    /// The place of the element with a name.
    public func index(of name: String) -> Int? { elements.firstIndex { $0.name == name || $0.aliases.contains(name) } }

    private mutating func addButton(_ name: String, label: String? = nil, symbol: String, other: String? = nil, gesture: Bool = false, isAnalog: Bool) {
        elements.append(.init(name: name, kind: .button, label: label ?? name, symbol: symbol, aliases: [name] + (other.map { [$0] } ?? []),
                              hasSystemGesture: gesture, isAnalog: isAnalog))
    }
    private mutating func addLetters(_ letters: String, isAnalog: Bool) {
        for letter in letters {
            addButton("Button \(letter)", label: "\(letter) Button", symbol: "\(letter.lowercased()).circle", isAnalog: isAnalog)
        }
    }
    private mutating func addShoulders(isAnalog: Bool) {
        addButton("Left Shoulder", label: "L1 Button", symbol: "l1.rectangle.roundedbottom", isAnalog: isAnalog)
        addButton("Right Shoulder", label: "R1 Button", symbol: "r1.rectangle.roundedbottom", isAnalog: isAnalog)
    }
    private mutating func addMenu(isAnalog: Bool) {
        addButton("Button Menu", label: "Menu Button", symbol: "line.horizontal.3.circle", isAnalog: isAnalog)
    }
    private mutating func addPad(_ name: String, symbol: String, tilt: String, filled: Bool, isAnalog: Bool) {
        let parent = elements.count
        elements.append(.init(name: name, kind: .pad, label: name, symbol: symbol, aliases: [name], isAnalog: isAnalog))
        for (axis, label) in [("X", "Horizontal"), ("Y", "Vertical")] {
            elements.append(.init(name: "\(name) \(axis) Axis", kind: .axis, parent: parent, label: "\(name) (\(label))",
                                  aliases: ["\(name) \(axis) Axis"], isAnalog: isAnalog))
        }
        for side in ["Up", "Down", "Left", "Right"] {
            elements.append(.init(name: "\(name) \(side)", kind: .button, parent: parent, label: "\(name) (\(side))",
                                  symbol: "\(tilt).\(side.lowercased())\(filled ? ".fill" : "")", aliases: ["\(name) \(side)"], isAnalog: isAnalog))
        }
    }
}
