#import <Foundation/Foundation.h>
#import <AppKit/NSView.h>
#import <AppKit/NSCell.h>

@class NSFont;
@class NSFormatter;
@class NSText;

NS_ASSUME_NONNULL_BEGIN

/// A view that sends an action to a target when the user acts on it: the base
/// of buttons, fields and sliders. It keeps its value, font and other settings
/// in its cell; a control with no cell keeps them itself. It tracks the mouse
/// as events arrive, and does not draw.
NS_SWIFT_UI_ACTOR
@interface NSControl : NSView

/// Makes a control with the frame and no cell.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a control with an empty frame and no cell.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a control from an archive: the view, its cell, and whether it is enabled.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The cell the control keeps its values in, or nil. Setting a cell makes this its control view.
@property (nullable, strong) NSCell *cell;
/// The class of cell a new control of this class makes for itself, or nil for none: NSButtonCell for a button, NSTextFieldCell for a text field.
@property (class, nullable) Class cellClass;
/// The cell of the selection; the cell itself here.
- (nullable NSCell *)selectedCell;
/// The tag of the selected cell, or -1 if there is none; the control's own here.
- (NSInteger)selectedTag;

/// The object the action goes to, or nil to find one along the responder chain. Not retained.
@property (nullable, weak) id target;
/// The action, or nil.
@property (nullable) SEL action;
/// A number the program may use to tell controls apart; 0 unless set.
@property NSInteger tag;
/// Starts following the mouse if the cell asks for it (a button's does), showing the control pressed. Otherwise the event goes up the responder chain.
- (void)mouseDown:(NSEvent *)event NS_SWIFT_NAME(mouseDown(with:));
/// While following the mouse, shows the control pressed as long as the pointer is inside it.
- (void)mouseDragged:(NSEvent *)event NS_SWIFT_NAME(mouseDragged(with:));
/// Ends following the mouse. A release inside clicks the control.
- (void)mouseUp:(NSEvent *)event NS_SWIFT_NAME(mouseUp(with:));
/// Whether the control responds to the user. Yes by default. A disabled control still sends an action when told to.
@property (getter=isEnabled) BOOL enabled NS_SWIFT_NAME(isEnabled);
/// Whether the control is shown pressed.
@property (getter=isHighlighted) BOOL highlighted NS_SWIFT_NAME(isHighlighted);
/// Whether the action is sent repeatedly while the user drags.
@property (getter=isContinuous) BOOL continuous NS_SWIFT_NAME(isContinuous);
/// Whether the control may not take the keyboard focus.
@property BOOL refusesFirstResponder;
/// Whether the control ignores the second click of a double click.
@property BOOL ignoresMultiClick;

/// The value as any object: a string, a number, or what a formatter parsed. Setting nil clears it.
@property (nullable, copy) id objectValue;
/// The value as text. Numbers are shown with grouping and no more digits than they need; with a formatter, text is parsed to a value and a value formatted back.
@property (copy) NSString *stringValue;
/// The value as an int, from a number or from the leading digits of text; zero if neither.
@property int intValue;
/// The value as an integer.
@property NSInteger integerValue;
/// The value as a float.
@property float floatValue;
/// The value as a double.
@property double doubleValue;
/// Sets the object value from the sender's.
- (void)takeObjectValueFrom:(nullable id)sender NS_SWIFT_NAME(takeObjectValueFrom(_:));
/// Sets the string value from the sender's.
- (void)takeStringValueFrom:(nullable id)sender NS_SWIFT_NAME(takeStringValueFrom(_:));
/// Sets the int value from the sender's.
- (void)takeIntValueFrom:(nullable id)sender NS_SWIFT_NAME(takeIntValueFrom(_:));
/// Sets the integer value from the sender's.
- (void)takeIntegerValueFrom:(nullable id)sender NS_SWIFT_NAME(takeIntegerValueFrom(_:));
/// Sets the float value from the sender's.
- (void)takeFloatValueFrom:(nullable id)sender NS_SWIFT_NAME(takeFloatValueFrom(_:));
/// Sets the double value from the sender's.
- (void)takeDoubleValueFrom:(nullable id)sender NS_SWIFT_NAME(takeDoubleValueFrom(_:));

