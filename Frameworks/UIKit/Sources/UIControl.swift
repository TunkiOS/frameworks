import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIControl {
    @nonobjc final let controlRecord = ControlRecord()

    /// Reads the Control's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeControl(from: coder)
    }

    /// Writes the Control's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeControl(to: coder)
    }

    /// Makes a control with an empty frame.
    @objc override init() {
        super.init()
    }

    /// Makes a control at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
    }

    /// Makes a control that runs an action for its primary action event.
    @objc(initWithFrame:primaryAction:) convenience init(frame: CGRect, primaryAction: UIAction?) {
        self.init(frame: frame)
        if let primaryAction { addAction(primaryAction, for: .primaryActionTriggered) }
    }

    // MARK: State

    /// Whether the control takes touches.
    @objc(isEnabled) final func enabledGetter() -> Bool { controlRecord.flags.isEnabled }
    @objc(enabled) var isEnabled: Bool {
        get { controlRecord.flags.isEnabled }
        set {
            guard newValue != controlRecord.flags.isEnabled else { return }
            controlRecord.flags.isEnabled = newValue
            setNeedsDisplay()
            controlRecord.stateDidChange?()
            if !newValue { FocusMovement.becameUnavailable(self) }
        }
    }

    /// Whether the control is selected.
    @objc(isSelected) final func selectedGetter() -> Bool { controlRecord.flags.isSelected }
    @objc(selected) var isSelected: Bool {
        get { controlRecord.flags.isSelected }
        set {
            guard newValue != controlRecord.flags.isSelected else { return }
            controlRecord.flags.isSelected = newValue
            setNeedsDisplay()
            controlRecord.stateDidChange?()
        }
    }

    /// Whether the control is drawn as pressed.
    @objc(isHighlighted) final func highlightedGetter() -> Bool { controlRecord.flags.isHighlighted }
    @objc(highlighted) var isHighlighted: Bool {
        get { controlRecord.flags.isHighlighted }
        set {
            guard newValue != controlRecord.flags.isHighlighted else { return }
            controlRecord.flags.isHighlighted = newValue
            setNeedsDisplay()
            controlRecord.stateDidChange?()
        }
    }

    /// The flags as one mask.
    @objc var state: UIControl.State { UIControl.State(rawValue: controlRecord.flags.mask) }

    /// Where the content goes up and down.
    @objc var contentVerticalAlignment: UIControl.ContentVerticalAlignment {
        get { controlRecord.verticalAlignment }
        set { controlRecord.verticalAlignment = newValue; setNeedsLayout() }
    }

    /// Where the content goes across.
    @objc var contentHorizontalAlignment: UIControl.ContentHorizontalAlignment {
        get { controlRecord.horizontalAlignment }
        set { controlRecord.horizontalAlignment = newValue; setNeedsLayout() }
    }

    /// The horizontal alignment with leading and trailing made left or right; the layout is left to right.
    @objc var effectiveContentHorizontalAlignment: UIControl.ContentHorizontalAlignment {
        UIControl.ContentHorizontalAlignment(rawValue: ContentAlignment.effective(controlRecord.horizontalAlignment.rawValue, rightToLeft: false)) ?? .center
    }

    /// Whether a touch is being followed.
    @objc(isTracking) final func trackingGetter() -> Bool { controlRecord.tracking.isTracking }
    @objc(tracking) var isTracking: Bool { controlRecord.tracking.isTracking }

    /// Whether the followed touch is inside.
    @objc(isTouchInside) final func touchInsideGetter() -> Bool { controlRecord.tracking.isTouchInside }
    @objc(touchInside) var isTouchInside: Bool { controlRecord.tracking.isTouchInside }

    // MARK: Tracking

    /// Follows the touch.
    @objc(beginTrackingWithTouch:withEvent:) func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool { true }
    /// Keeps following the touch.
    @objc(continueTrackingWithTouch:withEvent:) func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool { true }
    /// Nothing to do when the touch lifts.
    @objc(endTrackingWithTouch:withEvent:) func endTracking(_ touch: UITouch?, with event: UIEvent?) {}
    /// Nothing to do when the touch is taken away.
    @objc(cancelTrackingWithEvent:) func cancelTracking(with event: UIEvent?) {}

    /// A disabled control is left out, with its subviews.
    /// QUIRK: hit testing passes over a disabled control and its subviews to the views behind; observed on Mac Catalyst 27.0 through hitTest:withEvent:, pinned by runControlTests.
    @objc(hitTest:withEvent:) public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard isEnabled else { return nil }
        return super.hitTest(point, with: event)
    }

    /// A touch lands: the control highlights, asks whether to follow it, and sends touch down.
    @objc(touchesBegan:withEvent:) public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, isEnabled, !controlRecord.tracking.isTracking else { return }
        controlRecord.touch = touch
        let events = controlRecord.tracking.began(tapCount: Int(touch.tapCount))
        isHighlighted = true
        if !beginTracking(touch, with: event) {
            controlRecord.tracking.stop()
            isHighlighted = false
        }
        sendTracked(events, event: event)
    }

    /// The touch moves: the highlight follows whether it is inside, and the drag events go out.
    @objc(touchesMoved:withEvent:) public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = controlRecord.touch, touches.contains(touch), controlRecord.tracking.isTracking else { return }
        let inside = point(inside: touch.location(in: self), with: event)
        let events = controlRecord.tracking.moved(inside: inside)
        isHighlighted = inside
        if !continueTracking(touch, with: event) {
            controlRecord.tracking.stop()
            isHighlighted = false
        }
        sendTracked(events, event: event)
    }

    /// The touch lifts: the highlight goes, tracking ends, and touch up inside or outside goes out.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = controlRecord.touch, touches.contains(touch) else { return }
        controlRecord.touch = nil
        guard controlRecord.tracking.isTracking else { return }
        let inside = point(inside: touch.location(in: self), with: event)
        let events = controlRecord.tracking.ended(inside: inside)
        isHighlighted = false
        endTracking(touch, with: event)
        sendTracked(events, event: event)
    }

    /// The touch is taken away: the highlight goes, tracking is cancelled, and touch cancel goes out.
    @objc(touchesCancelled:withEvent:) public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = controlRecord.touch, touches.contains(touch) else { return }
        controlRecord.touch = nil
        let wasTracking = controlRecord.tracking.isTracking
        let events = controlRecord.tracking.cancelled()
        isHighlighted = false
        if wasTracking { cancelTracking(with: event) }
        sendTracked(events, event: event)
    }

    /// Sends the actions of tracked events, with the event that caused them.
    @nonobjc final func sendTracked(_ events: UInt, event: UIEvent?) {
        controlRecord.currentEvent = event
        defer { controlRecord.currentEvent = nil }
        sendActions(for: UIControl.Event(rawValue: eventsAfterMenu(events)))
    }

    // MARK: Targets and actions

    /// Adds a target and action for events.
    @objc(addTarget:action:forControlEvents:) func addTarget(_ target: Any?, action: Selector, for controlEvents: UIControl.Event) {
        controlRecord.handlers.add(target: target as AnyObject?, action: action, events: controlEvents.rawValue)
    }

    /// Takes events away from matching pairs.
    @objc(removeTarget:action:forControlEvents:) func removeTarget(_ target: Any?, action: Selector?, for controlEvents: UIControl.Event) {
        controlRecord.handlers.remove(target: target as AnyObject?, action: action, events: controlEvents.rawValue)
    }

    /// Runs an action object for events.
    @objc(addAction:forControlEvents:) func addAction(_ action: UIAction, for controlEvents: UIControl.Event) {
        controlRecord.handlers.add(handler: action, identifier: action.identifier.rawValue, events: controlEvents.rawValue)
    }

    /// Stops running an action object for events.
    @objc(removeAction:forControlEvents:) func removeAction(_ action: UIAction, for controlEvents: UIControl.Event) {
        controlRecord.handlers.removeHandler(identifier: action.identifier.rawValue, events: controlEvents.rawValue)
    }

    /// Stops running the action object with an identifier for events.
    @objc(removeActionForIdentifier:forControlEvents:) func removeAction(identifiedBy actionIdentifier: UIAction.Identifier, for controlEvents: UIControl.Event) {
        controlRecord.handlers.removeHandler(identifier: actionIdentifier.rawValue, events: controlEvents.rawValue)
    }

    /// Shows the menu when that is the primary action; else sends the primary action event.
    @objc func performPrimaryAction() {
        if showsMenuAsPrimaryAction, _compatShowMenu() { return }
        sendActions(for: .primaryActionTriggered)
    }

    /// Every living target, and NSNull for pairs added with none.
    @objc var allTargets: Set<AnyHashable> {
        var targets = Set<AnyHashable>()
        for entry in controlRecord.handlers.targets {
            if entry.hasNoTarget { targets.insert(NSNull()) }
            else if let target = entry.target as? NSObject { targets.insert(target) }
        }
        return targets
    }

    /// Every event with a handler.
    @objc var allControlEvents: UIControl.Event { UIControl.Event(rawValue: controlRecord.handlers.allEvents) }

    /// The names of a target's actions for events.
    @objc(actionsForTarget:forControlEvent:) func actions(forTarget target: Any?, forControlEvent controlEvent: UIControl.Event) -> [String]? {
        controlRecord.handlers.actions(for: target as AnyObject?, events: controlEvent.rawValue)?.map { NSStringFromSelector($0) }
    }

    /// Calls the block for each handler, in the order they were last added.
    @objc(enumerateEventHandlers:) func __enumerateEventHandlers(_ iterator: (UIAction?, Any?, Selector?, UIControl.Event, UnsafeMutablePointer<ObjCBool>) -> Void) {
        var stop = ObjCBool(false)
        for entry in controlRecord.handlers.inOrder {
            switch entry {
            case .target(let pair):
                if !pair.hasNoTarget && pair.target == nil { continue }
                iterator(nil, pair.target, pair.action, UIControl.Event(rawValue: pair.events), &stop)
            case .handler(let object):
                iterator(object.handler, nil, nil, UIControl.Event(rawValue: object.events), &stop)
            }
            if stop.boolValue { return }
        }
    }

    /// Hands one action to the application, which finds the receiver and sends it.
    @objc(sendAction:to:forEvent:) func sendAction(_ action: Selector, to target: Any?, for event: UIEvent?) {
        _ = UIApplication.shared.sendAction(action, to: target, from: self, for: event)
    }

    /// Runs an action object with the control as sender.
    @objc(sendAction:) func sendAction(_ action: UIAction) {
        action.perform(sender: self)
    }

    /// Sends the targets' actions for the events, then runs the action objects.
    @objc(sendActionsForControlEvents:) func sendActions(for controlEvents: UIControl.Event) {
        let found = controlRecord.handlers.entries(for: controlEvents.rawValue)
        let event = controlRecord.currentEvent
        for entry in found.targets {
            if entry.hasNoTarget {
                sendAction(entry.action, to: nil, for: event)
            } else if let target = entry.target {
                sendAction(entry.action, to: target, for: event)
            }
        }
        for entry in found.handlers { sendAction(entry.handler) }
    }

    // MARK: Menus and pointer

    /// Whether a long press shows the menu.
    @objc(isContextMenuInteractionEnabled) final func contextMenuInteractionEnabledGetter() -> Bool { controlRecord.contextMenuEnabled }
    @objc(contextMenuInteractionEnabled) var isContextMenuInteractionEnabled: Bool {
        get { controlRecord.contextMenuEnabled }
        set {
            controlRecord.contextMenuEnabled = newValue
            _compatSetContextMenuInteractionEnabled(newValue)
        }
    }

    /// Whether a touch up inside shows the menu in place of the primary action.
    @objc var showsMenuAsPrimaryAction: Bool {
        get { controlRecord.showsMenuAsPrimaryAction }
        set {
            controlRecord.showsMenuAsPrimaryAction = newValue
            (self as? UIButton)?.popUpMenuChanged()
        }
    }

    /// The pointer's help text: the default tip of the control's own tool tip
    /// interaction. Setting text adds that interaction, or changes the one
    /// there; setting nil removes it, and the next text makes a new one.
    ///
    /// QUIRK: the text lives in the interaction, so changing its default tip
    /// changes the control's, and an interaction added by the program is not
    /// the control's; observed on Mac Catalyst 27.0, pinned by runControlTests.
    @objc var toolTip: String? {
        get { toolTipInteraction?.defaultToolTip }
        set {
            guard let newValue else {
                if let own = toolTipInteraction { removeInteraction(own) }
                return
            }
            let own = toolTipInteraction ?? UIToolTipInteraction()
            controlRecord.toolTipInteraction = own
            own.defaultToolTip = newValue
            if own.view !== self { addInteraction(own) }
        }
    }

    /// The tool tip interaction the control made, while it is on the control.
    @objc var toolTipInteraction: UIToolTipInteraction? {
        guard let own = controlRecord.toolTipInteraction, own.view === self else { return nil }
        return own
    }

    /// Whether symbol images animate.
    @objc(isSymbolAnimationEnabled) final func symbolAnimationEnabledGetter() -> Bool { controlRecord.symbolAnimation }
    @objc(symbolAnimationEnabled) var isSymbolAnimationEnabled: Bool {
        get { controlRecord.symbolAnimation }
        set { controlRecord.symbolAnimation = newValue }
    }
}

/// A control's values, in an object of their own.
final class ControlRecord {
    var flags = ControlFlags()
    var tracking = TouchTracking()
    var handlers = EventHandlerTable<Selector, UIAction>()
    var verticalAlignment: UIControl.ContentVerticalAlignment = .center
    var horizontalAlignment: UIControl.ContentHorizontalAlignment = .center
    weak var touch: UITouch?
    weak var currentEvent: UIEvent?
    var contextMenuEnabled = false
    var showsMenuAsPrimaryAction = false
    var toolTipInteraction: UIToolTipInteraction?
    var symbolAnimation = false
    /// Called after enabled, selected or highlighted changes, for subclasses that follow the state.
    var stateDidChange: (() -> Void)?
}
