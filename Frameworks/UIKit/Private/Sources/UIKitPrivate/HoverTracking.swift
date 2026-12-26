/// Which of the things that follow a hovering pointer have it over them, and what each is told as it moves.
public struct HoverTracking<ID: Hashable> {
    /// What one move of the pointer means for those that follow it.
    public struct Change: Equatable {
        /// Those the pointer has left, in the order it had come to them.
        public var left: [ID]
        /// Those it was over and still is.
        public var stayed: [ID]
        /// Those it has just come over, in the order given.
        public var entered: [ID]

        /// Makes a change.
        public init(left: [ID], stayed: [ID], entered: [ID]) {
            self.left = left
            self.stayed = stayed
            self.entered = entered
        }
    }

    /// Those the pointer is over.
    public private(set) var active: [ID] = []

    /// Starts with the pointer over nothing.
    public init() {}

    /// The pointer is now over these, none when it left the window. Each is told of its coming and going once,
    /// also when the pointer goes from a view into one inside it, which it is then over as well.
    public mutating func update(over now: [ID]) -> Change {
        let change = Change(left: active.filter { !now.contains($0) }, stayed: active.filter { now.contains($0) },
                            entered: now.filter { !active.contains($0) })
        active = change.stayed + change.entered
        return change
    }
}
