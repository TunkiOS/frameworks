#pragma once
#import <SpriteKit/SKCameraNode.h>
#import <SpriteKit/SKEffectNode.h>
#import <SpriteKit/SpriteKitBase.h>
#if SKVIEW_AVAILABLE
@class SKView;
#endif
@class SKPhysicsWorld, AVAudioEngine;
NS_ASSUME_NONNULL_BEGIN
/// How a scene's size is fitted to the view showing it when the two differ.
typedef NS_ENUM(NSInteger, SKSceneScaleMode) {
    /// Stretches each axis separately so the scene exactly covers the view; shapes may be distorted.
    SKSceneScaleModeFill,
    /// Scales both axes by the same factor until the scene covers the view; the parts that spill over are cut off.
    SKSceneScaleModeAspectFill,
    /// Scales both axes by the same factor until the whole scene fits in the view; the space left over shows bars.
    SKSceneScaleModeAspectFit,
    /// Changes the scene's size to the view's, so one scene point is one view point.
    SKSceneScaleModeResizeFill
} NS_ENUM_AVAILABLE(10_9, 7_0);
/// Methods an object implements to take part in a scene's frame cycle without subclassing the scene.
API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @protocol SKSceneDelegate <NSObject>
@optional
/// Called at the start of each frame with the time in seconds. When the delegate implements it, the scene's own `update:` is not called.
- (void)update:(NSTimeInterval)currentTime forScene:(SKScene *)scene;
/// Called each frame once actions have run; replaces the scene's `didEvaluateActions`.
- (void)didEvaluateActionsForScene:(SKScene *)scene;
/// Called each frame once the physics step is done; replaces the scene's `didSimulatePhysics`.
- (void)didSimulatePhysicsForScene:(SKScene *)scene;
/// Called each frame once constraints have been applied; replaces the scene's `didApplyConstraints`.
- (void)didApplyConstraintsForScene:(SKScene *)scene;
/// Called last in each frame, before drawing; replaces the scene's `didFinishUpdate`.
- (void)didFinishUpdateForScene:(SKScene *)scene;
@end
/// The root of a tree of nodes that a view shows. Each frame it calls `update:`, runs actions, steps physics, applies constraints and is then drawn, with a callback after each stage.
/// See https://developer.apple.com/documentation/spritekit/skscene
SK_EXPORT @interface SKScene : SKEffectNode
/// Makes a scene of the size, in points.
- (instancetype)initWithSize:(CGSize)size;
/// Class form of `initWithSize:`.
+ (instancetype)sceneWithSize:(CGSize)size;
/// Called once the scene is ready, for subclasses to set up their content. Ours calls it only for scenes loaded from a file.
- (void)sceneDidLoad API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The size of the area the scene shows, in scene points. Changing it calls `didChangeSize:`.
@property (nonatomic) CGSize size;
/// How the scene's size is fitted to its view.
@property (nonatomic) SKSceneScaleMode scaleMode;
/// A camera node in the scene that decides what is shown; nil shows the scene placed by its anchor point.
@property (nonatomic, weak, nullable) SKCameraNode *camera API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// The node that positional audio nodes are heard from, as if it were the listener's ears.
@property (nonatomic, weak, nullable) SKNode *listener API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
#if __has_include(<AVFoundation/AVAudioEngine.h>)
/// The AVFoundation audio engine for the scene's sound, made on first use. Audio nodes made around an AVFoundation node are connected to it when the scene is shown.
@property (nonatomic, retain, readonly) AVAudioEngine *audioEngine API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
#endif
/// The color behind everything the scene draws.
@property (nonatomic, retain) SKColor *backgroundColor;
/// An object called at each stage of the frame instead of the scene's own methods. Not retained.
@property (nonatomic, weak, nullable) id<SKSceneDelegate> delegate API_AVAILABLE(ios(8.0), tvos(9.0), watchos(2.0), macos(10.10));
/// Where the scene's origin lies in the view, as a fraction of its size; (0, 0), the bottom left, by default. Not used while a camera is set.
@property (nonatomic) CGPoint anchorPoint;
/// The physics simulation of the scene's bodies.
@property (nonatomic, readonly) SKPhysicsWorld *physicsWorld;
#if SKVIEW_AVAILABLE
/// The view showing the scene, or nil.
@property (nonatomic, weak, readonly, nullable) SKView *view;
/// Maps a point in the view's coordinates to the scene's.
- (CGPoint)convertPointFromView:(CGPoint)point;
/// Maps a point in the scene's coordinates to the view's.
- (CGPoint)convertPointToView:(CGPoint)point;
#endif
/// Called first in each frame with the current time in seconds, for subclasses to run their game logic. Does nothing by default.
- (void)update:(NSTimeInterval)currentTime;
/// Called each frame once actions have run. Does nothing by default.
- (void)didEvaluateActions;
/// Called each frame once the physics step is done. Does nothing by default.
- (void)didSimulatePhysics;
/// Called each frame once constraints have been applied. Does nothing by default.
- (void)didApplyConstraints API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Called last in each frame, before drawing. Does nothing by default.
- (void)didFinishUpdate API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
#if SKVIEW_AVAILABLE
/// Called when a view starts showing the scene. Does nothing by default.
- (void)didMoveToView:(SKView *)view;
/// Called when a view is about to stop showing the scene. Does nothing by default.
- (void)willMoveFromView:(SKView *)view;
#endif
/// Called after the scene's size changes, with the size it had before. Does nothing by default.
- (void)didChangeSize:(CGSize)oldSize;
@end
NS_ASSUME_NONNULL_END
