/// The values of a controller's elements.
public struct InputModel: Sendable {
    /// An element that has another value, by its place in the layout.
    public struct Change: Equatable, Sendable {
        public var element: Int
        /// The value of a button or an axis, or the x of a pad.
        public var x: Float
        /// The y of a pad.
        public var y: Float
        /// Whether a button is down.
        public var isPressed: Bool
        /// Whether a button went down or up with it.
        public var pressChanged: Bool

        public init(element: Int, x: Float, y: Float = 0, isPressed: Bool = false, pressChanged: Bool = false) {
            self.element = element
            self.x = x
            self.y = y
            self.isPressed = isPressed
            self.pressChanged = pressChanged
        }
    }

    public let layout: ProfileLayout
    /// The value of each button and axis. A pad's place has no use.
    public private(set) var values: [Float]

    public init(_ layout: ProfileLayout) {
        self.layout = layout
        values = Array(repeating: 0, count: layout.elements.count)
    }

    // A button is down as soon as it has a value at all.
    public func isPressed(_ element: Int) -> Bool { values[element] > 0 }

    /// Gives an element a value, and returns what changed, in the order in which it is reported. Buttons go from 0 to 1 and
    /// axes from -1 to 1. A pad's buttons follow its axes, and have no values of their own to set.
    public mutating func set(_ element: Int, to value: Float) -> [Change] {
        let description = layout.elements[element]
        switch (description.kind, description.parent) {
        case (.button, nil): return setButton(element, to: value)
        case (.axis, let pad?):
            let isX = element == pad + 1
            return setPad(pad, x: isX ? value : values[pad + 1], y: isX ? values[pad + 2] : value)
        default: return []
        }
    }

    /// Moves a pad. Each axis that changes reports its buttons, itself and the pad.
    public mutating func setPad(_ pad: Int, x: Float, y: Float) -> [Change] {
        guard layout.elements[pad].kind == .pad else { return [] }
        var changes: [Change] = []
        // Up and right are positive.
        for (axis, value, negative, positive) in [(pad + 1, x, pad + 5, pad + 6), (pad + 2, y, pad + 4, pad + 3)] {
            let value = value.isNaN ? 0 : min(max(value, -1), 1)
            guard values[axis] != value else { continue }
            changes += setButton(negative, to: -value) + setButton(positive, to: value)
            values[axis] = value
            changes.append(.init(element: axis, x: value))
            changes.append(.init(element: pad, x: values[pad + 1], y: values[pad + 2]))
        }
        return changes
    }

    private mutating func setButton(_ element: Int, to value: Float) -> [Change] {
        // The larger of the two comes first, so that zero has no sign and NaN is nothing.
        let value = value > 0 ? min(value, 1) : 0, wasPressed = isPressed(element)
        guard values[element] != value else { return [] }
        values[element] = value
        return [.init(element: element, x: value, isPressed: value > 0, pressChanged: wasPressed != (value > 0))]
    }

    /// Takes the values of the elements that another controller has too.
    public mutating func copy(from other: InputModel) -> [Change] {
        var changes: [Change] = []
        for (index, element) in layout.elements.enumerated() where element.parent == nil {
            guard let source = other.layout.index(of: element.name), other.layout.elements[source].kind == element.kind else { continue }
            changes += element.kind == .pad ? setPad(index, x: other.values[source + 1], y: other.values[source + 2]) : set(index, to: other.values[source])
        }
        return changes
    }

    /// The elements that contain the changes: a pad for its axes and buttons. Each is there once.
    public func containers(of changes: [Change]) -> [Int] {
        var containers: [Int] = []
        for change in changes {
            let container = layout.elements[change.element].parent ?? change.element
            if !containers.contains(container) { containers.append(container) }
        }
        return containers
    }
}