/// The font of the control's text, or nil.
@property (nullable, copy) NSFont *font;
/// How the text lines up.
@property NSTextAlignment alignment;
/// What happens to text that does not fit.
@property NSLineBreakMode lineBreakMode;
/// The size the control is made in.
@property NSControlSize controlSize;
/// The object that turns the value to text and back, or nil.
@property (nullable, strong) NSFormatter *formatter;

/// Sends the action to the target, or along the responder chain if there is no target, through the application; whether anything handled it. A nil action sends nothing. This does not look at whether the control is enabled.
- (BOOL)sendAction:(nullable SEL)action to:(nullable id)target;
/// Sets which mouse events send the action and returns the old set. A new control sends on the release of the left button.
- (NSInteger)sendActionOn:(NSEventMask)mask;
/// Acts as though the user had clicked: shows the control pressed, and sends the action. Does nothing if there is no cell or the control is disabled.
- (void)performClick:(nullable id)sender;
/// A control takes the keyboard focus when it is enabled and does not refuse it.
@property (readonly) BOOL acceptsFirstResponder;
/// Ends editing and discards the edits; whether the control was editing. A control that does not edit answers no.
- (BOOL)abortEditing;
/// Applies what the user has typed to the value. A control that does not edit does nothing.
- (void)validateEditing;

/// The value as attributed text, through the cell.
@property (copy) NSAttributedString *attributedStringValue;
/// The size that fits the cell's contents within the size given: the cell's own size.
- (NSSize)sizeThatFits:(NSSize)size;
/// Resizes the control to the size of its cell's contents.
- (void)sizeToFit;
/// Whether the text stays on one line while it is edited, through the cell.
@property BOOL usesSingleLineMode;
/// The direction the text is written in, through the cell.
@property NSWritingDirection baseWritingDirection;
/// Whether text cut off by the control is shown whole in a tool tip.
@property BOOL allowsExpansionToolTips;
/// The frame that would show cut off text whole; empty when nothing is cut off.
- (NSRect)expansionFrameWithFrame:(NSRect)contentFrame;
/// Draws the cell in the expansion frame.
- (void)drawWithExpansionFrame:(NSRect)contentFrame inView:(NSView *)view;
/// Recomputes the cell's drawing values.
- (void)calcSize;
/// Marks the control for drawing after a cell changed.
- (void)updateCell:(NSCell *)cell;
/// Marks the control for drawing after the inside of a cell changed.
- (void)updateCellInside:(NSCell *)cell NS_SWIFT_NAME(updateCellInside(_:));
/// Draws the inside of a cell again.
- (void)drawCellInside:(NSCell *)cell NS_SWIFT_NAME(drawCellInside(_:));
/// Draws a cell again.
- (void)drawCell:(NSCell *)cell;
/// Selects the cell when it is the control's own, and draws it again.
- (void)selectCell:(NSCell *)cell;
/// Marks the whole control for drawing.
- (void)setNeedsDisplay;
/// Notes that a cell's size changed.
- (void)invalidateIntrinsicContentSizeForCell:(NSCell *)cell;
/// Draws the cell in the bounds.
- (void)drawRect:(NSRect)dirtyRect NS_SWIFT_NAME(draw(_:));


@end

@interface NSControl (NSDeprecated)
/// Gives the cell a number formatter with the digits given.
- (void)setFloatingPointFormat:(BOOL)autoRange left:(NSUInteger)leftDigits right:(NSUInteger)rightDigits API_DEPRECATED("", macos(10.0,10.0));
@end

@interface NSControl (NSControlEvents)
/// Sends the action to the target whenever one of the events happens, besides the control's own target and action. A nil target sends it along the responder chain; the target is not retained.
- (void)addTarget:(nullable id)target action:(SEL)action forControlEvents:(NSControlEvents)controlEvents API_AVAILABLE(macos(11.0));
/// Stops sending the action to the target for the events; a nil action stops all of the target's actions for them.
- (void)removeTarget:(nullable id)target action:(nullable SEL)action forControlEvents:(NSControlEvents)controlEvents API_AVAILABLE(macos(11.0));
@end

NS_ASSUME_NONNULL_END
