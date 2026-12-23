#if os(macOS)
import Foundation

// A control keeps its values in its cell. One made without a cell (NSControl
// itself) keeps them in a private action cell that is not shown as its cell,
// so that every accessor can read and write through one path. A target and
// action live in an action cell; a control whose cell is of another kind
// keeps them in that private one.

/// The cell classes set on control classes; a class without an entry uses its default.
private enum CellClassTable {
    nonisolated(unsafe) static var entries: [ObjectIdentifier: AnyClass?] = [:]
}

/// The cell class of a control class that nobody set one on: a button's is a button cell, a text field's a text field cell, and a slider, a stepper and a level indicator have theirs.
private func defaultCellClass(of kind: AnyClass) -> AnyClass? {
    if kind is NSForm.Type { return NSFormCell.self }
    if kind is NSMatrix.Type { return NSActionCell.self }
    if kind is NSPopUpButton.Type { return NSPopUpButtonCell.self }
    if kind is NSComboBox.Type { return NSComboBoxCell.self }
    if kind is NSButton.Type { return NSButtonCell.self }
    if kind is NSTextField.Type { return NSTextFieldCell.self }
    if kind is NSSegmentedControl.Type { return NSSegmentedCell.self }
    if kind is NSDatePicker.Type { return NSDatePickerCell.self }
    if kind is NSSlider.Type { return NSSliderCell.self }
    if kind is NSStepper.Type { return NSStepperCell.self }
    if kind is NSLevelIndicator.Type { return NSLevelIndicatorCell.self }
    if kind is NSImageView.Type { return NSImageCell.self }
    return nil
}

@objc @implementation
extension NSControl {
    private var controlCell: NSCell?
    private var controlOwnCell = NSActionCell()
    private var controlTag = 0
    private var controlIgnoresMultiClick = false
    private var controlTracking = false
    private var controlInside = false
    private var controlLastPoint = NSPoint.zero
    private var controlExpansionToolTips = false
    /// The targets and actions added for control events, in the order they were added.
    @nonobjc final var controlEventActions: [ControlEventAction] = []

