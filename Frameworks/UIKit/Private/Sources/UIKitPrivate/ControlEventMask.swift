/// The bits of a control's event mask and of its state, with the rules that
/// combine them. The values are the ones the SDK's headers fix.
public enum ControlEventMask {
    /// A finger landed on the control.
    public static let touchDown: UInt = 1 << 0
    /// A finger landed again, as the second or later tap of a series.
    public static let touchDownRepeat: UInt = 1 << 1
    /// A finger moved and is inside the control.
    public static let touchDragInside: UInt = 1 << 2
    /// A finger moved and is outside the control.
    public static let touchDragOutside: UInt = 1 << 3
    /// A finger moved from outside the control to inside it.
    public static let touchDragEnter: UInt = 1 << 4
    /// A finger moved from inside the control to outside it.
    public static let touchDragExit: UInt = 1 << 5
    /// A finger lifted inside the control.
    public static let touchUpInside: UInt = 1 << 6
    /// A finger lifted outside the control.
    public static let touchUpOutside: UInt = 1 << 7
    /// The system took the touch away.
    public static let touchCancel: UInt = 1 << 8
    /// The control's value changed.
    public static let valueChanged: UInt = 1 << 12
    /// The control's main action happened, such as a button being tapped.
    public static let primaryActionTriggered: UInt = 1 << 13
    /// The control's menu is about to show.
    public static let menuActionTriggered: UInt = 1 << 14
    /// Every touch event.
    public static let allTouchEvents: UInt = 0x0000_0FFF
    /// Every event.
    public static let allEvents: UInt = 0xFFFF_FFFF
}

/// The state flags of a control, and the mask they make together.
public struct ControlFlags: Equatable {
    /// The highlighted bit of the state mask.
    public static let highlightedBit: UInt = 1 << 0
    /// The disabled bit of the state mask.
    public static let disabledBit: UInt = 1 << 1
    /// The selected bit of the state mask.
    public static let selectedBit: UInt = 1 << 2
    /// The focused bit of the state mask.
    public static let focusedBit: UInt = 1 << 3

    /// Whether the control takes touches.
    public var isEnabled = true
    /// Whether the control is selected.
    public var isSelected = false
    /// Whether the control is drawn as pressed.
    public var isHighlighted = false

    /// Makes the flags of a new control: enabled, neither selected nor highlighted.
    public init() {}

    /// The state mask: each flag that is set, with disabled for a control that is not enabled.
    /// A highlighted control keeps its highlighted bit when it is disabled.
    public var mask: UInt {
        (isHighlighted ? Self.highlightedBit : 0) | (isEnabled ? 0 : Self.disabledBit) | (isSelected ? Self.selectedBit : 0)
    }
}

/// How a control places its content across, with leading and trailing resolved.
public enum ContentAlignment {
    /// The alignment values the SDK fixes: center 0, left 1, right 2, fill 3, leading 4, trailing 5.
    public static let center = 0, left = 1, right = 2, fill = 3, leading = 4, trailing = 5

    /// The alignment with leading and trailing turned into left or right for the writing direction.
    public static func effective(_ alignment: Int, rightToLeft: Bool) -> Int {
        switch alignment {
        case leading: return rightToLeft ? right : left
        case trailing: return rightToLeft ? left : right
        default: return alignment
        }
    }
}
