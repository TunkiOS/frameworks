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

/// From the node's space to the world.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNModelTransform;
/// From the world to the camera.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNViewTransform;
/// From the camera to the picture.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNProjectionTransform;
/// For normals, from the node's space to the camera's.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNNormalTransform;
/// From the node's space to the camera's.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNModelViewTransform;
/// From the node's space to the picture.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SCNModelViewProjectionTransform;
enum __attribute__((enum_extensibility(open))) SCNMovabilityHint : NSInteger;
typedef enum SCNMovabilityHint SCNMovabilityHint;

/// Whether a node moves much.
enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) SCNMovabilityHint : NSInteger {
    /// It stays.
    SCNMovabilityHintFixed,
    /// It moves.
    SCNMovabilityHintMovable
};
enum __attribute__((enum_extensibility(open))) SCNNodeFocusBehavior : NSInteger;
typedef enum SCNNodeFocusBehavior SCNNodeFocusBehavior;

/// What a node does to the focus of a remote.
enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNNodeFocusBehavior : NSInteger {
    /// Nothing.
    SCNNodeFocusBehaviorNone = 0,
    /// It hides others from it.
    SCNNodeFocusBehaviorOccluding,
    /// It can have it.
    SCNNodeFocusBehaviorFocusable
};

/// A place in a scene, with what is there and the nodes that go with it.
__attribute__((visibility("default")))
@interface SCNNode : NSObject <NSCopying, NSSecureCoding, SCNAnimatable, SCNActionable, SCNBoundingVolume>
/// Makes an empty one.
+ (nonnull instancetype)node;
/// Makes one that shows a geometry.
+ (nonnull SCNNode *)nodeWithGeometry:(nullable SCNGeometry *)geometry;
/// Copies it and those below; what they show is shared.
- (nonnull instancetype)clone;
/// Makes one node with the shapes of it and all below.
- (nonnull instancetype)flattenedClone API_AVAILABLE(macos(10.9));
/// A name to find it by.
@property (copy, nonatomic, nullable) NSString *name;
/// The light here.
@property (retain, nonatomic, nullable) SCNLight *light;
/// The camera here.
@property (retain, nonatomic, nullable) SCNCamera *camera;
/// The shape here.
@property (retain, nonatomic, nullable) SCNGeometry *geometry;
/// How bones bend the shape.
@property (retain, nonatomic, nullable) SCNSkinner *skinner API_AVAILABLE(macos(10.9));
/// How other shapes bend it.
@property (retain, nonatomic, nullable) SCNMorpher *morpher API_AVAILABLE(macos(10.9));
/// From its space to its parent's, without the pivot.
@property (nonatomic) SCNMatrix4 transform;
/// From its space to the world.
@property (readonly, nonatomic) SCNMatrix4 worldTransform;
/// Moves it to where it has a transform in the world.
- (void)setWorldTransform:(SCNMatrix4)worldTransform API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Where it is in its parent's space.
@property (nonatomic) SCNVector3 position;
/// Where it is in the world.
@property (nonatomic) SCNVector3 worldPosition API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its turn as an axis and an angle around it, in radians.
@property (nonatomic) SCNVector4 rotation;
/// Its turn as a quaternion.
@property (nonatomic) SCNQuaternion orientation API_AVAILABLE(macos(10.10));
/// Its turn in the world.
@property (nonatomic) SCNQuaternion worldOrientation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its turn as angles around x, y and z, in radians, z's done first.
@property (nonatomic) SCNVector3 eulerAngles API_AVAILABLE(macos(10.10));
/// How big it is along its axes.
@property (nonatomic) SCNVector3 scale;
/// What counts as its own middle: the inverse goes before everything else.
@property (nonatomic) SCNMatrix4 pivot;
/// Whether it and those below aren't shown.
@property (getter=isHidden, nonatomic) BOOL hidden;
/// How opaque it and those below are, from 0 to 1.
@property (nonatomic) CGFloat opacity;
/// The order it is drawn in; the greater the later.
@property (nonatomic) NSInteger renderingOrder;
/// Whether it casts shadows.
@property (nonatomic) BOOL castsShadow API_AVAILABLE(macos(10.10));
/// Whether it moves much. It is kept, and changes nothing here.
@property (nonatomic) SCNMovabilityHint movabilityHint API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// The node it is in.
@property (readonly, nonatomic, nullable) SCNNode *parentNode;
/// The nodes in it.
@property (readonly, nonatomic) NSArray<SCNNode *> * _Nonnull childNodes;
/// Adds a node at the end, out of where it was.
- (void)addChildNode:(nonnull SCNNode *)child;
/// Puts a node in at an index.
- (void)insertChildNode:(nonnull SCNNode *)child atIndex:(NSUInteger)index;
/// Takes it out of its parent.
- (void)removeFromParentNode;
/// Puts another node in the place of a child.
- (void)replaceChildNode:(nonnull SCNNode *)oldChild with:(nonnull SCNNode *)newChild;
/// The first node in it with a name, those further down too if wanted.
- (nullable SCNNode *)childNodeWithName:(nonnull NSString *)name recursively:(BOOL)recursively;
/// The nodes below that a block picks.
- (nonnull NSArray<SCNNode *> *)childNodesPassingTest:(nonnull BOOL (^)(SCNNode * _Nonnull __strong, BOOL * _Nonnull))predicate;
/// Runs a block for each node below.
- (void)enumerateChildNodesUsingBlock:(nonnull void (^)(SCNNode * _Nonnull __strong, BOOL * _Nonnull))block API_AVAILABLE(macos(10.10));
/// Runs a block for this node and each below.
- (void)enumerateHierarchyUsingBlock:(nonnull void (^)(SCNNode * _Nonnull __strong, BOOL * _Nonnull))block API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
/// Takes a place from its space to another node's; no node is the world.
- (SCNVector3)convertPosition:(SCNVector3)position toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.9));
/// Takes a place from another node's space to its own.
- (SCNVector3)convertPosition:(SCNVector3)position fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.9));
/// Takes a direction from its space to another node's.
- (SCNVector3)convertVector:(SCNVector3)vector toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Takes a direction from another node's space to its own.
- (SCNVector3)convertVector:(SCNVector3)vector fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Takes a transform from its space to another node's.
- (SCNMatrix4)convertTransform:(SCNMatrix4)transform toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.9));
/// Takes a transform from another node's space to its own.
- (SCNMatrix4)convertTransform:(SCNMatrix4)transform fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.9));
/// Its body in the world of forces.
@property (retain, nonatomic, nullable) SCNPhysicsBody *physicsBody API_AVAILABLE(macos(10.10));
/// The force field it is the middle of.
@property (retain, nonatomic, nullable) SCNPhysicsField *physicsField API_AVAILABLE(macos(10.10));
/// What holds for it, in order.
@property (copy, nullable) NSArray<SCNConstraint *> *constraints API_AVAILABLE(macos(10.9));
/// Core Image filters for what it shows. They are kept, and not drawn.
@property (copy, nonatomic, nullable) NSArray<CIFilter *> *filters API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(watchos);
/// How it is shown now, with what animations and forces have done.
@property (readonly, nonatomic) SCNNode * _Nonnull presentationNode;
/// Whether actions, animations and particles stand still from here down.
@property (getter=isPaused, nonatomic) BOOL paused API_AVAILABLE(macos(10.10));
/// Draws in its place.
@property (assign, nonatomic, nullable) id<SCNNodeRendererDelegate> rendererDelegate;
/// Where a line in its space goes through it and those below.
- (nonnull NSArray<SCNHitTestResult *> *)hitTestWithSegmentFromPoint:(SCNVector3)pointA toPoint:(SCNVector3)pointB options:(nullable NSDictionary<NSString *,id> *)options API_AVAILABLE(macos(10.9));
/// The kinds it counts as.
@property (nonatomic) NSUInteger categoryBitMask API_AVAILABLE(macos(10.10));
@end

