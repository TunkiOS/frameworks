#import <Foundation/Foundation.h>
#import <AppKit/NSAttributedString.h>
#import <AppKit/NSImage.h>

NS_ASSUME_NONNULL_BEGIN

/// A picture that stands in for one character of attributed text. The
/// character is U+FFFC with this object as its attachment attribute, and
/// drawing the text draws the image in its place, sitting on the baseline
/// unless the bounds move it.
NS_SWIFT_UI_ACTOR
@interface NSTextAttachment : NSObject

/// Makes an attachment with no image.
- (instancetype)init;
/// The picture shown.
@property (nullable, strong) NSImage *image;
/// Where the picture goes relative to the text origin on the baseline, and how big: the zero rectangle means the image's own size sitting on the baseline.
@property NSRect bounds;

@end

/// Making an attributed string of one attachment.
@interface NSAttributedString (NSAttributedStringAttachmentConveniences)

/// A one character string holding the attachment.
+ (NSAttributedString *)attributedStringWithAttachment:(NSTextAttachment *)attachment NS_SWIFT_NAME(attributedString(attachment:));

@end

NS_ASSUME_NONNULL_END
