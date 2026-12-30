#import <Foundation/Foundation.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSText.h>
#import <AppKit/NSParagraphStyle.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSFont;
@class NSImage;
@class NSView;
@class NSFormatter;
@class NSMenu;
@class NSColor;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, NSControlTint) {
    NSDefaultControlTint = 0,
    NSBlueControlTint = 1,
    NSGraphiteControlTint = 6,
    NSClearControlTint = 7,
};

/// The three values of a two-or-three-state element such as a check box or
/// a menu item with a check mark.
typedef NS_ENUM(NSInteger, NSControlStateValue) {
    /// A dash: some of what the element stands for is on.
    NSControlStateValueMixed = -1,
    /// Off.
    NSControlStateValueOff = 0,
    /// On.
    NSControlStateValueOn = 1,
} NS_SWIFT_NAME(NSControl.StateValue);

/// What a cell shows.
typedef NS_ENUM(NSUInteger, NSCellType) {
    /// Nothing.
    NSNullCellType = 0,
    /// Text.
    NSTextCellType = 1,
    /// A picture.
    NSImageCellType = 2,
} NS_SWIFT_NAME(NSCell.CellType);

/// The size a control is made in. Its font size follows it.
typedef NS_ENUM(NSUInteger, NSControlSize) {
    /// The usual size.
    NSControlSizeRegular = 0,
    /// A smaller size.
    NSControlSizeSmall = 1,
    /// The smallest size.
    NSControlSizeMini = 2,
    /// A size larger than regular.
    NSControlSizeLarge = 3,
    /// The largest size.
    NSControlSizeExtraLarge API_AVAILABLE(macos(26.0)) = 4,
} NS_SWIFT_NAME(NSControl.ControlSize);

/// What a cell is drawn on, so that it can pick a legible color.
typedef NS_ENUM(NSInteger, NSBackgroundStyle) {
    /// The ordinary background.
    NSBackgroundStyleNormal = 0,
    /// A background that is emphasized, such as a selected row.
    NSBackgroundStyleEmphasized = 1,
    /// A raised surface.
    NSBackgroundStyleRaised = 2,
    /// A lowered surface.
    NSBackgroundStyleLowered = 3,
} NS_SWIFT_NAME(NSView.BackgroundStyle);

/// The parts of a button's look that follow its state or its pressed look.
typedef NS_OPTIONS(NSUInteger, NSCellStyleMask) {
    /// Nothing.
    NSNoCellMask NS_SWIFT_NAME(noCell) = 0,
    /// The contents change.
    NSContentsCellMask NS_SWIFT_NAME(contentsCell) = 1,
    /// The button looks pushed in.
    NSPushInCellMask NS_SWIFT_NAME(pushInCell) = 2,
    /// The button's gray level changes.
    NSChangeGrayCellMask NS_SWIFT_NAME(changeGrayCell) = 4,
    /// The button's background changes.
    NSChangeBackgroundCellMask NS_SWIFT_NAME(changeBackgroundCell) = 8,
} NS_SWIFT_NAME(NSCell.StyleMask);

/// The lightweight object that holds what a control shows and how: a value,
/// a font, an image and a handful of flags. A control keeps its values in its
/// cell. This holds the state and its rules; drawing is left to a backend, so
/// there are no sizes or drawing methods here.
NS_SWIFT_UI_ACTOR
@interface NSCell : NSObject

/// Makes a cell that shows nothing: no value, no font, enabled, with the tag -1.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a text cell holding the string, in the 13 point system font.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a cell for the image. With no image the cell shows nothing.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;
/// Makes a cell from an archive: its flags, contents, font, tag and control view.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Archives the cell under the keys initWithCoder: reads.
- (void)encodeWithCoder:(NSCoder *)coder;

