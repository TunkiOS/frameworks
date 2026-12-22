#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PKStrokePoint;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) __attribute__((swift_name("PKConvertedBezierPointReference")))
@interface PKConvertedBezierPoint : NSObject
@property (readonly, assign, nonatomic) NSInteger index;
@property (readonly, assign, nonatomic) NSInteger pointCount;
@property (readonly, assign, nonatomic) CGPoint location;
@property (readonly, assign, nonatomic) NSInteger bezierSegmentIndex;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(ios(14.0), macos(11.0))
@interface PKStrokePath : NSObject <NSCopying>
- (nonnull instancetype)initWithControlPoints:(nonnull NSArray<PKStrokePoint *> *)controlPoints creationDate:(nonnull NSDate *)creationDate __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithControlPoints:(nonnull NSArray<PKStrokePoint *> *)controlPoints creationDate:(nonnull NSDate *)creationDate strokePathID:(nonnull NSUUID *)strokePathID API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
- (nonnull instancetype)initWithBezierPath:(nonnull CGPathRef)bezierPath creationDate:(nonnull NSDate *)creationDate pointProvider:(nonnull PKStrokePoint * _Nonnull (^)(PKConvertedBezierPoint * _Nonnull))pointProvider API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@property (readonly, nonatomic) NSUUID * _Nonnull strokePathID API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@property (readonly, nonatomic) NSUInteger count;
@property (readonly, nonatomic) NSDate * _Nonnull creationDate;
@property (readonly, nonatomic) CGPathRef _Nonnull bezierRepresentation API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
- (nonnull PKStrokePath *)subpathWithRange:(nonnull PKFloatRange *)range API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
- (nonnull PKStrokePoint *)pointAtIndex:(NSUInteger)i;
- (nonnull PKStrokePoint *)objectAtIndexedSubscript:(NSUInteger)i;
- (CGPoint)interpolatedLocationAt:(CGFloat)parametricValue;
- (nonnull PKStrokePoint *)interpolatedPointAt:(CGFloat)parametricValue;
- (void)enumerateInterpolatedPointsInRange:(nonnull PKFloatRange *)range strideByDistance:(CGFloat)distanceStep usingBlock:(nonnull void (^)(PKStrokePoint * _Nonnull __strong, BOOL * _Nonnull))block;
- (void)enumerateInterpolatedPointsInRange:(nonnull PKFloatRange *)range strideByTime:(NSTimeInterval)timeStep usingBlock:(nonnull void (^)(PKStrokePoint * _Nonnull __strong, BOOL * _Nonnull))block;
- (void)enumerateInterpolatedPointsInRange:(nonnull PKFloatRange *)range strideByParametricStep:(CGFloat)parametricStep usingBlock:(nonnull void (^)(PKStrokePoint * _Nonnull __strong, BOOL * _Nonnull))block;
- (CGFloat)parametricValue:(CGFloat)parametricValue offsetByDistance:(CGFloat)distanceStep;
- (CGFloat)parametricValue:(CGFloat)parametricValue offsetByTime:(NSTimeInterval)timeStep;
@end

#ifdef __cplusplus
}
#endif
