#if os(macOS)
import Foundation
import ObjectiveC

// The field editor. A window keeps one text view that edits whichever text
// field has the focus, and another for secure fields. A cell puts the editor
// over its text in the control and makes it first responder; the control is
// the editor's delegate and hears of every change and of the end. The
// behaviour was read from the system's AppKit (macOS 27.0.1) through
// NSTextField and NSWindow, and is pinned by TextFieldTests.

private let sharedEditorKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
private let secureEditorKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

/// A field editor as the window makes it.
/// QUIRK: the field editor is not rich, imports no graphics, allows undo, draws no background, resizes vertically only and has a maximum size of 40000 by 40000; observed on macOS 27.0.1, pinned by TextFieldTests.
private func makeFieldEditor(secure: Bool) -> NSTextView {
    let editor = NSTextView(frame: .zero)
    editor.isFieldEditor = true
    editor.isRichText = false
    editor.importsGraphics = false
    editor.allowsUndo = true
    editor.drawsBackground = false
    editor.isHorizontallyResizable = false
    editor.isVerticallyResizable = true
    editor.maxSize = NSSize(width: 40000, height: 40000)
    editor.setSecureEntry(secure)
    return editor
}

@objc(NSFieldEditing) @implementation
extension NSWindow {
    /// The delegate's editor for the object if it gives one, else the window's own: the secure one for a secure field, the shared one for anything else.
    /// QUIRK: one editor serves every field of a window and a secure field has another; there is none before one is asked for with createFlag; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc(fieldEditor:forObject:) func fieldEditor(_ createFlag: Bool, for object: Any?) -> NSText? {
        if let given = delegate?.windowWillReturnFieldEditor?(self, to: object) as? NSText { return given }
        let secure = object is NSSecureTextField || object is NSSecureTextFieldCell
        let key = secure ? secureEditorKey : sharedEditorKey
        if let editor = objc_getAssociatedObject(self, key) as? NSText { return editor }
        guard createFlag else { return nil }
        let editor = makeFieldEditor(secure: secure)
        objc_setAssociatedObject(self, key, editor, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return editor
    }

    /// Ends the field editor's editing for the object (any object for nil) without asking its delegate; the window becomes first responder.
    /// QUIRK: the end is announced with movement 0 and the window becomes first responder; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc(endEditingFor:) func endEditing(for object: Any?) {
        guard let editor = firstResponder as? NSTextView, editor.isFieldEditor else { return }
        if let object, editor.delegateTarget !== object as AnyObject { return }
        _ = editor.forceEndFieldEditing()
        if firstResponder === editor {
            editor.setDelegateObject(nil)
            _ = makeFirstResponder(self)
        }
    }
}

@objc(NSFieldEditing) @implementation
extension NSCell {
    /// Gives the editor the cell's font and alignment, plain text, no graphics and no background.
    /// QUIRK: the editor is left editable and selectable whatever the cell's flags, and its text color is the control text color; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc(setUpFieldEditorAttributes:) func setUpFieldEditorAttributes(_ textObj: NSText) -> NSText {
        textObj.isRichText = false
        textObj.importsGraphics = false
        textObj.drawsBackground = false
        if let font { textObj.font = font }
        textObj.alignment = alignment
        textObj.textColor = NSColor.controlTextColor
        return textObj
    }

    /// Edits with the insertion point at the start.
    @objc(editWithFrame:inView:editor:delegate:event:) func edit(withFrame rect: NSRect, in controlView: NSView, editor textObj: NSText, delegate: Any?, event: NSEvent?) {
        select(withFrame: rect, in: controlView, editor: textObj, delegate: delegate, start: 0, length: 0)
    }

    /// Puts the editor, set up like the cell and holding its text, over the rectangle of the control view, selects the range and makes the editor first responder. A cell that is not a text cell does nothing.
    /// QUIRK: the editor's minimum size is the rectangle's; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc(selectWithFrame:inView:editor:delegate:start:length:) func select(withFrame rect: NSRect, in controlView: NSView, editor textObj: NSText, delegate: Any?, start selStart: Int, length selLength: Int) {
        guard type == .textCellType else { return }
        _ = setUpFieldEditorAttributes(textObj)
        // QUIRK: the editor of a field being edited draws no background, even when setting it up like a text field
        // cell that draws one turned it on: the field draws its own. Observed on macOS 27.0.1; pinned by TextFieldTests.
        textObj.drawsBackground = false
        textObj.isEditable = isEditable
        textObj.isSelectable = isSelectable || isEditable
        textObj.setDelegateObject(delegate as AnyObject?)
        textObj.minSize = rect.size
        textObj.frame = rect
        if textObj.superview !== controlView { controlView.addSubview(textObj) }
        textObj.string = stringValue
        let total = (stringValue as NSString).length
        let start = max(0, min(selStart, total))
        textObj.selectedRange = NSRange(location: start, length: max(0, min(selLength, total - start)))
        _ = controlView.window?.makeFirstResponder(textObj)
    }

    /// Takes the editor out of its view, drops its delegate and empties it.
    @objc(endEditing:) func endEditing(_ textObj: NSText) {
        textObj.setDelegateObject(nil)
        textObj.removeFromSuperview()
        textObj.string = ""
    }
}

@objc(NSFieldEditing) @implementation
extension NSControl {
    /// The window's first responder when it is a field editor editing for this control.
    @objc func currentEditor() -> NSText? {
        guard let editor = window?.firstResponder as? NSText, editor.isFieldEditor, editor.delegateTarget === self else { return nil }
        return editor
    }

    /// Edits the cell in the rectangle.
    @objc(editWithFrame:editor:delegate:event:) func edit(withFrame rect: NSRect, editor textObj: NSText, delegate: Any?, event: NSEvent) {
        cell?.edit(withFrame: rect, in: self, editor: textObj, delegate: delegate, event: event)
    }

    /// Edits the cell in the rectangle with the range selected.
    @objc(selectWithFrame:editor:delegate:start:length:) func select(withFrame rect: NSRect, editor textObj: NSText, delegate: Any?, start selStart: Int, length selLength: Int) {
        cell?.select(withFrame: rect, in: self, editor: textObj, delegate: delegate, start: selStart, length: selLength)
    }

    /// Ends the cell's editing.
    @objc(endEditing:) func endEditing(_ textObj: NSText) {
        cell?.endEditing(textObj)
    }
}
#endif