/// What the cell shows. Setting an image makes it an image cell; setting a value makes it a text cell.
@property NSCellType type;
/// The value the cell holds: a string, a number or any other object. Setting it makes a copy when the object can be copied.
@property (nullable, copy) id objectValue;
/// The value as text. A formatter, if there is one, turns a non-string value into text; setting text goes through the formatter the other way.
@property (copy) NSString *stringValue;
/// The value as an int; zero if it is not a number.
@property int intValue;
/// The value as an integer.
@property NSInteger integerValue;
/// The value as a float.
@property float floatValue;
/// The value as a double.
@property double doubleValue;
/// The title: the same as the string value for most cells.
@property (copy) NSString *title;
/// The picture, or nil. Setting one makes this an image cell.
@property (nullable, strong) NSImage *image;
/// The font of the text, or nil.
@property (nullable, strong) NSFont *font;
/// How the text lines up.
@property NSTextAlignment alignment;
/// What happens to text that does not fit.
@property NSLineBreakMode lineBreakMode;
/// Whether text wraps to more lines.
@property BOOL wraps;
/// Whether text longer than the cell scrolls.
@property (getter=isScrollable) BOOL scrollable NS_SWIFT_NAME(isScrollable);
/// Whether the cell responds to the user. Yes by default.
@property (getter=isEnabled) BOOL enabled NS_SWIFT_NAME(isEnabled);
/// Whether the user can change the text. Making a cell editable makes it selectable; making it unselectable makes it uneditable.
@property (getter=isEditable) BOOL editable NS_SWIFT_NAME(isEditable);
/// Whether the user can select the text.
@property (getter=isSelectable) BOOL selectable NS_SWIFT_NAME(isSelectable);
/// Whether the cell has a plain border.
@property (getter=isBordered) BOOL bordered NS_SWIFT_NAME(isBordered);
/// Whether the cell has a bezel, a sunken frame.
@property (getter=isBezeled) BOOL bezeled NS_SWIFT_NAME(isBezeled);
/// Whether the action is sent repeatedly while the user tracks the cell.
@property (getter=isContinuous) BOOL continuous NS_SWIFT_NAME(isContinuous);
/// Whether the cell is shown pressed.
@property (getter=isHighlighted) BOOL highlighted NS_SWIFT_NAME(isHighlighted);
/// On, off or mixed. A cell that does not allow the mixed state keeps any nonzero value as on.
@property NSControlStateValue state;
/// Whether the cell may be in the mixed state.
@property BOOL allowsMixedState;
/// The state that follows the current one: off to on to off, or off to mixed to on to off when mixed is allowed.
@property (readonly) NSInteger nextState;
/// Moves the cell to the state that follows its current one.
- (void)setNextState;
/// A number the program may use to tell cells apart; -1 for a plain cell.
@property NSInteger tag;
/// The object the action goes to, or nil to find one along the responder chain. Not retained.
@property (nullable, weak) id target;
/// The action, or nil.
@property (nullable) SEL action;
/// The key equivalent of the cell: empty, unless a subclass has one.
@property (readonly, copy) NSString *keyEquivalent;
/// The size the cell is made in.
@property NSControlSize controlSize;
/// What the cell is on, so it can choose its colors.
@property NSBackgroundStyle backgroundStyle;
/// The object that turns the value to text and back, or nil.
@property (nullable, strong) NSFormatter *formatter;
/// An object the program associates with the cell.
@property (nullable, strong) id representedObject;
/// Whether the cell may not take the keyboard focus.
@property BOOL refusesFirstResponder;
/// Whether the action is sent when editing ends, not only when the user presses return.
@property BOOL sendsActionOnEndEditing;
/// Whether the value is valid for the formatter, if there is one.
@property (readonly) BOOL hasValidObjectValue;
/// Sets which events send the action and returns the old set. The default is the mouse button's release.
- (NSInteger)sendActionOn:(NSEventMask)mask;
/// Compares the string values, ignoring case. Raises if the object is not a cell.
- (NSComparisonResult)compare:(id)otherCell;

/// Called when the mouse goes down in the cell. The default does nothing and answers no.
- (BOOL)startTrackingAt:(NSPoint)startPoint inView:(NSView *)controlView NS_SWIFT_NAME(startTracking(at:in:));
/// Called as the mouse moves while it is down. The default answers whether the cell is continuous.
- (BOOL)continueTracking:(NSPoint)lastPoint at:(NSPoint)currentPoint inView:(NSView *)controlView NS_SWIFT_NAME(continueTracking(last:current:in:));
/// Called when the mouse comes up, or leaves, ending the tracking. The default does nothing.
- (void)stopTracking:(NSPoint)lastPoint at:(NSPoint)stopPoint inView:(NSView *)controlView mouseIsUp:(BOOL)flag NS_SWIFT_NAME(stopTracking(last:current:in:mouseIsUp:));
/// Whether a control should follow the mouse through this cell (highlighting it and acting on release); no unless a subclass says so, as buttons do.
@property (readonly) BOOL _compatTracksMouse;
/// The events that send the action, as the mask sendActionOn: takes, read without changing it.
@property (readonly) NSInteger _compatActionMask;

