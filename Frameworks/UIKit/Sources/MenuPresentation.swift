import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

// A menu on screen: a view over the whole window that takes the touches beside the menu, with the menu's card in it
// and, for a context menu, what the menu is for lifted over the dimmed window.

/// The animator the delegates of menus are handed. What is added runs in the menu's own animation, and completions when
/// that is over; what is added later than that runs at once.
final class ContextMenuAnimator: NSObject, UIContextMenuInteractionCommitAnimating {
    let previewViewController: UIViewController?
    var preferredCommitStyle = UIContextMenuInteractionCommitStyle.dismiss
    private var animations: [() -> Void] = []
    private var completions: [() -> Void] = []
    private var isRunning = false, isFinished = false

    init(previewViewController: UIViewController?) {
        self.previewViewController = previewViewController
        super.init()
    }

    func addAnimations(_ animations: @escaping () -> Void) {
        if isRunning { animations() } else { self.animations.append(animations) }
    }

    func addCompletion(_ completion: @escaping () -> Void) {
        if isFinished { completion() } else { completions.append(completion) }
    }

    /// Runs the animations beside `change`; `finish` is called when they end, before the completions. Nothing is
    /// animated, and all of it is over when this returns, unless `animated`.
    func run(animated: Bool, change: @escaping () -> Void = {}, finish: @escaping () -> Void = {}) {
        func body() {
            change()
            animate()
        }
        func end() {
            finish()
            complete()
        }
        guard animated, UIView.areAnimationsEnabled else {
            body()
            return end()
        }
        UIView.animate(withDuration: 0.25, animations: body) { _ in end() }
    }

    /// Runs the animations added so far.
    func animate() {
        isRunning = true
        let pending = animations
        animations = []
        pending.forEach { $0() }
    }

    /// Runs the completions added so far.
    func complete() {
        isFinished = true
        let waiting = completions
        completions = []
        waiting.forEach { $0() }
    }
}

/// What a context menu is for, lifted over the window: the program's preview of the view, or the view of a controller.
final class MenuPreviewView: UIView {
    /// The controller whose view is shown.
    let controller: UIViewController?
    /// Where the preview is before the menu makes room for itself, in the window.
    let resting: CGRect
    /// The size the paths are for: that of the view in its own coordinates.
    private var pathSize = CGSize.zero
    private var visiblePath: CGPath?, shadowPath: CGPath?
    private let clip = CAShapeLayer()

    /// A preview of a view, where its target puts it.
    init?(_ preview: UITargetedPreview, in window: UIWindow) {
        guard let picture = preview.view.snapshotView(afterScreenUpdates: false) else { return nil }
        controller = nil
        let size = preview.size, target = preview.target
        let place = target.container.convert(target.center, to: window)
        let turned = CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height).applying(target.transform)
        resting = turned.offsetBy(dx: place.x, dy: place.y)
        super.init(frame: resting)
        let parameters = preview.parameters
        picture.frame = bounds
        picture.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        let ground = UIView(frame: bounds)
        ground.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        ground.backgroundColor = parameters.backgroundColor
        ground.addSubview(picture)
        addSubview(ground)
        // The paths are in the view's coordinates.
        var shift = CGAffineTransform(translationX: -preview.view.bounds.minX, y: -preview.view.bounds.minY)
        pathSize = size
        visiblePath = parameters.visiblePath?.cgPath.copy(using: &shift)
        shadowPath = parameters.shadowPath?.cgPath.copy(using: &shift) ?? visiblePath
        if visiblePath != nil { ground.layer.mask = clip }
        castShadow()
        fitPaths()
    }

    /// The view of a controller, at the size it prefers, over the middle of what the menu is for.
    init(_ controller: UIViewController, over source: CGRect, in window: UIWindow) {
        self.controller = controller
        var size = controller.preferredContentSize
        if size.width <= 0 { size.width = window.bounds.width - 32 }
        if size.height <= 0 { size.height = window.bounds.height / 2 }
        resting = CGRect(x: source.midX - size.width / 2, y: source.midY - size.height / 2, width: size.width, height: size.height)
        super.init(frame: resting)
        if let shown = controller.view {
            shown.frame = bounds
            shown.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            shown.isUserInteractionEnabled = false
            addSubview(shown)
        }
        layer.cornerRadius = 14
        clipsToBounds = true
    }

    required init?(coder: NSCoder) { nil }

    /// Scales the paths with the picture, which is smaller than the view when the menu needs the room.
    private func fitPaths() {
        guard pathSize.width > 0, pathSize.height > 0 else { return }
        var scale = CGAffineTransform(scaleX: bounds.width / pathSize.width, y: bounds.height / pathSize.height)
        clip.frame = CGRect(origin: .zero, size: bounds.size)
        clip.path = visiblePath?.copy(using: &scale)
        layer.shadowPath = shadowPath?.copy(using: &scale)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        fitPaths()
    }

    private func castShadow() {
        layer.shadowColor = CGColor(gray: 0, alpha: 1)
        layer.shadowOpacity = 0.2
        layer.shadowRadius = 10
        layer.shadowOffset = CGSize(width: 0, height: 4)
    }

    /// Gives the controller its view back, ready to be shown elsewhere.
    func letGo() {
        guard let shown = controller?.viewIfLoaded, shown.superview === self else { return }
        controller?._compatDisappear(animated: false)
        shown.removeFromSuperview()
        shown.isUserInteractionEnabled = true
    }
}

