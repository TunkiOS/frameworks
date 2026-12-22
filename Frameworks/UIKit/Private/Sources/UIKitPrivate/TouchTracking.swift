/// What a control's touch does to its tracking state, and which events it
/// sends, phase by phase.
public struct TouchTracking: Equatable {
    /// Whether a touch is being followed.
    public private(set) var isTracking = false
    /// Whether the followed touch was last inside the control.
    public private(set) var isTouchInside = false

    /// Makes the state of a control that follows no touch.
    public init() {}

    /// A touch lands: tracking starts inside, with touch down, and touch down repeat for a later tap of a series.
    public mutating func began(tapCount: Int) -> UInt {
        isTracking = true
        isTouchInside = true
        return ControlEventMask.touchDown | (tapCount > 1 ? ControlEventMask.touchDownRepeat : 0)
    }

    /// The touch moves: drag inside or outside, with enter or exit when it crossed the edge.
    public mutating func moved(inside: Bool) -> UInt {
        let was = isTouchInside
        isTouchInside = inside
        var events = inside ? ControlEventMask.touchDragInside : ControlEventMask.touchDragOutside
        if inside && !was { events |= ControlEventMask.touchDragEnter }
        if !inside && was { events |= ControlEventMask.touchDragExit }
        return events
    }

    /// The touch lifts: touch up inside or outside, and tracking ends.
    public mutating func ended(inside: Bool) -> UInt {
        isTouchInside = inside
        isTracking = false
        return inside ? ControlEventMask.touchUpInside : ControlEventMask.touchUpOutside
    }

    /// The touch is taken away: touch cancel, and tracking ends.
    public mutating func cancelled() -> UInt {
        isTracking = false
        isTouchInside = false
        return ControlEventMask.touchCancel
    }

    /// The control stops following the touch without an event.
    public mutating func stop() {
        isTracking = false
    }
}
