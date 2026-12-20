#pragma once
#import <SpriteKit/SKCameraNode.h>
#import <SpriteKit/SKEffectNode.h>
#import <SpriteKit/SpriteKitBase.h>
#if SKVIEW_AVAILABLE
@class SKView;
#endif
@class SKPhysicsWorld, AVAudioEngine;
NS_ASSUME_NONNULL_BEGIN
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKSceneScaleMode) {
    /// Scene scale mode fill.
    SKSceneScaleModeFill,
    /// Scene scale mode aspect fill.
    SKSceneScaleModeAspectFill,
    /// Scene scale mode aspect fit.
    SKSceneScaleModeAspectFit,
    /// Scene scale mode resize fill.
    SKSceneScaleModeResizeFill
} NS_ENUM_AVAILABLE(10_9, 7_0);
API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @protocol SKSceneDelegate <NSObject>
@optional
/// Instance method: update for scene.
- (void)update:(NSTimeInterval)currentTime forScene:(SKScene *)scene;
/// Instance method: did evaluate actions for scene.
- (void)didEvaluateActionsForScene:(SKScene *)scene;
/// Instance method: did simulate physics for scene.
- (void)didSimulatePhysicsForScene:(SKScene *)scene;
/// Instance method: did apply constraints for scene.
- (void)didApplyConstraintsForScene:(SKScene *)scene;
/// Instance method: did finish update for scene.
- (void)didFinishUpdateForScene:(SKScene *)scene;
@end
/// The scene class.
SK_EXPORT @interface SKScene : SKEffectNode
/// Instance method: init with size.
- (instancetype)initWithSize:(CGSize)size;
/// Class method: scene with size.
+ (instancetype)sceneWithSize:(CGSize)size;
/// Instance method: scene did load.
- (void)sceneDidLoad API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The size.
@property (nonatomic) CGSize size;
/// The scale mode.
@property (nonatomic) SKSceneScaleMode scaleMode;
/// The camera.
@property (nonatomic, weak, nullable) SKCameraNode *camera API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// The listener.
@property (nonatomic, weak, nullable) SKNode *listener API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
#if __has_include(<AVFoundation/AVAudioEngine.h>)
/// The audio engine (read only).
@property (nonatomic, retain, readonly) AVAudioEngine *audioEngine API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
#endif
/// The background color.
@property (nonatomic, retain) SKColor *backgroundColor;
/// The delegate.
@property (nonatomic, weak, nullable) id<SKSceneDelegate> delegate API_AVAILABLE(ios(8.0), tvos(9.0), watchos(2.0), macos(10.10));
/// The anchor point.
@property (nonatomic) CGPoint anchorPoint;
/// The physics world (read only).
@property (nonatomic, readonly) SKPhysicsWorld *physicsWorld;
#if SKVIEW_AVAILABLE
/// The view (read only).
@property (nonatomic, weak, readonly, nullable) SKView *view;
/// Instance method: convert point from view.
- (CGPoint)convertPointFromView:(CGPoint)point;
/// Instance method: convert point to view.
- (CGPoint)convertPointToView:(CGPoint)point;
#endif
/// Instance method: update.
- (void)update:(NSTimeInterval)currentTime;
/// Instance method: did evaluate actions.
- (void)didEvaluateActions;
/// Instance method: did simulate physics.
- (void)didSimulatePhysics;
/// Instance method: did apply constraints.
- (void)didApplyConstraints API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Instance method: did finish update.
- (void)didFinishUpdate API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
#if SKVIEW_AVAILABLE
/// Instance method: did move to view.
- (void)didMoveToView:(SKView *)view;
/// Instance method: will move from view.
- (void)willMoveFromView:(SKView *)view;
#endif
/// Instance method: did change size.
- (void)didChangeSize:(CGSize)oldSize;
@end
NS_ASSUME_NONNULL_END
