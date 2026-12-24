#import <UIKit/CIColor+UIKitAdditions.h>
#import <UIKit/CIImage+UIKitAdditions.h>
#import <UIKit/UNNotificationResponse+UIKitAdditions.h>
#import <UIKit/UIColor.h>
#import <UIKit/UIImage.h>

@implementation CIColor (UIKitAdditions)
- (instancetype)initWithColor:(UIColor *)color {
    return [self initWithCGColor:color.CGColor];
}
@end

@implementation CIImage (UIKitAdditions)
- (nullable instancetype)initWithImage:(UIImage *)image {
    return [self initWithImage:image options:nil];
}

// QUIRK: the image's orientation and scale are not applied, whatever the options say (including
// kCIImageApplyOrientationProperty), and no orientation is added to the properties: the extent is
// the bitmap's pixel size and the pixels keep the bitmap's order. An image with no bitmap, one
// backed only by a Core Image image included, gives nil. Observed by a black-box program against
// the system UIKit on Mac Catalyst 27.0, for every orientation at scales 1, 2 and 3; pinned by
// runCoreImageOrientationTests.
- (nullable instancetype)initWithImage:(UIImage *)image options:(nullable NSDictionary<CIImageOption, id> *)options {
    CGImageRef bitmap = image.CGImage;
    if (bitmap == NULL) {
        return nil;
    }
    return [self initWithCGImage:bitmap options:options];
}
@end

@implementation UNNotificationResponse (UIKitAdditions)
- (UIScene *)targetScene {
    return nil;
}
@end
