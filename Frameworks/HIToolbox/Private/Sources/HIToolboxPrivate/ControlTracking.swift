// TrackControl's work, apart from the mouse: what the Control Manager does
// as the mouse moves in a control it went down in and when the button comes
// up. A button's part is drawn pressed while the mouse is over it; a scroll
// bar's arrows and page parts are pressed and the action procedure called
// while the mouse holds them; its thumb follows the mouse. The caller
// follows the mouse, draws the control again when `needsDrawing` says so,
// and calls the action procedure for the parts `move` and `start` answer.

import Foundation
import GraphiteCore
import GraphiteControls

public final class ControlTrack {

    /// kControlIndicatorPart: a scroll bar's thumb.
    public static let indicatorPart: Int16 = 129

    public let model: ControlModel
    /// The part the mouse went down in; 0 when it went down in none, and
    /// tracking does nothing.
    public let part: Int16
    /// Whether the control's look changed since the caller last drew it.
    public private(set) var needsDrawing = false

    private var isPressed = false

    /// Whether a clock's arrow stepped it.
    public private(set) var clockChanged = false

    private let clock: () -> Double
    private var arrowRepeat: ArrowRepeat?

    /// Starts tracking at a point of the control's window. `clock` gives the
    /// time in seconds.
    public init(model: ControlModel, start: Point, clock: @escaping () -> Double = { ProcessInfo.processInfo.systemUptime }) {
        self.model = model
        self.clock = clock
        part = model.part(at: start)
    }

    private var control: Control { model.control }

    /// A scroll bar's, a slider's or a scrolling text box's thumb, which follows the mouse.
    private var isThumb: Bool {
        (control.kind == .scrollBar || control.kind == .slider || control.isScrollingText) && part == Self.indicatorPart
    }

    /// Whether the mouse over the part repeats the action, as a scroll
    /// bar's arrows and page parts do.
    /// A scroll bar's arrows and pages, and little arrows, act for as long
    /// as the mouse holds them. So does any other part of a control with
    /// the program's own definition.
    private var repeats: Bool {
        if model.custom != nil { return part != Self.indicatorPart }
        return (control.kind == .scrollBar && part != Self.indicatorPart) || control.kind == .littleArrows
    }

    private func press(_ pressed: Bool) {
        guard pressed != isPressed else { return }
        isPressed = pressed
        control.hilite(pressed ? ControlPart(part) : .none)
        needsDrawing = true
    }

    /// Steps a clock whose arrow is held, or scrolls a text box whose
    /// scroll bar is. Whether there was one and it changed.
    private func act() -> Bool {
        if model.stepClock(arrow: part) {
            clockChanged = true
        } else if !control.scrollText(part: ControlPart(rawValue: part)) {
            return false
        }
        needsDrawing = true
        return true
    }

    /// The mouse went down: the part is pressed. The part whose action is
    /// due now, or nil.
    public func start() -> Int16? {
        guard part != 0, !isThumb else { return nil }
        press(true)
        if act() {
            arrowRepeat = ArrowRepeat(now: clock())
            return part
        }
        return repeats ? part : nil
    }

    /// The mouse moved to a point of the window, or stayed there while
    /// held. The part whose action is due, or nil. The thumb takes the
    /// value the point names.
    public func move(to point: Point) -> Int16? {
        guard part != 0 else { return nil }
        if isThumb, control.isScrollingText {
            if let value = control.textScrollBar?.value(at: point), Int(value) != control.textScrollOffset {
                control.textScrollOffset = Int(value)
                needsDrawing = true
            }
            return nil
        }
        if isThumb {
            if let value = control.value(at: point), value != control.value {
                control.value = value
                needsDrawing = true
            }
            return nil
        }
        let inside = model.part(at: point) == part
        press(inside)
        if arrowRepeat != nil {
            return inside && arrowRepeat?.isDue(at: clock()) == true && act() ? part : nil
        }
        return inside && repeats ? part : nil
    }

    /// The radio group whose buttons the click changed, for the caller to
    /// draw again.
    public private(set) var changedGroup: Control?

    /// The caller drew the control.
    public func drew() { needsDrawing = false }

    /// The button came up at a point: the part, if the mouse is still over
    /// it (or the thumb, wherever it is), else 0. A checkbox or radio
    /// button made to toggle itself toggles.
    public func end(at point: Point) -> Int16 {
        guard part != 0 else { return 0 }
        if isThumb {
            _ = move(to: point)
            return part
        }
        let inside = model.part(at: point) == part
        press(false)
        guard inside else { return 0 }
        // A radio group turns the button clicked in it on, and the others
        // off, whether or not the button toggles itself.
        if control.chooseInRadioGroup() { changedGroup = control.superControl }
        // A tab clicked comes to the front: its part is its number.
        if control.selectTab(part: ControlPart(rawValue: part)) { needsDrawing = true }
        // A segment does what its behavior says.
        if control.clickSegment(part: ControlPart(rawValue: part)) { needsDrawing = true }
        // A bevel button toggles or sticks as it was made to.
        if control.clickBevelButton() { needsDrawing = true }
        if model.togglesItself {
            switch control.kind {
            case .checkBox, .checkGroupBox:
                control.value = control.value == 0 ? 1 : 0
                needsDrawing = true
            case .radioButton:
                control.value = 1
                needsDrawing = true
            case .disclosureTriangle, .disclosureButton:
                control.value = control.value == 0 ? 1 : 0
                needsDrawing = true
            default:
                break
            }
        }
        return part
    }
}

public extension ControlRegistry {

    /// The order a window's controls are drawn in, back to front: with a
    /// root control, each container before the controls embedded in it;
    /// the controls of the plain list from the first made.
    func drawingOrder(of window: UInt) -> [ControlModel] {
        let list = list(of: window)
        var order: [ControlModel] = []
        func walk(_ control: Control) {
            for child in control.subControls {
                if let found = model(of: child) { order.append(found) }
                walk(child)
            }
        }
        if let root = list.root { walk(root) }
        // Then what is beside a compositing window's content.
        if isCompositing(window), let frame = rootView(of: window) {
            for child in frame.control.subControls where child !== list.root {
                if let found = model(of: child) { order += drawingOrder(from: found) }
            }
        }
        let embedded = Set(order.map { ObjectIdentifier($0.control) })
        for control in list.controls.reversed() where !embedded.contains(ObjectIdentifier(control)) {
            if let found = model(of: control) { order.append(found) }
        }
        return order
    }

    /// A control and the controls embedded in it, in the order they are
    /// drawn.
    func drawingOrder(from model: ControlModel) -> [ControlModel] {
        var order = [model]
        func walk(_ control: Control) {
            for child in control.subControls {
                if let found = self.model(of: child) { order.append(found) }
                walk(child)
            }
        }
        walk(model.control)
        return order
    }
}
