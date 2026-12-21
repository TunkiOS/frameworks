#if os(macOS)
import Foundation

/// The view of a stepper item: its value, written by the formatter or
/// drawn by the handler, between the buttons that step it.
private final class StepperTouchBarItemView: NSView {
    /// The item the view shows.
    weak var item: NSStepperTouchBarItem?
    /// The button that steps the value down.
    private(set) var downButton = NSButton(frame: .zero)
    /// The button that steps the value up.
    private(set) var upButton = NSButton(frame: .zero)

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        for (button, title) in [(downButton, "\u{2212}"), (upButton, "+")] {
            button.title = title
            button.target = self
            button.action = #selector(stepped(_:))
            addSubview(button)
        }
    }

    required init?(coder: NSCoder) { nil }

    /// Steps the item's value by one of the buttons.
    @objc private func stepped(_ sender: NSButton) { item?._step(up: sender === upButton) }

    /// Puts the buttons at the ends, each a square as high as the view.
    override func layout() {
        super.layout()
        let side = bounds.height
        downButton.frame = NSRect(x: 0, y: 0, width: side, height: side)
        upButton.frame = NSRect(x: bounds.width - side, y: 0, width: side, height: side)
    }

    /// Draws the value in the middle of the view.
    override func draw(_ dirtyRect: NSRect) {
        guard let item else { return }
        if let handler = item._drawingHandler {
            handler(bounds, item.value)
        } else if let text = item._formatter?.string(for: NSNumber(value: item.value)) {
            let attributes: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: NSFont.systemFontSize)]
            let size = (text as NSString).size(withAttributes: attributes)
            let origin = NSPoint(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2)
            (text as NSString).draw(at: origin, withAttributes: attributes)
        }
    }
}

private final class StepperTouchBarItemState {
    // QUIRK: on macOS 27.0.1 a new stepper item ran from 0 to 59 in steps of
    // 1, starting at 0; pinned by TouchBarItemTests.
    var maxValue = 59.0
    var minValue = 0.0
    var increment = 1.0
    var value = 0.0
    weak var target: AnyObject?
    var action: Selector?
    var customizationLabel = ""
    var formatter: Formatter?
    var drawingHandler: ((NSRect, Double) -> Void)?
    var view: StepperTouchBarItemView?
}

@objc @implementation
extension NSStepperTouchBarItem {
    @nonobjc private var stepper = StepperTouchBarItemState()

    /// The view showing the value, made the first time it is asked for.
    @objc public override var view: NSView? {
        if let view = stepper.view { return view }
        let view = StepperTouchBarItemView(frame: .zero)
        view.item = self
        stepper.view = view
        return view
    }

    /// Brings the value back between the lowest and highest, and redraws.
    /// QUIRK: on macOS 27.0.1 the value was held at the highest first and
    /// then at the lowest, so a lowest above the highest won; pinned by
    /// TouchBarItemTests.
    @nonobjc private final func clampValue() {
        stepper.value = max(min(stepper.value, stepper.maxValue), stepper.minValue)
        stepper.view?.needsDisplay = true
    }

    /// The highest value; 59 unless set.
    @objc var maxValue: Double {
        get { stepper.maxValue }
        set {
            stepper.maxValue = newValue
            clampValue()
        }
    }

    /// The lowest value; 0 unless set.
    @objc var minValue: Double {
        get { stepper.minValue }
        set {
            stepper.minValue = newValue
            clampValue()
        }
    }

    /// The step of a press; 1 unless set.
    @objc var increment: Double {
        get { stepper.increment }
        set { stepper.increment = newValue }
    }

    /// The value, held between the lowest and highest. Setting it does not
    /// send the action, which tells only of presses.
    @objc var value: Double {
        get { stepper.value }
        set {
            stepper.value = newValue
            clampValue()
        }
    }

    /// The object the action goes to; held weakly.
    @objc weak var target: AnyObject? {
        get { stepper.target }
        set { stepper.target = newValue }
    }

    /// The message sent when a press changes the value.
    @objc var action: Selector? {
        get { stepper.action }
        set { stepper.action = newValue }
    }

    /// The palette name; nil sets it back to empty.
    @objc public override var customizationLabel: String {
        get { stepper.customizationLabel }
        set { stepper.customizationLabel = newValue }
    }
}

extension NSStepperTouchBarItem {
    /// Sets how the value is shown, for the factories of
    /// TouchBarItemFactories.m.
    @objc(_setFormatter:drawingHandler:) func _setFormatter(_ formatter: Formatter?, drawingHandler: ((NSRect, Double) -> Void)?) {
        stepper.formatter = formatter
        stepper.drawingHandler = drawingHandler
        stepper.view?.needsDisplay = true
    }

    /// The formatter that writes the value, if any.
    @nonobjc var _formatter: Formatter? { stepper.formatter }

    /// The block that draws the value, if any.
    @nonobjc var _drawingHandler: ((NSRect, Double) -> Void)? { stepper.drawingHandler }

    /// Steps the value by the increment, up or down, and sends the action
    /// when it changed, as a press on the platform's Touch Bar does.
    @nonobjc func _step(up: Bool) {
        let before = stepper.value
        stepper.value += up ? stepper.increment : -stepper.increment
        clampValue()
        guard stepper.value != before, let action = stepper.action else { return }
        _ = NSApplication.shared.sendAction(action, to: stepper.target, from: self)
    }
}
#endif
