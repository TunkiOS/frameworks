import Foundation

@objc @implementation
extension UIBandSelectionInteraction {
    @nonobjc final weak var interactionView: UIView?
    @nonobjc final var interactionEnabled = true
    @nonobjc final var bandState = UIBandSelectionInteractionState.possible
    @nonobjc final var origin = CGPoint.zero
    @nonobjc final var band = CGRect.null
    @nonobjc final var modifiers = UIKeyModifierFlags()
    @nonobjc final var handler: ((UIBandSelectionInteraction) -> Void)?

    /// An interaction that calls the handler as the band changes.
    @objc(initWithSelectionHandler:) init(selectionHandler: @escaping (UIBandSelectionInteraction) -> Void) {
        handler = selectionHandler
        super.init()
    }

    /// An interaction that calls nothing.
    ///
    /// QUIRK: it is off until it is turned on; observed on Mac Catalyst 27.0, pinned by runMadeInteractionTests.
    @objc override init() {
        interactionEnabled = false
        super.init()
    }

    /// Whether bands can be drawn; turning it off ends a band.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { interactionEnabled }
        set {
            interactionEnabled = newValue
            if !newValue { _compatEnd() }
        }
    }

    /// Where the band is.
    @objc var state: UIBandSelectionInteractionState { bandState }
    /// The band.
    @objc(selectionRect) var __selectionRect: CGRect { band }
    /// The modifiers held when the band began.
    @objc var initialModifierFlags: UIKeyModifierFlags { modifiers }
    /// Whether a band may begin at a point.
    @objc var shouldBeginHandler: ((UIBandSelectionInteraction, CGPoint) -> Bool)?

    /// The view the interaction is in.
    @objc var view: UIView? { interactionView }

    /// A view losing the interaction ends its band.
    @objc(willMoveToView:) func willMove(to view: UIView?) {
        _compatEnd()
    }

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionView = view
    }

    /// Begins a band at the point.
    @objc(_compatBeginAtPoint:modifierFlags:) func _compatBegin(at point: CGPoint, modifierFlags: UIKeyModifierFlags) -> Bool {
        guard interactionEnabled, interactionView != nil, bandState == .possible || bandState == .ended else { return false }
        if let shouldBeginHandler, !shouldBeginHandler(self, point) { return false }
        origin = point
        modifiers = modifierFlags
        band = CGRect(origin: point, size: .zero)
        bandState = .began
        handler?(self)
        return true
    }

    /// Drags the far corner to the point.
    @objc(_compatMoveToPoint:) func _compatMove(to point: CGPoint) {
        guard bandState == .began || bandState == .selecting else { return }
        band = CGRect(x: min(origin.x, point.x), y: min(origin.y, point.y),
                      width: abs(point.x - origin.x), height: abs(point.y - origin.y))
        bandState = .selecting
        handler?(self)
    }

    /// Lets the band go: the handler sees the last band, then it is cleared.
    @objc func _compatEnd() {
        guard bandState == .began || bandState == .selecting else { return }
        bandState = .ended
        handler?(self)
        band = .null
    }
}
