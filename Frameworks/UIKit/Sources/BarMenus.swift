import Foundation
import CoreGraphics

// The menus of bar button items, opened by touches on the bar that draws the items: as a finger lands on an item that
// does nothing else, by holding one that has an action too, or by the secondary button of a pointer.

/// A bar that draws bar button items itself.
@MainActor protocol MenuShowingBar: UIView {
    /// The item drawn at a point of the bar, and where.
    func drawnItem(at point: CGPoint) -> (item: UIBarButtonItem, frame: CGRect)?
}

/// Opens the menus of a bar's items.
final class BarMenuRecognizer: MenuOpeningRecognizer {
    private var touched: (item: UIBarButtonItem, frame: CGRect)?
    private weak var shown: MenuPresentation?

    /// Has a bar open the menus of its items, from its first layout on.
    static func watch(_ bar: any MenuShowingBar) {
        guard !bar.record.gestures.contains(where: { $0 is BarMenuRecognizer }) else { return }
        let recognizer = BarMenuRecognizer(target: nil, action: nil)
        recognizer.name = "UIKitBarMenu"
        bar.addGestureRecognizer(recognizer)
    }

    override func takes(_ touch: UITouch) -> Bool {
        guard let bar = view as? any MenuShowingBar, let found = bar.drawnItem(at: touch.location(in: bar)),
              found.item.isEnabled, found.item.shownMenu != nil else { return false }
        touched = found
        return true
    }

    override var opensAtOnce: Bool { touched.map { $0.item.primaryAction == nil && $0.item.action == nil } ?? false }
    override var presentation: MenuPresentation? { shown }

    override func openMenu() -> Bool {
        guard let view, let touched, let made = touched.item.presentMenu(from: view, rect: touched.frame) else { return false }
        shown = made
        return true
    }

    override func reset() {
        super.reset()
        touched = nil
    }
}