/// Whether the cell keeps tracking the mouse until it comes up, wherever it goes. No for a plain cell.
@property (readonly, class) BOOL prefersTrackingUntilMouseUp;
/// Whether the cell covers its whole frame when it draws. No for a plain cell.
@property (readonly, getter=isOpaque) BOOL opaque;
/// Sets the value to the sender's int value.
- (void)takeIntValueFrom:(nullable id)sender NS_SWIFT_NAME(takeIntValueFrom(_:));
/// Sets the value to the sender's float value.
- (void)takeFloatValueFrom:(nullable id)sender NS_SWIFT_NAME(takeFloatValueFrom(_:));
/// Sets the value to the sender's double value.
- (void)takeDoubleValueFrom:(nullable id)sender NS_SWIFT_NAME(takeDoubleValueFrom(_:));
/// Sets the value to the sender's string value.
- (void)takeStringValueFrom:(nullable id)sender NS_SWIFT_NAME(takeStringValueFrom(_:));
/// Sets the value to the sender's object value.
- (void)takeObjectValueFrom:(nullable id)sender NS_SWIFT_NAME(takeObjectValueFrom(_:));
/// Sets the value to the sender's integer value.
- (void)takeIntegerValueFrom:(nullable id)sender NS_SWIFT_NAME(takeIntegerValueFrom(_:));
/// One of the cell's settings by its old attribute number; 0 for an attribute the cell does not have.
- (NSInteger)cellAttribute:(NSCellAttribute)parameter;
/// Changes one of the cell's settings by its old attribute number.
- (void)setCellAttribute:(NSCellAttribute)parameter to:(NSInteger)value;
/// Where the image goes in the bounds: centered at its own size where it fits.
- (NSRect)imageRectForBounds:(NSRect)rect;
/// Where the text goes in the bounds: inside the border or bezel.
- (NSRect)titleRectForBounds:(NSRect)rect;
/// The part of the bounds the cell draws its contents in.
- (NSRect)drawingRectForBounds:(NSRect)rect;
/// The smallest size that shows the whole contents, with no limit on the width.
@property (readonly) NSSize cellSize;
/// The size that shows the contents inside the bounds' width, wrapping text that wraps.
- (NSSize)cellSizeForBounds:(NSRect)rect;
/// The color a highlighted cell is filled with; nil for a plain cell.
- (nullable NSColor *)highlightColorWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// Recomputes cached drawing values; a plain cell keeps none.
- (void)calcDrawInfo:(NSRect)rect;
/// Draws the contents: the image, or the text in its font and color.
- (void)drawInteriorWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// Draws the border or bezel and then the contents.
- (void)drawWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// Shows the cell pressed or not, and draws it again.
- (void)highlight:(BOOL)flag withFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// The modifier keys of the mouse-down that started the current tracking; 0 when not tracking.
@property (readonly) NSInteger mouseDownFlags;
/// The delay before a held cell repeats its action, and the time between repeats, in seconds.
- (void)getPeriodicDelay:(float *)delay interval:(float *)interval;
/// Follows the mouse from the event until it comes up (or, without the flag, until it leaves the frame), calling the tracking methods; whether the mouse came up.
- (BOOL)trackMouse:(NSEvent *)event inRect:(NSRect)cellFrame ofView:(NSView *)controlView untilMouseUp:(BOOL)flag NS_SWIFT_NAME(trackMouse(with:in:of:untilMouseUp:));
/// The menu the cell shows on a right click, or nil.
@property (nullable, strong) NSMenu *menu;
/// The menu for an event: the cell's own.
- (nullable NSMenu *)menuForEvent:(NSEvent *)event inRect:(NSRect)cellFrame ofView:(NSView *)view;
/// The menu every cell of the class starts with; nil for a plain cell.
@property (readonly, strong, class, nullable) NSMenu *defaultMenu;
/// The direction the text is written in; natural by default.
@property NSWritingDirection baseWritingDirection;
/// Whether editing the text can be undone. Yes by default.
@property BOOL allowsUndo;
/// Whether the last line that fits ends in an ellipsis when the text is cut off.
@property BOOL truncatesLastVisibleLine;
/// Whether the cell is laid out left to right or right to left.
@property NSUserInterfaceLayoutDirection userInterfaceLayoutDirection;
/// Whether the text stays on one line while it is edited.
@property BOOL usesSingleLineMode;
/// Whether the cell can become the first responder: when it is enabled and does not refuse.
@property (readonly) BOOL acceptsFirstResponder;
/// Whether the cell draws its keyboard focus ring.
@property BOOL showsFirstResponder;
/// Sends the action as if the user clicked the cell, highlighting it for the moment.
- (void)performClick:(nullable id)sender;
/// How the focus ring is drawn.
@property NSFocusRingType focusRingType;
/// The focus ring type every cell of the class starts with.
@property (readonly, class) NSFocusRingType defaultFocusRingType;
/// Draws the shape the focus ring follows: nothing for a plain cell.
- (void)drawFocusRingMaskWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// The bounds of the focus ring's shape; empty for a plain cell.
- (NSRect)focusRingMaskBoundsForFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// Whether the cell wants to hear about marked text while it is edited. No.
@property (readonly) BOOL wantsNotificationForMarkedText;
/// The value as attributed text: an attributed value as it is, else the text in the cell's font, color and alignment.
@property (copy) NSAttributedString *attributedStringValue;
/// Whether the user may change the text's attributes while editing.
@property BOOL allowsEditingTextAttributes;
/// Whether the user may put pictures into the text while editing.
@property BOOL importsGraphics;
/// What a mouse event at a point in the frame reaches: the content, editable text or a part that tracks.
- (NSCellHitResult)hitTestForEvent:(NSEvent *)event inRect:(NSRect)cellFrame ofView:(NSView *)controlView;
/// The frame that would show text cut off by the cell's frame; empty when nothing is cut off or the cell does not expand.
- (NSRect)expansionFrameWithFrame:(NSRect)cellFrame inView:(NSView *)view;
/// Draws the cell in its expansion frame.
- (void)drawWithExpansionFrame:(NSRect)cellFrame inView:(NSView *)view;
/// The background style of what the cell draws inside its border.
@property (readonly) NSBackgroundStyle interiorBackgroundStyle;
/// The tint of the control's parts.
@property NSControlTint controlTint;
/// Makes another cell of the same class with the same values.
- (id)copyWithZone:(nullable NSZone *)zone;

