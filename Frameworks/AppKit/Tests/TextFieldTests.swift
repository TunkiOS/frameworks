import AppKit
import Foundation

// Text fields and their cell. Values marked QUIRK were read from the system's
// AppKit (macOS 27.0.1) through its public API. The editing here is the
// reduced one described in NSTextField.swift: no field editor, the field is
// its own first responder.

final class FieldDelegate: NSObject, NSTextFieldDelegate {
    var log: [String] = []
    var valid = true
    func controlTextDidBeginEditing(_ obj: Notification) { log.append("begin") }
    func controlTextDidChange(_ obj: Notification) { log.append("change") }
    func controlTextDidEndEditing(_ obj: Notification) { log.append("end") }
    func control(_ control: NSControl, isValidObject obj: Any?) -> Bool { log.append("valid"); return valid }
}

func runTextFieldTests() {
    _ = NSApplication.shared

    // Cell
    let cell = NSTextFieldCell()
    check(cell.type == .textCellType && cell.stringValue == "Field", "QUIRK: a text field cell holds Field")
    check(!cell.isEditable && !cell.isSelectable && !cell.isBordered && !cell.isBezeled && !cell.drawsBackground, "cell flags are off")
    check(cell.textColor == NSColor.controlTextColor && cell.backgroundColor == NSColor.textBackgroundColor, "cell colors")
    check(cell.font?.pointSize == 13 && cell.placeholderString == nil && cell.alignment == .left && cell.wraps && !cell.isScrollable && cell.bezelStyle == .squareBezel, "cell settings")
    check(cell.sendAction(on: []) == 4, "cell sends on mouse up")
    check(!cell.startTracking(at: .zero, in: NSView()) && !cell.continueTracking(last: .zero, current: .zero, in: NSView()), "cell does not track")
    cell.placeholderString = "type"
    check(cell.placeholderString == "type", "placeholder")

    // Field defaults
    let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 100, height: 20))
    check(field.isEditable && field.isSelectable && field.isBezeled && !field.isBordered && field.drawsBackground, "field defaults")
    check(field.frame == NSRect(x: 0, y: 0, width: 100, height: 20) && field.tag == 0 && !field.isContinuous && field.acceptsFirstResponder, "field frame, tag, focus")
    check(field.alignment == .left && field.lineBreakMode == .byWordWrapping && field.cell?.wraps == true && field.cell?.isScrollable == false, "field text settings")
    check(field.maximumNumberOfLines == 0 && field.preferredMaxLayoutWidth == 0 && field.delegate == nil && field.bezelStyle == .squareBezel, "field misc")
    check(field.textColor == NSColor.controlTextColor && field.backgroundColor == NSColor.textBackgroundColor && field.font?.pointSize == 13, "field colors and font")
    check(field.cell is NSTextFieldCell && field.cell?.sendsActionOnEndEditing == false, "field cell")
    // Factories
    let label = NSTextField.label(string: "L")
    check(label.stringValue == "L" && !label.isEditable && !label.isSelectable && !label.isBezeled && !label.isBordered && !label.drawsBackground, "QUIRK: label flags")
    check(label.alignment == .natural && label.lineBreakMode == .byClipping && label.cell?.wraps == false && label.textColor == NSColor.labelColor, "QUIRK: label text settings")
    check(!label.acceptsFirstResponder, "a label does not take focus")
    let wrapping = NSTextField.wrappingLabel(string: "W")
    check(wrapping.isSelectable && !wrapping.isEditable && wrapping.lineBreakMode == .byWordWrapping && wrapping.cell?.wraps == true && wrapping.alignment == .natural, "QUIRK: a wrapping label is selectable")
    check(!wrapping.acceptsFirstResponder, "QUIRK: a selectable label does not take focus here")
    let made = NSTextField.textField(string: "S")
    check(made.isEditable && made.isSelectable && made.isBezeled && made.alignment == .natural && made.lineBreakMode == .byClipping && made.cell?.wraps == false && made.cell?.isScrollable == true && made.cell?.sendsActionOnEndEditing == true, "QUIRK: a string field")
    // Flags
    let flags = NSTextField()
    flags.isEditable = false
    check(!flags.isEditable, "uneditable")
    flags.isSelectable = false
    flags.isEditable = true
    check(flags.isSelectable, "editable makes it selectable")
    flags.isEnabled = false
    check(!flags.acceptsFirstResponder, "disabled takes no focus")
    flags.isEnabled = true
    flags.isBordered = false
    check(!flags.isBordered && !flags.isBezeled, "QUIRK: unsetting the border removes the bezel too")
    flags.isBezeled = true
    check(flags.isBezeled && !flags.isBordered, "a bezel removes the border")
    flags.isBordered = true
    check(flags.isBordered && !flags.isBezeled, "a border removes the bezel")
    flags.placeholderString = "p"
    flags.isEditable = false
    check(flags.placeholderString == "p", "the placeholder is kept")
    flags.intValue = 5
    check(flags.stringValue == "5", "numbers show as text")
    flags.font = NSFont.boldSystemFont(ofSize: 20)
    check((flags.cell?.font?.pointSize ?? 0) == 20, "the font is the cell's")
    flags.textColor = .red
    check(flags.textColor == .red, "text color")
    flags.selectText(nil)
    check(!flags._compatIsEditing, "no window, no editing")

    // Editing
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 200, height: 100), styleMask: [.titled], backing: .buffered, defer: true)
    let edit = NSTextField(frame: NSRect(x: 0, y: 0, width: 100, height: 20))
    let other = NSTextField(frame: NSRect(x: 0, y: 30, width: 100, height: 20))
    window.contentView?.addSubview(edit)
    window.contentView?.addSubview(other)
    let delegate = FieldDelegate()
    let log = ActionLog()
    edit.delegate = delegate
    edit.target = log
    edit.action = #selector(ActionLog.fire(_:))
    edit.stringValue = "abc"
    var names: [String] = []
    let center = NotificationCenter.default
    let tokens = ["NSControlTextDidBeginEditingNotification", "NSControlTextDidChangeNotification", "NSControlTextDidEndEditingNotification"].map { name in
        center.addObserver(forName: Notification.Name(name), object: edit, queue: nil) { note in
            names.append(name.replacingOccurrences(of: "NSControlTextDid", with: "").replacingOccurrences(of: "Notification", with: ""))
            if name.contains("End") { check((note.userInfo?["NSTextMovement"] as? Int) == 0, "the end notification carries movement 0") }
        }
    }
    check(window.makeFirstResponder(edit) && edit._compatIsEditing && edit._compatSelectedRange == NSRange(location: 0, length: 3), "becoming first responder starts editing with all selected")
    edit.keyDown(with: keyDown("x", flags: []))
    check(edit.stringValue == "x", "typing replaces the selection")
    edit.keyDown(with: keyDown("y", flags: []))
    check(edit.stringValue == "xy" && edit._compatSelectedRange == NSRange(location: 2, length: 0), "typing appends")
    check(delegate.log == ["begin", "change", "change"] && names == ["BeginEditing", "Change", "Change"], "begin once, then a change each time")
    edit.keyDown(with: keyDown("\u{7f}", flags: []))
    check(edit.stringValue == "x", "delete removes a character")
    edit.keyDown(with: keyDown("\r", flags: []))
    check(log.senders.count == 1 && edit._compatIsEditing && edit._compatSelectedRange == NSRange(location: 0, length: 1), "QUIRK: return sends the action, keeps editing and selects all again")
    check(log.senders[0] as AnyObject === edit, "the field is the sender")
    delegate.log = []
    names = []
    check(window.makeFirstResponder(nil) && !edit._compatIsEditing, "resigning ends editing")
    check(delegate.log == ["valid", "end"] && names == ["EndEditing"], "QUIRK: after a change, validity is asked, then editing ends")
    check(log.senders.count == 1, "no action at the end of editing without the cell asking for it")
    // End without change still announces
    delegate.log = []
    _ = window.makeFirstResponder(edit)
    _ = window.makeFirstResponder(nil)
    check(delegate.log == ["end"], "QUIRK: ending without a change announces only the end")
    // Invalid keeps the focus
    _ = window.makeFirstResponder(edit)
    edit.keyDown(with: keyDown("z", flags: []))
    delegate.valid = false
    check(!window.makeFirstResponder(other) && edit._compatIsEditing, "an invalid value keeps the focus")
    delegate.valid = true
    // Action on end editing
    edit.cell?.sendsActionOnEndEditing = true
    check(window.makeFirstResponder(other), "valid now")
    check(log.senders.count == 2, "the action goes out at the end of editing after a change")
    // Abort
    check(!edit.abortEditing(), "QUIRK: aborting when not editing answers false")
    _ = window.makeFirstResponder(edit)
    edit.keyDown(with: keyDown("q", flags: []))
    check(edit.abortEditing() && !edit._compatIsEditing && edit.stringValue == "z", "abort puts the text back")
    _ = window.makeFirstResponder(nil)
    // Not editable: no editing
    other.isEditable = false
    check(!window.makeFirstResponder(other), "an uneditable field refuses focus")
    for token in tokens { center.removeObserver(token) }
    // Non-printing keys and command keys do not change the text
    let typing = NSTextField()
    window.contentView?.addSubview(typing)
    typing.stringValue = "a"
    _ = window.makeFirstResponder(typing)
    typing.keyDown(with: keyDown("b", flags: .command))
    typing.keyDown(with: keyDown("\u{F700}", flags: []))
    check(typing.stringValue == "a", "command and function keys leave the text alone")
}
