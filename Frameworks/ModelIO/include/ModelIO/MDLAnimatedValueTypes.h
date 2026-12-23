#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/MDLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MDLAnimatedValueInterpolation : NSUInteger;
typedef enum MDLAnimatedValueInterpolation MDLAnimatedValueInterpolation;

/// What is between two times.
enum MDLAnimatedValueInterpolation : NSUInteger {
    /// The value of the earlier one.
    MDLAnimatedValueInterpolationConstant,
    /// Something in between, by how far it is.
    MDLAnimatedValueInterpolationLinear
};

/// A value that changes over time. The subclasses say what it is.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedValue : NSObject <NSCopying>
/// Whether there is more than one time.
- (BOOL)isAnimated;
/// How exact the values are kept.
@property (readonly, nonatomic) MDLDataPrecision precision;
/// How many times there are.
@property (readonly, nonatomic) NSUInteger timeSampleCount;
/// The first time.
@property (readonly, nonatomic) NSTimeInterval minimumTime;
/// The last time.
@property (readonly, nonatomic) NSTimeInterval maximumTime;
/// What is between two times.
@property (nonatomic) MDLAnimatedValueInterpolation interpolation;
/// The times.
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull keyTimes;
/// Removes all values.
- (void)clear;
/// Copies the times, and returns how many.
- (NSUInteger)getTimes:(nonnull NSTimeInterval *)timesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

