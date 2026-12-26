import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

// How a touch becomes a drag: it is held until the items under it lift, moves them, and drops them where it goes up.

/// Follows the touches on a drag interaction's view. The first touch lifts and drags; a tap with another one adds the
/// items under it to a drag that is under way.
final class DragLiftRecognizer: UIGestureRecognizer {
    private weak var interaction: UIDragInteraction?
    /// The touch that lifts and drags, and how far it has come.
    private weak var leader: UITouch?
    private var lift: DragLift?
    /// The other touches down, by where and when each landed.
    private var landings: [ObjectIdentifier: (point: CGPoint, time: TimeInterval)] = [:]
    /// Whether the view's list of recognizers has this one.
    var showsInList = true

    init(interaction: UIDragInteraction) {
        self.interaction = interaction
        super.init(target: nil, action: nil)
        name = "UIKitDragLift"
        delaysTouchesEnded = false
    }

    private var isActive: Bool { state == .began || state == .changed }

    /// Other gestures go on during a lift when the interaction says so, and no longer once the items are dragged.
    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let interaction, interaction.allowsSimultaneousRecognitionDuringLift else { return true }
        return lift?.isDragging ?? false
    }

    /// Nothing another finger does calls off items that are lifted: its tap may be there to add more.
    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { !isActive }

    /// Whether the touch may still lift and drag. When something ended the gesture meanwhile, so does what it lifted.
    private var goesOn: Bool {
        if isActive || state == .possible { return true }
        drop()
        return false
    }

    /// Calls off what the touch lifted, if anything.
    private func drop() {
        if lift?.isDragging ?? false { interaction?._compatCancelDrag() } else if lift?.isLifted ?? false { interaction?.endLift() }
        lift = nil
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches { landings[ObjectIdentifier(touch)] = (touch.windowLocation, touch.timestamp) }
        guard leader == nil, let interaction, let touch = touches.first else { return }
        leader = touch
        // Where the items under the touch can only join a drag, a tap is all there is to wait for.
        guard interaction.interactionRecord.session == nil, !event.buttonMask.contains(.secondary) else { return }
        let pointer = touch.type == .indirectPointer
        lift = DragLift(at: touch.windowLocation, time: touch.timestamp, extended: interaction.interactionRecord.liftBehavior != 0,
                        dragsAtOnce: pointer && interaction.interactionRecord.pointerBeforeDelay)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let leader, touches.contains(leader), goesOn else { return }
        let point = leader.windowLocation
        interaction?.interactionRecord.session?.time = leader.timestamp
        act(on: lift?.move(to: point, time: leader.timestamp), at: point)
        guard isActive, lift?.isDragging ?? false else { return }
        interaction?.moveDrag(to: point)
        state = .changed
    }

    override func _compatTimeAdvanced(to time: TimeInterval) {
        guard let leader, goesOn else { return }
        act(on: lift?.advance(to: time), at: leader.windowLocation)
    }

    /// Does what the touch has come to.
    private func act(on step: DragLift.Step?, at point: CGPoint) {
        switch step {
        case .lift: begin(at: point)
        case .liftAndDrag: if begin(at: point) { interaction?.beginDrag() }
        case .drag:
            interaction?.beginDrag()
            // What was let go on during the lift ends here.
            if interaction?.allowsSimultaneousRecognitionDuringLift ?? false { GestureEngine.prevent(by: self) }
        case .fail:
            lift = nil
            state = .failed
        case .waiting, nil, .some(.none): break
        }
    }

    /// Lifts the items at a point, or gives up when there are none.
    @discardableResult private func begin(at point: CGPoint) -> Bool {
        guard let interaction, let leader, interaction.liftItems(atWindowPoint: point) else {
            lift = nil
            state = .failed
            return false
        }
        interaction.interactionRecord.session?.time = leader.timestamp
        state = .began
        guard isActive else {
            interaction.endLift()
            lift = nil
            return false
        }
        return true
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches where touch !== leader || lift == nil || !isActive { tapped(touch) }
        guard let leader, touches.contains(leader) else { return }
        guard isActive else {
            drop()
            if state == .possible { state = .failed }
            return
        }
        interaction?.interactionRecord.session?.time = leader.timestamp
        if lift?.isDragging ?? false {
            interaction?.moveDrag(to: leader.windowLocation)
            _ = interaction?._compatDropDrag()
        } else {
            interaction?.endLift()
        }
        lift = nil
        state = .ended
    }

    /// Adds what is under a short touch that did not move to a drag that is under way.
    private func tapped(_ touch: UITouch) {
        guard let landing = landings.removeValue(forKey: ObjectIdentifier(touch)), touch.timestamp - landing.time < DragLift.delay,
              hypot(touch.windowLocation.x - landing.point.x, touch.windowLocation.y - landing.point.y) <= DragLift.allowedMovement,
              let interaction, interaction.addItems(atWindowPoint: touch.windowLocation) else { return }
        // The tap was for the drag, and selects nothing.
        if state == .possible { state = .ended }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches { landings[ObjectIdentifier(touch)] = nil }
        guard let leader, touches.contains(leader) else { return }
        drop()
        state = isActive ? .cancelled : .failed
    }

    override func reset() {
        // Another gesture, or turning this one off, may have ended it with the items in the air.
        drop()
        leader = nil
        landings.removeAll()
    }
}

