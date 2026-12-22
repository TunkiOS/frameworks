#pragma once
#include <os/availability.h>
#import <SceneKit/SCNAnimation.h>
#import <SceneKit/SCNBoundingVolume.h>
#import <SceneKit/SCNAction.h>
#import <AvailabilityMacros.h>

@class CIFilter;
@class SCNLight;
@class SCNCamera;
@class SCNGeometry;
@class SCNSkinner;
@class SCNMorpher;
@class SCNConstraint;
@class SCNPhysicsBody;
@class SCNPhysicsField;
@class SCNHitTestResult;
@class SCNRenderer;
@protocol SCNNodeRendererDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNModelTransform;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNViewTransform;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNProjectionTransform;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNNormalTransform;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNModelViewTransform;
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNModelViewProjectionTransform;
enum __attribute__((enum_extensibility(open))) SCNMovabilityHint : NSInteger;
typedef enum SCNMovabilityHint SCNMovabilityHint;

enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) SCNMovabilityHint : NSInteger {
    SCNMovabilityHintFixed,
    SCNMovabilityHintMovable
};
enum __attribute__((enum_extensibility(open))) SCNNodeFocusBehavior : NSInteger;
typedef enum SCNNodeFocusBehavior SCNNodeFocusBehavior;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNNodeFocusBehavior : NSInteger {
    SCNNodeFocusBehaviorNone = 0,
    SCNNodeFocusBehaviorOccluding,
    SCNNodeFocusBehaviorFocusable
};

__attribute__((visibility("default")))
@interface SCNNode : NSObject <NSCopying, NSSecureCoding, SCNAnimatable, SCNActionable, SCNBoundingVolume>
+ (nonnull instancetype)node;
+ (nonnull SCNNode *)nodeWithGeometry:(nullable SCNGeometry *)geometry;
- (nonnull instancetype)clone;
- (nonnull instancetype)flattenedClone API_AVAILABLE(macos(10.9));
@property (copy, nonatomic, nullable) NSString *name;
@property (retain, nonatomic, nullable) SCNLight *light;
@property (retain, nonatomic, nullable) SCNCamera *camera;
@property (retain, nonatomic, nullable) SCNGeometry *geometry;
@property (retain, nonatomic, nullable) SCNSkinner *skinner API_AVAILABLE(macos(10.9));
@property (retain, nonatomic, nullable) SCNMorpher *morpher API_AVAILABLE(macos(10.9));
@property (nonatomic) SCNMatrix4 transform;
@property (readonly, nonatomic) SCNMatrix4 worldTransform;
- (void)setWorldTransform:(SCNMatrix4)worldTransform API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@property (nonatomic) SCNVector3 position;
@property (nonatomic) SCNVector3 worldPosition API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) SCNVector4 rotation;
@property (nonatomic) SCNQuaternion orientation API_AVAILABLE(macos(10.10));
@property (nonatomic) SCNQuaternion worldOrientation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) SCNVector3 eulerAngles API_AVAILABLE(macos(10.10));
@property (nonatomic) SCNVector3 scale;
@property (nonatomic) SCNMatrix4 pivot;
@property (getter=isHidden, nonatomic) BOOL hidden;
@property (nonatomic) CGFloat opacity;
@property (nonatomic) NSInteger renderingOrder;
@property (nonatomic) BOOL castsShadow API_AVAILABLE(macos(10.10));
@property (nonatomic) SCNMovabilityHint movabilityHint API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (readonly, nonatomic, nullable) SCNNode *parentNode;
@property (readonly, nonatomic) NSArray<SCNNode *> * _Nonnull childNodes;
- (void)addChildNode:(nonnull SCNNode *)child;
- (void)insertChildNode:(nonnull SCNNode *)child atIndex:(NSUInteger)index;
- (void)removeFromParentNode;
- (void)replaceChildNode:(nonnull SCNNode *)oldChild with:(nonnull SCNNode *)newChild;
- (nullable SCNNode *)childNodeWithName:(nonnull NSString *)name recursively:(BOOL)recursively;
- (nonnull NSArray<SCNNode *> *)childNodesPassingTest:(nonnull BOOL (^)(SCNNode * _Nonnull __strong, BOOL * _Nonnull))predicate;
- (void)enumerateChildNodesUsingBlock:(nonnull void (^)(SCNNode * _Nonnull __strong, BOOL * _Nonnull))block API_AVAILABLE(macos(10.10));
- (void)enumerateHierarchyUsingBlock:(nonnull void (^)(SCNNode * _Nonnull __strong, BOOL * _Nonnull))block API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
- (SCNVector3)convertPosition:(SCNVector3)position toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.9));
- (SCNVector3)convertPosition:(SCNVector3)position fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.9));
- (SCNVector3)convertVector:(SCNVector3)vector toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (SCNVector3)convertVector:(SCNVector3)vector fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (SCNMatrix4)convertTransform:(SCNMatrix4)transform toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.9));
- (SCNMatrix4)convertTransform:(SCNMatrix4)transform fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.9));
@property (retain, nonatomic, nullable) SCNPhysicsBody *physicsBody API_AVAILABLE(macos(10.10));
@property (retain, nonatomic, nullable) SCNPhysicsField *physicsField API_AVAILABLE(macos(10.10));
@property (copy, nullable) NSArray<SCNConstraint *> *constraints API_AVAILABLE(macos(10.9));
@property (copy, nonatomic, nullable) NSArray<CIFilter *> *filters API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) SCNNode * _Nonnull presentationNode;
@property (getter=isPaused, nonatomic) BOOL paused API_AVAILABLE(macos(10.10));
@property (assign, nonatomic, nullable) id<SCNNodeRendererDelegate> rendererDelegate;
- (nonnull NSArray<SCNHitTestResult *> *)hitTestWithSegmentFromPoint:(SCNVector3)pointA toPoint:(SCNVector3)pointB options:(nullable NSDictionary<NSString *,id> *)options API_AVAILABLE(macos(10.9));
@property (nonatomic) NSUInteger categoryBitMask API_AVAILABLE(macos(10.10));
@end

