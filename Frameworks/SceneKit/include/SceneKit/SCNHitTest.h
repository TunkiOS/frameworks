#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNHitTestSearchMode : NSInteger;
typedef enum SCNHitTestSearchMode SCNHitTestSearchMode;

/// Which hits to give.
enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNHitTestSearchMode : NSInteger {
    /// The closest only.
    SCNHitTestSearchModeClosest = 0,
    /// Every one.
    SCNHitTestSearchModeAll = 1,
    /// Whichever is found.
    SCNHitTestSearchModeAny = 2
};
/// How to look for hits.
typedef NSString *SCNHitTestOption __attribute__((swift_wrapper(enum)));
/// Whether only what is between the camera's near and far distances counts.
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestClipToZRangeKey;
/// Whether faces seen from behind are left out.
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestBackFaceCullingKey;
/// Whether to look at the boxes around things only.
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestBoundingBoxOnlyKey;
/// Whether to leave out the nodes below the first.
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestIgnoreChildNodesKey;
/// The node to start from.
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestRootNodeKey;
/// Whether to leave out hidden nodes.
__attribute__((visibility("default"))) extern const SCNHitTestOption SCNHitTestIgnoreHiddenNodesKey API_AVAILABLE(macos(10.9));
/// The kinds of nodes that count.
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestOptionCategoryBitMask API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
/// Which hits to give.
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestOptionSearchMode API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Whether to leave out the shapes of lights.
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestOptionIgnoreLightArea API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Whether to stop at the first hit, whichever it is.
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestFirstFoundOnlyKey;
/// Whether the nearest hits are first.
__attribute__((visibility("default"))) extern const SCNHitTestOption _Nonnull SCNHitTestSortResultsKey;

/// Where a line goes through a node.
__attribute__((visibility("default")))
@interface SCNHitTestResult : NSObject
/// The node.
@property (readonly, nonatomic) SCNNode * _Nonnull node;
/// Which element was hit.
@property (readonly, nonatomic) NSInteger geometryIndex;
/// Which of the element's primitives was hit.
@property (readonly, nonatomic) NSInteger faceIndex;
/// The place, in the node's space.
@property (readonly, nonatomic) SCNVector3 localCoordinates;
/// The place, in the world.
@property (readonly, nonatomic) SCNVector3 worldCoordinates;
/// The way the surface faces there, in the node's space.
@property (readonly, nonatomic) SCNVector3 localNormal;
/// The way the surface faces there, in the world.
@property (readonly, nonatomic) SCNVector3 worldNormal;
/// The node's world transform.
@property (readonly, nonatomic) SCNMatrix4 modelTransform;
/// The bone that moves the place most, if any.
@property (readonly, nonatomic, nullable) SCNNode *boneNode API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// The place in a texture.
- (CGPoint)textureCoordinatesWithMappingChannel:(NSInteger)channel;
@end

/// The same with SIMD's types.
@interface SCNHitTestResult(SIMD)
/// The place, in the node's space.
@property (readonly, nonatomic) simd_float3 simdLocalCoordinates API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// The place, in the world.
@property (readonly, nonatomic) simd_float3 simdWorldCoordinates API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// The way the surface faces there, in the node's space.
@property (readonly, nonatomic) simd_float3 simdLocalNormal API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// The way the surface faces there, in the world.
@property (readonly, nonatomic) simd_float3 simdWorldNormal API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// The node's world transform.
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
