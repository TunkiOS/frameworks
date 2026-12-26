#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

@class NSTextAttachmentViewProvider;

NS_ASSUME_NONNULL_BEGIN

// The images are the process's kind, `NSImage` under AppKit and `UIImage`
// under UIKit, and so are the views; the text containers, layout managers and
// locations are those frameworks' too.

/// How a TextKit 2 layout asks an attachment for its picture, its size and its view.
@protocol NSTextAttachmentLayout <NSObject>
/// The picture drawn for the attachment in a rectangle.
- (nullable id)imageForBounds:(CGRect)bounds attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes location:(id)location textContainer:(nullable id)textContainer;
/// The rectangle the attachment takes on its line.
- (CGRect)attachmentBoundsForAttributes:(NSDictionary<NSAttributedStringKey, id> *)attributes location:(id)location textContainer:(nullable id)textContainer proposedLineFragment:(CGRect)proposedLineFragment position:(CGPoint)position;
/// The provider of a view shown for the attachment, or nil to draw its picture.
- (nullable NSTextAttachmentViewProvider *)viewProviderForParentView:(nullable id)parentView location:(id)location textContainer:(nullable id)textContainer;
@end

/// How a TextKit 1 layout asks an attachment for its picture and its size.
@protocol NSTextAttachmentContainer <NSObject>
/// The picture drawn for the attachment in a rectangle.
- (nullable id)imageForBounds:(CGRect)imageBounds textContainer:(nullable id)textContainer characterIndex:(NSUInteger)charIndex;
/// The rectangle the attachment takes on its line.
- (CGRect)attachmentBoundsForTextContainer:(nullable id)textContainer proposedLineFragment:(CGRect)lineFrag glyphPosition:(CGPoint)position characterIndex:(NSUInteger)charIndex;
@end

/// Something shown in attributed text in place of one character: a picture, some data, a file or a view.
@interface NSTextAttachment : NSObject <NSTextAttachmentLayout, NSTextAttachmentContainer, NSSecureCoding>
/// An attachment of some data of a type, both optional.
- (instancetype)initWithData:(nullable NSData *)contentData ofType:(nullable NSString *)uti NS_DESIGNATED_INITIALIZER;
/// An attachment with no data.
- (instancetype)init;
/// An attachment of a file.
- (instancetype)initWithFileWrapper:(nullable NSFileWrapper *)fileWrapper;
/// Reads an attachment from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The attachment's data.
@property (nullable, copy) NSData *contents;
/// The type of the data or the file.
@property (nullable, copy) NSString *fileType;
/// The picture drawn for the attachment.
@property (nullable, strong) id image;
/// The rectangle the attachment takes; zero means the picture's own size.
@property CGRect bounds;
/// The attachment's file: the one set, or one made of the data.
@property (nullable, strong) NSFileWrapper *fileWrapper;
/// The AppKit cell that draws the attachment, made when it is first asked for.
@property (nullable, strong) id attachmentCell;
/// The room left on each side of the attachment on its line.
@property CGFloat lineLayoutPadding;
/// The provider class registered for a file type.
+ (nullable Class)textAttachmentViewProviderClassForFileType:(NSString *)fileType;
/// Registers the provider class whose views show attachments of a file type.
+ (void)registerTextAttachmentViewProviderClass:(Class)textAttachmentViewProviderClass forFileType:(NSString *)fileType;
/// Whether the attachment may be shown by a view.
@property BOOL allowsTextAttachmentView;
/// Whether the attachment is shown by a view.
@property (readonly) BOOL usesTextAttachmentView;
@end

/// The maker of the view that shows an attachment.
@interface NSTextAttachmentViewProvider : NSObject
/// A provider for an attachment at a location in a layout.
- (instancetype)initWithTextAttachment:(NSTextAttachment *)textAttachment parentView:(nullable id)parentView textLayoutManager:(nullable id)textLayoutManager location:(id)location NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The attachment shown; not retained.
@property (readonly, weak, nullable) NSTextAttachment *textAttachment;
/// The layout showing it; not retained.
@property (readonly, weak, nullable) id textLayoutManager;
/// Where the attachment is.
@property (readonly, strong) id location;
/// The view, made by loadView when asked for.
@property (nullable, strong) id view;
/// Makes the view; a subclass overrides it. Nothing is made here.
- (void)loadView;
/// Whether the attachment's bounds follow the view's size.
@property BOOL tracksTextAttachmentViewBounds;
/// The rectangle the attachment takes on its line.
- (CGRect)attachmentBoundsForAttributes:(NSDictionary<NSAttributedStringKey, id> *)attributes location:(id)location textContainer:(nullable id)textContainer proposedLineFragment:(CGRect)proposedLineFragment position:(CGPoint)position;
@end

NS_ASSUME_NONNULL_END
