import Foundation

// Who hears of a tint change. A view's tint comes in two parts: its color, and its adjustment
// mode (dimmed or not). Each part is set on the view or taken from the nearest view above that
// sets it. When either part changes for a view, the view gets `tintColorDidChange`, before the
// views below it, in the order of the subviews. The rules below were recorded by watching the
// system's UIKit on Mac Catalyst 27.0; Tests/TintPropagationTests.swift pins them.

/// The parts of a tint a change is about.
struct TintParts: OptionSet {
    let rawValue: UInt8
    static let color = TintParts(rawValue: 1)
    static let mode = TintParts(rawValue: 2)
}

extension UIView {
    /// Whether the view takes this part of its tint from above, having set none of its own.
    @nonobjc func takesFromAbove(_ parts: TintParts) -> Bool {
        let own = appearanceRecord
        return (parts.contains(.color) && own.tint == nil) || (parts.contains(.mode) && own.tintMode == .automatic)
    }

    /// Tells the view that a part of its tint changed, then each view below that takes that part from it.
    @nonobjc func tintChanged(_ parts: TintParts) {
        TraitEnvironments.asCurrent(for: self) { tintColorDidChange() }
        for subview in subviews where subview.takesFromAbove(parts) {
            subview.tintChanged(parts)
        }
    }

    /// The nearest views above this one that set a color and that set a mode: where it would take them from.
    @nonobjc var tintSources: (color: UIView?, mode: UIView?) {
        var color: UIView?, mode: UIView?
        var current = superview
        while let view = current, color == nil || mode == nil {
            let own = view.appearanceRecord
            if color == nil, own.tint != nil { color = view }
            if mode == nil, own.tintMode != .automatic { mode = view }
            current = view.superview
        }
        return (color, mode)
    }

    /// Tells the view and the views below it of a move to a new superview, given where the parts of its
    /// tint came from before the move. A part changes when the view above that sets it is another one,
    /// whatever its value: two superviews with equal colors still make a change.
    @nonobjc func tintMoved(from before: (color: UIView?, mode: UIView?)) {
        let after = tintSources
        var parts: TintParts = []
        if before.color !== after.color { parts.insert(.color) }
        if before.mode !== after.mode { parts.insert(.mode) }
        // QUIRK: a moved view that sets both its color and its mode tells nobody, not even the views below it
        // that set neither; observed with tintColorDidChange overrides on Mac Catalyst 27.0, pinned by
        // testTintWhenAdded.
        guard !parts.isEmpty, takesFromAbove([.color, .mode]) else { return }
        tellAllBelow(parts)
    }

    /// QUIRK: after a move, each view at or below the moved one that takes a changed part from above is told,
    /// even when a view between them sets that part and so keeps it from changing; observed with
    /// tintColorDidChange overrides on Mac Catalyst 27.0, pinned by testTintWhenAdded.
    @nonobjc private func tellAllBelow(_ parts: TintParts) {
        if takesFromAbove(parts) { TraitEnvironments.asCurrent(for: self) { tintColorDidChange() } }
        for subview in subviews { subview.tellAllBelow(parts) }
    }
}
