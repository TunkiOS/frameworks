#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/MDLValueTypes.h>
#import <ModelIO/MDLAnimatedValueTypes.h>
#import <ModelIO/MDLObject.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Joints that move a mesh.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLSkeleton : MDLObject <NSCopying>
/// The joints. A path says which joint one belongs to.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull jointPaths;
/// Where the joints were when the mesh was fastened to them.
@property (readonly, nonatomic) MDLMatrix4x4Array * _Nonnull jointBindTransforms;
/// Where the joints are when nothing moves them.
@property (readonly, nonatomic) MDLMatrix4x4Array * _Nonnull jointRestTransforms;
/// Makes a skeleton of some joints.
- (nonnull instancetype)initWithName:(nonnull NSString *)name jointPaths:(nonnull NSArray<NSString *> *)jointPaths;
@end

/// Something that moves joints.
__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0))
@protocol MDLJointAnimation
@end

/// Values over time for all joints of a skeleton.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLPackedJointAnimation : MDLObject <NSCopying, MDLJointAnimation>
/// The joints that move.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull jointPaths;
/// Where the joints are.
@property (readonly, nonatomic) MDLAnimatedVector3Array * _Nonnull translations;
/// How the joints are turned.
@property (readonly, nonatomic) MDLAnimatedQuaternionArray * _Nonnull rotations;
/// How large the joints are.
@property (readonly, nonatomic) MDLAnimatedVector3Array * _Nonnull scales;
/// Makes one for some joints.
- (nonnull instancetype)initWithName:(nonnull NSString *)name jointPaths:(nonnull NSArray<NSString *> *)jointPaths;
@end

/// Fastens a mesh to a skeleton.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MDLAnimationBindComponent : NSObject <NSCopying, MDLComponent>
/// The skeleton.
@property (retain, nonatomic, nullable) MDLSkeleton *skeleton;
/// What moves it.
@property (retain, nonatomic, nullable) id<MDLJointAnimation> jointAnimation;
/// The joints that move the mesh, or nil for all of the skeleton's.
@property (retain, nonatomic, nullable) NSArray<NSString *> *jointPaths;
/// Where the mesh was when it was fastened.
@property (nonatomic) matrix_double4x4 geometryBindTransform;
@end

#ifdef __cplusplus
}
#endif
