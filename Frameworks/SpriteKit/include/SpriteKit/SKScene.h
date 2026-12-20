#pragma once
#import <SpriteKit/SKCameraNode.h>
#import <SpriteKit/SKEffectNode.h>
#import <SpriteKit/SpriteKitBase.h>
#if SKVIEW_AVAILABLE
@class SKView;
#endif
@class SKPhysicsWorld, AVAudioEngine;
NS_ASSUME_NONNULL_BEGIN
/// How a scene is scaled to fit the view that presents it.
typedef NS_ENUM(NSInteger, SKSceneScaleMode) {
    /// Stretches the scene to fill the view, ignoring aspect ratio.
    SKSceneScaleModeFill,
    /// Scales uniformly so the view is completely covered, cropping the excess.
    SKSceneScaleModeAspectFill,
    /// Scales uniformly so the whole scene is visible, leaving letterbox bars.
    SKSceneScaleModeAspectFit,
    /// Resizes the scene to match the view's size, without scaling.
    SKSceneScaleModeResizeFill
} NS_ENUM_AVAILABLE(10_9, 7_0);
API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @protocol SKSceneDelegate <NSObject>
@optional
/// Called once per frame before actions are evaluated, in place of the scene's own update method.
- (void)update:(NSTimeInterval)currentTime forScene:(SKScene *)scene;
/// Called each frame after actions have been evaluated.
- (void)didEvaluateActionsForScene:(SKScene *)scene;
/// Called each frame after physics has been simulated.
- (void)didSimulatePhysicsForScene:(SKScene *)scene;
/// Called each frame after constraints have been applied.
- (void)didApplyConstraintsForScene:(SKScene *)scene;
/// Called at the end of each frame's update, just before rendering.
- (void)didFinishUpdateForScene:(SKScene *)scene;
@end
/// The root node of a scene graph; it defines the coordinate space, runs the per-frame update cycle and owns the physics world.
SK_EXPORT @interface SKScene : SKEffectNode
/// Creates a scene with the given size in points.
- (instancetype)initWithSize:(CGSize)size;
/// Creates a scene with the given size in points.
+ (instancetype)sceneWithSize:(CGSize)size;
/// Called once after the scene has been created or unarchived.
- (void)sceneDidLoad API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The visible area of the scene in its own coordinate units.
@property (nonatomic) CGSize size;
/// How the scene is mapped onto its view.
@property (nonatomic) SKSceneScaleMode scaleMode;
/// The camera node that determines which part of the scene is shown, or nil for the default view.
@property (nonatomic, weak, nullable) SKCameraNode *camera API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// The node whose position defines where positional audio is heard from.
@property (nonatomic, weak, nullable) SKNode *listener API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
#if __has_include(<AVFoundation/AVAudioEngine.h>)
/// The audio engine used to play the scene's positional audio.
@property (nonatomic, retain, readonly) AVAudioEngine *audioEngine API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
#endif
/// The color the scene is cleared to before drawing.
@property (nonatomic, retain) SKColor *backgroundColor;
/// Receives callbacks at the stages of each frame's update cycle.
@property (nonatomic, weak, nullable) id<SKSceneDelegate> delegate API_AVAILABLE(ios(8.0), tvos(9.0), watchos(2.0), macos(10.10));
/// The point of the scene, in unit coordinates, that is placed at the view's origin; (0, 0) is the lower left.
@property (nonatomic) CGPoint anchorPoint;
/// The physics world that simulates bodies in this scene.
@property (nonatomic, readonly) SKPhysicsWorld *physicsWorld;
#if SKVIEW_AVAILABLE
/// The view currently presenting the scene, or nil.
@property (nonatomic, weak, readonly, nullable) SKView *view;
/// Converts a point from the presenting view's coordinates into scene coordinates.
- (CGPoint)convertPointFromView:(CGPoint)point;
/// Converts a point from scene coordinates into the presenting view's coordinates.
- (CGPoint)convertPointToView:(CGPoint)point;
#endif
/// Override to perform per-frame logic; called before actions are evaluated, with the current system time in seconds.
- (void)update:(NSTimeInterval)currentTime;
/// Called after the frame's actions have been evaluated.
- (void)didEvaluateActions;
/// Called after the frame's physics simulation.
- (void)didSimulatePhysics;
/// Called after the frame's constraints have been applied.
- (void)didApplyConstraints API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Called at the end of the update cycle, just before the frame is drawn.
- (void)didFinishUpdate API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
#if SKVIEW_AVAILABLE
/// Called when the scene is presented by a view.
- (void)didMoveToView:(SKView *)view;
/// Called just before the scene is removed from its view.
- (void)willMoveFromView:(SKView *)view;
#endif
/// Called after the scene's size changes, with the previous size.
- (void)didChangeSize:(CGSize)oldSize;
@end
NS_ASSUME_NONNULL_END
