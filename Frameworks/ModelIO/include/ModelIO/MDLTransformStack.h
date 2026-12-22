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

/// Around which axis to turn first.
enum MDLTransformOpRotationOrder : NSUInteger {
    /// First X, then Y, then Z.
    MDLTransformOpRotationOrderXYZ = 1,
    /// First X, then Z, then Y.
    MDLTransformOpRotationOrderXZY,
    /// First Y, then X, then Z.
    MDLTransformOpRotationOrderYXZ,
    /// First Y, then Z, then X.
    MDLTransformOpRotationOrderYZX,
    /// First Z, then X, then Y.
    MDLTransformOpRotationOrderZXY,
    /// First Z, then Y, then X.
    MDLTransformOpRotationOrderZYX
};

/// One step of moving, turning or stretching something.
API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0))
@protocol MDLTransformOp
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// The matrix at a time.
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time;
/// The matrix at a time, in double precision.
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time;
/// Whether it does the opposite.
- (bool)IsInverseOp;
@end

/// Turns around the x axis.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformRotateXOp : NSObject <MDLTransformOp>
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// The values over time.
@property (readonly, nonatomic) MDLAnimatedScalar * _Nonnull animatedValue;
@end

/// Turns around the y axis.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformRotateYOp : NSObject <MDLTransformOp>
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// The values over time.
@property (readonly, nonatomic) MDLAnimatedScalar * _Nonnull animatedValue;
@end

/// Turns around the z axis.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformRotateZOp : NSObject <MDLTransformOp>
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// The values over time.
@property (readonly, nonatomic) MDLAnimatedScalar * _Nonnull animatedValue;
@end

/// Turns around all three axes.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformRotateOp : NSObject <MDLTransformOp>
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// The values over time.
@property (readonly, nonatomic) MDLAnimatedVector3 * _Nonnull animatedValue;
@end

/// Moves.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformTranslateOp : NSObject <MDLTransformOp>
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// The values over time.
@property (readonly, nonatomic) MDLAnimatedVector3 * _Nonnull animatedValue;
@end

/// Stretches.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformScaleOp : NSObject <MDLTransformOp>
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// The values over time.
@property (readonly, nonatomic) MDLAnimatedVector3 * _Nonnull animatedValue;
@end

/// Uses a matrix.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformMatrixOp : NSObject <MDLTransformOp>
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// The values over time.
@property (readonly, nonatomic) MDLAnimatedMatrix4x4 * _Nonnull animatedValue;
@end

/// Turns by a quaternion.
API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MDLTransformOrientOp : NSObject <MDLTransformOp>
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// The values over time.
@property (readonly, nonatomic) MDLAnimatedQuaternion * _Nonnull animatedValue;
@end

/// Several such steps, one after the other.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLTransformStack : NSObject <NSCopying, MDLTransformComponent>
/// Makes one with no steps.
- (nonnull id)init;
/// Adds a step that moves.
- (nonnull MDLTransformTranslateOp *)addTranslateOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
/// Adds a step that turns around the x axis.
- (nonnull MDLTransformRotateXOp *)addRotateXOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
/// Adds a step that turns around the y axis.
- (nonnull MDLTransformRotateYOp *)addRotateYOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
/// Adds a step that turns around the z axis.
- (nonnull MDLTransformRotateZOp *)addRotateZOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
/// Adds a step that turns around all three axes.
- (nonnull MDLTransformRotateOp *)addRotateOp:(nonnull NSString *)animatedValueName order:(MDLTransformOpRotationOrder)order inverse:(bool)inverse;
/// Adds a step that stretches.
- (nonnull MDLTransformScaleOp *)addScaleOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
/// Adds a step that uses a matrix.
- (nonnull MDLTransformMatrixOp *)addMatrixOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
/// Adds a step that turns by a quaternion.
- (nonnull MDLTransformOrientOp *)addOrientOp:(nonnull NSString *)animatedValueName inverse:(bool)inverse;
/// The values of the step with a name.
- (nonnull MDLAnimatedValue *)animatedValueWithName:(nonnull NSString *)name;
/// The matrix at a time.
- (matrix_float4x4)float4x4AtTime:(NSTimeInterval)time;
/// The matrix at a time, in double precision.
- (matrix_double4x4)double4x4AtTime:(NSTimeInterval)time;
/// How many steps there are.
- (NSUInteger)count;
/// The times of all steps.
@property (readonly, copy, nonatomic) NSArray<NSNumber *> * _Nonnull keyTimes;
/// The steps.
@property (readonly, copy, nonatomic) NSArray<id<MDLTransformOp>> * _Nonnull transformOps;
@end

#ifdef __cplusplus
}
#endif