/// Directions, and moves by them.
@interface SCNNode(Transforms)
/// Up in a node's own space, +y.
@property (readonly, nonatomic, class) SCNVector3 localUp API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Right in a node's own space, +x.
@property (readonly, nonatomic, class) SCNVector3 localRight API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Front in a node's own space, -z.
@property (readonly, nonatomic, class) SCNVector3 localFront API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its up, in the world.
@property (readonly, nonatomic) SCNVector3 worldUp API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its right, in the world.
@property (readonly, nonatomic) SCNVector3 worldRight API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its front, in the world.
@property (readonly, nonatomic) SCNVector3 worldFront API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Turns its front to a place in the world.
- (void)lookAt:(SCNVector3)worldTarget API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Turns a side of it to a place in the world, with a way that is up.
- (void)lookAt:(SCNVector3)worldTarget up:(SCNVector3)worldUp localFront:(SCNVector3)localFront API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Moves it along its own axes.
- (void)localTranslateBy:(SCNVector3)translation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Turns it in its own space.
- (void)localRotateBy:(SCNQuaternion)rotation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Turns it around a place in the world.
- (void)rotateBy:(SCNQuaternion)worldRotation aroundTarget:(SCNVector3)worldTarget API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@end

/// Draws a node itself.
@protocol SCNNodeRendererDelegate <NSObject>
@optional
/// Draws a node; the arguments have its matrices.
- (void)renderNode:(nonnull SCNNode *)node renderer:(nonnull SCNRenderer *)renderer arguments:(nonnull NSDictionary<NSString *,id> *)arguments;
@end

