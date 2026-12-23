import Foundation
import Testing
import GameControllerPrivate

private typealias Change = InputModel.Change
private func model(_ kind: ProfileLayout.Kind) -> InputModel { InputModel(ProfileLayout(kind)) }

/// The changes as text, by the names of the elements.
private func text(_ changes: [InputModel.Change], _ model: InputModel) -> [String] {
    changes.map { change in
        let element = model.layout.elements[change.element]
        switch element.kind {
        case .button: return "\(element.name) \(change.x) \(change.isPressed)\(change.pressChanged ? " changed" : "")"
        case .axis: return "\(element.name) \(change.x)"
        case .pad: return "\(element.name) \(change.x) \(change.y)"
        }
    }
}

@Test func layouts() {
    let extended = ProfileLayout(.extended).elements
    #expect(extended.count == 40)
    #expect([ElementDescription.Kind.button, .axis, .pad].map { kind in extended.filter { $0.kind == kind }.count } == [31, 6, 3])
    #expect(ProfileLayout(.extendedSnapshot).elements.count == 34)
    #expect(ProfileLayout(.standard).elements.filter { $0.kind == .button }.count == 11)
    #expect(ProfileLayout(.micro).elements.count == 10)
    #expect(ProfileLayout(.empty).elements.isEmpty)
}

@Test func descriptions() throws {
    let layout = ProfileLayout(.extended)
    let paddle = layout.elements[try #require(layout.index(of: "Back Right Button 1"))]
    #expect(paddle.name == "Paddle 2" && paddle.label == "M3 Button" && paddle.symbol == "m3.button.horizontal")
    let up = layout.elements[try #require(layout.index(of: "Left Thumbstick Up"))]
    #expect(up.label == "Left Thumbstick (Up)" && up.symbol == "l.joystick.tilt.up" && up.parent == layout.index(of: "Left Thumbstick"))
    #expect(layout.elements[try #require(layout.index(of: "Direction Pad Down"))].symbol == "dpad.down.fill")
    let axis = layout.elements[try #require(layout.index(of: "Direction Pad X Axis"))]
    #expect(axis.label == "Direction Pad (Horizontal)" && axis.symbol == nil)
    #expect(layout.elements.filter(\.hasSystemGesture).map(\.name) == ["Button Options", "Button Home"])
    #expect(layout.index(of: "Button Z") == nil)
}

@Test func buttons() throws {
    var model = model(.extended)
    let a = try #require(model.layout.index(of: "Button A"))
    #expect(text(model.set(a, to: 0.05), model) == ["Button A 0.05 true changed"])
    #expect(text(model.set(a, to: 0.5), model) == ["Button A 0.5 true"])
    #expect(text(model.set(a, to: 2), model) == ["Button A 1.0 true"])
    #expect(model.set(a, to: 1).isEmpty)
    #expect(text(model.set(a, to: 0), model) == ["Button A 0.0 false changed"])
    #expect(model.set(a, to: -1).isEmpty)
    #expect(model.set(a, to: .nan).isEmpty)
}

@Test func sticks() throws {
    var model = model(.extended)
    let stick = try #require(model.layout.index(of: "Left Thumbstick"))
    #expect(text(model.setPad(stick, x: 0.5, y: 0.25), model) == [
        "Left Thumbstick Right 0.5 true changed", "Left Thumbstick X Axis 0.5", "Left Thumbstick 0.5 0.0",
        "Left Thumbstick Up 0.25 true changed", "Left Thumbstick Y Axis 0.25", "Left Thumbstick 0.5 0.25",
    ])
    #expect(text(model.setPad(stick, x: -2, y: 0.25), model) == [
        "Left Thumbstick Left 1.0 true changed", "Left Thumbstick Right 0.0 false changed", "Left Thumbstick X Axis -1.0", "Left Thumbstick -1.0 0.25",
    ])
    #expect(model.setPad(stick, x: -1, y: 0.25).isEmpty)
    #expect(text(model.set(stick + 1, to: 0), model).last == "Left Thumbstick 0.0 0.25")
    // The buttons of a pad have no values of their own.
    #expect(model.set(stick + 3, to: 1).isEmpty && model.values[stick + 3] == 0.25)
}

@Test func containers() throws {
    var model = model(.gamepad)
    let changes = GamepadReading(buttons: [.south, .up], leftStick: (0.5, 0.5)).apply(to: &model)
    #expect(model.containers(of: changes).map { model.layout.elements[$0].name } == ["Button A", "Direction Pad", "Left Thumbstick"])
}