/// A string of the bullet character as long as the string given, as a secure field shows it.
+ (NSString *)_bulletStringForString:(NSString *)string bulletCharacter:(unichar)bulletChar;
/// Gives the view an I-beam cursor over the text of a cell that edits or selects text.
- (void)resetCursorRect:(NSRect)cellFrame inView:(NSView *)controlView;
/// The text view the cell edits with in the view, or nil to use the window's.
- (nullable NSTextView *)fieldEditorForView:(NSView *)controlView API_AVAILABLE(macos(10.6));
/// The parts of the image a drag of the cell shows: its image and its text.
- (NSArray<NSDraggingImageComponent *> *)draggingImageComponentsWithFrame:(NSRect)frame inView:(NSView *)view API_AVAILABLE(macos(10.7));

@end

/// The interfaces cells had before formatters, and mnemonics, which macOS does not use.
@interface NSCell (NSDeprecated)
/// The kind of number the cell accepts, set through its formatter.
- (NSInteger)entryType API_DEPRECATED("", macos(10.0,10.0));
/// Sets the kind of number the cell accepts by giving it a number formatter.
- (void)setEntryType:(NSInteger)type API_DEPRECATED("", macos(10.0,10.0));
/// Whether the formatter, if any, reads the string as a value.
- (BOOL)isEntryAcceptable:(NSString *)string API_DEPRECATED("", macos(10.0,10.0));
/// Gives the cell a number formatter with the digits given.
- (void)setFloatingPointFormat:(BOOL)autoRange left:(NSUInteger)leftDigits right:(NSUInteger)rightDigits API_DEPRECATED("", macos(10.0,10.0));
/// Does nothing: macOS does not use mnemonics.
- (void)setMnemonicLocation:(NSUInteger)location API_DEPRECATED("", macos(10.0,10.8));
/// Always NSNotFound.
- (NSUInteger)mnemonicLocation API_DEPRECATED("", macos(10.0,10.8));
/// Always empty.
- (NSString *)mnemonic API_DEPRECATED("", macos(10.0,10.8));
/// Sets the title with the first ampersand taken out.
- (void)setTitleWithMnemonic:(NSString *)stringWithAmpersand API_DEPRECATED("", macos(10.0,10.8));
@end

/// References the system declares as not retained (assign, unsafe_unretained or weak). Here each
/// reads nil once its object is gone, where an assign reference of the system would dangle.
@interface NSCell (UnretainedReferences)

/// The control the cell is in, or nil. Not retained.
@property (nullable, assign) NSView *controlView;

@end

NS_ASSUME_NONNULL_END