/// Collects a delegate's animations for a lift, a cancel or a drop, and what comes after them.
class DragAnimator: NSObject, UIDragAnimating {
    private var animations: [() -> Void] = []
    private var completions: [(UIViewAnimatingPosition) -> Void] = []

    func addAnimations(_ animations: @escaping () -> Void) { self.animations.append(animations) }
    func addCompletion(_ completion: @escaping (UIViewAnimatingPosition) -> Void) { completions.append(completion) }

    /// Makes the changes, inside whatever animation is under way. Each runs once.
    func animate() {
        let pending = animations
        animations = []
        for change in pending { change() }
    }

    /// Says where the animations ended. Each completion runs once.
    func finish(at position: UIViewAnimatingPosition) {
        let pending = completions
        completions = []
        for completion in pending { completion(position) }
    }
}

/// The previews of the items of one drag, drawn over the window's content.
final class DragPreviews {
    /// One item's preview: the picture on show and where it is from the drag's place.
    private struct Shown {
        let item: UIDragItem
        var preview: UITargetedDragPreview
        var picture: UIView
        var offset: CGPoint
    }

    /// Not kept: a program may keep the drag's session after its end.
    private weak var window: UIWindow?
    private var shown: [Shown] = []
    /// Those on their way to where they drop.
    private var settling: [Shown] = []

    init(window: UIWindow) { self.window = window }

    var isEmpty: Bool { shown.isEmpty }
    /// The pictures on show, in the items' order.
    var pictures: [UIView] { shown.map(\.picture) }
    func size(of item: UIDragItem) -> CGSize? { shown.first { $0.item === item }?.preview.size }

    /// Shows an item's preview at its own place, for the drag at a point to take along.
    func add(_ preview: UITargetedDragPreview, for item: UIDragItem, dragAt point: CGPoint) {
        guard let window, preview.target.container.window === window else { return }
        let picture = Self.picture(of: preview.view, preview.parameters)
        let center = Self.center(of: preview, in: window)
        picture.center = center
        picture.transform = preview.target.transform
        window.addSubview(picture)
        shown.append(Shown(item: item, preview: preview, picture: picture, offset: CGPoint(x: center.x - point.x, y: center.y - point.y)))
    }

    /// Follows the drag to a point.
    func move(to point: CGPoint) {
        for entry in shown { entry.picture.center = CGPoint(x: point.x + entry.offset.x, y: point.y + entry.offset.y) }
    }

