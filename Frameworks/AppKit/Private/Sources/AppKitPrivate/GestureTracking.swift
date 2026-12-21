import Foundation

/// The decisions of the mouse gesture recognizers, kept apart from events and views:
/// each tracker is fed the pointer's place and the time, and says what the gesture has become.
public enum GestureTracking {
    /// What a gesture is after an event, numbered as the public recognizer states are.
    public enum Phase: Int, Sendable {
        case possible = 0, began, changed, ended, cancelled, failed
    }

    /// How far, in points, the pointer may move from where the button went down before a click stops being one,
    /// and before a pan begins.
    public static let slop: Double = 4

    /// Whether a mouse button, numbered from zero, is in a recognizer's button mask.
    public static func accepts(button: Int, mask: UInt) -> Bool {
        button >= 0 && button < UInt.bitWidth && mask & (UInt(1) << UInt(button)) != 0
    }

    /// The distance between two points.
    public static func distance(_ a: (x: Double, y: Double), _ b: (x: Double, y: Double)) -> Double {
        ((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)).squareRoot()
    }

    /// A click: the button goes down and comes up again without the pointer wandering off,
    /// as many times as the recognizer needs.
    public struct Click: Sendable {
        /// The clicks that make the gesture; at least one.
        public var clicksRequired: Int
        /// What the click has become.
        public private(set) var phase = Phase.possible
        private var start: (x: Double, y: Double)?

        /// A tracker waiting for the clicks; fewer than one counts as one.
        public init(clicksRequired: Int) { self.clicksRequired = max(1, clicksRequired) }

        /// The button went down; the click count is the event's.
        public mutating func down(at point: (x: Double, y: Double), clickCount: Int) {
            guard phase == .possible else { return }
            start = point
            if clickCount > clicksRequired { phase = .failed }
        }

        /// The pointer moved with the button down.
        public mutating func dragged(to point: (x: Double, y: Double)) {
            guard phase == .possible, let start else { return }
            if GestureTracking.distance(point, start) > GestureTracking.slop { phase = .failed }
        }

        /// The button came up; inside says whether the pointer is still over the view.
        public mutating func up(at point: (x: Double, y: Double), clickCount: Int, inside: Bool) {
            guard phase == .possible, start != nil else { return }
            start = nil
            if !inside { phase = .failed } else if clickCount >= clicksRequired { phase = .ended }
        }

        /// Back to waiting for a first click.
        public mutating func reset() { phase = .possible; start = nil }
    }

    /// A pan: once the pointer has moved past the slop with the button down, every move changes it,
    /// and the button coming up ends it.
    public struct Pan: Sendable {
        /// What the pan has become.
        public private(set) var phase = Phase.possible
        /// Where the button went down.
        public private(set) var start: (x: Double, y: Double) = (0, 0)
        /// Where the translation counts from; setting a translation moves it.
        public private(set) var origin: (x: Double, y: Double) = (0, 0)
        /// Where the pointer is now.
        public private(set) var current: (x: Double, y: Double) = (0, 0)
        private var samples: [(x: Double, y: Double, time: Double)] = []
        private var tracking = false

        /// A tracker waiting for the button.
        public init() {}

        /// The button went down: the pan counts from here.
        public mutating func down(at point: (x: Double, y: Double), time: Double) {
            guard phase == .possible else { return }
            tracking = true
            start = point; origin = point; current = point
            samples = [(point.x, point.y, time)]
        }

        /// The pointer moved with the button down: past the slop the pan begins, and later moves change it.
        public mutating func dragged(to point: (x: Double, y: Double), time: Double) {
            guard tracking else { return }
            current = point
            samples.append((point.x, point.y, time))
            if samples.count > 8 { samples.removeFirst(samples.count - 8) }
            switch phase {
            case .possible:
                if GestureTracking.distance(point, start) > GestureTracking.slop { phase = .began }
            case .began, .changed:
                phase = .changed
            default: break
            }
        }

        /// The button came up: a pan that began ends, and one that never did fails.
        public mutating func up(at point: (x: Double, y: Double), time: Double) {
            guard tracking else { return }
            tracking = false
            current = point
            samples.append((point.x, point.y, time))
            phase = phase == .possible ? .failed : .ended
        }

        /// How far the pointer is from the origin.
        public var translation: (x: Double, y: Double) { (current.x - origin.x, current.y - origin.y) }

        /// Moves the origin so that the translation is the one given.
        public mutating func setTranslation(_ value: (x: Double, y: Double)) {
            origin = (current.x - value.x, current.y - value.y)
        }

        /// Points a second, over the last two samples that are apart in time.
        public var velocity: (x: Double, y: Double) {
            guard let last = samples.last,
                  let earlier = samples.dropLast().last(where: { $0.time < last.time }) else { return (0, 0) }
            let span = last.time - earlier.time
            return ((last.x - earlier.x) / span, (last.y - earlier.y) / span)
        }

        /// Back to waiting for the button.
        public mutating func reset() {
            phase = .possible
            tracking = false
            samples = []
        }
    }

    /// A press: the button held for the minimum time without moving further than allowed.
    public struct Press: Sendable {
        /// How long, in seconds, the button must be held.
        public var minimumDuration: Double
        /// How far, in points, the pointer may move before the press fails.
        public var allowableMovement: Double
        /// What the press has become.
        public private(set) var phase = Phase.possible
        private var start: (x: Double, y: Double)?
        private var downTime = 0.0

        /// A tracker waiting for the button, with the time and movement allowed.
        public init(minimumDuration: Double, allowableMovement: Double) {
            self.minimumDuration = minimumDuration
            self.allowableMovement = allowableMovement
        }

        /// The button went down at the time.
        public mutating func down(at point: (x: Double, y: Double), time: Double) {
            guard phase == .possible else { return }
            start = point
            downTime = time
        }

        /// The time has come for the press to begin, if the button is still down.
        public mutating func held(until time: Double) {
            guard phase == .possible, start != nil, time - downTime >= minimumDuration else { return }
            phase = .began
        }

        /// The pointer moved: too far before the press began fails it; after, it changes it.
        public mutating func dragged(to point: (x: Double, y: Double)) {
            guard let start else { return }
            switch phase {
            case .possible:
                if GestureTracking.distance(point, start) > allowableMovement { phase = .failed }
            case .began, .changed:
                phase = .changed
            default: break
            }
        }

        /// The button came up: a press that began ends, and one that never did fails.
        public mutating func up() {
            guard start != nil else { return }
            start = nil
            phase = phase == .possible ? .failed : .ended
        }

        /// Back to waiting for the button.
        public mutating func reset() { phase = .possible; start = nil }
    }

    /// A magnification or rotation from trackpad gesture events: the amounts add up while the gesture lasts.
    public struct Accumulator: Sendable {
        /// What the gesture has become.
        public private(set) var phase = Phase.possible
        /// The amounts so far.
        public var total = 0.0

        /// A tracker waiting for a gesture.
        public init() {}

        /// An event's amount; ending says the gesture's last event has come, cancelling that it was cancelled.
        public mutating func add(_ amount: Double, ending: Bool, cancelling: Bool) {
            switch phase {
            case .possible:
                total = amount
                phase = ending ? .ended : .began
            case .began, .changed:
                total += amount
                phase = cancelling ? .cancelled : (ending ? .ended : .changed)
            default: break
            }
        }

        /// Back to waiting, with nothing added.
        public mutating func reset() { phase = .possible; total = 0 }
    }
}
