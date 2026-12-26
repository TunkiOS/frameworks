import Foundation
import UIKitPrivate

// Bars that a navigation controller hides by itself: in a compact height, and while a keyboard is up. A tap on the content
// brings them back.

/// What a navigation controller hides its bars for, and what it hid.
final class BarHiding {
    var inCompactHeight = false
    var forKeyboard = false
    /// Whether the height was compact at the last layout.
    var wasCompact = false
    /// The bars that were hidden, to be shown again.
    var hid: (bar: Bool, toolbar: Bool)?
    nonisolated(unsafe) var watching: (any NSObjectProtocol)?

    deinit { if let watching { NotificationCenter.default.removeObserver(watching) } }
}

extension UINavigationController {
    /// Hides the bars as the height becomes compact, and shows them again as it no longer is.
    @nonobjc func hideBarsForHeight() {
        let hiding = nav.hiding, compact = traitCollection.verticalSizeClass == .compact
        guard compact != hiding.wasCompact else { return }
        hiding.wasCompact = compact
        if compact, hiding.inCompactHeight { hideBars() } else if !compact { showBarsAgain() }
    }

    /// Hides the bars when a keyboard is about to be shown for something in the controller's view.
    @nonobjc func watchKeyboard() {
        let hiding = nav.hiding
        if !hiding.forKeyboard {
            if let watching = hiding.watching { NotificationCenter.default.removeObserver(watching) }
            hiding.watching = nil
        } else if hiding.watching == nil {
            hiding.watching = NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: nil) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, let editing = self.viewIfLoaded?.window?.windowRecord.firstResponder as? UIView, editing.isDescendant(of: self.view) else { return }
                    self.hideBars()
                }
            }
        }
    }

    @nonobjc private func hideBars() {
        guard nav.hiding.hid == nil, !nav.barHidden || !nav.toolbarHidden else { return }
        nav.hiding.hid = (!nav.barHidden, !nav.toolbarHidden)
        if !nav.barHidden { setNavigationBarHidden(true, animated: isViewAppeared) }
        if !nav.toolbarHidden { setToolbarHidden(true, animated: isViewAppeared) }
        attach(gestures.tap, true)
    }

    /// Shows what was hidden, if anything; says whether it was.
    @nonobjc @discardableResult func showBarsAgain() -> Bool {
        guard let hid = nav.hiding.hid else { return false }
        nav.hiding.hid = nil
        if hid.bar { setNavigationBarHidden(false, animated: isViewAppeared) }
        if hid.toolbar { setToolbarHidden(false, animated: isViewAppeared) }
        attach(gestures.tap, nav.hidesOnTap)
        return true
    }
}
