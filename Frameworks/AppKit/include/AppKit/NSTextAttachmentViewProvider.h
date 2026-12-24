#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// Gives the view that shows an attachment in TextKit 2. Programs subclass
/// it and make the view in `loadView`.
API_UNAVAILABLE(macCatalyst) @interface NSTextAttachmentViewProvider : NSObject
/// Makes a provider for the attachment at the location.
- (nonnull instancetype)initWithTextAttachment:(nonnull NSTextAttachment *)textAttachment parentView:(nullable NSView *)parentView textLayoutManager:(nullable NSTextLayoutManager *)textLayoutManager location:(nonnull id<NSTextLocation>)location NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The attachment, not retained.
@property(readonly, weak) NSTextAttachment * _Nullable textAttachment API_UNAVAILABLE(macCatalyst);
/// The layout manager, not retained.
@property(readonly, weak, nullable) NSTextLayoutManager *textLayoutManager API_UNAVAILABLE(macCatalyst);
/// Where the attachment is.
@property(readonly, strong) id<NSTextLocation> _Nonnull location API_UNAVAILABLE(macCatalyst);
/// The view; nil until a subclass makes one.
@property(strong, nullable) NSView *view API_UNAVAILABLE(macCatalyst);
/// Makes the view: nothing here, for subclasses to fill in.
- (void)loadView API_UNAVAILABLE(macCatalyst);
/// Whether the attachment takes the bounds of the view; no to begin with.
@property BOOL tracksTextAttachmentViewBounds API_UNAVAILABLE(macCatalyst);
/// The bounds of the attachment: the view's when tracked, zero otherwise.
- (CGRect)attachmentBoundsForAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes location:(nonnull id<NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer proposedLineFragment:(CGRect)proposedLineFragment position:(CGPoint)position NS_SWIFT_NAME(attachmentBounds(for:location:textContainer:proposedLineFragment:position:)) API_UNAVAILABLE(macCatalyst);
@end

#endif

NS_ASSUME_NONNULL_END
