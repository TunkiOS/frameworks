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
