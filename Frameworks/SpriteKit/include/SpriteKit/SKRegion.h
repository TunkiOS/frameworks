#pragma once
#import <SpriteKit/SpriteKit.h>
#import <CoreGraphics/CGPath.h>
NS_ASSUME_NONNULL_BEGIN
/// The region class.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKRegion : NSObject <NSCopying, NSSecureCoding>
/// The path (read only).
@property (nonatomic, readonly, nullable) CGPathRef path;
/// Class method: infinite region.
+ (instancetype)infiniteRegion;
/// Instance method: init with radius.
- (instancetype)initWithRadius:(float)radius;
/// Instance method: init with size.
- (instancetype)initWithSize:(CGSize)size;
/// Instance method: init with path.
- (instancetype)initWithPath:(CGPathRef)path;
/// Instance method: inverse region.
- (instancetype)inverseRegion;
/// Instance method: region by union with region.
- (instancetype)regionByUnionWithRegion:(SKRegion *)region;
/// Instance method: region by difference from region.
- (instancetype)regionByDifferenceFromRegion:(SKRegion *)region;
/// Instance method: region by intersection with region.
- (instancetype)regionByIntersectionWithRegion:(SKRegion *)region;
/// Instance method: contains point.
- (BOOL)containsPoint:(CGPoint)point;
@end
NS_ASSUME_NONNULL_END
