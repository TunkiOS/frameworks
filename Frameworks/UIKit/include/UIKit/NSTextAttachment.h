#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextContainer, NSTextLayoutManager, NSTextAttachmentViewProvider, UIImage, UIView;
@protocol NSTextLocation;

/// How a TextKit 2 layout asks an attachment for its picture, its size and its view.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0))
@protocol NSTextAttachmentLayout <NSObject>
/// The picture drawn for the attachment in a rectangle.
- (nullable UIImage *)imageForBounds:(CGRect)bounds attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes location:(id <NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer;
/// The rectangle the attachment takes on its line.
- (CGRect)attachmentBoundsForAttributes:(NSDictionary<NSAttributedStringKey, id> *)attributes location:(id <NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer proposedLineFragment:(CGRect)proposedLineFragment position:(CGPoint)position;
/// The provider of a view shown for the attachment, or nil to draw its picture.
- (nullable NSTextAttachmentViewProvider *)viewProviderForParentView:(nullable UIView *)parentView location:(id <NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer API_UNAVAILABLE(watchos);
@end

/// How a TextKit 1 layout asks an attachment for its picture and its size.
API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol NSTextAttachmentContainer <NSObject>
/// The picture drawn for the attachment in a rectangle.
- (nullable UIImage *)imageForBounds:(CGRect)imageBounds textContainer:(nullable NSTextContainer *)textContainer characterIndex:(NSUInteger)charIndex;
/// The rectangle the attachment takes on its line.
- (CGRect)attachmentBoundsForTextContainer:(nullable NSTextContainer *)textContainer proposedLineFragment:(CGRect)lineFrag glyphPosition:(CGPoint)position characterIndex:(NSUInteger)charIndex;
@end

/// Something shown in attributed text in place of one character: a picture, some data, or a view.
API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface NSTextAttachment : NSObject <NSTextAttachmentLayout, NSTextAttachmentContainer, NSSecureCoding>
/// An attachment of some data of a type, both optional.
- (instancetype)initWithData:(nullable NSData *)contentData ofType:(nullable NSString *)uti NS_DESIGNATED_INITIALIZER;
/// An attachment with no data.
- (instancetype)init;
/// Reads an attachment from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The attachment's data.
@property (nullable, copy, nonatomic) NSData *contents;
/// The type of the data.
@property (nullable, copy, nonatomic) NSString *fileType;
/// The picture drawn for the attachment.
@property (nullable, strong, nonatomic) UIImage *image;
/// The rectangle the attachment takes; zero means the picture's own size.
@property (nonatomic) CGRect bounds;
/// The attachment's file.
@property (nullable, strong, nonatomic) NSFileWrapper *fileWrapper;
/// The room left on each side of the attachment on its line.
@property CGFloat lineLayoutPadding API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// The provider class registered for a file type.
+ (nullable Class)textAttachmentViewProviderClassForFileType:(NSString *)fileType API_UNAVAILABLE(watchos) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// Registers the provider class whose views show attachments of a file type.
+ (void)registerTextAttachmentViewProviderClass:(Class)textAttachmentViewProviderClass forFileType:(NSString *)fileType API_UNAVAILABLE(watchos) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// Whether the attachment may be shown by a view; YES at first.
@property BOOL allowsTextAttachmentView API_UNAVAILABLE(watchos) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// Whether the attachment is shown by a view.
@property (readonly) BOOL usesTextAttachmentView API_UNAVAILABLE(watchos) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
@end

/// The factory of picture attachments.
@interface NSTextAttachment (NSTextAttachmentFactories)
/// An attachment showing a picture.
+ (NSTextAttachment *)textAttachmentWithImage:(UIImage *)image API_AVAILABLE(macos(13.0), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
@end

/// Attributed strings of one attachment.
@interface NSAttributedString (NSAttributedStringAttachmentConveniences)
/// A string of the attachment character, carrying the attachment.
+ (NSAttributedString *)attributedStringWithAttachment:(NSTextAttachment *)attachment API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// A string of the attachment character, carrying the attachment and other attributes.
+ (instancetype)attributedStringWithAttachment:(NSTextAttachment *)attachment attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
@end

/// Whether attributed text holds attachments.
@interface NSAttributedString (NSAttributedStringAttachmentQueries)
/// Whether any character of a range carries an attachment.
- (BOOL)containsAttachmentsInRange:(NSRange)range API_AVAILABLE(ios(9.0), macCatalyst(13.1));
@end

/// The maker of the view that shows an attachment.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextAttachmentViewProvider : NSObject
/// A provider for an attachment at a location in a layout.
- (instancetype)initWithTextAttachment:(NSTextAttachment *)textAttachment parentView:(nullable UIView *)parentView textLayoutManager:(nullable NSTextLayoutManager *)textLayoutManager location:(id <NSTextLocation>)location NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The attachment shown; not retained.
@property (readonly, weak) NSTextAttachment *textAttachment;
/// The layout showing it; not retained.
@property (readonly, weak, nullable) NSTextLayoutManager *textLayoutManager;
/// Where the attachment is.
@property (readonly, strong) id <NSTextLocation> location;
/// The view, made by loadView when asked for.
@property (nullable, strong) UIView *view;
/// Makes the view; a subclass overrides it. Nothing is made here.
- (void)loadView;
/// Whether the attachment's bounds follow the view's size; NO at first.
@property BOOL tracksTextAttachmentViewBounds;
/// The rectangle the attachment takes on its line: the attachment's own bounds.
- (CGRect)attachmentBoundsForAttributes:(NSDictionary<NSAttributedStringKey, id> *)attributes location:(id <NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer proposedLineFragment:(CGRect)proposedLineFragment position:(CGPoint)position;
@end

/// Making an attributed string's attributes consistent after it changed.
@interface NSMutableAttributedString (NSAttributedStringAttributeFixing)
/// Gives every character in a range without a font the default font, and takes the attachment attribute off
/// characters other than the attachment character.
- (void)fixAttributesInRange:(NSRange)range API_AVAILABLE(ios(7.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END
