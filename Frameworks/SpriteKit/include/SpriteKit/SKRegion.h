#pragma once
#import <SpriteKit/SpriteKit.h>
#import <CoreGraphics/CGPath.h>
NS_ASSUME_NONNULL_BEGIN
/// A two-dimensional area of space, built from simple shapes and combinable with set operations.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKRegion : NSObject <NSCopying, NSSecureCoding>
/// The path outlining the region, or nil when it has none (for example an infinite region).
@property (nonatomic, readonly, nullable) CGPathRef path;
/// Creates a region that contains every point.
+ (instancetype)infiniteRegion;
/// Initializes a circular region of the given radius centered at the origin.
- (instancetype)initWithRadius:(float)radius;
/// Initializes a rectangular region of the given size centered at the origin.
- (instancetype)initWithSize:(CGSize)size;
/// Initializes a region bounded by the given path.
- (instancetype)initWithPath:(CGPathRef)path;
/// Returns a region containing exactly the points this one does not.
- (instancetype)inverseRegion;
/// Returns a region containing the points that are in either region.
- (instancetype)regionByUnionWithRegion:(SKRegion *)region;
/// Returns a region containing the points of this region that are not in the other.
- (instancetype)regionByDifferenceFromRegion:(SKRegion *)region;
/// Returns a region containing only the points that are in both regions.
- (instancetype)regionByIntersectionWithRegion:(SKRegion *)region;
/// Returns whether the point lies inside the region.
- (BOOL)containsPoint:(CGPoint)point;
@end
NS_ASSUME_NONNULL_END