@interface SCNNode(Transforms)
@property (readonly, nonatomic, class) SCNVector3 localUp API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic, class) SCNVector3 localRight API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic, class) SCNVector3 localFront API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) SCNVector3 worldUp API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) SCNVector3 worldRight API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) SCNVector3 worldFront API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
- (void)lookAt:(SCNVector3)worldTarget API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)lookAt:(SCNVector3)worldTarget up:(SCNVector3)worldUp localFront:(SCNVector3)localFront API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)localTranslateBy:(SCNVector3)translation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)localRotateBy:(SCNQuaternion)rotation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)rotateBy:(SCNQuaternion)worldRotation aroundTarget:(SCNVector3)worldTarget API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@end

@protocol SCNNodeRendererDelegate <NSObject>
@optional
- (void)renderNode:(nonnull SCNNode *)node renderer:(nonnull SCNRenderer *)renderer arguments:(nonnull NSDictionary<NSString *,id> *)arguments;
@end

@interface SCNNode(SIMD)
@property (nonatomic) simd_float4x4 simdTransform API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) simd_float3 simdPosition API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) simd_float4 simdRotation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) simd_quatf simdOrientation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) simd_float3 simdEulerAngles API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) simd_float3 simdScale API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) simd_float4x4 simdPivot API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) simd_float3 simdWorldPosition API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) simd_quatf simdWorldOrientation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) simd_float4x4 simdWorldTransform API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
- (simd_float3)simdConvertPosition:(simd_float3)position toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (simd_float3)simdConvertPosition:(simd_float3)position fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (simd_float3)simdConvertVector:(simd_float3)vector toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (simd_float3)simdConvertVector:(simd_float3)vector fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (simd_float4x4)simdConvertTransform:(simd_float4x4)transform toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (simd_float4x4)simdConvertTransform:(simd_float4x4)transform fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic, class) simd_float3 simdLocalUp API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic, class) simd_float3 simdLocalRight API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic, class) simd_float3 simdLocalFront API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) simd_float3 simdWorldUp API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) simd_float3 simdWorldRight API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) simd_float3 simdWorldFront API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
- (void)simdLookAt:(simd_float3)worldTarget API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)simdLookAt:(simd_float3)worldTarget up:(simd_float3)worldUp localFront:(simd_float3)localFront API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)simdLocalTranslateBy:(simd_float3)translation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)simdLocalRotateBy:(simd_quatf)rotation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)simdRotateBy:(simd_quatf)worldRotation aroundTarget:(simd_float3)worldTarget API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@end

@interface SCNNode(Focus)
@property (nonatomic) SCNNodeFocusBehavior focusBehavior API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
