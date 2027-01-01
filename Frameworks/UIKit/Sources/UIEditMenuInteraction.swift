import Foundation
import CoreGraphics
import UIKitPrivate

// The edit menu. Presenting asks the delegate for a menu (with the standard
// editing commands the responder chain can perform as suggestions), for the
// target rectangle, and tells it the menu will show. The menu is a row of
// buttons in the view's window (EditMenuBar.swift). It ends with a choice, a
// touch elsewhere in the window, or its view leaving the window.

@objc @implementation
extension UIEditMenuConfiguration {
    @nonobjc final var menuIdentifier: (any NSCopying)?
    @nonobjc final var point = CGPoint.zero
    @nonobjc final var arrow: UIEditMenuArrowDirection = .automatic

    /// QUIRK: a nil identifier becomes a new UUID string; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc(initWithCompatIdentifier:sourcePoint:) init(_compatIdentifier identifier: (any NSCopying)?, sourcePoint: CGPoint) {
        menuIdentifier = identifier.map { $0.copy(with: nil) as! any NSCopying } ?? UUID().uuidString as NSString
        point = sourcePoint
        super.init()
    }

    /// A configuration at the origin.
    ///
    /// QUIRK: it has no identifier, though the property is not declared nullable; observed on Mac Catalyst 27.0, pinned
    /// by runMadeInteractionTests.
    @objc override init() {
        super.init()
    }

    @objc(identifier) var __identifier: (any NSCopying)! { menuIdentifier }
    @objc var sourcePoint: CGPoint { point }

    @objc var preferredArrowDirection: UIEditMenuArrowDirection {
        get { arrow }
        set { arrow = newValue }
    }

    /// The identifier, source point and arrow direction, as the system describes them.
    @objc public override var description: String {
        let arrowName = ["automatic", "up", "down", "left", "right"][max(0, min(arrow.rawValue, 4))]
        return "<UIEditMenuConfiguration: \(Unmanaged.passUnretained(self).toOpaque()): identifier=\(menuIdentifier.map { "\($0)" } ?? "(null)"), sourcePoint=\(__NSStringFromCGPoint(point)), arrowDirection=.\(arrowName)>"
    }
}

@objc @implementation
extension UIEditMenuInteraction {
    @nonobjc final let menuRecord = EditMenuRecord()

    @objc(initWithDelegate:) init(delegate: (any UIEditMenuInteractionDelegate)?) {
        heldDelegate = delegate
        super.init()
    }

    /// An interaction with no delegate. It shows the standard editing commands, as one made with a nil delegate does.
    @objc override init() {
        super.init()
    }

    @objc weak var delegate: (any UIEditMenuInteractionDelegate)? { heldDelegate }
    @nonobjc private final weak var heldDelegate: (any UIEditMenuInteractionDelegate)?

    @objc var view: UIView? { menuRecord.view }

    @objc(willMoveToView:) func willMove(to view: UIView?) {
        if view == nil { dismissMenu() }
    }

    @objc(didMoveToView:) func didMove(to view: UIView?) {
        menuRecord.view = view
    }

    /// QUIRK: nothing is shown, and the delegate is not asked, while the view is not in a window; observed on Mac
    /// Catalyst 27.0, pinned by TextInputTests.
    @objc(presentEditMenuWithConfiguration:) func presentEditMenu(with configuration: UIEditMenuConfiguration) {
        guard let view = menuRecord.view, view.window != nil else { return }
        dismissMenu()
        let shown = EditMenuRecord.Shown(configuration: configuration)
        menuRecord.shown = shown
        shown.menu = makeMenu(for: configuration)
        shown.target = targetRect(for: configuration)
        let animator = EditMenuAnimator()
        delegate?.editMenuInteraction?(self, willPresentMenuFor: configuration, animator: animator)
        if menuRecord.shown === shown { showBar() }
        animator.finish()
    }

    @objc func dismissMenu() {
        guard let shown = menuRecord.shown else { return }
        menuRecord.shown = nil
        menuRecord.bar?.removeFromSuperview()
        menuRecord.bar = nil
        let animator = EditMenuAnimator()
        delegate?.editMenuInteraction?(self, willDismissMenuFor: shown.configuration, animator: animator)
        animator.finish()
    }

    @objc func reloadVisibleMenu() {
        guard let shown = menuRecord.shown else { return }
        shown.menu = makeMenu(for: shown.configuration)
        showBar()
    }

    @objc(updateVisibleMenuPositionAnimated:) func updateVisibleMenuPosition(animated: Bool) {
        guard let shown = menuRecord.shown else { return }
        shown.target = targetRect(for: shown.configuration)
        showBar()
    }

