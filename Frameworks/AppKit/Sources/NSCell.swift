#if os(macOS)
import AppKitPrivate
import Foundation

// A cell holds the value and the look of a control: an object value, a font,
// an image, and flags. A value is read through its type: strings and numbers
// convert to each other as the documentation of NSControl describes, and a
// formatter, if there is one, stands between text and value.

/// The text of a number as a control shows it: grouped digits, up to 16 significant digits, and scientific notation for the very small and very large.
/// QUIRK: 1e-5 is shown as "1E-05" and 1e21 as "1E+21" while 1e10 is "10,000,000,000"; observed on macOS 27.0.1 through NSControl.stringValue after doubleValue, pinned by ControlTests. Where the switch to scientific notation happens between the observed values (here: below 1e-4 and from 1e16) was not observed.
func displayString(of number: NSNumber) -> String {
    if number is NSDecimalNumber { return number.description }
    let type = String(cString: number.objCType)
    switch type {
    case "f", "d":
        let value = number.doubleValue
        if value.isNaN { return "NaN" }
        if value.isInfinite { return value < 0 ? "-∞" : "∞" }
        let magnitude = abs(value)
        if magnitude != 0 && (magnitude < 1e-4 || magnitude >= 1e16) {
            var text = String(format: "%.15E", value)
            // Trim the zeros of the mantissa: "1.000000000000000E+21" is "1E+21".
            if let e = text.firstIndex(of: "E") {
                var mantissa = String(text[..<e])
                while mantissa.hasSuffix("0") { mantissa.removeLast() }
                if mantissa.hasSuffix(".") { mantissa.removeLast() }
                text = mantissa + text[e...]
            }
            return text
        }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesSignificantDigits = true
        formatter.minimumSignificantDigits = 1
        formatter.maximumSignificantDigits = 16
        return formatter.string(from: NSNumber(value: value)) ?? number.description
    case "c", "C", "B":
        return number.boolValue ? "1" : "0"
    default:
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: number) ?? number.description
    }
}

/// The text of any value.
func displayString(of value: Any) -> String {
    switch value {
    case let string as String: return string
    case let attributed as NSAttributedString: return attributed.string
    case let number as NSNumber: return displayString(of: number)
    case let date as Date:
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .full
        return formatter.string(from: date)
    default: return (value as AnyObject).description ?? ""
    }
}

@objc @implementation
extension NSCell {
    private var cellTypeValue = NSCell.CellType.nullCellType
    private var cellValue: Any?
    /// What the user typed when a formatter would not take it, kept until the value is set again.
    private var cellInvalidText: String?
    private var cellFont: NSFont?
    private var cellImage: NSImage?
    private var cellAlignment = NSTextAlignment.left
    private var cellLineBreak = NSLineBreakMode.byWordWrapping
    private var cellWraps = true
    private var cellScrollable = false
    private var cellEnabled = true
    private var cellEditable = false
    private var cellSelectableFlag = false
    private var cellBordered = false
    private var cellBezeled = false
    private var cellContinuous = false
    private var cellHighlighted = false
    private var cellState = 0
    private var cellAllowsMixed = false
    private var cellTag = -1
    private var cellControlSize = NSControl.ControlSize.regular
    private var cellBackgroundStyle = NSView.BackgroundStyle.normal
    private var cellFormatter: Formatter?
    private var cellRepresented: Any?
    private var cellRefuses = false
    private var cellSendsOnEnd = false
    private var cellActionMask = 1 << Int(NSEvent.EventType.leftMouseUp.rawValue)
    private var cellTint = NSControlTint.defaultControlTint
    private var cellTruncates = false
    private var cellSingleLine = false
    private var cellFocusRing = NSFocusRingType.default
    private var cellShowsFirstResponder = false
    private var cellEditsAttributes = false
    private var cellImportsGraphics = false
    private var cellAllowsUndo = true
    private var cellLayoutDirection = NSUserInterfaceLayoutDirection.leftToRight
    private var cellWritingDirection = NSWritingDirection.natural
    private var cellMenu: NSMenu?
    /// The modifier flags of the mouse-down being tracked.
    private var cellMouseDownFlags = 0

    /// Makes a cell that shows nothing: no value and no font.
    @objc override init() { super.init() }

    /// Makes a text cell, in the 13 point system font.
    @objc(initTextCell:) init(textCell string: String) {
        super.init()
        cellTypeValue = .textCellType
        cellValue = string
        cellFont = NSFont.systemFont(ofSize: 13)
    }

