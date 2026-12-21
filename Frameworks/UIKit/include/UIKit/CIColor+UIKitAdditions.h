#import <Foundation/Foundation.h>
#import <CoreImage/CoreImage.h>

@class UIColor;

NS_ASSUME_NONNULL_BEGIN

/// UIKit's addition to Core Image's color.
@interface CIColor (UIKitAdditions)
/// A Core Image color of a UIKit color's components and color space.
- (instancetype)initWithColor:(UIColor *)color;
@end

NS_ASSUME_NONNULL_END
