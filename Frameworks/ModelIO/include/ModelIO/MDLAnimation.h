#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/MDLValueTypes.h>
#import <ModelIO/MDLAnimatedValueTypes.h>
#import <ModelIO/MDLObject.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLSkeleton : MDLObject <NSCopying>
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull jointPaths;
@property (readonly, nonatomic) MDLMatrix4x4Array * _Nonnull jointBindTransforms;
@property (readonly, nonatomic) MDLMatrix4x4Array * _Nonnull jointRestTransforms;
- (nonnull instancetype)initWithName:(nonnull NSString *)name jointPaths:(nonnull NSArray<NSString *> *)jointPaths;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0))
@protocol MDLJointAnimation
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLPackedJointAnimation : MDLObject <NSCopying, MDLJointAnimation>
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull jointPaths;
@property (readonly, nonatomic) MDLAnimatedVector3Array * _Nonnull translations;
@property (readonly, nonatomic) MDLAnimatedQuaternionArray * _Nonnull rotations;
@property (readonly, nonatomic) MDLAnimatedVector3Array * _Nonnull scales;
- (nonnull instancetype)initWithName:(nonnull NSString *)name jointPaths:(nonnull NSArray<NSString *> *)jointPaths;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimationBindComponent : NSObject <NSCopying, MDLComponent>
@property (retain, nonatomic, nullable) MDLSkeleton *skeleton;
@property (retain, nonatomic, nullable) id<MDLJointAnimation> jointAnimation;
@property (retain, nonatomic, nullable) NSArray<NSString *> *jointPaths;
@property (nonatomic) matrix_double4x4 geometryBindTransform;
@end

#ifdef __cplusplus
}
#endif
