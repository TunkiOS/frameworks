#import <Foundation/Foundation.h>
#import <CoreImage/CoreImage.h>

@class UIImage;

NS_ASSUME_NONNULL_BEGIN

/// UIKit's additions to Core Image's image.
@interface CIImage (UIKitAdditions)
/// A Core Image image of a UIKit image's bitmap. The image's orientation and scale are not applied.
- (nullable instancetype)initWithImage:(UIImage *)image API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The same, with Core Image options passed on unchanged; the orientation and scale are not
/// applied here either. Nil when the image has no bitmap (one backed only by a Core Image image, say).
- (nullable instancetype)initWithImage:(UIImage *)image options:(nullable NSDictionary<CIImageOption, id> *)options API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END