/// A menu over a window.
final class MenuPresentation: UIView, MadeBySuperview {
    /// What a menu is shown with.
    struct Setting {
        /// What the menu is for, in the window.
        var source: CGRect
        /// Whether the first element is nearest to what the menu is for, when the menu is above it.
        var startsAtSource = false
        /// What is lifted over the dimmed window; the first is what the menu goes beside.
        var previews: [MenuPreviewView] = []
        /// The number shown at the preview's corner.
        var badge: Int?
        /// Whether typing goes to an element by its title.
        var allowsTypeSelect = true
    }

    /// Where commands start looking for something that takes them, and what actions hear they come from.
    private let responder: UIResponder, sender: Any?
    private let setting: Setting
    private let shade = UIView()
    let list: MenuListView
    var allowsTypeSelect: Bool { setting.allowsTypeSelect }
    private var badge: UILabel?
    /// Asked to put the menu away, before a chosen element runs or for a touch beside the menu.
    var dismiss: (() -> Void)?
    /// Told of a tap on the preview.
    var openPreview: (() -> Void)?

    init(menu: UIMenu, setting: Setting, responder: UIResponder, sender: Any?) {
        self.setting = setting
        self.responder = responder
        self.sender = sender
        list = MenuListView(menu: menu, responder: responder)
        super.init(frame: .zero)
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
        shade.isUserInteractionEnabled = false
        shade.backgroundColor = setting.previews.isEmpty ? nil : UIColor(white: 0, alpha: 0.25)
        addSubview(shade)
        setting.previews.reversed().forEach { addSubview($0) }
        if let number = setting.badge, let preview = setting.previews.first {
            let label = UILabel()
            label.text = String(number)
            label.textColor = .white
            label.textAlignment = .center
            label.font = UIFont.systemFont(ofSize: 13)
            label.backgroundColor = .systemRed
            label.layer.cornerRadius = 11
            label.clipsToBounds = true
            preview.superview?.addSubview(label)
            badge = label
        }
        addSubview(list)
        accessibilityViewIsModal = true
        list.choose = { [weak self] in self?.choose($0) }
        list.rowsChanged = { [weak self] in
            self?.setNeedsLayout()
            self?.layoutIfNeeded()
        }
    }

    required init?(coder: NSCoder) { nil }

    /// Puts the menu over a window; the animator's changes go along.
    func show(in window: UIWindow, animator: ContextMenuAnimator?) {
        frame = window.bounds
        window.addSubview(self)
        layoutIfNeeded()
        for preview in setting.previews { preview.controller?._compatAppear(animated: false) }
        let animator = animator ?? ContextMenuAnimator(previewViewController: nil)
        alpha = 0
        animator.run(animated: true) { self.alpha = 1 }
    }

    /// Takes the menu away. The previews go to `ends`, those of the view they show, or fill the window when a
    /// controller is to take its place there.
    func hide(animator: ContextMenuAnimator, fillsWindow: Bool = false, ends: [CGRect] = []) {
        isUserInteractionEnabled = false
        list.highlight(nil)
        let previews = setting.previews
        animator.run(animated: window != nil, change: {
            if fillsWindow {
                self.list.alpha = 0
                self.shade.alpha = 0
                previews.first?.frame = self.bounds
            } else {
                self.alpha = 0
                for (preview, end) in zip(previews, ends) { preview.frame = end }
            }
        }, finish: {
            previews.forEach { $0.letGo() }
            self.removeFromSuperview()
        })
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard let window = superview else { return }
        shade.frame = bounds
        let safe = window.safeAreaInsets
        let room = CGRect(x: bounds.minX + safe.left + 8, y: bounds.minY + safe.top + 8,
                          width: max(0, bounds.width - safe.left - safe.right - 16), height: max(0, bounds.height - safe.top - safe.bottom - 16))
        let size = list.isEmpty ? .zero : list.fullSize
        let placed: MenuPlacement
        if let first = setting.previews.first {
            let both = MenuPlacement.withPreview(first.resting, menu: size, in: room)
            first.frame = both.preview
            placed = both.menu
            for other in setting.previews.dropFirst() { other.frame = other.resting }
            badge?.frame = CGRect(x: both.preview.maxX - 11, y: both.preview.minY - 11, width: 22, height: 22)
        } else {
            placed = MenuPlacement.beside(setting.source, size: size, in: room)
        }
        list.isHidden = list.isEmpty
        list.isReversed = setting.startsAtSource && placed.isAbove
        list.frame = placed.frame
    }

