#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// The radius of one corner of a view: a length, or the corner of the
/// container less the distance to it.
API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
__attribute__((objc_subclassing_restricted))
@interface UICornerRadius : NSObject <NSCopying>
/// A radius of the given length.
+ (instancetype)fixedRadius:(CGFloat)radius;
/// A radius that follows the container's corner, never below zero.
+ (instancetype)containerConcentricRadius;
/// A radius that follows the container's corner, never below the minimum.
+ (instancetype)containerConcentricRadiusWithMinimum:(CGFloat)minimum;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
