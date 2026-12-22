#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;
@class SCNGeometry;
@class SCNGeometrySource;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNSkinner : NSObject <NSSecureCoding>
@property (nonatomic, weak, nullable) SCNNode *skeleton;
+ (nonnull instancetype)skinnerWithBaseGeometry:(nullable SCNGeometry *)baseGeometry bones:(nonnull NSArray<SCNNode *> *)bones boneInverseBindTransforms:(nullable NSArray<NSValue *> *)boneInverseBindTransforms boneWeights:(nonnull SCNGeometrySource *)boneWeights boneIndices:(nonnull SCNGeometrySource *)boneIndices API_AVAILABLE(macos(10.10));
@property (retain, nonatomic, nullable) SCNGeometry *baseGeometry API_AVAILABLE(macos(10.9));
@property (nonatomic) SCNMatrix4 baseGeometryBindTransform API_AVAILABLE(macos(10.10));
@property (readonly, nonatomic, nullable) NSArray<NSValue *> *boneInverseBindTransforms API_AVAILABLE(macos(10.10));
@property (readonly, nonatomic) NSArray<SCNNode *> *bones API_AVAILABLE(macos(10.10));
@property (readonly, nonatomic) SCNGeometrySource *boneWeights API_AVAILABLE(macos(10.10));
@property (readonly, nonatomic) SCNGeometrySource *boneIndices API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
}
#endif
