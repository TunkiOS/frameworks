#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
@class SCNScene;
@class SCNNode;
@class SCNHitTestResult;
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// A node that draws a SceneKit scene as part of a SpriteKit scene.
SK_EXPORT @interface SK3DNode : SKNode
/// Initializes the node with the size of the area in which the 3D scene is drawn.
- (instancetype)initWithViewportSize:(CGSize)viewportSize NS_DESIGNATED_INITIALIZER;
/// Initializes the node from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Creates a node with the given viewport size.
+ (instancetype)nodeWithViewportSize:(CGSize)viewportSize;
/// The size, in points, of the area in which the 3D scene is drawn.
@property CGSize viewportSize;
/// The SceneKit scene the node displays.
@property (nonatomic, retain, nullable) SCNScene *scnScene;
/// The time, in seconds, used to evaluate the scene's animations.
@property(nonatomic) NSTimeInterval sceneTime;
/// Returns the 3D scene objects found at a point in the node's 2D coordinate space.
- (NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(nullable NSDictionary<NSString *, id> *)options;
/// Converts a point in the 3D scene to viewport coordinates.
- (vector_float3)projectPoint:(vector_float3)point;
/// Converts a point in viewport coordinates, with depth, to the 3D scene.
- (vector_float3)unprojectPoint:(vector_float3)point;
/// Whether the scene's animations advance automatically.
@property(getter=isPlaying) BOOL playing;
/// Whether the scene's animations restart when they reach the end.
@property(nonatomic) BOOL loops;
/// The camera node used to view the scene.
@property(nonatomic, retain, nullable) SCNNode *pointOfView;
/// Whether a default light is added when the scene has none.
@property(nonatomic) BOOL autoenablesDefaultLighting;
@end
NS_ASSUME_NONNULL_END