/// Numbers that change over time.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedScalarArray : MDLAnimatedValue
/// How many elements it has.
@property (readonly, nonatomic) NSUInteger elementCount;
/// Makes one for a number of elements.
- (nonnull id)initWithElementCount:(NSUInteger)arrayElementCount;
/// Sets all elements at a time.
- (void)setFloatArray:(nonnull const float *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Sets all elements at a time.
- (void)setDoubleArray:(nonnull const double *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Copies all elements at a time, and returns how many.
- (NSUInteger)getFloatArray:(nonnull float *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Copies all elements at a time, and returns how many.
- (NSUInteger)getDoubleArray:(nonnull double *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithFloatArray:(nonnull const float *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithDoubleArray:(nonnull const double *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getFloatArray:(nonnull float *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getDoubleArray:(nonnull double *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

/// Vectors of three numbers that change over time.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedVector3Array : MDLAnimatedValue
/// How many elements it has.
@property (readonly, nonatomic) NSUInteger elementCount;
/// Makes one for a number of elements.
- (nonnull id)initWithElementCount:(NSUInteger)arrayElementCount;
/// Sets all elements at a time.
- (void)setFloat3Array:(nonnull const vector_float3 *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Sets all elements at a time.
- (void)setDouble3Array:(nonnull const vector_double3 *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Copies all elements at a time, and returns how many.
- (NSUInteger)getFloat3Array:(nonnull vector_float3 *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Copies all elements at a time, and returns how many.
- (NSUInteger)getDouble3Array:(nonnull vector_double3 *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithFloat3Array:(nonnull const vector_float3 *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithDouble3Array:(nonnull const vector_double3 *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getFloat3Array:(nonnull vector_float3 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getDouble3Array:(nonnull vector_double3 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

/// Rotations that change over time.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedQuaternionArray : MDLAnimatedValue
/// How many elements it has.
@property (readonly, nonatomic) NSUInteger elementCount;
/// Makes one for a number of elements.
- (nonnull id)initWithElementCount:(NSUInteger)arrayElementCount;
/// Sets all elements at a time.
- (void)setFloatQuaternionArray:(nonnull const simd_quatf *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Sets all elements at a time.
- (void)setDoubleQuaternionArray:(nonnull const simd_quatd *)array count:(NSUInteger)count atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Copies all elements at a time, and returns how many.
- (NSUInteger)getFloatQuaternionArray:(nonnull simd_quatf *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Copies all elements at a time, and returns how many.
- (NSUInteger)getDoubleQuaternionArray:(nonnull simd_quatd *)array maxCount:(NSUInteger)maxCount atTime:(NSTimeInterval)time __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithFloatQuaternionArray:(nonnull const simd_quatf *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithDoubleQuaternionArray:(nonnull const simd_quatd *)valuesArray count:(NSUInteger)valuesCount atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)timesCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getFloatQuaternionArray:(nonnull simd_quatf *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getDoubleQuaternionArray:(nonnull simd_quatd *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

/// A number that changes over time.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedScalar : MDLAnimatedValue
/// Sets the value at a time.
- (void)setFloat:(float)value atTime:(NSTimeInterval)time;
/// Sets the value at a time.
- (void)setDouble:(double)value atTime:(NSTimeInterval)time;
/// The value at a time.
- (float)floatAtTime:(NSTimeInterval)time;
/// The value at a time.
- (double)doubleAtTime:(NSTimeInterval)time;
/// Puts new values and times in place of all old ones.
- (void)resetWithFloatArray:(nonnull const float *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithDoubleArray:(nonnull const double *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getFloatArray:(nonnull float *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getDoubleArray:(nonnull double *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

/// A vector of two numbers that changes over time.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedVector2 : MDLAnimatedValue
/// Sets the value at a time.
- (void)setFloat2:(vector_float2)value atTime:(NSTimeInterval)time;
/// Sets the value at a time.
- (void)setDouble2:(vector_double2)value atTime:(NSTimeInterval)time;
/// The value at a time.
- (vector_float2)float2AtTime:(NSTimeInterval)time;
/// The value at a time.
- (vector_double2)double2AtTime:(NSTimeInterval)time;
/// Puts new values and times in place of all old ones.
- (void)resetWithFloat2Array:(nonnull const vector_float2 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithDouble2Array:(nonnull const vector_double2 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getFloat2Array:(nonnull vector_float2 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getDouble2Array:(nonnull vector_double2 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

/// A vector of three numbers that changes over time.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedVector3 : MDLAnimatedValue
/// Sets the value at a time.
- (void)setFloat3:(vector_float3)value atTime:(NSTimeInterval)time;
/// Sets the value at a time.
- (void)setDouble3:(vector_double3)value atTime:(NSTimeInterval)time;
/// The value at a time.
- (vector_float3)float3AtTime:(NSTimeInterval)time;
/// The value at a time.
- (vector_double3)double3AtTime:(NSTimeInterval)time;
/// Puts new values and times in place of all old ones.
- (void)resetWithFloat3Array:(nonnull const vector_float3 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithDouble3Array:(nonnull const vector_double3 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getFloat3Array:(nonnull vector_float3 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getDouble3Array:(nonnull vector_double3 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

/// A vector of four numbers that changes over time.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedVector4 : MDLAnimatedValue
/// Sets the value at a time.
- (void)setFloat4:(vector_float4)value atTime:(NSTimeInterval)time;
/// Sets the value at a time.
- (void)setDouble4:(vector_double4)value atTime:(NSTimeInterval)time;
/// The value at a time.
- (vector_float4)float4AtTime:(NSTimeInterval)time;
/// The value at a time.
- (vector_double4)double4AtTime:(NSTimeInterval)time;
/// Puts new values and times in place of all old ones.
- (void)resetWithFloat4Array:(nonnull const vector_float4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithDouble4Array:(nonnull const vector_double4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getFloat4Array:(nonnull vector_float4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getDouble4Array:(nonnull vector_double4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

/// A rotation that changes over time.
API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MDLAnimatedQuaternion : MDLAnimatedValue
/// Sets the value at a time.
- (void)setFloatQuaternion:(simd_quatf)value atTime:(NSTimeInterval)time;
/// Sets the value at a time.
- (void)setDoubleQuaternion:(simd_quatd)value atTime:(NSTimeInterval)time;
/// The value at a time.
- (simd_quatf)floatQuaternionAtTime:(NSTimeInterval)time;
/// The value at a time.
- (simd_quatd)doubleQuaternionAtTime:(NSTimeInterval)time;
/// Puts new values and times in place of all old ones.
- (void)resetWithFloatQuaternionArray:(nonnull const simd_quatf *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithDoubleQuaternionArray:(nonnull const simd_quatd *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getFloatQuaternionArray:(nonnull simd_quatf *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getDoubleQuaternionArray:(nonnull simd_quatd *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

/// A matrix that changes over time.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimatedMatrix4x4 : MDLAnimatedValue
/// Sets the value at a time.
- (void)setFloat4x4:(matrix_float4x4)value atTime:(NSTimeInterval)time;
/// Sets the value at a time.
- (void)setDouble4x4:(matrix_double4x4)value atTime:(NSTimeInterval)time;
/// The matrix at a time.
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time;
/// The matrix at a time, in double precision.
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time;
/// Puts new values and times in place of all old ones.
- (void)resetWithFloat4x4Array:(nonnull const matrix_float4x4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Puts new values and times in place of all old ones.
- (void)resetWithDouble4x4Array:(nonnull const matrix_double4x4 *)valuesArray atTimes:(nonnull const NSTimeInterval *)timesArray count:(NSUInteger)count __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getFloat4x4Array:(nonnull matrix_float4x4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
/// Copies the values of all times, and returns how many.
- (NSUInteger)getDouble4x4Array:(nonnull matrix_double4x4 *)valuesArray maxCount:(NSUInteger)maxCount __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
