#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNHitTestSearchMode : NSInteger;
typedef enum SCNHitTestSearchMode SCNHitTestSearchMode;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNHitTestSearchMode : NSInteger {
    SCNHitTestSearchModeClosest = 0,
    SCNHitTestSearchModeAll = 1,
    SCNHitTestSearchModeAny = 2
};
typedef NSString *SCNHitTestOption __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestClipToZRangeKey;
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestBackFaceCullingKey;
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestBoundingBoxOnlyKey;
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestIgnoreChildNodesKey;
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestRootNodeKey;
__attribute__((visibility("default"))) extern const SCNHitTestOption SCNHitTestIgnoreHiddenNodesKey API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestOptionCategoryBitMask API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestOptionSearchMode API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestOptionIgnoreLightArea API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestFirstFoundOnlyKey;
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestSortResultsKey;

__attribute__((visibility("default")))
@interface SCNHitTestResult : NSObject
@property (readonly, nonatomic) SCNNode * _Nonnull node;
@property (readonly, nonatomic) NSInteger geometryIndex;
@property (readonly, nonatomic) NSInteger faceIndex;
@property (readonly, nonatomic) SCNVector3 localCoordinates;
@property (readonly, nonatomic) SCNVector3 worldCoordinates;
@property (readonly, nonatomic) SCNVector3 localNormal;
@property (readonly, nonatomic) SCNVector3 worldNormal;
@property (readonly, nonatomic) SCNMatrix4 modelTransform;
@property (readonly, nonatomic, nullable) SCNNode *boneNode API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
- (CGPoint)textureCoordinatesWithMappingChannel:(NSInteger)channel;
@end

@interface SCNHitTestResult(SIMD)
@property (readonly, nonatomic) simd_float3 simdLocalCoordinates API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic) simd_float3 simdWorldCoordinates API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic) simd_float3 simdLocalNormal API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic) simd_float3 simdWorldNormal API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic) simd_float4x4 simdModelTransform API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@end

// The names these had before.
#define SCNHitTestOptionFirstFoundOnly SCNHitTestFirstFoundOnlyKey
#define SCNHitTestOptionSortResults SCNHitTestSortResultsKey
#define SCNHitTestOptionClipToZRange SCNHitTestClipToZRangeKey
#define SCNHitTestOptionBackFaceCulling SCNHitTestBackFaceCullingKey
#define SCNHitTestOptionBoundingBoxOnly SCNHitTestBoundingBoxOnlyKey
#define SCNHitTestOptionIgnoreChildNodes SCNHitTestIgnoreChildNodesKey
#define SCNHitTestOptionRootNode SCNHitTestRootNodeKey
#define SCNHitTestOptionIgnoreHiddenNodes SCNHitTestIgnoreHiddenNodesKey

#ifdef __cplusplus
}
#endif