    /// Makes an image cell; with no image it shows nothing.
    @objc(initImageCell:) init(imageCell image: NSImage?) {
        super.init()
        cellImage = image
        cellTypeValue = image == nil ? .nullCellType : .imageCellType
    }

    // MARK: Value

    /// What the cell shows. A cell given an image is an image cell; a cell given a value is a text cell. Asking for an image type with no image gives a null cell.
    /// QUIRK: a cell given an image is an image cell, and one given a string afterwards is a text cell with no image; setting the type to image with no image leaves it null; observed on macOS 27.0.1 with NSCell, pinned by ControlTests.
    @objc var type: NSCell.CellType {
        get { cellTypeValue }
        set { cellTypeValue = (newValue == .imageCellType && cellImage == nil) ? .nullCellType : newValue }
    }

    /// The value; setting it copies the object where it can be copied.
    @objc var objectValue: Any? {
        get { cellInvalidText != nil ? nil : cellValue }
        set {
            cellInvalidText = nil
            if let copyable = newValue as? NSCopying {
                cellValue = copyable.copy(with: nil)
            } else {
                cellValue = newValue
            }
            if newValue != nil { cellTypeValue = .textCellType; cellImage = nil }
        }
    }

    /// The text: the formatter's, if there is one, else the value's own.
    /// QUIRK: with a formatter that rejects the text, the control keeps the text and reports it as its string value, while the object value is nil and every number reads 0; observed on macOS 27.0.1 with a NumberFormatter on an NSControl, pinned by ControlTests.
    @objc var stringValue: String {
        get {
            if let invalid = cellInvalidText { return invalid }
            guard let value = cellValue else { return "" }
            if let formatter = cellFormatter, let text = formatter.string(for: value) { return text }
            return displayString(of: value)
        }
        set {
            cellTypeValue = .textCellType
            cellImage = nil
            cellInvalidText = nil
            if let formatter = cellFormatter {
                var parsed: AnyObject?
                if formatter.getObjectValue(&parsed, for: newValue, errorDescription: nil) {
                    cellValue = parsed
                } else {
                    cellValue = nil
                    cellInvalidText = newValue
                }
            } else {
                cellValue = newValue
            }
        }
    }

    /// The value as an int: the number's low 32 bits, or the leading integer of text.
    @objc var intValue: Int32 {
        get {
            switch objectValue {
            case let number as NSNumber: return Int32(truncatingIfNeeded: number.int64Value)
            case let text as String: return (text as NSString).intValue
            default: return 0
            }
        }
        set { objectValue = NSNumber(value: newValue) }
    }

    /// The value as an integer.
    @objc var integerValue: Int {
        get {
            switch objectValue {
            case let number as NSNumber: return number.intValue
            case let text as String: return (text as NSString).integerValue
            default: return 0
            }
        }
        set { objectValue = NSNumber(value: newValue) }
    }

    /// The value as a float.
    @objc var floatValue: Float {
        get {
            switch objectValue {
            case let number as NSNumber: return number.floatValue
            case let text as String: return (text as NSString).floatValue
            default: return 0
            }
        }
        set { objectValue = NSNumber(value: newValue) }
    }

    /// The value as a double.
    @objc var doubleValue: Double {
        get {
            switch objectValue {
            case let number as NSNumber: return number.doubleValue
            case let text as String: return (text as NSString).doubleValue
            default: return 0
            }
        }
        set { objectValue = NSNumber(value: newValue) }
    }

    /// The title is the string value.
    @objc var title: String {
        get { stringValue }
        set { stringValue = newValue }
    }

    /// Whether the object value is acceptable to the formatter.
    @objc var hasValidObjectValue: Bool { cellInvalidText == nil }

    // MARK: Looks

