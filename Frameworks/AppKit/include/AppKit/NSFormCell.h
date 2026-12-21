#import <Foundation/Foundation.h>
#import <AppKit/NSActionCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSAttributedString;
@class NSFont;

NS_ASSUME_NONNULL_BEGIN

/// A cell of a form: a title on the left and an editable, bezeled field
/// after it. The cell's value is the field's text; the title is kept apart.
NS_SWIFT_UI_ACTOR
@interface NSFormCell : NSActionCell

/// Makes a form cell with the title and an empty field.
- (instancetype)initTextCell:(nullable NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a form cell from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The width the title takes in a cell of the size.
- (CGFloat)titleWidth:(NSSize)size;
/// The width the title takes: its text and a margin unless set.
@property CGFloat titleWidth;
/// The title shown before the field.
@property (copy) NSString *title;
/// The title's font.
@property (strong) NSFont *titleFont;
/// The text the empty field shows, or nil.
@property (copy, nullable) NSString *placeholderString;
/// The attributed text the empty field shows, or nil.
@property (copy, nullable) NSAttributedString *placeholderAttributedString;
/// How the title is aligned in its width.
@property NSTextAlignment titleAlignment;
/// The writing direction of the title.
@property NSWritingDirection titleBaseWritingDirection;
/// The width the field would like for layout, or -1 for none.
@property CGFloat preferredTextFieldWidth;
/// The title with its font and alignment.
@property (copy) NSAttributedString *attributedTitle;
/// Whether the cell covers its frame: a bezeled cell with no title does.
@property (getter=isOpaque, readonly) BOOL opaque;

@end

@interface NSFormCell (NSDeprecated)
/// Sets the title with the first ampersand taken out.
- (void)setTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand API_DEPRECATED("", macos(10.0,10.8));
@end

NS_ASSUME_NONNULL_END
