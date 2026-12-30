#import <Foundation/Foundation.h>
#import <AppKit/NSAttributedString.h>
#import <AppKit/NSImage.h>
#import <AppKit/NSTextAttachmentCell.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

@class NSTextContainer, NSTextAttachmentViewProvider, NSView;
@protocol NSTextLocation;

/// What a text layout asks of an attachment: its picture, the room it
/// takes on a line, and the view that may stand in for it.
@protocol NSTextAttachmentLayout <NSObject>
/// The picture drawn for the attachment in the bounds, at a place in the text of a container.
- (nullable NSImage *)imageForBounds:(CGRect)bounds attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes location:(id <NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer;
/// The rectangle the attachment takes on its line, given the line fragment proposed and where on it the attachment starts.
- (CGRect)attachmentBoundsForAttributes:(NSDictionary<NSAttributedStringKey, id> *)attributes location:(id <NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer proposedLineFragment:(CGRect)proposedLineFragment position:(CGPoint)position;
/// The provider of the view shown for the attachment under a parent view; nil to draw the picture.
- (nullable NSTextAttachmentViewProvider *)viewProviderForParentView:(nullable NSView *)parentView location:(id <NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer;
@end

/// A picture that stands in for one character of attributed text. The
/// character is U+FFFC with this object as its attachment attribute, and
/// drawing the text draws the image in its place, sitting on the baseline
/// unless the bounds move it.
NS_SWIFT_UI_ACTOR
@interface NSTextAttachment : NSObject <NSTextAttachmentLayout, NSSecureCoding>

/// An attachment of data of a type, such as "public.png".
- (instancetype)initWithData:(nullable NSData *)contentData ofType:(nullable NSString *)uti NS_DESIGNATED_INITIALIZER API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// An attachment of a file's contents.
- (instancetype)initWithFileWrapper:(nullable NSFileWrapper *)fileWrapper;
/// The data, if the attachment was made from data.
@property (nullable, copy) NSData *contents API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The type of the data or file.
@property (nullable, copy) NSString *fileType API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The picture shown.
@property (nullable, strong) NSImage *image API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Where the picture goes relative to the text origin on the baseline, and how big: the zero rectangle means the image's own size sitting on the baseline.
@property CGRect bounds API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The file wrapper: the one given, or one made of the data.
@property (nullable, strong) NSFileWrapper *fileWrapper;
/// The cell that draws the attachment: made the first time it is asked for, and forgotten when the image changes.
@property (nullable, strong) id <NSTextAttachmentCell> attachmentCell API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
/// The space beside the attachment on its line.
@property CGFloat lineLayoutPadding API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The view provider class registered for the file type; nil when none is.
+ (nullable Class)textAttachmentViewProviderClassForFileType:(NSString *)fileType API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Registers the view provider class for attachments of the file type, in place of any registered before.
+ (void)registerTextAttachmentViewProviderClass:(Class)textAttachmentViewProviderClass forFileType:(NSString *)fileType API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether a view may stand in for the attachment.
@property BOOL allowsTextAttachmentView API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether a view stands in for the attachment.
@property (readonly) BOOL usesTextAttachmentView API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);

@end

/// Making an attributed string of one attachment.
@interface NSAttributedString (NSAttributedStringAttachmentConveniences)

/// A one character string holding the attachment.
+ (NSAttributedString *)attributedStringWithAttachment:(NSTextAttachment *)attachment NS_SWIFT_NAME(attributedString(attachment:));

@end

#endif

NS_ASSUME_NONNULL_END
