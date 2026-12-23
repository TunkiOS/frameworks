#import <UIKit/UIKit.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@implementation UIColor (UIColorLegacyBackgrounds)

+ (UIColor *)scrollViewTexturedBackgroundColor {
    return [UIColor colorWithRed:111.0 / 255 green:113.0 / 255 blue:121.0 / 255 alpha:1];
}

+ (UIColor *)underPageBackgroundColor {
    return [UIColor colorWithRed:181.0 / 255 green:183.0 / 255 blue:189.0 / 255 alpha:1];
}

+ (UIColor *)viewFlipsideBackgroundColor {
    return [UIColor colorWithRed:31.0 / 255 green:33.0 / 255 blue:36.0 / 255 alpha:1];
}

@end

#pragma clang diagnostic pop
