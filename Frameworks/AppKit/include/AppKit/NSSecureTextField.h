#import <AppKit/NSTextField.h>
#import <AppKit/NSTextFieldCell.h>

NS_ASSUME_NONNULL_BEGIN

/// A text field for a password: its text is shown as bullets, and its field
/// editor, a separate one of the window's, gives nothing to the pasteboard.
NS_SWIFT_UI_ACTOR
@interface NSSecureTextField : NSTextField
@end

/// The cell of a secure text field.
NS_SWIFT_UI_ACTOR
@interface NSSecureTextFieldCell : NSTextFieldCell
/// Whether a bullet stands for each character; otherwise nothing is shown.
@property BOOL echosBullets;
@end

NS_ASSUME_NONNULL_END
