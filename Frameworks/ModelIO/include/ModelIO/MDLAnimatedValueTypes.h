#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/MDLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MDLAnimatedValueInterpolation : NSUInteger;
typedef enum MDLAnimatedValueInterpolation MDLAnimatedValueInterpolation;

enum MDLAnimatedValueInterpolation : NSUInteger {
    MDLAnimatedValueInterpolationConstant,
    MDLAnimatedValueInterpolationLinear
};

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedValue : NSObject <NSCopying>
- (BOOL)isAnimated;
@property (readonly, nonatomic) MDLDataPrecision precision;
@property (readonly, nonatomic) NSUInteger timeSampleCount;
@property (readonly, nonatomic) NSTimeInterval minimumTime;
@property (readonly, nonatomic) NSTimeInterval maximumTime;
@property (nonatomic) MDLAnimatedValueInterpolation interpolation;
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull keyTimes;
- (void)clear;
- (NSUInteger)getTimes:(nonnull NSTimeInterval *)timesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedScalarArray : MDLAnimatedValue
@property (readonly, nonatomic) NSUInteger elementCount;
- (nonnull id)initWithElementCount:(NSUInteger)arrayElementCount;
- (void)setFloatArray:(nonnull const float *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
- (void)setDoubleArray:(nonnull const double *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
- (NSUInteger)getFloatArray:(nonnull float *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
- (NSUInteger)getDoubleArray:(nonnull double *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
- (void)resetWithFloatArray:(nonnull const float *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
- (void)resetWithDoubleArray:(nonnull const double *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
- (NSUInteger)getFloatArray:(nonnull float *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
- (NSUInteger)getDoubleArray:(nonnull double *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedVector3Array : MDLAnimatedValue
@property (readonly, nonatomic) NSUInteger elementCount;
- (nonnull id)initWithElementCount:(NSUInteger)arrayElementCount;
- (void)setFloat3Array:(nonnull const vector_float3 *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
- (void)setDouble3Array:(nonnull const vector_double3 *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
- (NSUInteger)getFloat3Array:(nonnull vector_float3 *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
- (NSUInteger)getDouble3Array:(nonnull vector_double3 *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
- (void)resetWithFloat3Array:(nonnull const vector_float3 *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
- (void)resetWithDouble3Array:(nonnull const vector_double3 *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
- (NSUInteger)getFloat3Array:(nonnull vector_float3 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
- (NSUInteger)getDouble3Array:(nonnull vector_double3 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedQuaternionArray : MDLAnimatedValue
@property (readonly, nonatomic) NSUInteger elementCount;
- (nonnull id)initWithElementCount:(NSUInteger)arrayElementCount;
- (void)setFloatQuaternionArray:(nonnull const simd_quatf *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
- (void)setDoubleQuaternionArray:(nonnull const simd_quatd *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
- (NSUInteger)getFloatQuaternionArray:(nonnull simd_quatf *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
- (NSUInteger)getDoubleQuaternionArray:(nonnull simd_quatd *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
- (void)resetWithFloatQuaternionArray:(nonnull const simd_quatf *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
- (void)resetWithDoubleQuaternionArray:(nonnull const simd_quatd *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
- (NSUInteger)getFloatQuaternionArray:(nonnull simd_quatf *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
- (NSUInteger)getDoubleQuaternionArray:(nonnull simd_quatd *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedScalar : MDLAnimatedValue
- (void)setFloat:(float)value atTime:(NSTimeInterval)time;
- (void)setDouble:(double)value atTime:(NSTimeInterval)time;
- (float)floatAtTime:(NSTimeInterval)time;
- (double)doubleAtTime:(NSTimeInterval)time;
- (void)resetWithFloatArray:(nonnull const float *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (void)resetWithDoubleArray:(nonnull const double *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (NSUInteger)getFloatArray:(nonnull float *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
- (NSUInteger)getDoubleArray:(nonnull double *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedVector2 : MDLAnimatedValue
- (void)setFloat2:(vector_float2)value atTime:(NSTimeInterval)time;
- (void)setDouble2:(vector_double2)value atTime:(NSTimeInterval)time;
- (vector_float2)float2AtTime:(NSTimeInterval)time;
- (vector_double2)double2AtTime:(NSTimeInterval)time;
- (void)resetWithFloat2Array:(nonnull const vector_float2 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (void)resetWithDouble2Array:(nonnull const vector_double2 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (NSUInteger)getFloat2Array:(nonnull vector_float2 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
- (NSUInteger)getDouble2Array:(nonnull vector_double2 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedVector3 : MDLAnimatedValue
- (void)setFloat3:(vector_float3)value atTime:(NSTimeInterval)time;
- (void)setDouble3:(vector_double3)value atTime:(NSTimeInterval)time;
- (vector_float3)float3AtTime:(NSTimeInterval)time;
- (vector_double3)double3AtTime:(NSTimeInterval)time;
- (void)resetWithFloat3Array:(nonnull const vector_float3 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (void)resetWithDouble3Array:(nonnull const vector_double3 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (NSUInteger)getFloat3Array:(nonnull vector_float3 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
- (NSUInteger)getDouble3Array:(nonnull vector_double3 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedVector4 : MDLAnimatedValue
- (void)setFloat4:(vector_float4)value atTime:(NSTimeInterval)time;
- (void)setDouble4:(vector_double4)value atTime:(NSTimeInterval)time;
- (vector_float4)float4AtTime:(NSTimeInterval)time;
- (vector_double4)double4AtTime:(NSTimeInterval)time;
- (void)resetWithFloat4Array:(nonnull const vector_float4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (void)resetWithDouble4Array:(nonnull const vector_double4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (NSUInteger)getFloat4Array:(nonnull vector_float4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
- (NSUInteger)getDouble4Array:(nonnull vector_double4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MDLAnimatedQuaternion : MDLAnimatedValue
- (void)setFloatQuaternion:(simd_quatf)value atTime:(NSTimeInterval)time;
- (void)setDoubleQuaternion:(simd_quatd)value atTime:(NSTimeInterval)time;
- (simd_quatf)floatQuaternionAtTime:(NSTimeInterval)time;
- (simd_quatd)doubleQuaternionAtTime:(NSTimeInterval)time;
- (void)resetWithFloatQuaternionArray:(nonnull const simd_quatf *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (void)resetWithDoubleQuaternionArray:(nonnull const simd_quatd *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (NSUInteger)getFloatQuaternionArray:(nonnull simd_quatf *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
- (NSUInteger)getDoubleQuaternionArray:(nonnull simd_quatd *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedMatrix4x4 : MDLAnimatedValue
- (void)setFloat4x4:(matrix_float4x4)value atTime:(NSTimeInterval)time;
- (void)setDouble4x4:(matrix_double4x4)value atTime:(NSTimeInterval)time;
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time;
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time;
- (void)resetWithFloat4x4Array:(nonnull const matrix_float4x4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (void)resetWithDouble4x4Array:(nonnull const matrix_double4x4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
- (NSUInteger)getFloat4x4Array:(nonnull matrix_float4x4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
- (NSUInteger)getDouble4x4Array:(nonnull matrix_double4x4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
