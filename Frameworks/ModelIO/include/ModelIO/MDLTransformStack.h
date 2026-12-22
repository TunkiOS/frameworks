#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <simd/simd.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLTransform.h>
#import <ModelIO/MDLAnimatedValueTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MDLTransformOpRotationOrder : NSUInteger;
typedef enum MDLTransformOpRotationOrder MDLTransformOpRotationOrder;

enum MDLTransformOpRotationOrder : NSUInteger {
    MDLTransformOpRotationOrderXYZ = 1,
    MDLTransformOpRotationOrderXZY,
    MDLTransformOpRotationOrderYXZ,
    MDLTransformOpRotationOrderYZX,
    MDLTransformOpRotationOrderZXY,
    MDLTransformOpRotationOrderZYX
};

API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0))
@protocol MDLTransformOp
@property (readonly, nonatomic) NSString * _Nonnull name;
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time;
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time;
- (bool)IsInverseOp;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformRotateXOp : NSObject <MDLTransformOp>
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) MDLAnimatedScalar * _Nonnull animatedValue;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformRotateYOp : NSObject <MDLTransformOp>
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) MDLAnimatedScalar * _Nonnull animatedValue;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformRotateZOp : NSObject <MDLTransformOp>
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) MDLAnimatedScalar * _Nonnull animatedValue;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformRotateOp : NSObject <MDLTransformOp>
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) MDLAnimatedVector3 * _Nonnull animatedValue;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformTranslateOp : NSObject <MDLTransformOp>
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) MDLAnimatedVector3 * _Nonnull animatedValue;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformScaleOp : NSObject <MDLTransformOp>
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) MDLAnimatedVector3 * _Nonnull animatedValue;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformMatrixOp : NSObject <MDLTransformOp>
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) MDLAnimatedMatrix4x4 * _Nonnull animatedValue;
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MDLTransformOrientOp : NSObject <MDLTransformOp>
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) MDLAnimatedQuaternion * _Nonnull animatedValue;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformStack : NSObject <NSCopying, MDLTransformComponent>
- (nonnull id)init;
- (nonnull MDLTransformTranslateOp *)addTranslateOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
- (nonnull MDLTransformRotateXOp *)addRotateXOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
- (nonnull MDLTransformRotateYOp *)addRotateYOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
- (nonnull MDLTransformRotateZOp *)addRotateZOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
- (nonnull MDLTransformRotateOp *)addRotateOp:(nonnull NSString *)animatedValueName order:(MDLTransformOpRotationOrder)order inverse:(bool)inverse;
- (nonnull MDLTransformScaleOp *)addScaleOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
- (nonnull MDLTransformMatrixOp *)addMatrixOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
- (nonnull MDLTransformOrientOp *)addOrientOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
- (nonnull MDLAnimatedValue *)animatedValueWithName:(nonnull NSString *)name;
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time;
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time;
- (NSUInteger)count;
@property (readonly, copy, nonatomic) NSArray<NSNumber *> * _Nonnull keyTimes;
@property (readonly, copy, nonatomic) NSArray<id<MDLTransformOp>> * _Nonnull transformOps;
@end

#ifdef __cplusplus
}
#endif
