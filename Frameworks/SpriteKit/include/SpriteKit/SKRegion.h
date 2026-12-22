#pragma once
#import <SpriteKit/SpriteKit.h>
#import <CoreGraphics/CGPath.h>
NS_ASSUME_NONNULL_BEGIN
/// An area of the plane, made from a circle, rectangle or path, or by combining other regions. Fields use one to decide where they act.
/// See https://developer.apple.com/documentation/spritekit/skregion
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKRegion : NSObject <NSCopying, NSSecureCoding>
/// The path a region was made from with `initWithPath:`. Ours gives nil for every other region, including circles and rectangles.
@property (nonatomic, readonly, nullable) CGPathRef path;
/// A region holding every point of the plane.
+ (instancetype)infiniteRegion;
/// A disc of the radius, centered on the origin.
- (instancetype)initWithRadius:(float)radius;
/// A rectangle of the size, centered on the origin.
- (instancetype)initWithSize:(CGSize)size;
/// The area inside a closed path.
- (instancetype)initWithPath:(CGPathRef)path;
/// A new region holding every point this one leaves out.
- (instancetype)inverseRegion;
/// A new region holding the points of either region.
- (instancetype)regionByUnionWithRegion:(SKRegion *)region;
/// A new region holding this region's points that the other does not hold.
- (instancetype)regionByDifferenceFromRegion:(SKRegion *)region;
/// A new region holding only the points both regions share.
- (instancetype)regionByIntersectionWithRegion:(SKRegion *)region;
/// Whether the point is inside the region.
- (BOOL)containsPoint:(CGPoint)point;
@end
NS_ASSUME_NONNULL_END
