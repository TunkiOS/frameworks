#import <AppKit/NSImageRep.h>

@class CIImage;

NS_ASSUME_NONNULL_BEGIN

/// A Core Image image as an image representation, rendered when drawn.
@interface NSCIImageRep : NSImageRep
/// A representation of the image, sized to its extent.
- (instancetype)initWithCIImage:(CIImage *)image;
/// The image given.
@property (readonly, strong) CIImage *CIImage;
@end

/// Making a Core Image representation.
@interface NSCIImageRep (NSCIImageRepFactory)
/// A representation of the image.
+ (instancetype)imageRepWithCIImage:(CIImage *)image;
@end

NS_ASSUME_NONNULL_END
