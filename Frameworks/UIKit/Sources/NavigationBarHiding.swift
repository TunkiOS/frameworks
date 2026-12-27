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
    /// The bars that were hidden and not shown since, to be shown again.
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
        guard !nav.barHidden || !nav.toolbarHidden else { return }
        // One that is hidden already is still to be shown again when the other was shown by the program.
        let before = nav.hiding.hid ?? (false, false)
        nav.hiding.hid = (before.bar || !nav.barHidden, before.toolbar || !nav.toolbarHidden)
        if !nav.barHidden { setNavigationBarHidden(true, animated: isViewAppeared) }
        if !nav.toolbarHidden { setToolbarHidden(true, animated: isViewAppeared) }
        attach(gestures.tap, true)
    }

    /// Forgets that a bar was hidden, as something else shows it; with nothing left to show, a tap does what it did before.
    @nonobjc func forgetHiding(bar: Bool = false, toolbar: Bool = false) {
        guard var hid = nav.hiding.hid else { return }
        if bar { hid.bar = false }
        if toolbar { hid.toolbar = false }
        nav.hiding.hid = hid.bar || hid.toolbar ? hid : nil
        if nav.hiding.hid == nil { attach(gestures.tap, nav.hidesOnTap) }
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
