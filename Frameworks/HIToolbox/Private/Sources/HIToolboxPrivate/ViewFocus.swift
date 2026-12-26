// The HIView focus calls' options, and whether a view shows the focus.

import GraphiteControls

/// kHIViewFocusOnAnyControl and the others.
public struct ViewFocusOptions: OptionSet, Hashable, Sendable {
    public var rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }

    public static var onAnyControl: ViewFocusOptions { ViewFocusOptions(rawValue: 1 << 0) }
    public static var traditionally: ViewFocusOptions { ViewFocusOptions(rawValue: 1 << 1) }
    public static var withoutWrapping: ViewFocusOptions { ViewFocusOptions(rawValue: 1 << 2) }

    /// The options a program passed; nil for ones it can't.
    // QUIRK: Mac OS X 10.5.8 (PowerPC) refused the two that say which controls
    // may have the focus together, with paramErr. Observed through
    // HIViewAdvanceFocusWithOptions; pinned by ViewFocusTests.
    public init?(_ options: UInt32) {
        self.init(rawValue: options)
        let known: ViewFocusOptions = [.onAnyControl, .traditionally, .withoutWrapping]
        guard isSubset(of: known), !isSuperset(of: [.onAnyControl, .traditionally]) else { return nil }
    }
}

public extension ControlModel {

    /// HIViewShowsFocus, but for the window: whether a part, or any for 0,
    /// has the focus and the control is active and enabled.
    func showsFocus(part: Int16) -> Bool {
        let focused = control.focusedPart
        return focused != .none && (part == 0 || part == focused.rawValue) && control.isActiveInHierarchy && control.isEnabledInHierarchy
    }
}
