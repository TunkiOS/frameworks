#import <Foundation/Foundation.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSText.h>
#import <AppKit/NSParagraphStyle.h>

@class NSFont;
@class NSImage;
@class NSView;
@class NSFormatter;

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
/// The control the cell is in, or nil. Not retained.
@property (nullable, weak) NSView *controlView;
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

@end

NS_ASSUME_NONNULL_END
