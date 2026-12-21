#if os(macOS)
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
    /// The control; not retained.
    @objc weak var controlView: NSView?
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

    /// Makes a cell from an archive: its flags, contents, font, tag and control view.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        cellTag = 0
        applyArchivedCellState(coder)
    }
}
#endif