    /// A finger that opened the menu moved on over it, at a point of the window.
    func follow(_ point: CGPoint) { list.highlight(at: convert(convert(point, from: nil), to: list)) }

    /// The finger that opened the menu lifted.
    func release(at point: CGPoint) { list.release(at: convert(convert(point, from: nil), to: list)) }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let point = touch.location(in: self)
        if let preview = setting.previews.first, preview.frame.contains(point) { return }
        dismiss?()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let preview = setting.previews.first, preview.frame.contains(touch.location(in: self)) else { return }
        openPreview?()
    }

    /// Runs an element, after putting the menu away unless the element keeps it.
    private func choose(_ element: UIMenuElement) {
        let keeps = MenuItem.element(element).attributes.contains(.keepsMenuPresented)
        if !keeps { dismiss?() }
        if let action = element as? UIAction {
            action.perform(sender: sender)
        } else if let command = element as? UICommand {
            MenuSelectionGroups.chosen(command)
            (responder.target(forAction: command.action, withSender: command) as? NSObject)?.perform(command.action, with: command)
        }
        // What the element did may show in the menu.
        if keeps { list.reload() }
    }
}

/// Watches for what opens a menu: a finger held still, the secondary button of a pointer, or a touch that lands where
/// the menu is what a tap is for. The finger may go on to an element of the menu.
class MenuOpeningRecognizer: UIGestureRecognizer {
    private var since: TimeInterval?
    private(set) var start = CGPoint.zero
    private var follows = false
    static let holdTime: TimeInterval = 0.5, slop: CGFloat = 10

    /// Whether a touch may open a menu where it landed.
    func takes(_ touch: UITouch) -> Bool { true }
    /// Whether the menu opens as the touch lands.
    var opensAtOnce: Bool { false }
    /// Shows the menu; whether there is one.
    func openMenu() -> Bool { false }
    /// The menu on screen.
    var presentation: MenuPresentation? { nil }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        // The menu of a view inside this one may have opened for the same touch.
        guard state == .possible else { return }
        guard let touch = touches.first, numberOfTouches == 1, takes(touch) else {
            state = .failed
            return
        }
        start = touch.location(in: nil)
        since = touch.timestamp
        if opensAtOnce || (touch.type == .indirectPointer && event.buttonMask.contains(.secondary)) { open() }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let touch = touches.first else { return }
        let point = touch.location(in: nil)
        let isAway = hypot(point.x - start.x, point.y - start.y) > Self.slop
        if state == .began || state == .changed {
            follows = follows || isAway
            if follows { presentation?.follow(point) }
            state = .changed
        } else if isAway {
            state = .failed
        } else {
            _compatTimeAdvanced(to: touch.timestamp)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        if let touch = touches.first, state == .possible { _compatTimeAdvanced(to: touch.timestamp) }
        guard state == .began || state == .changed else {
            if state == .possible { state = .failed }
            return
        }
        if follows, let touch = touches.first { presentation?.release(at: touch.location(in: nil)) }
        state = .ended
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        state = state == .possible ? .failed : .cancelled
    }

    override func _compatTimeAdvanced(to time: TimeInterval) {
        guard state == .possible, let since, time - since >= Self.holdTime else { return }
        open()
    }

    private func open() {
        since = nil
        state = openMenu() ? .began : .failed
    }

    override func reset() {
        super.reset()
        since = nil
        follows = false
    }
}

/// Opens an interaction's menu; one that is its control's primary action, as a touch lands.
final class ContextMenuRecognizer: MenuOpeningRecognizer {
    private weak var interaction: UIContextMenuInteraction?

    init(_ interaction: UIContextMenuInteraction) {
        self.interaction = interaction
        super.init(target: nil, action: nil)
        name = "UIKitContextMenu"
    }

    /// The control that shows the interaction's menu as its own, and whether it does now.
    private var control: (shows: Bool, isPrimary: Bool)? {
        guard let control = view as? UIControl, control.contextMenuInteraction === interaction else { return nil }
        return (control.isContextMenuInteractionEnabled && control.isEnabled, control.showsMenuAsPrimaryAction)
    }

    override func takes(_ touch: UITouch) -> Bool { control?.shows ?? true }
    override var opensAtOnce: Bool { control?.isPrimary ?? false }
    override var presentation: MenuPresentation? { interaction?.interactionRecord.presentation }
    override func openMenu() -> Bool {
        guard let interaction, let view else { return false }
        return interaction._compatPresentMenu(atLocation: view.convert(start, from: nil))
    }
}
