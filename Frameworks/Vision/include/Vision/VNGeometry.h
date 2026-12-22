#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <simd/simd.h>
#import <Vision/VNDefines.h>
#import <Vision/VNRequestRevisionProviding.h>

@class VNVector;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNPoint : NSObject <NSCopying, NSSecureCoding>
@property (readonly, strong, class) VNPoint * _Nonnull zeroPoint;
+ (nonnull VNPoint *)pointByApplyingVector:(nonnull VNVector *)vector toPoint:(nonnull VNPoint *)point __attribute__((swift_name("apply(_:to:)")));
+ (double)distanceBetweenPoint:(nonnull VNPoint *)point1 point:(nonnull VNPoint *)point2 __attribute__((swift_name("distance(_:_:)"))) API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
- (double)distanceToPoint:(nonnull VNPoint *)point __attribute__((swift_name("distance(_:)")));
- (nonnull instancetype)initWithX:(double)x y:(double)y __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithLocation:(CGPoint)location;
@property (readonly) CGPoint location;
@property (readonly) double x;
@property (readonly) double y;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNPoint3D : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithPosition:(simd_float4x4)position __attribute__((objc_designated_initializer));
@property (readonly) simd_float4x4 position;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNVector : NSObject <NSCopying, NSSecureCoding>
@property (readonly, strong, class) VNVector * _Nonnull zeroVector;
+ (nonnull VNVector *)unitVectorForVector:(nonnull VNVector *)vector;
+ (nonnull VNVector *)vectorByMultiplyingVector:(nonnull VNVector *)vector byScalar:(double)scalar;
+ (nonnull VNVector *)vectorByAddingVector:(nonnull VNVector *)v1 toVector:(nonnull VNVector *)v2;
+ (nonnull VNVector *)vectorBySubtractingVector:(nonnull VNVector *)v1 fromVector:(nonnull VNVector *)v2;
+ (double)dotProductOfVector:(nonnull VNVector *)v1 vector:(nonnull VNVector *)v2;
- (nonnull instancetype)initWithXComponent:(double)x yComponent:(double)y __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithR:(double)r theta:(double)theta;
- (nonnull instancetype)initWithVectorHead:(nonnull VNPoint *)head tail:(nonnull VNPoint *)tail;
@property (readonly) double x;
@property (readonly) double y;
@property (readonly) double r;
@property (readonly) double theta;
@property (readonly) double length;
@property (readonly) double squaredLength;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNCircle : NSObject <NSCopying, NSSecureCoding>
@property (readonly, strong, class) VNCircle * _Nonnull zeroCircle;
- (nonnull instancetype)initWithCenter:(nonnull VNPoint *)center radius:(double)radius __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCenter:(nonnull VNPoint *)center diameter:(double)diameter;
- (BOOL)containsPoint:(nonnull VNPoint *)point;
- (BOOL)containsPoint:(nonnull VNPoint *)point inCircumferentialRingOfWidth:(double)ringWidth;
@property (readonly, strong) VNPoint * _Nonnull center;
@property (readonly) double radius;
@property (readonly) double diameter;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNContour : NSObject <NSCopying, VNRequestRevisionProviding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) NSIndexPath * _Nonnull indexPath;
@property (readonly) NSInteger childContourCount;
@property (readonly) NSArray<VNContour *> * _Nonnull childContours;
- (nullable VNContour *)childContourAtIndex:(NSUInteger)childContourIndex error:(NSError * _Nullable * _Nullable)error;
@property (readonly) NSInteger pointCount;
@property (readonly) const simd_float2 *normalizedPoints __attribute__((objc_returns_inner_pointer));
@property (readonly) CGPathRef normalizedPath __attribute__((objc_returns_inner_pointer));
@property (readonly) float aspectRatio;
- (nullable VNContour *)polygonApproximationWithEpsilon:(float)epsilon error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("polygonApproximation(epsilon:)")));
@end

#ifdef __cplusplus
}
#endif
