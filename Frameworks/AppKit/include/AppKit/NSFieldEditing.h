#import <Foundation/Foundation.h>
#import <AppKit/NSCell.h>
#import <AppKit/NSControl.h>
#import <AppKit/NSText.h>
#import <AppKit/NSWindow.h>

NS_ASSUME_NONNULL_BEGIN

/// The field editor: one text view per window that edits whichever text
/// field has the keyboard focus. A field that becomes first responder puts
/// the editor over its cell's text and hands the focus to it; the editor
/// tells the field, its delegate, of the changes and of the end of editing.
@interface NSWindow (NSFieldEditing)

/// The window's field editor for the object: the delegate's
/// `windowWillReturnFieldEditor:toObject:` answer if it gives one, else the
/// window's shared editor (a separate one for secure text fields), made when
/// `createFlag` is yes and it does not exist yet.
- (nullable NSText *)fieldEditor:(BOOL)createFlag forObject:(nullable id)object;
/// Ends the field editor's editing, whatever its delegate would answer: the
/// object being edited (or any, for nil) hears that editing ended and the
/// window becomes its own first responder.
- (void)endEditingFor:(nullable id)object;

@end

/// A text cell's part in editing: it sets up a field editor to look like
/// itself and puts it over its text in the control.
@interface NSCell (NSFieldEditing)

/// Gives the editor the cell's font, alignment, color, and flags; returns the editor.
- (NSText *)setUpFieldEditorAttributes:(NSText *)textObj;
/// Puts the editor over the rectangle of the control view with the cell's text,
/// the insertion point at the start, and makes it first responder. Only a text cell edits.
- (void)editWithFrame:(NSRect)rect inView:(NSView *)controlView editor:(NSText *)textObj delegate:(nullable id)delegate event:(nullable NSEvent *)event;
/// As editing, with the range of characters given selected.
- (void)selectWithFrame:(NSRect)rect inView:(NSView *)controlView editor:(NSText *)textObj delegate:(nullable id)delegate start:(NSInteger)selStart length:(NSInteger)selLength;
/// Takes the editor out of the view, empties it and drops its delegate.
- (void)endEditing:(NSText *)textObj;

@end

/// The editing of a control's cell through a field editor.
@interface NSControl (NSFieldEditing)

/// The editor editing the control: the window's first responder when it is a
/// field editor whose delegate is the control, else nil.
- (nullable NSText *)currentEditor;
/// Edits the cell in the rectangle with the editor.
- (void)editWithFrame:(NSRect)rect editor:(NSText *)textObj delegate:(nullable id)delegate event:(NSEvent *)event;
/// Edits the cell in the rectangle with the editor, the range given selected.
- (void)selectWithFrame:(NSRect)rect editor:(NSText *)textObj delegate:(nullable id)delegate start:(NSInteger)selStart length:(NSInteger)selLength;
/// Ends the cell's editing with the editor.
- (void)endEditing:(NSText *)textObj;

@end

NS_ASSUME_NONNULL_END
