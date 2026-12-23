/// What a control does with the events of a finished touch when it may
/// show a menu.
public enum ControlMenus {
    /// The outcome of a touch: the events to send and whether to show the menu.
    public struct Outcome: Equatable, Sendable {
        /// The events still sent to targets.
        public var events: UInt
        /// Whether the control's menu is shown.
        public var showsMenu: Bool
    }

    /// A control that shows its menu as its primary action and has one shows
    /// it on a touch up inside, sending the menu event in place of the
    /// primary action event. Any other control sends the events unchanged.
    public static func outcome(events: UInt, showsMenuAsPrimaryAction: Bool, hasMenu: Bool) -> Outcome {
        guard showsMenuAsPrimaryAction, hasMenu, events & ControlEventMask.touchUpInside != 0 else {
            return Outcome(events: events, showsMenu: false)
        }
        let sent = (events & ~ControlEventMask.primaryActionTriggered) | ControlEventMask.menuActionTriggered
        return Outcome(events: sent, showsMenu: true)
    }
}
