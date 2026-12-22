#pragma once
#include <os/availability.h>
#import <ModelIO/MDLObject.h>
#import <ModelIO/MDLTypes.h>
#import <Foundation/Foundation.h>
#import <simd/simd.h>

@class MDLObject;

#ifdef __cplusplus
extern "C" {
#endif

/// Where something is.
__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLTransformComponent <MDLComponent>
/// The matrix at the first time.
@property (assign, nonatomic) matrix_float4x4 matrix;
/// Whether it doesn't move with its parent.
@property (assign, nonatomic) BOOL resetsTransform;
/// The first time.
@property (readonly, nonatomic) NSTimeInterval minimumTime;
/// The last time.
@property (readonly, nonatomic) NSTimeInterval maximumTime;
/// The times.
@property (readonly, copy, nonatomic) NSArray<NSNumber *> * _Nonnull keyTimes;
@optional
/// Sets the matrix at a time.
- (void)setLocalTransform:(matrix_float4x4)transform forTime:(NSTimeInterval)time;
/// Sets the matrix for all times.
- (void)setLocalTransform:(matrix_float4x4)transform;
/// The matrix at a time.
- (matrix_float4x4)localTransformAtTime:(NSTimeInterval)time;
/// Where an object is in all, at a time.
+ (matrix_float4x4)globalTransformWithObject:(nonnull MDLObject *)object atTime:(NSTimeInterval)time;
@end

/// Where something is, how it is turned and how large it is.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLTransform : NSObject <NSCopying, MDLTransformComponent>
/// Makes one that changes nothing.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes one that changes nothing.
- (nonnull instancetype)initWithIdentity API_DEPRECATED("No longer supported.", macos(10.11, 10.13), ios(9.0, 11.0), tvos(9.0, 11.0));
/// Makes one of another.
- (nonnull instancetype)initWithTransformComponent:(nonnull id<MDLTransformComponent>)component;
/// Makes one of another, which moves with its parent or doesn't.
- (nonnull instancetype)initWithTransformComponent:(nonnull id<MDLTransformComponent>)component resetsTransform:(BOOL)resetsTransform;
/// Makes one of a matrix.
- (nonnull instancetype)initWithMatrix:(matrix_float4x4)matrix;
/// Makes one of a matrix, which moves with its parent or doesn't.
- (nonnull instancetype)initWithMatrix:(matrix_float4x4)matrix resetsTransform:(BOOL)resetsTransform;
/// Makes it change nothing.
- (void)setIdentity;
/// Where it is at a time.
- (vector_float3)translationAtTime:(NSTimeInterval)time;
/// How it is turned at a time, in radians.
- (vector_float3)rotationAtTime:(NSTimeInterval)time;
/// How it is slanted at a time.
- (vector_float3)shearAtTime:(NSTimeInterval)time;
/// How large it is at a time.
- (vector_float3)scaleAtTime:(NSTimeInterval)time;
/// Sets the matrix at a time.
- (void)setMatrix:(matrix_float4x4)matrix forTime:(NSTimeInterval)time API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Sets where it is at a time.
- (void)setTranslation:(vector_float3)translation forTime:(NSTimeInterval)time;
/// Sets how it is turned at a time, in radians.
- (void)setRotation:(vector_float3)rotation forTime:(NSTimeInterval)time;
/// Sets how it is slanted at a time.
- (void)setShear:(vector_float3)shear forTime:(NSTimeInterval)time;
/// Sets how large it is at a time.
- (void)setScale:(vector_float3)scale forTime:(NSTimeInterval)time;
/// How it is turned at a time, as a matrix.
- (matrix_float4x4)rotationMatrixAtTime:(NSTimeInterval)time;
/// Where it is at the first time.
@property (readwrite, nonatomic) vector_float3 translation;
/// How it is turned at the first time, in radians.
@property (readwrite, nonatomic) vector_float3 rotation;
/// How it is slanted at the first time.
@property (readwrite, nonatomic) vector_float3 shear;
/// How large it is at the first time.
@property (readwrite, nonatomic) vector_float3 scale;
@end

#ifdef __cplusplus
}
#endif
