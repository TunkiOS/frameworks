#import <Foundation/Foundation.h>
#import <AppKit/NSActionCell.h>

@class NSColor;

NS_ASSUME_NONNULL_BEGIN

/// How the bezel of a text field is shaped.
typedef NS_ENUM(NSUInteger, NSTextFieldBezelStyle) {
    /// A square bezel.
    NSTextFieldSquareBezel = 0,
    /// Rounded ends.
    NSTextFieldRoundedBezel = 1,
} NS_SWIFT_NAME(NSTextField.BezelStyle);

/// The cell of a text field: the color of its text and background, whether it
/// draws the background, the placeholder, and the bezel style. A plain one is
/// not editable, is not selectable, and holds the string "Field".
NS_SWIFT_UI_ACTOR
@interface NSTextFieldCell : NSActionCell

/// Makes a cell holding the string "Field", in the 13 point system font.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a cell holding the string.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a cell for the image.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;
/// Makes a text field cell from an archive, with its colors, background and placeholder.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The color of the text: the system's control text color unless set.
@property (nullable, copy) NSColor *textColor API_UNAVAILABLE(macCatalyst);
/// The color of the background: the system's text background color unless set.
@property (nullable, copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Whether the background is drawn.
@property BOOL drawsBackground;
/// Text shown in gray while the cell is empty, or nil.
@property (nullable, copy) NSString *placeholderString;
/// How the bezel is shaped, when the cell has one.
@property NSTextFieldBezelStyle bezelStyle;

/// Text shown while the cell is empty, with its own attributes, or nil.
@property (nullable, copy) NSAttributedString *placeholderAttributedString;
/// The locales whose input sources may be used while editing, or nil for any.
@property (nullable, copy) NSArray<NSString *> *allowedInputSourceLocales;
/// Sets whether the field editor reports changes while text is still being composed; kept by the cell.
- (void)setWantsNotificationForMarkedText:(BOOL)flag API_AVAILABLE(macos(10.5));
@end

/// How a text field cell sets up the editor of its field, declared apart
/// because it overrides a method of the cell's field editing.
@interface NSTextFieldCell (NSTextFieldCellFieldEditing)
/// Sets the editor up as the cell's own: its font and alignment, its text color, and its background when it draws one.
- (NSText *)setUpFieldEditorAttributes:(NSText *)textObj;
@end

NS_ASSUME_NONNULL_END