    /// Makes a control with the frame and the cell its class makes.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        makeOwnCell()
    }

    /// Makes a control with an empty frame and the cell its class makes.
    @objc override init() {
        super.init()
        makeOwnCell()
    }

    private func makeOwnCell() {
        if let kind = type(of: self).cellClass as? NSObject.Type, let made = kind.init() as? NSCell {
            cell = made
        }
    }

    /// The cell, or nil.
    @objc var cell: NSCell? {
        get { controlCell }
        set {
            controlCell?.controlView = nil
            controlCell = newValue
            newValue?.controlView = self
            actionCell.target = target
            actionCell.action = action
            needsDisplay = true
        }
    }

    /// The class of the cell a control of this class makes for itself: none for a plain control.
    /// QUIRK: NSControl has no cell class, NSButton's is NSButtonCell and NSTextField's NSTextFieldCell; observed on macOS 27.0.1, pinned by ControlTests.
    @objc class var cellClass: AnyClass? {
        get {
            if let entry = CellClassTable.entries[ObjectIdentifier(self)] { return entry }
            return defaultCellClass(of: self)
        }
        set { CellClassTable.entries.updateValue(newValue, forKey: ObjectIdentifier(self)) }
    }


    /// The cell that holds the values: the control's own, or the private one.
    private var valueCell: NSCell { controlCell ?? controlOwnCell }
    /// The cell that holds the target and action.
    private var actionCell: NSActionCell { (controlCell as? NSActionCell) ?? controlOwnCell }

    /// The cell.
    @objc func selectedCell() -> NSCell? { controlCell }
    /// The tag of the cell, or -1 without one.
    @objc func selectedTag() -> Int { controlCell?.tag ?? -1 }

    // MARK: Target and action

    /// The target; not retained. It is also given to the cell, if the cell is an action cell.
    @objc weak var target: AnyObject? {
        didSet { actionCell.target = target }
    }
    /// The action, which is also given to the cell, if the cell is an action cell.
    @objc var action: Selector? {
        didSet { actionCell.action = action }
    }
    /// The control's own tag, kept apart from the cell's.
    /// QUIRK: setting the tag leaves the cell's tag alone, and a plain control's tag is 0; observed on macOS 27.0.1, pinned by ControlTests.
    @objc public override var tag: Int {
        get { controlTag }
        set { controlTag = newValue }
    }
    /// Whether the control is enabled.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { valueCell.isEnabled }
        set {
            valueCell.isEnabled = newValue
            needsDisplay = true
        }
    }
    /// Whether the control is pressed.
    @objc(highlighted) var isHighlighted: Bool {
        @objc(isHighlighted) get { valueCell.isHighlighted }
        set {
            valueCell.isHighlighted = newValue
            needsDisplay = true
        }
    }
    /// Whether the action repeats while dragging.
    @objc(continuous) var isContinuous: Bool {
        @objc(isContinuous) get { valueCell.isContinuous }
        set { valueCell.isContinuous = newValue }
    }
    /// Whether the control refuses focus.
    @objc var refusesFirstResponder: Bool {
        get { valueCell.refusesFirstResponder }
        set { valueCell.refusesFirstResponder = newValue }
    }
    /// Whether the second click of a double click is ignored.
    @objc var ignoresMultiClick: Bool {
        get { controlIgnoresMultiClick }
        set { controlIgnoresMultiClick = newValue }
    }

    // MARK: Values

    /// The object value.
    @objc var objectValue: Any? {
        get { valueCell.objectValue }
        set {
            valueCell.objectValue = newValue
            needsDisplay = true
        }
    }
    /// The string value.
    @objc var stringValue: String {
        get { valueCell.stringValue }
        set {
            valueCell.stringValue = newValue
            needsDisplay = true
        }
    }
    /// The int value.
    @objc var intValue: Int32 {
        get { valueCell.intValue }
        set {
            valueCell.intValue = newValue
            needsDisplay = true
        }
    }
    /// The integer value.
    @objc var integerValue: Int {
        get { valueCell.integerValue }
        set {
            valueCell.integerValue = newValue
            needsDisplay = true
        }
    }
    /// The float value.
    @objc var floatValue: Float {
        get { valueCell.floatValue }
        set {
            valueCell.floatValue = newValue
            needsDisplay = true
        }
    }
    /// The double value.
    @objc var doubleValue: Double {
        get { valueCell.doubleValue }
        set {
            valueCell.doubleValue = newValue
            needsDisplay = true
        }
    }

    /// The names of the readers a sender must have to be asked for a value.
    private func senderValue(_ sender: Any?, _ key: String) -> Any? {
        guard let object = sender as? NSObject, object.responds(to: Selector(key)) else { return nil }
        return object.value(forKey: key)
    }

    /// Takes the sender's object value.
    @objc(takeObjectValueFrom:) func takeObjectValueFrom(_ sender: Any?) {
        if sender != nil { objectValue = senderValue(sender, "objectValue") }
    }
    /// Takes the sender's string value.
    @objc(takeStringValueFrom:) func takeStringValueFrom(_ sender: Any?) {
        if let text = senderValue(sender, "stringValue") as? String { stringValue = text }
    }
    /// Takes the sender's int value.
    @objc(takeIntValueFrom:) func takeIntValueFrom(_ sender: Any?) {
        if let number = senderValue(sender, "intValue") as? NSNumber { intValue = number.int32Value }
    }
    /// Takes the sender's integer value.
    @objc(takeIntegerValueFrom:) func takeIntegerValueFrom(_ sender: Any?) {
        if let number = senderValue(sender, "integerValue") as? NSNumber { integerValue = number.intValue }
    }
    /// Takes the sender's float value.
    @objc(takeFloatValueFrom:) func takeFloatValueFrom(_ sender: Any?) {
        if let number = senderValue(sender, "floatValue") as? NSNumber { floatValue = number.floatValue }
    }
    /// Takes the sender's double value.
    @objc(takeDoubleValueFrom:) func takeDoubleValueFrom(_ sender: Any?) {
        if let number = senderValue(sender, "doubleValue") as? NSNumber { doubleValue = number.doubleValue }
    }

    // MARK: Looks

    /// The font.
    @objc var font: NSFont? {
        get { valueCell.font }
        set {
            valueCell.font = newValue
            needsDisplay = true
        }
    }
    /// The alignment.
    @objc var alignment: NSTextAlignment {
        get { valueCell.alignment }
        set {
            valueCell.alignment = newValue
            needsDisplay = true
        }
    }
    /// The line break mode.
    @objc var lineBreakMode: NSLineBreakMode {
        get { valueCell.lineBreakMode }
        set {
            valueCell.lineBreakMode = newValue
            needsDisplay = true
        }
    }
    /// The control size.
    @objc var controlSize: NSControl.ControlSize {
        get { valueCell.controlSize }
        set { valueCell.controlSize = newValue }
    }
    /// The formatter.
    @objc var formatter: Formatter? {
        get { valueCell.formatter }
        set {
            valueCell.formatter = newValue
            needsDisplay = true
        }
    }

    // MARK: Actions

    /// Sends the action through the application. Sending the control's own action first sends what was added for the primary action event.
    /// QUIRK: the targets added for the primary action event hear it before the control's own action goes out, for sliders as for buttons; observed on macOS 27.0.1, pinned by ControlFillTests.
    @objc(sendAction:to:) func sendAction(_ action: Selector?, to target: Any?) -> Bool {
        // A bound value or choice goes to the bound object first, whether or not there is an action.
        BindingTable.pushValue(of: self)
        BindingTable.pushChoice(of: self)
        if action == self.action { sendActions(for: .primaryActionTriggered) }
        guard let action else { return false }
        return NSApplication.shared.sendAction(action, to: target, from: self)
    }

    /// Sets the events that send the action.
    @objc(sendActionOn:) func sendAction(on mask: NSEvent.EventTypeMask) -> Int { valueCell.sendAction(on: mask) }

    /// Clicks the control: shows it pressed while the action is sent. Does nothing for a control without a cell or one that is disabled.
    /// QUIRK: the highlight is on while the action runs and off afterwards, the action's sender is the control, and a plain NSControl with no cell sends nothing; observed on macOS 27.0.1, pinned by ControlTests.
    @objc(performClick:) func performClick(_ sender: Any?) {
        guard controlCell != nil, isEnabled else { return }
        isHighlighted = true
        _ = sendAction(action, to: target)
        isHighlighted = false
    }

    /// A control that does not edit was not editing.
    @objc func abortEditing() -> Bool { false }
    /// Nothing to apply.
    @objc func validateEditing() {}

    /// A control takes the focus when it is enabled and does not refuse it.
    @objc public override var acceptsFirstResponder: Bool { isEnabled && !refusesFirstResponder }

    // MARK: Mouse

    /// Whether the mouse position is the control's, in its coordinates.
    private func mousePoint(_ event: NSEvent) -> NSPoint { convert(event.locationInWindow, from: nil) }

    /// Starts following the mouse if the cell wants that (buttons do): the control shows pressed and the cell hears startTracking. With the action set to go out on the press, it goes out now.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        guard isEnabled, let cell = controlCell, cell._compatTracksMouse else {
            super.mouseDown(with: event)
            return
        }
        controlTracking = true
        controlInside = true
        controlLastPoint = mousePoint(event)
        sendActions(for: event.clickCount > 1 ? [.trackingBegan, .trackingRepeated] : .trackingBegan)
        _ = cell.startTracking(at: controlLastPoint, in: self)
        isHighlighted = true
        if cell._compatActionMask & (1 << Int(NSEvent.EventType.leftMouseDown.rawValue)) != 0 {
            performClick(nil)
            isHighlighted = true
        }
    }

    /// While following, the control is shown pressed as long as the pointer is inside it, and a continuous control sends its action.
    @objc(mouseDragged:) public override func mouseDragged(with event: NSEvent) {
        guard controlTracking, let cell = controlCell else {
            super.mouseDragged(with: event)
            return
        }
        let point = mousePoint(event)
        let wasInside = controlInside
        controlInside = bounds.contains(point)
        var events: NSControl.Events = controlInside ? .trackingInside : .trackingOutside
        if controlInside != wasInside { events.insert(controlInside ? .trackingEntered : .trackingExited) }
        sendActions(for: events)
        isHighlighted = controlInside
        _ = cell.continueTracking(last: controlLastPoint, current: point, in: self)
        controlLastPoint = point
        if controlInside && cell.isContinuous { _ = sendAction(action, to: target) }
    }

    /// Ends the following. A release inside the control clicks it, unless the action was already sent on the press.
    @objc(mouseUp:) public override func mouseUp(with event: NSEvent) {
        guard controlTracking, let cell = controlCell else {
            super.mouseUp(with: event)
            return
        }
        controlTracking = false
        isHighlighted = false
        let point = mousePoint(event)
        cell.stopTracking(last: controlLastPoint, current: point, in: self, mouseIsUp: true)
        sendActions(for: bounds.contains(point) ? .trackingEndedInside : .trackingEndedOutside)
        let mask = cell._compatActionMask & (1 << Int(NSEvent.EventType.leftMouseUp.rawValue))
        if bounds.contains(point) && mask != 0 { performClick(nil) }
    }
    // MARK: Size and drawing

    /// The value as attributed text.
    @objc var attributedStringValue: NSAttributedString {
        get { valueCell.attributedStringValue }
        set {
            valueCell.attributedStringValue = newValue
            needsDisplay = true
        }
    }
    /// Whether editing stays on one line.
    @objc var usesSingleLineMode: Bool {
        get { valueCell.usesSingleLineMode }
        set { valueCell.usesSingleLineMode = newValue }
    }
    /// The writing direction.
    @objc var baseWritingDirection: NSWritingDirection {
        get { valueCell.baseWritingDirection }
        set { valueCell.baseWritingDirection = newValue }
    }
    /// Whether cut off text shows in a tool tip; no by default.
    @objc var allowsExpansionToolTips: Bool {
        get { controlExpansionToolTips }
        set { controlExpansionToolTips = newValue }
    }

    /// The cell's size.
    @objc(sizeThatFits:) func sizeThatFits(_ size: NSSize) -> NSSize { controlCell?.cellSize ?? size }

    /// Takes the cell's size, rounded up to whole points.
    @objc func sizeToFit() {
        guard let cell = controlCell else { return }
        let size = cell.cellSize
        setFrameSize(NSSize(width: size.width.rounded(.up), height: size.height.rounded(.up)))
    }

    /// The cell's size; none for a plain cell holding nothing.
    @objc public override var intrinsicContentSize: NSSize {
        guard let cell = controlCell else { return NSSize(width: -1, height: -1) }
        let plain = Swift.type(of: cell) == NSCell.self || Swift.type(of: cell) == NSActionCell.self
        if plain && cell.objectValue == nil && cell.image == nil { return NSSize(width: -1, height: -1) }
        return cell.cellSize
    }

    /// The cell's expansion frame.
    @objc(expansionFrameWithFrame:) func expansionFrame(withFrame contentFrame: NSRect) -> NSRect {
        controlCell?.expansionFrame(withFrame: contentFrame, in: self) ?? .zero
    }
    /// Draws the cell in the frame.
    @objc(drawWithExpansionFrame:inView:) func draw(withExpansionFrame contentFrame: NSRect, in view: NSView) {
        controlCell?.draw(withExpansionFrame: contentFrame, in: view)
    }
    /// The cell keeps nothing to recompute.
    @objc func calcSize() { controlCell?.calcDrawInfo(bounds) }
    /// Draws again.
    @objc(updateCell:) func updateCell(_ cell: NSCell) { needsDisplay = true }
    /// Draws again.
    @objc(updateCellInside:) func updateCellInside(_ cell: NSCell) { needsDisplay = true }
    /// Draws again.
    @objc(drawCellInside:) func drawCellInside(_ cell: NSCell) { needsDisplay = true }
    /// Draws again.
    @objc(drawCell:) func drawCell(_ cell: NSCell) { needsDisplay = true }
    /// Draws again when the cell is the control's.
    @objc(selectCell:) func selectCell(_ cell: NSCell) { if cell === controlCell { needsDisplay = true } }
    /// Marks the control for drawing.
    @objc func setNeedsDisplay() { needsDisplay = true }
    /// Nothing is cached.
    @objc(invalidateIntrinsicContentSizeForCell:) func invalidateIntrinsicContentSize(for cell: NSCell) {}

    /// Sends the actions added for any of the events, in the order they were added.
    @nonobjc final func sendActions(for events: NSControl.Events) {
        controlEventActions.removeAll { $0.targetWasSet && $0.target == nil }
        for entry in controlEventActions where entry.events.rawValue & events.rawValue != 0 {
            _ = NSApplication.shared.sendAction(entry.action, to: entry.target, from: self)
        }
    }

    /// The cell draws itself in the bounds.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        controlCell?.draw(withFrame: bounds, in: self)
    }

    /// Makes a control from an archive: the view, then its cell, enabled state and tag.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedControlState(coder)
        if cell == nil { makeOwnCell() }
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeControlState(coder)
    }
}
/// A target and action added to a control for some of its events.
struct ControlEventAction {
    /// The target; not retained.
    weak var target: AnyObject?
    /// Whether a target was given, so that one that went away can be told from the responder chain.
    let targetWasSet: Bool
    /// The message sent.
    let action: Selector
    /// The events that send it.
    var events: NSControl.Events
}

@objc(NSControlEvents) @implementation
extension NSControl {
    /// Adds the target and action for the events; adding the same pair again widens its events.
    @objc(addTarget:action:forControlEvents:) func addTarget(_ target: Any?, action: Selector, for controlEvents: NSControl.Events) {
        let object = target as AnyObject?
        if let index = controlEventActions.firstIndex(where: { $0.target === object && $0.action == action }) {
            controlEventActions[index].events.formUnion(controlEvents)
        } else {
            controlEventActions.append(ControlEventAction(target: object, targetWasSet: object != nil, action: action, events: controlEvents))
        }
    }

    /// Takes the events away from the target's action, or from all its actions when the action is nil; a pair left with no events goes.
    @objc(removeTarget:action:forControlEvents:) func removeTarget(_ target: Any?, action: Selector?, for controlEvents: NSControl.Events) {
        let object = target as AnyObject?
        for index in controlEventActions.indices where controlEventActions[index].target === object
            && (action == nil || controlEventActions[index].action == action) {
            controlEventActions[index].events.subtract(controlEvents)
        }
        controlEventActions.removeAll { $0.events.isEmpty }
    }
}
#endif
