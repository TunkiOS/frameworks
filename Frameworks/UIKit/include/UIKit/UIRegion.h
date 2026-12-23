#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// An area of a field behavior's coordinate space, centered on the origin:
/// a circle, a rectangle, or one of those combined with others.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIRegion : NSObject <NSCopying, NSCoding>

/// The region that holds every point; always the same object.
@property (class, nonatomic, readonly) UIRegion *infiniteRegion;

/// Makes the circle of a radius around the origin, edge included. A radius
/// of zero or less gives a region that holds every point.
- (instancetype)initWithRadius:(CGFloat)radius;
/// Makes the rectangle of a size centered on the origin, edge excluded.
- (instancetype)initWithSize:(CGSize)size;

/// The region of the points this one does not hold.
- (instancetype)inverseRegion;
/// The region of the points either region holds.
- (instancetype)regionByUnionWithRegion:(UIRegion *)region;
/// The region of the points this one holds and the other does not.
- (instancetype)regionByDifferenceFromRegion:(UIRegion *)region;
/// The region of the points both regions hold.
- (instancetype)regionByIntersectionWithRegion:(UIRegion *)region;
/// Whether the region holds a point.
- (BOOL)containsPoint:(CGPoint)point;

@end

NS_ASSUME_NONNULL_END
