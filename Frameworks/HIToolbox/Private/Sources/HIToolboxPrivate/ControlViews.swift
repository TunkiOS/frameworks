// A control seen as a view, for the HIView calls: its place among the views
// around it, and its state on its own and as its superviews make it.

import GraphiteCore
import GraphiteControls

/// What the HIView calls answer.
public enum ViewStatus {
    /// controlHandleInvalidErr, for no view.
    public static let noView: Int32 = -30599
    /// errNeedsCompositedWindow: nothing goes in another window's own views.
    public static let needsCompositedWindow: Int32 = -30598
    /// errControlNotFound, for an ID no view has.
    public static let notFound: Int32 = -30584
}

// QUIRK: Mac OS X 10.5.8 (PowerPC) answered as the members here do, where
// the reference says less: index 1 is the view at the back, a view is
// "latently" active or enabled only while a superview keeps it from being
// so, HIViewSetHilite of any part first undoes 255 or 254 and leaves the
// pressed part, and the attributes past the third are refused. Observed
// through the public calls; pinned by ControlViewTests.
public extension Control {

    /// The views in it, the front one first.
    var subviews: [Control] { subControls.reversed() }

    /// HIViewGetNextView: the one behind it in its superview.
    var nextView: Control? { sibling(1) }
    /// HIViewGetPreviousView: the one in front of it.
    var previousView: Control? { sibling(-1) }

    private func sibling(_ step: Int) -> Control? {
        guard let siblings = superControl?.subviews, let index = siblings.firstIndex(where: { $0 === self }),
              siblings.indices.contains(index + step) else { return nil }
        return siblings[index + step]
    }

    /// HIViewGetIndexedSubview: from 1, the one at the back.
    func subview(at index: Int) -> Control? {
        index >= 1 && index <= subControls.count ? subControls[index - 1] : nil
    }

    /// HIViewFindByID: it, or the first of those in it with an ID.
    func view(signature: UInt32, id: Int32) -> Control? {
        if let identifier, identifier.signature.rawValue == signature, identifier.id == id { return self }
        for view in subviews {
            if let found = view.view(signature: signature, id: id) { return found }
        }
        return nil
    }

    /// HIViewIsEnabled: it and all it is in.
    var isEnabledInHierarchy: Bool { isEnabled && superControl?.isEnabledInHierarchy != false }
    /// Whether it would be enabled but for what it is in.
    var isLatentlyEnabled: Bool { isEnabled && !isEnabledInHierarchy }
    /// Whether it would be active but for what it is in.
    var isLatentlyActive: Bool { isActive && !isActiveInHierarchy }
}

public extension ControlModel {

    /// HIViewSetHilite: 255 deactivates the view and 254 disables it. Any
    /// other part enables a disabled view, or activates an inactive one,
    /// and is pressed only in a view that is neither.
    func setViewHilite(_ part: Int16) {
        switch UInt16(bitPattern: part) {
        case Self.inactiveHilite: control.deactivate()
        case Self.disabledHilite: control.disable()
        case _ where !control.isEnabled: control.enable()
        case _ where !control.isActive: control.activate()
        default: control.hilite(ControlPart(part))
        }
    }

    /// HIViewChangeAttributes: false, and nothing changed, for one there
    /// isn't or one both set and cleared.
    func changeViewAttributes(set: UInt32, clear: UInt32) -> Bool {
        guard (set | clear) & ~7 == 0, set & clear == 0 else { return false }
        viewAttributes = (viewAttributes | set) & ~clear
        return true
    }
}
