#pragma once
#include <os/availability.h>
#import <PHASE/PHASETypes.h>
#import <simd/types.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASENumericPair : NSObject
- (nonnull instancetype)initWithFirstValue:(double)first secondValue:(double)second;
@property (assign, nonatomic) double first;
@property (assign, nonatomic) double second;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEEnvelopeSegment : NSObject
- (nonnull instancetype)initWithEndPoint:(simd_double2)endPoint curveType:(PHASECurveType)curveType;
@property (assign, nonatomic) simd_double2 endPoint;
@property (assign, nonatomic) PHASECurveType curveType;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEEnvelope : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable instancetype)initWithStartPoint:(simd_double2)startPoint segments:(nonnull NSArray<PHASEEnvelopeSegment *> *)segments __attribute__((objc_designated_initializer));
- (double)evaluateForValue:(double)x __attribute__((swift_name("evaluate(x:)")));
@property (readonly, nonatomic) simd_double2 startPoint;
@property (readonly, copy, nonatomic) NSArray<PHASEEnvelopeSegment *> * _Nonnull segments;
@property (readonly, nonatomic, strong) PHASENumericPair * _Nonnull domain;
@property (readonly, nonatomic, strong) PHASENumericPair * _Nonnull range;
@end

#ifdef __cplusplus
}
#endif
