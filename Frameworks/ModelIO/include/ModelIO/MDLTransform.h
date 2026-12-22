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

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0))
@protocol MDLTransformComponent <MDLComponent>
@property (assign, nonatomic) matrix_float4x4 matrix;
@property (assign, nonatomic) BOOL resetsTransform;
@property (readonly, nonatomic) NSTimeInterval minimumTime;
@property (readonly, nonatomic) NSTimeInterval maximumTime;
@property (readonly, copy, nonatomic) NSArray<NSNumber *> * _Nonnull keyTimes;
@optional
- (void)setLocalTransform:(matrix_float4x4)transform forTime:(NSTimeInterval)time;
- (void)setLocalTransform:(matrix_float4x4)transform;
- (matrix_float4x4)localTransformAtTime:(NSTimeInterval)time;
+ (matrix_float4x4)globalTransformWithObject:(nonnull MDLObject *)object atTime:(NSTimeInterval)time;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLTransform : NSObject <NSCopying, MDLTransformComponent>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithIdentity API_DEPRECATED("No longer supported.", macos(10.11, 10.13), ios(9.0, 11.0), tvos(9.0, 11.0));
- (nonnull instancetype)initWithTransformComponent:(nonnull id<MDLTransformComponent>)component;
- (nonnull instancetype)initWithTransformComponent:(nonnull id<MDLTransformComponent>)component resetsTransform:(BOOL)resetsTransform;
- (nonnull instancetype)initWithMatrix:(matrix_float4x4)matrix;
- (nonnull instancetype)initWithMatrix:(matrix_float4x4)matrix resetsTransform:(BOOL)resetsTransform;
- (void)setIdentity;
- (vector_float3)translationAtTime:(NSTimeInterval)time;
- (vector_float3)rotationAtTime:(NSTimeInterval)time;
- (vector_float3)shearAtTime:(NSTimeInterval)time;
- (vector_float3)scaleAtTime:(NSTimeInterval)time;
- (void)setMatrix:(matrix_float4x4)matrix forTime:(NSTimeInterval)time API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (void)setTranslation:(vector_float3)translation forTime:(NSTimeInterval)time;
- (void)setRotation:(vector_float3)rotation forTime:(NSTimeInterval)time;
- (void)setShear:(vector_float3)shear forTime:(NSTimeInterval)time;
- (void)setScale:(vector_float3)scale forTime:(NSTimeInterval)time;
- (matrix_float4x4)rotationMatrixAtTime:(NSTimeInterval)time;
@property (readwrite, nonatomic) vector_float3 translation;
@property (readwrite, nonatomic) vector_float3 rotation;
@property (readwrite, nonatomic) vector_float3 shear;
@property (readwrite, nonatomic) vector_float3 scale;
@end

#ifdef __cplusplus
}
#endif