    /// QUIRK: with no menu shown the location is the largest CGFloat in both directions; observed on Mac Catalyst
    /// 27.0, pinned by TextInputTests.
    @objc(locationInView:) func location(in view: UIView?) -> CGPoint {
        guard let shown = menuRecord.shown, let own = menuRecord.view else {
            return CGPoint(x: CGFloat.greatestFiniteMagnitude, y: CGFloat.greatestFiniteMagnitude)
        }
        return own.convert(shown.configuration.sourcePoint, to: view)
    }

    @objc var _compatVisibleMenu: UIMenu? { menuRecord.shown?.menu }
    @objc var _compatTargetRect: CGRect { menuRecord.shown?.target ?? .null }

    /// Puts the bar for the shown menu in the window, in the place of any bar before it.
    @nonobjc final func showBar() {
        menuRecord.bar?.removeFromSuperview()
        menuRecord.bar = nil
        guard let shown = menuRecord.shown, let menu = shown.menu, let view = menuRecord.view, let window = view.window else { return }
        let bar = EditMenuBar(menu: menu, sender: firstResponder(in: view)) { [weak self] in self?.dismissMenu() }
        guard !bar.isEmpty else { return }
        bar.touchedOutside = { [weak self] touch in
            self?.menuRecord.endingTouch = touch
            self?.dismissMenu()
        }
        window.addSubview(bar)
        bar.place(at: view.convert(shown.target, to: window), arrow: shown.configuration.preferredArrowDirection)
        menuRecord.bar = bar
    }

    /// The first responder when it is in the view, else the view.
    @nonobjc final func firstResponder(in view: UIView) -> UIResponder {
        if let first = FirstResponder.current(in: FirstResponder.scope(of: view)) as? UIView, first.isDescendant(of: view) { return first }
        return view
    }

    /// The delegate's menu, or the suggested actions in a menu of their own.
    @nonobjc final func makeMenu(for configuration: UIEditMenuConfiguration) -> UIMenu {
        let suggested = suggestedActions()
        if let menu = delegate?.editMenuInteraction?(self, menuFor: configuration, suggestedActions: suggested) { return menu }
        return UIMenu(_compatTitle: "", image: nil, identifier: nil, options: [], children: suggested)
    }

    /// The delegate's rectangle, or an empty one at the source point.
    @nonobjc final func targetRect(for configuration: UIEditMenuConfiguration) -> CGRect {
        let asked = delegate?.editMenuInteraction?(self, targetRectFor: configuration) ?? .null
        return asked.isNull ? CGRect(origin: configuration.sourcePoint, size: .zero) : asked
    }

    /// The standard editing commands the responder chain can perform, from the first responder when it is in the
    /// interaction's view, else from the view.
    @nonobjc final func suggestedActions() -> [UIMenuElement] {
        guard let view = menuRecord.view else { return [] }
        let start = firstResponder(in: view)
        return EditMenuCommands.commands(from: start) + UIMenuController.shared.customCommands(from: start)
    }
}

/// The standard editing commands of a responder chain.
enum EditMenuCommands {
    static func commands(from responder: UIResponder) -> [UIMenuElement] {
        TextEditAction.allCases.compactMap { action in
            let selector = NSSelectorFromString(action.selectorName)
            guard responder.target(forAction: selector, withSender: nil) != nil else { return nil }
            return UICommand(_compatTitle: action.title, image: nil, action: selector, propertyList: nil, alternates: [])
        }
    }
}

/// An interaction's state, in an object of its own.
final class EditMenuRecord {
    final class Shown {
        let configuration: UIEditMenuConfiguration
        var menu: UIMenu?
        var target = CGRect.null

        init(configuration: UIEditMenuConfiguration) {
            self.configuration = configuration
        }
    }

    weak var view: UIView?
    var shown: Shown?
    /// The buttons in the window.
    var bar: EditMenuBar?
    /// The touch elsewhere in the window that ended the last menu, while it goes on.
    weak var endingTouch: UITouch?
}

/// The animator an edit menu's delegate is handed. There is no transition here: animations run as they are added,
/// and completions once the delegate returns.
final class EditMenuAnimator: NSObject, UIEditMenuInteractionAnimating {
    private var completions: [() -> Void] = []
    private var finished = false

    func addAnimations(_ animations: @escaping () -> Void) {
        animations()
    }

    func addCompletion(_ completion: @escaping () -> Void) {
        if finished { completion() } else { completions.append(completion) }
    }

    func finish() {
        finished = true
        let pending = completions
        completions = []
        pending.forEach { $0() }
    }
}
