#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
@class SCNScene;
@class SCNNode;
@class SCNHitTestResult;
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// A node that shows a picture of a SceneKit scene, redrawn every frame, inside the SpriteKit scene.
/// Ours finds SceneKit at run time, so it draws only once the program has loaded SceneKit and a Metal device exists; otherwise it stays blank.
/// See https://developer.apple.com/documentation/spritekit/sk3dnode
SK_EXPORT @interface SK3DNode : SKNode
/// Makes a node whose picture of the 3D scene has this size, in points.
- (instancetype)initWithViewportSize:(CGSize)viewportSize NS_DESIGNATED_INITIALIZER;
/// Restores a node from an archive, with a 1 by 1 point viewport.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Class form of `initWithViewportSize:`.
+ (instancetype)nodeWithViewportSize:(CGSize)viewportSize;
/// The size of the node's picture of the 3D scene, in points.
@property CGSize viewportSize;
/// The SceneKit scene the node shows; nil leaves the node blank.
@property (nonatomic, retain, nullable) SCNScene *scnScene;
/// The scene time, in seconds, at which the 3D scene's animations are evaluated.
@property(nonatomic) NSTimeInterval sceneTime;
/// The 3D objects under a point, nearest first. The point is in the picture's pixels with the origin at the bottom left; the options are SceneKit's hit-test options.
- (NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(nullable NSDictionary<NSString *, id> *)options;
/// Maps a point in the 3D scene to the picture: x and y in pixels from the bottom left, z the depth.
- (vector_float3)projectPoint:(vector_float3)point;
/// Maps a picture point with a depth back into the 3D scene; the reverse of `projectPoint:`.
- (vector_float3)unprojectPoint:(vector_float3)point;
/// Whether `sceneTime` moves forward on its own as frames are drawn.
@property(getter=isPlaying) BOOL playing;
/// Whether `sceneTime` wraps back to the start when it passes the scene's end time. A scene with no end time never wraps.
@property(nonatomic) BOOL loops;
/// The node whose camera the scene is seen through; nil lets SceneKit choose.
@property(nonatomic, retain, nullable) SCNNode *pointOfView;
/// Whether a light is supplied for a scene that has none of its own. YES for a new node.
@property(nonatomic) BOOL autoenablesDefaultLighting;
@end
NS_ASSUME_NONNULL_END
