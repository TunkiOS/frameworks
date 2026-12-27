// When a user pane's procedures are called, as the Control Manager's
// reference has it: each only if the pane was made with its feature.

import GraphiteCore
import GraphiteControls

/// A user pane's procedures that need a feature, by their data tags.
public enum UserPaneCall: UInt32, CaseIterable, Sendable {
    /// kControlUserPaneTrackingProcTag.
    case tracking = 0x7472_616B
    /// kControlUserPaneIdleProcTag.
    case idle = 0x6964_6C65
    /// kControlUserPaneKeyDownProcTag.
    case keyDown = 0x6B65_7964
    /// kControlUserPaneActivateProcTag.
    case activate = 0x6163_7469
    /// kControlUserPaneFocusProcTag.
    case focus = 0x666F_6369
    /// kControlUserPaneBackgroundProcTag.
    case background = 0x6261_636B

    /// The feature the procedure is called for: kControlSupportsFocus,
    /// kControlWantsIdle, kControlWantsActivate, kControlHandlesTracking,
    /// kControlHasSpecialBackground.
    public var feature: UInt32 {
        switch self {
        case .keyDown, .focus: return 1 << 2
        case .idle: return 1 << 3
        case .activate: return 1 << 4
        case .tracking: return 1 << 5
        case .background: return 1 << 7
        }
    }
}

public extension ControlModel {

    /// kControlGetsFocusOnClick.
    private static var focusOnClick: UInt32 { 1 << 8 }

    /// The address of the pane's procedure, or nil for a control that isn't
    /// a pane, or a pane without the feature or the procedure.
    func paneProcedure(_ call: UserPaneCall) -> UInt? {
        guard control.kind == .userPane, pane.features & call.feature != 0,
              let address = pane.callback(for: call.rawValue), address != 0 else { return nil }
        return address
    }

    /// The features of the pane that something here acts on.
    var paneFeatures: UInt32 {
        guard control.kind == .userPane else { return 0 }
        return pane.features & UserPaneCall.allCases.reduce(Self.focusOnClick) { $0 | $1.feature }
    }

    /// Whether a click gives the control the focus: edit text, a clock that
    /// can be edited, a list box, a data browser, a text view, and a pane made with both focus features
    /// or a control whose own definition has them.
    var getsFocusOnClick: Bool {
        if isCustomView { return control.supportsFocus && viewFeatures.contains(.getsFocusOnClick) }
        if let custom { return control.supportsFocus && custom.supports(ControlFeature.focusOnClick) }
        return control.isEditText || control.isEditableClock || control.isListBox || dataBrowser != nil || isTextView || (control.supportsFocus && pane.features & Self.focusOnClick != 0)
    }

    /// Whether the control is told as it is activated or deactivated.
    var wantsActivation: Bool { paneProcedure(.activate) != nil || custom?.supports(ControlFeature.activate) == true }

    /// Whether the user can work the control now.
    var isLive: Bool { control.isVisibleInHierarchy && control.isActiveInHierarchy && control.isEnabled }
}

public extension ControlRegistry {

    /// The panes to tell before a control is activated or deactivated: the
    /// control and those embedded in it that become active or inactive
    /// with it, controls of the program's own definition among them. One in
    /// a container that stays inactive isn't told.
    func panesToTell(activating: Bool, _ model: ControlModel) -> [ControlModel] {
        func isActive(_ control: Control) -> Bool {
            var each: Control? = control
            while let current = each {
                guard current === model.control ? activating : current.isActive else { return false }
                each = current.superControl
            }
            return true
        }
        return drawingOrder(from: model).filter {
            $0.wantsActivation && $0.control.isActiveInHierarchy != isActive($0.control)
        }
    }
}