    /// The picture. Giving one makes this an image cell.
    @objc var image: NSImage? {
        get { cellImage }
        set {
            cellImage = newValue
            if newValue != nil { cellTypeValue = .imageCellType }
        }
    }
    /// The font.
    @objc var font: NSFont? {
        get { cellFont }
        set { cellFont = newValue }
    }
    /// The alignment.
    @objc var alignment: NSTextAlignment {
        get { cellAlignment }
        set { cellAlignment = newValue }
    }
    /// The line break mode.
    @objc var lineBreakMode: NSLineBreakMode {
        get { cellLineBreak }
        set { cellLineBreak = newValue }
    }
    /// Whether text wraps.
    @objc var wraps: Bool {
        get { cellWraps }
        set { cellWraps = newValue }
    }
    /// Whether text scrolls.
    @objc(scrollable) var isScrollable: Bool {
        @objc(isScrollable) get { cellScrollable }
        set { cellScrollable = newValue }
    }
    /// Whether the cell is enabled.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { cellEnabled }
        set { cellEnabled = newValue }
    }
    /// Whether the text can be edited.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { cellEditable }
        set { cellEditable = newValue }
    }
    /// Whether the text can be selected: it can if it can be edited.
    /// QUIRK: an editable cell is selectable, but only for as long as it is editable: setting isEditable to false takes the selectability away unless isSelectable was set to true as well, and setting isSelectable to false makes the cell uneditable; observed on macOS 27.0.1 with NSCell, pinned by ControlTests.
    @objc(selectable) var isSelectable: Bool {
        @objc(isSelectable) get { cellSelectableFlag || cellEditable }
        set {
            cellSelectableFlag = newValue
            if !newValue { cellEditable = false }
        }
    }
    /// Whether the cell has a border.
    @objc(bordered) var isBordered: Bool {
        @objc(isBordered) get { cellBordered }
        set { cellBordered = newValue }
    }
    /// Whether the cell has a bezel.
    @objc(bezeled) var isBezeled: Bool {
        @objc(isBezeled) get { cellBezeled }
        set { cellBezeled = newValue }
    }
    /// Whether the action repeats while tracking.
    @objc(continuous) var isContinuous: Bool {
        @objc(isContinuous) get { cellContinuous }
        set { cellContinuous = newValue }
    }
    /// Whether the cell is pressed.
    @objc(highlighted) var isHighlighted: Bool {
        @objc(isHighlighted) get { cellHighlighted }
        set { cellHighlighted = newValue }
    }

    /// On, off or mixed.
    /// QUIRK: a cell that does not allow the mixed state keeps any nonzero value, negative or not, as on (1); with the mixed state allowed, a negative value is mixed (-1) and a positive one on; observed on macOS 27.0.1 with NSCell and NSButton, pinned by ControlTests.
    @objc var state: NSControl.StateValue {
        get { NSControl.StateValue(rawValue: cellState) ?? .off }
        set {
            let raw = newValue.rawValue
            if raw == 0 { cellState = 0 } else if raw < 0 && cellAllowsMixed { cellState = -1 } else { cellState = 1 }
        }
    }
    /// Whether mixed is allowed.
    @objc var allowsMixedState: Bool {
        get { cellAllowsMixed }
        set { cellAllowsMixed = newValue }
    }
    /// The state that comes next: off, on, off, and with mixed allowed off, mixed, on, off.
    @objc var nextState: Int {
        if cellAllowsMixed { return cellState == 0 ? -1 : (cellState < 0 ? 1 : 0) }
        return cellState == 0 ? 1 : 0
    }
    /// Moves to the next state.
    @objc func setNextState() { cellState = nextState }

    /// The tag.
    /// The target; not retained.
    @objc weak var target: AnyObject?
    /// The action.
    @objc var action: Selector?
    /// No key equivalent, for a cell that has none.
    @objc var keyEquivalent: String { "" }

    @objc var tag: Int {
        get { cellTag }
        set { cellTag = newValue }
    }
    /// The control size.
    @objc var controlSize: NSControl.ControlSize {
        get { cellControlSize }
        set { cellControlSize = newValue }
    }
    /// The background style.
    @objc var backgroundStyle: NSView.BackgroundStyle {
        get { cellBackgroundStyle }
        set { cellBackgroundStyle = newValue }
    }
    /// The formatter.
    @objc var formatter: Formatter? {
        get { cellFormatter }
        set { cellFormatter = newValue }
    }
    /// The represented object.
    @objc var representedObject: Any? {
        get { cellRepresented }
        set { cellRepresented = newValue }
    }
    /// The control; not retained, and nil once it is gone. Read and set through `controlView` (UnretainedReferences.m).
    @objc(_compatCellControlView) private weak var controlViewRef: NSView?
    /// Whether the cell may not take focus.
    @objc var refusesFirstResponder: Bool {
        get { cellRefuses }
        set { cellRefuses = newValue }
    }
    /// Whether the action is sent when editing ends.
    @objc var sendsActionOnEndEditing: Bool {
        get { cellSendsOnEnd }
        set { cellSendsOnEnd = newValue }
    }

    // MARK: Events

    /// Sets the events that send the action; the old set comes back.
    @objc(sendActionOn:) func sendAction(on mask: NSEvent.EventTypeMask) -> Int {
        let old = cellActionMask
        cellActionMask = Int(truncatingIfNeeded: mask.rawValue)
        return old
    }

    /// Compares the string values without regard to case.
    @objc(compare:) func compare(_ otherCell: Any) -> ComparisonResult {
        guard let other = otherCell as? NSCell else {
            NSException(name: NSExceptionName("NSBadComparisonException"), reason: "NSCell can only compare with another NSCell", userInfo: nil).raise()
            return .orderedSame
        }
        return stringValue.caseInsensitiveCompare(other.stringValue)
    }

    /// Does nothing and answers no: a plain cell takes no part in tracking.
    /// QUIRK: observed on macOS 27.0.1: a plain cell, and the cells of buttons and text fields, answer no to startTracking; pinned by ControlTests.
    @objc(startTrackingAt:inView:) func startTracking(at startPoint: NSPoint, in controlView: NSView) -> Bool { false }

    /// Answers whether the cell is continuous.
    @objc(continueTracking:at:inView:) func continueTracking(last lastPoint: NSPoint, current currentPoint: NSPoint, in controlView: NSView) -> Bool { cellContinuous }

    /// Does nothing.
    @objc(stopTracking:at:inView:mouseIsUp:) func stopTracking(last lastPoint: NSPoint, current stopPoint: NSPoint, in controlView: NSView, mouseIsUp flag: Bool) {}

    /// The events that send the action, read without changing the mask.
    @objc var _compatActionMask: Int { cellActionMask }

    /// No: a plain cell is not followed with the mouse.
    @objc var _compatTracksMouse: Bool { false }
    // MARK: More settings

    /// No: a plain cell stops tracking when the mouse leaves it.
    @objc class var prefersTrackingUntilMouseUp: Bool { false }
    /// No: a plain cell does not cover its frame.
    @objc(opaque) var isOpaque: Bool {
        @objc(isOpaque) get { false }
    }
    /// The tint.
    @objc var controlTint: NSControlTint {
        get { cellTint }
        set { cellTint = newValue }
    }
    /// Whether the last visible line is truncated.
    @objc var truncatesLastVisibleLine: Bool {
        get { cellTruncates }
        set { cellTruncates = newValue }
    }
    /// Whether editing keeps one line.
    @objc var usesSingleLineMode: Bool {
        get { cellSingleLine }
        set { cellSingleLine = newValue }
    }
    /// The focus ring type.
    @objc var focusRingType: NSFocusRingType {
        get { cellFocusRing }
        set { cellFocusRing = newValue }
    }
    /// QUIRK: NSCell.defaultFocusRingType is the exterior ring (2); observed on macOS 27.0.1, pinned by ControlTests.
    @objc class var defaultFocusRingType: NSFocusRingType { .exterior }
    /// Whether the focus ring is drawn.
    @objc var showsFirstResponder: Bool {
        get { cellShowsFirstResponder }
        set { cellShowsFirstResponder = newValue }
    }
    /// Whether attributes can be edited.
    @objc var allowsEditingTextAttributes: Bool {
        get { cellEditsAttributes }
        set { cellEditsAttributes = newValue }
    }
    /// Whether pictures can be put into the text.
    @objc var importsGraphics: Bool {
        get { cellImportsGraphics }
        set { cellImportsGraphics = newValue }
    }
    /// QUIRK: a new cell allows undo; observed on macOS 27.0.1 with NSCell, pinned by ControlTests.
    @objc var allowsUndo: Bool {
        get { cellAllowsUndo }
        set { cellAllowsUndo = newValue }
    }
    /// The layout direction.
    @objc var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection {
        get { cellLayoutDirection }
        set { cellLayoutDirection = newValue }
    }
    /// The writing direction; natural (-1) by default.
    @objc var baseWritingDirection: NSWritingDirection {
        get { cellWritingDirection }
        set { cellWritingDirection = newValue }
    }
    /// The menu.
    @objc var menu: NSMenu? {
        get { cellMenu }
        set { cellMenu = newValue }
    }
    /// The cell's menu.
    @objc(menuForEvent:inRect:ofView:) func menu(for event: NSEvent, in cellFrame: NSRect, of view: NSView) -> NSMenu? { cellMenu }
    /// No default menu.
    @objc class var defaultMenu: NSMenu? { nil }
    /// Enabled and not refusing.
    @objc var acceptsFirstResponder: Bool { cellEnabled && !cellRefuses }
    /// No marked text notifications.
    @objc var wantsNotificationForMarkedText: Bool { false }
    /// The background style inside the border: the cell's own.
    @objc var interiorBackgroundStyle: NSView.BackgroundStyle { cellBackgroundStyle }
    /// The modifier flags of the tracked mouse-down.
    @objc var mouseDownFlags: Int { cellMouseDownFlags }

    /// QUIRK: a plain cell repeats after 0.2 seconds every 0.025 seconds; observed on macOS 27.0.1 with NSCell.getPeriodicDelay(_:interval:), pinned by ControlTests.
    @objc(getPeriodicDelay:interval:) func getPeriodicDelay(_ delay: UnsafeMutablePointer<Float>, interval: UnsafeMutablePointer<Float>) {
        delay.pointee = 0.2
        interval.pointee = 0.025
    }

    // MARK: Taking values from others

    /// Takes the sender's int value.
    @objc(takeIntValueFrom:) func takeIntValueFrom(_ sender: Any?) {
        intValue = (sender as AnyObject?)?.intValue ?? 0
    }
    /// Takes the sender's float value.
    @objc(takeFloatValueFrom:) func takeFloatValueFrom(_ sender: Any?) {
        floatValue = (sender as AnyObject?)?.floatValue ?? 0
    }
    /// Takes the sender's double value.
    @objc(takeDoubleValueFrom:) func takeDoubleValueFrom(_ sender: Any?) {
        doubleValue = (sender as AnyObject?)?.doubleValue ?? 0
    }
    /// Takes the sender's string value.
    @objc(takeStringValueFrom:) func takeStringValueFrom(_ sender: Any?) {
        stringValue = ((sender as AnyObject?)?.value(forKey: "stringValue") as? String) ?? ""
    }
    /// Takes the sender's object value.
    @objc(takeObjectValueFrom:) func takeObjectValueFrom(_ sender: Any?) {
        objectValue = (sender as AnyObject?)?.value(forKey: "objectValue")
    }
    /// Takes the sender's integer value.
    @objc(takeIntegerValueFrom:) func takeIntegerValueFrom(_ sender: Any?) {
        integerValue = (sender as AnyObject?)?.integerValue ?? 0
    }

    // MARK: Attributes by number

    /// The disabled, state, editable, highlighted and bordered attributes; 0 for the others.
    @objc(cellAttribute:) func cellAttribute(_ parameter: NSCell.Attribute) -> Int {
        switch parameter.rawValue {
        case 0: return cellEnabled ? 0 : 1
        case 1: return cellState
        case 3: return cellEditable ? 1 : 0
        case 5: return cellHighlighted ? 1 : 0
        case 10: return cellBordered ? 1 : 0
        case 16: return cellAllowsMixed ? 1 : 0
        default: return 0
        }
    }

    /// Sets the disabled, state, editable, highlighted or bordered attribute; the others are ignored.
    @objc(setCellAttribute:to:) func setCellAttribute(_ parameter: NSCell.Attribute, to value: Int) {
        switch parameter.rawValue {
        case 0: isEnabled = value == 0
        case 1: state = value == 0 ? .off : value < 0 ? .mixed : .on
        case 3: isEditable = value != 0
        case 5: isHighlighted = value != 0
        case 10: isBordered = value != 0
        case 16: allowsMixedState = value != 0
        default: break
        }
    }

    // MARK: Geometry

    /// The border the flags give.
    @nonobjc private final var border: CellBorder { CellBorder(bordered: cellBordered, bezeled: cellBezeled) }

    /// The font text is measured and drawn in.
    @nonobjc final var effectiveFont: NSFont { cellFont ?? NSFont.systemFont(ofSize: 13) }

    /// The height of one line of text in the font.
    @nonobjc final var lineHeight: CGFloat { ("X" as NSString).size(withAttributes: [.font: effectiveFont]).height }

    /// The image centered at its size where it fits; the bounds themselves for a cell with no image.
    /// QUIRK: an NSCell without an image answers its bounds; observed on macOS 27.0.1, pinned by ControlTests.
    @objc(imageRectForBounds:) func imageRect(forBounds rect: NSRect) -> NSRect {
        guard let image else { return rect }
        return CellLayout.imageRect(for: LayoutSize(image.size), in: LayoutRect(rect)).rect
    }

    /// Inside the border or bezel.
    @objc(titleRectForBounds:) func titleRect(forBounds rect: NSRect) -> NSRect {
        CellLayout.titleRect(forBounds: LayoutRect(rect), border: border).rect
    }

    /// The title rectangle.
    @objc(drawingRectForBounds:) func drawingRect(forBounds rect: NSRect) -> NSRect { titleRect(forBounds: rect) }

    /// The size with no limit.
    /// QUIRK: a null cell asks for 40000 by 40000; observed on macOS 27.0.1 with NSCell().cellSize, pinned by ControlTests.
    @objc var cellSize: NSSize {
        if cellTypeValue == .nullCellType { return NSSize(width: 40000, height: 40000) }
        return cellSize(forBounds: NSRect(x: 0, y: 0, width: 40000, height: 40000))
    }

    /// The size of the image, or of the text wrapped to the bounds' width when it wraps and cut to it when it does not, with the border's padding.
    @objc(cellSizeForBounds:) func cellSize(forBounds rect: NSRect) -> NSSize {
        if cellTypeValue == .imageCellType, let image { return image.size }
        let padding = border.sizePadding.size
        let text = attributedStringValue
        var measured: NSSize
        if cellWraps && !cellSingleLine {
            measured = text.boundingRect(with: NSSize(width: max(0, rect.width - padding.width), height: 0), options: .usesLineFragmentOrigin).size
        } else {
            measured = text.size()
        }
        measured.height = max(measured.height, lineHeight)
        var size = CellLayout.textCellSize(text: LayoutSize(measured), lineHeight: Double(lineHeight), border: border).size
        // QUIRK: a cell that does not wrap is no wider than the bounds; observed on macOS 27.0.1 with NSCell.cellSize(forBounds:), pinned by ControlTests.
        if !cellWraps { size.width = min(size.width, rect.width) }
        return size
    }

    /// No highlight color for a plain cell.
    @objc(highlightColorWithFrame:inView:) func highlightColor(withFrame cellFrame: NSRect, in controlView: NSView) -> NSColor? { nil }

    /// Nothing is cached.
    @objc(calcDrawInfo:) func calcDrawInfo(_ rect: NSRect) {}

    // MARK: Text

    /// The color text is drawn in: disabled text is dimmed, and dark text on an emphasized background turns white.
    @nonobjc final func displayColor(_ color: NSColor?) -> NSColor {
        let base = color ?? NSColor.controlTextColor
        if !cellEnabled { return NSColor.disabledControlTextColor }
        if cellBackgroundStyle == .emphasized { return NSColor.alternateSelectedControlTextColor }
        return base
    }

    /// The attributes of the cell's text: font, color and a paragraph style with the alignment and line break mode.
    @nonobjc final func textAttributes(color: NSColor?) -> [NSAttributedString.Key: Any] {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = cellAlignment
        paragraph.lineBreakMode = cellLineBreak
        var attributes: [NSAttributedString.Key: Any] = [.font: effectiveFont, .paragraphStyle: paragraph]
        if let color { attributes[.foregroundColor] = color }
        return attributes
    }

    /// An attributed value as it is; else the text with the cell's attributes.
    /// QUIRK: the attributed value of a plain text cell carries its font, the control text color and a paragraph style with its alignment; observed on macOS 27.0.1, pinned by ControlTests.
    @objc var attributedStringValue: NSAttributedString {
        get {
            if let attributed = objectValue as? NSAttributedString { return attributed }
            return NSAttributedString(string: stringValue, attributes: textAttributes(color: NSColor.controlTextColor))
        }
        set { objectValue = newValue }
    }

    // MARK: Drawing

    /// The bezel or border, then the interior.
    @objc(drawWithFrame:inView:) func draw(withFrame cellFrame: NSRect, in controlView: NSView) {
        if cellBezeled || cellBordered {
            NSGraphicsContext.saveGraphicsState()
            if cellBezeled {
                NSColor.textBackgroundColor.setFill()
                NSRectFill(cellFrame)
            }
            NSColor(white: 0.72, alpha: 1).setFill()
            NSFrameRect(cellFrame)
            NSGraphicsContext.restoreGraphicsState()
        }
        drawInterior(withFrame: cellFrame, in: controlView)
    }

    /// The image fitted to the frame, or the text in its title rectangle.
    @objc(drawInteriorWithFrame:inView:) func drawInterior(withFrame cellFrame: NSRect, in controlView: NSView) {
        if cellTypeValue == .imageCellType || (cellImage != nil && stringValue.isEmpty) {
            if let image = cellImage {
                let rect = CellLayout.fittedRect(for: LayoutSize(image.size), in: LayoutRect(cellFrame)).rect
                if rect.width > 0, rect.height > 0 {
                    image.draw(in: rect, from: .zero, operation: .sourceOver, fraction: cellEnabled ? 1 : 0.5, respectFlipped: true, hints: nil)
                }
            }
            return
        }
        let rect = titleRect(forBounds: cellFrame)
        let text = NSMutableAttributedString(attributedString: attributedStringValue)
        text.addAttribute(.foregroundColor, value: displayColor(nil), range: NSRange(location: 0, length: text.length))
        var options: NSStringDrawingOptions = .usesLineFragmentOrigin
        if cellTruncates || !cellWraps { options.insert(.truncatesLastVisibleLine) }
        if !cellWraps { options.remove(.usesLineFragmentOrigin) }
        text.draw(with: rect, options: options)
    }

    /// Sets the highlight; the control draws again.
    @objc(highlight:withFrame:inView:) func highlight(_ flag: Bool, withFrame cellFrame: NSRect, in controlView: NSView) {
        isHighlighted = flag
        controlView.needsDisplay = true
    }

    /// Nothing: a plain cell has no focus shape.
    @objc(drawFocusRingMaskWithFrame:inView:) func drawFocusRingMask(withFrame cellFrame: NSRect, in controlView: NSView) {}

    /// QUIRK: the focus ring bounds of plain, text field and button cells are empty; observed on macOS 27.0.1, pinned by ControlTests.
    @objc(focusRingMaskBoundsForFrame:inView:) func focusRingMaskBounds(forFrame cellFrame: NSRect, in controlView: NSView) -> NSRect { .zero }

    /// QUIRK: a plain cell's expansion frame is empty, even when its text is cut off; observed on macOS 27.0.1, pinned by ControlTests.
    @objc(expansionFrameWithFrame:inView:) func expansionFrame(withFrame cellFrame: NSRect, in view: NSView) -> NSRect { .zero }

    /// Draws the cell in the frame.
    @objc(drawWithExpansionFrame:inView:) func draw(withExpansionFrame cellFrame: NSRect, in view: NSView) {
        draw(withFrame: cellFrame, in: view)
    }

    // MARK: Tracking

    /// What the event's point reaches in the frame.
    @objc(hitTestForEvent:inRect:ofView:) func hitTest(for event: NSEvent, in cellFrame: NSRect, of controlView: NSView) -> NSCell.HitResult {
        let point = controlView.convert(event.locationInWindow, from: nil)
        let onImage = cellImage.map { CellLayout.imageRect(for: LayoutSize($0.size), in: LayoutRect(cellFrame)).rect.contains(point) } ?? false
        let hit = CellHit.of(inside: cellFrame.contains(point), isImage: cellTypeValue == .imageCellType, onImage: onImage,
                             editable: cellEditable, tracks: _compatTracksMouse)
        return NSCell.HitResult(rawValue: hit.rawValue)
    }

    /// Follows the mouse from the event: startTracking first, continueTracking as it moves while it answers yes, and stopTracking when the mouse comes up or (without the flag) leaves the frame. The action is sent on the way as the action mask asks.
    @objc(trackMouse:inRect:ofView:untilMouseUp:) func trackMouse(with event: NSEvent, in cellFrame: NSRect, of controlView: NSView, untilMouseUp flag: Bool) -> Bool {
        cellMouseDownFlags = Int(event.modifierFlags.rawValue)
        defer { cellMouseDownFlags = 0 }
        var last = controlView.convert(event.locationInWindow, from: nil)
        let control = controlView as? NSControl
        guard startTracking(at: last, in: controlView) else { return false }
        if cellActionMask & (1 << Int(NSEvent.EventType.leftMouseDown.rawValue)) != 0 { _ = control?.sendAction(action, to: target) }
        let mask: NSEvent.EventTypeMask = [.leftMouseUp, .leftMouseDragged]
        while let next = NSApplication.shared.nextEvent(matching: mask, until: .distantFuture, inMode: RunLoop.Mode("NSEventTrackingRunLoopMode"), dequeue: true) {
            let point = controlView.convert(next.locationInWindow, from: nil)
            if next.type == .leftMouseUp {
                stopTracking(last: last, current: point, in: controlView, mouseIsUp: true)
                return true
            }
            if !flag && !cellFrame.contains(point) {
                stopTracking(last: last, current: point, in: controlView, mouseIsUp: false)
                return false
            }
            if !continueTracking(last: last, current: point, in: controlView) {
                stopTracking(last: last, current: point, in: controlView, mouseIsUp: false)
                return false
            }
            if cellContinuous { _ = control?.sendAction(action, to: target) }
            last = point
        }
        return false
    }

    /// Highlights the cell and sends its action through its control.
    @objc(performClick:) func performClick(_ sender: Any?) {
        guard cellEnabled else { return }
        isHighlighted = true
        if let control = controlView as? NSControl {
            _ = control.sendAction(action, to: target)
        } else if let action {
            _ = NSApplication.shared.sendAction(action, to: target, from: self)
        }
        isHighlighted = false
    }

    // MARK: Copying

    /// Another cell of the class with the same values; the target is shared and the control view dropped.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (Swift.type(of: self) as NSObject.Type).init() as! NSCell
        copy.copyCellValues(from: self)
        return copy
    }

    /// Takes the values of another cell.
    @nonobjc final func copyCellValues(from other: NSCell) {
        cellTypeValue = other.cellTypeValue; cellValue = other.cellValue; cellInvalidText = other.cellInvalidText
        cellFont = other.cellFont; cellImage = other.cellImage; cellAlignment = other.cellAlignment
        cellLineBreak = other.cellLineBreak; cellWraps = other.cellWraps; cellScrollable = other.cellScrollable
        cellEnabled = other.cellEnabled; cellEditable = other.cellEditable; cellSelectableFlag = other.cellSelectableFlag
        cellBordered = other.cellBordered; cellBezeled = other.cellBezeled; cellContinuous = other.cellContinuous
        cellHighlighted = other.cellHighlighted; cellState = other.cellState; cellAllowsMixed = other.cellAllowsMixed
        cellTag = other.cellTag; cellControlSize = other.cellControlSize; cellBackgroundStyle = other.cellBackgroundStyle
        cellFormatter = other.cellFormatter; cellRepresented = other.cellRepresented; cellRefuses = other.cellRefuses
        cellSendsOnEnd = other.cellSendsOnEnd; cellActionMask = other.cellActionMask; cellTint = other.cellTint
        cellTruncates = other.cellTruncates; cellSingleLine = other.cellSingleLine; cellFocusRing = other.cellFocusRing
        cellShowsFirstResponder = other.cellShowsFirstResponder; cellEditsAttributes = other.cellEditsAttributes
        cellImportsGraphics = other.cellImportsGraphics; cellAllowsUndo = other.cellAllowsUndo
        cellLayoutDirection = other.cellLayoutDirection; cellWritingDirection = other.cellWritingDirection
        cellMenu = other.cellMenu; target = other.target; action = other.action
    }

    /// Makes a cell from an archive: its flags, contents, font, tag and control view.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        cellTag = 0
        applyArchivedCellState(coder)
    }
    /// Archives the cell: its flags, contents, font, formatter, tag, action, target and control view.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        encodeArchivedCellState(coder)
    }
    // MARK: Older interfaces

    /// A run of the bullet character as long as the string, in UTF-16 units.
    @objc(_bulletStringForString:bulletCharacter:) class func _bulletString(for string: String, bulletCharacter bulletChar: unichar) -> String {
        String(repeating: String(utf16CodeUnits: [bulletChar], count: 1), count: string.utf16.count)
    }

    /// An editable or selectable text cell gives the view an I-beam over its text.
    @objc(resetCursorRect:inView:) func resetCursorRect(_ cellFrame: NSRect, in controlView: NSView) {
        guard cellTypeValue == .textCellType, isEditable || isSelectable, cellEnabled else { return }
        controlView.addCursorRect(titleRect(forBounds: cellFrame), cursor: NSCursor.iBeam)
    }

    /// A plain cell uses the window's field editor.
    @objc(fieldEditorForView:) func fieldEditor(for controlView: NSView) -> NSTextView? { nil }

    /// An icon part over the image's rectangle when there is an image, and a label part over the whole frame.
    @objc(draggingImageComponentsWithFrame:inView:) func draggingImageComponents(withFrame frame: NSRect, in view: NSView) -> [NSDraggingImageComponent] {
        func snapshot(_ rect: NSRect, _ body: () -> Void) -> NSImage {
            let image = NSImage(size: rect.size)
            image.lockFocusFlipped(view.isFlipped)
            body()
            image.unlockFocus()
            return image
        }
        var parts: [NSDraggingImageComponent] = []
        let icon = NSDraggingImageComponent(key: NSDraggingItem.ImageComponentKey(rawValue: "icon"))
        if cellTypeValue == .imageCellType, let image = cellImage {
            let rect = imageRect(forBounds: frame)
            let size = image.size
            let fitted = NSRect(x: rect.midX - min(size.width, rect.width) / 2, y: rect.minY,
                                width: min(size.width, rect.width), height: rect.height)
            icon.frame = fitted
            icon.contents = snapshot(fitted) { image.draw(in: NSRect(origin: .zero, size: fitted.size)) }
        } else {
            icon.frame = frame
            icon.contents = snapshot(frame) {}
        }
        parts.append(icon)
        let label = NSDraggingImageComponent(key: NSDraggingItem.ImageComponentKey(rawValue: "label"))
        label.frame = frame
        label.contents = snapshot(frame) { [self] in
            if cellTypeValue == .textCellType { drawInterior(withFrame: NSRect(origin: .zero, size: frame.size), in: view) }
        }
        parts.append(label)
        return parts
    }

}
#endif
