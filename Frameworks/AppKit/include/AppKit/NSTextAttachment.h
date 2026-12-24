#import <Foundation/Foundation.h>
#import <AppKit/NSAttributedString.h>
#import <AppKit/NSImage.h>
#import <AppKit/NSTextAttachmentCell.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// A picture that stands in for one character of attributed text. The
/// character is U+FFFC with this object as its attachment attribute, and
/// drawing the text draws the image in its place, sitting on the baseline
/// unless the bounds move it.
NS_SWIFT_UI_ACTOR
@interface NSTextAttachment : NSObject <NSSecureCoding>

/// Reads an attachment from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Makes an attachment with no image.
- (instancetype)init;
/// The picture shown.
@property (nullable, strong) NSImage *image;
/// Where the picture goes relative to the text origin on the baseline, and how big: the zero rectangle means the image's own size sitting on the baseline.
@property NSRect bounds;
/// An attachment of data of a type, such as "public.png".
- (instancetype)initWithData:(nullable NSData *)contentData ofType:(nullable NSString *)uti;
/// An attachment of a file's contents.
- (instancetype)initWithFileWrapper:(nullable NSFileWrapper *)fileWrapper;
/// The data, if the attachment was made from data.
@property (copy, nullable) NSData *contents;
/// The type of the data or file.
@property (copy, nullable) NSString *fileType;
/// The file wrapper: the one given, or one made of the data.
@property (strong, nullable) NSFileWrapper *fileWrapper;
/// The cell that draws the attachment: made the first time it is asked for, and forgotten when the image changes.
@property (strong, nullable) id<NSTextAttachmentCell> attachmentCell;
/// The space beside the attachment on its line.
@property CGFloat lineLayoutPadding;
/// The view provider class registered for the file type; nil when none is.
+ (nullable Class)textAttachmentViewProviderClassForFileType:(NSString *)fileType API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Registers the view provider class for attachments of the file type, in place of any registered before.
+ (void)registerTextAttachmentViewProviderClass:(Class)textAttachmentViewProviderClass forFileType:(NSString *)fileType API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether a view may stand in for the attachment.
@property BOOL allowsTextAttachmentView;
/// Whether a view stands in for the attachment.
@property (readonly) BOOL usesTextAttachmentView;

@end

/// Making an attributed string of one attachment.
@interface NSAttributedString (NSAttributedStringAttachmentConveniences)

/// A one character string holding the attachment.
+ (NSAttributedString *)attributedStringWithAttachment:(NSTextAttachment *)attachment NS_SWIFT_NAME(attributedString(attachment:));

@end

#endif

NS_ASSUME_NONNULL_END
