#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;
@class SCNGeometry;
@class SCNGeometrySource;

#ifdef __cplusplus
extern "C" {
#endif

/// Bends a geometry with bones.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNSkinner : NSObject <NSSecureCoding>
/// The node above all bones.
@property (nonatomic, weak, nullable) SCNNode *skeleton;
/// Makes one.
+ (nonnull instancetype)skinnerWithBaseGeometry:(nullable SCNGeometry *)baseGeometry bones:(nonnull NSArray<SCNNode *> *)bones boneInverseBindTransforms:(nullable NSArray<NSValue *> *)boneInverseBindTransforms boneWeights:(nonnull SCNGeometrySource *)boneWeights boneIndices:(nonnull SCNGeometrySource *)boneIndices API_AVAILABLE(macos(10.10));
/// The shape as it was joined to the bones.
@property (retain, nonatomic, nullable) SCNGeometry *baseGeometry API_AVAILABLE(macos(10.9));
/// The shape's transform when it was joined.
@property (nonatomic) SCNMatrix4 baseGeometryBindTransform API_AVAILABLE(macos(10.10));
/// The inverse of each bone's transform when it was joined.
@property (readonly, nonatomic, nullable) NSArray<NSValue *> *boneInverseBindTransforms API_AVAILABLE(macos(10.10));
/// The bones' nodes.
@property (readonly, nonatomic) NSArray<SCNNode *> *bones API_AVAILABLE(macos(10.10));
/// How much each bone moves each vertex.
@property (readonly, nonatomic) SCNGeometrySource *boneWeights API_AVAILABLE(macos(10.10));
/// Which bones move each vertex.
@property (readonly, nonatomic) SCNGeometrySource *boneIndices API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
}
#endif