@Test func readings() throws {
    var model = model(.gamepad)
    let reading = GamepadReading(buttons: [.start, .left, .down, .rightStick], leftStick: (1, -0.5), rightStick: (0, 1), triggers: (0.25, 1))
    #expect(!reading.apply(to: &model).isEmpty)
    #expect(reading.apply(to: &model).isEmpty)
    func value(_ name: String) throws -> Float { model.values[try #require(model.layout.index(of: name))] }
    #expect(try value("Button Menu") == 1 && value("Right Thumbstick Button") == 1 && value("Button A") == 0)
    #expect(try value("Direction Pad X Axis") == -1 && value("Direction Pad Down") == 1 && value("Direction Pad Up") == 0)
    // Up is negative in a reading, and positive in the framework.
    #expect(try value("Left Thumbstick Y Axis") == 0.5 && value("Right Thumbstick Down") == 1)
    #expect(try value("Left Trigger") == 0.25 && value("Right Trigger") == 1)
}

@Test func copies() throws {
    var gamepad = model(.gamepad), micro = model(.micro)
    _ = GamepadReading(buttons: [.south, .north, .right]).apply(to: &gamepad)
    #expect(text(micro.copy(from: gamepad), micro) == [
        "Direction Pad Right 1.0 true changed", "Direction Pad X Axis 1.0", "Direction Pad 1.0 0.0", "Button A 1.0 true changed",
    ])
}

@Test func lists() {
    var list = ControllerList()
    #expect(list.connect(7) && list.connect(9))
    let again = list.connect(7)
    #expect(!again && list.identifiers == [7, 9] && list.current == nil)
    let first = list.use(9), second = list.use(9), unknown = list.use(1)
    #expect(first && !second && !unknown && list.current == 9)
    let gone = list.disconnect(9), missing = list.disconnect(9)
    #expect(gone && !missing && list.current == 7)
    _ = list.disconnect(7)
    #expect(list.current == nil && list.identifiers.isEmpty)
}

@Test(arguments: [("Xbox 360 Controller", "Xbox One"), ("PS5 Controller", "DualSense"), ("Sony DualShock 4", "DualShock 4"), ("Pro Pad", "HID")])
func categories(_ name: String, _ category: String) { #expect(ProductCategory.named(name) == category) }

@Test func archives() throws {
    #expect(SnapshotFormat.extended.size == 63 && SnapshotFormat.standard.size == 36 && SnapshotFormat.micro.size == 20)
    var pad = model(.extendedSnapshot)
    _ = GamepadReading(buttons: [.south, .leftStick, .left], leftStick: (0.5, -1), triggers: (0, 0.25)).apply(to: &pad)
    let data = SnapshotFormat.extended.data(of: pad)
    #expect(data.count == 63 && data.prefix(4).elementsEqual([1, 1, 63, 0]) && data.suffix(3).elementsEqual([1, 1, 0]))
    var copy = model(.extendedSnapshot)
    SnapshotFormat.extended.apply(data, to: &copy)
    #expect(copy.values == pad.values)
    // Older data ends before the buttons of the sticks, and any data may be cut short.
    var older = model(.extendedSnapshot)
    SnapshotFormat.extended.apply(data.prefix(60), to: &older)
    let button = try #require(older.layout.index(of: "Left Thumbstick Button")), trigger = try #require(older.layout.index(of: "Right Trigger"))
    #expect(older.values[button] == 0 && older.values[trigger] == 0.25)
    var empty = model(.extendedSnapshot)
    SnapshotFormat.extended.apply(Data(), to: &empty)
    #expect(empty.values.allSatisfy { $0 == 0 })
}

@Test func archiveStructures() {
    let structure = Data([9, 9, 9, 9, 9, 9])
    #expect(SnapshotFormat.read(Data(), into: structure, requiring: 0x100) == Data(count: 6))
    #expect(SnapshotFormat.read(Data([0, 1, 5]), into: structure, requiring: 0x100) == Data([0, 1, 5, 9, 9, 9]))
    #expect(SnapshotFormat.read(Data([1, 1, 5]), into: structure, requiring: 0x100) == nil)
    #expect(SnapshotFormat.read(Data([2, 1, 5, 0, 1, 1, 1, 1]), into: structure, requiring: nil) == Data([2, 1, 5, 0, 1, 1]))
}