/// The same with SIMD's types.
@interface SCNNode(SIMD)
/// From its space to its parent's.
@property (nonatomic) simd_float4x4 simdTransform API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Where it is in its parent's space.
@property (nonatomic) simd_float3 simdPosition API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its turn as an axis and an angle.
@property (nonatomic) simd_float4 simdRotation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its turn as a quaternion.
@property (nonatomic) simd_quatf simdOrientation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its turn as angles around x, y and z.
@property (nonatomic) simd_float3 simdEulerAngles API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How big it is along its axes.
@property (nonatomic) simd_float3 simdScale API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// What counts as its own middle.
@property (nonatomic) simd_float4x4 simdPivot API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Where it is in the world.
@property (nonatomic) simd_float3 simdWorldPosition API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its turn in the world.
@property (nonatomic) simd_quatf simdWorldOrientation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// From its space to the world.
@property (nonatomic) simd_float4x4 simdWorldTransform API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Takes a position from its space to another node's.
- (simd_float3)simdConvertPosition:(simd_float3)position toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Takes a position from another node's space to its own.
- (simd_float3)simdConvertPosition:(simd_float3)position fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Takes a vector from its space to another node's.
- (simd_float3)simdConvertVector:(simd_float3)vector toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Takes a vector from another node's space to its own.
- (simd_float3)simdConvertVector:(simd_float3)vector fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Takes a transform from its space to another node's.
- (simd_float4x4)simdConvertTransform:(simd_float4x4)transform toNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Takes a transform from another node's space to its own.
- (simd_float4x4)simdConvertTransform:(simd_float4x4)transform fromNode:(nullable SCNNode *)node API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Up in a node's own space.
@property (readonly, nonatomic, class) simd_float3 simdLocalUp API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Right in a node's own space.
@property (readonly, nonatomic, class) simd_float3 simdLocalRight API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Front in a node's own space.
@property (readonly, nonatomic, class) simd_float3 simdLocalFront API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its up, in the world.
@property (readonly, nonatomic) simd_float3 simdWorldUp API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its right, in the world.
@property (readonly, nonatomic) simd_float3 simdWorldRight API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Its front, in the world.
@property (readonly, nonatomic) simd_float3 simdWorldFront API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Turns its front to a place in the world.
- (void)simdLookAt:(simd_float3)worldTarget API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Turns a side of it to a place in the world.
- (void)simdLookAt:(simd_float3)worldTarget up:(simd_float3)worldUp localFront:(simd_float3)localFront API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Moves it along its own axes.
- (void)simdLocalTranslateBy:(simd_float3)translation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Turns it in its own space.
- (void)simdLocalRotateBy:(simd_quatf)rotation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Turns it around a place in the world.
- (void)simdRotateBy:(simd_quatf)worldRotation aroundTarget:(simd_float3)worldTarget API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@end

/// The focus of a remote.
@interface SCNNode(Focus)
/// What it does to the focus. It is kept; there is no focus here.
@property (nonatomic) SCNNodeFocusBehavior focusBehavior API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