    /// Puts the items' own previews, where they make one, in place of what lifted, and makes large ones smaller.
    func leaveSource(at point: CGPoint, fullSize: Bool) {
        for index in shown.indices {
            if let made = shown[index].item.previewProvider?() {
                let picture = Self.picture(of: made.view, made.parameters)
                shown[index].picture.removeFromSuperview()
                window?.addSubview(picture)
                shown[index].picture = picture
                shown[index].offset = .zero
            }
            let scale = DragPreviewScale.scale(for: shown[index].picture.bounds.size, fullSize: fullSize)
            shown[index].picture.transform = CGAffineTransform(scaleX: scale, y: scale)
            shown[index].offset = CGPoint(x: shown[index].offset.x * scale, y: shown[index].offset.y * scale)
        }
        move(to: point)
    }

    /// The preview an item would go to a view with, from where it is now.
    func current(for item: UIDragItem, in container: UIView) -> UITargetedDragPreview? {
        guard let entry = shown.first(where: { $0.item === item }), let window, container.window === window else { return nil }
        let center = window.convert(entry.picture.center, to: container)
        return UITargetedDragPreview(view: entry.preview.view, parameters: entry.preview.parameters,
                                     target: UIDragPreviewTarget(container: container, center: center))
    }

    /// The preview an item lifted with.
    func original(for item: UIDragItem) -> UITargetedDragPreview? { shown.first { $0.item === item }?.preview }

    /// Takes the previews to where each goes, fading those that go nowhere, and then away. An animator of an item has
    /// its changes made alongside.
    func settle(to targets: [ObjectIdentifier: UITargetedDragPreview], animators: [DragAnimator], position: UIViewAnimatingPosition,
                completion: @escaping () -> Void) {
        let entries = shown
        settling = shown
        shown = []
        UIView.animate(withDuration: 0.25, animations: {
            for entry in entries {
                if let window = self.window, let target = targets[ObjectIdentifier(entry.item)], target.target.container.window === window {
                    entry.picture.center = Self.center(of: target, in: window)
                    entry.picture.transform = target.target.transform
                } else {
                    entry.picture.alpha = 0
                }
            }
            for animator in animators { animator.animate() }
        }, completion: { _ in
            for entry in entries { entry.picture.removeFromSuperview() }
            self.settling = []
            for animator in animators { animator.finish(at: position) }
            completion()
        })
    }

    /// Sends an item that is on its way elsewhere.
    func retarget(_ item: UIDragItem, to preview: UITargetedDragPreview?) {
        guard let entry = settling.first(where: { $0.item === item }), let window, let preview, preview.target.container.window === window else { return }
        UIView.animate(withDuration: 0.25) {
            entry.picture.center = Self.center(of: preview, in: window)
            entry.picture.transform = preview.target.transform
        }
    }

    func remove() {
        for entry in shown { entry.picture.removeFromSuperview() }
        shown = []
    }

    /// Where a preview's middle is, in the window.
    private static func center(of preview: UITargetedDragPreview, in window: UIWindow) -> CGPoint {
        preview.target.container.convert(preview.target.center, to: window)
    }

    /// A picture of a view as a preview's parameters have it, or the view itself when it is on no screen.
    private static func picture(of view: UIView, _ parameters: UIPreviewParameters) -> UIView {
        let content: UIView
        if view.window != nil, let made = view.resizableSnapshotView(from: view.bounds, afterScreenUpdates: false, withCapInsets: .zero) {
            content = made
        } else {
            content = view
        }
        let picture = UIView(frame: CGRect(origin: .zero, size: content.bounds.size))
        picture.isUserInteractionEnabled = false
        picture.backgroundColor = parameters.backgroundColor
        content.frame = picture.bounds
        picture.addSubview(content)
        if let path = parameters.visiblePath {
            let mask = CAShapeLayer()
            mask.path = path.cgPath
            // The path is in the view's coordinates.
            mask.frame = picture.bounds.offsetBy(dx: -view.bounds.minX, dy: -view.bounds.minY)
            picture.layer.mask = mask
        }
        return picture
    }
}

extension UIGestureRecognizer {
    /// Whether the recognizer is in the list its view gives.
    @nonobjc final var isListed: Bool { (self as? DragLiftRecognizer)?.showsInList ?? true }
}
