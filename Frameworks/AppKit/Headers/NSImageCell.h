#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// How a picture is fitted to the rectangle it is drawn in.
typedef NS_ENUM(NSUInteger, NSImageScaling) {
    /// Shrunk to fit if it is too big, with its proportions kept.
    NSImageScaleProportionallyDown = 0,
    /// Stretched on each axis to fill the rectangle.
    NSImageScaleAxesIndependently = 1,
    /// Drawn at its own size, cropped if it is too big.
    NSImageScaleNone = 2,
    /// Scaled up or down to fit, with its proportions kept.
    NSImageScaleProportionallyUpOrDown = 3,
} NS_SWIFT_NAME(NSImageScaling);

NS_ASSUME_NONNULL_END
