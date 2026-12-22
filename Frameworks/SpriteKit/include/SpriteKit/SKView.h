#pragma once
#import <SpriteKit/SpriteKitBase.h>
#if SKVIEW_AVAILABLE
@class SKScene, SKTransition, SKTexture, SKNode;
@protocol SKViewDelegate;
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN
/// A view that shows a scene and runs it: each frame it updates the scene's actions and physics and draws the result.
/// Ours draws with a CPU renderer; the options that only tune the system's GPU renderer are stored without effect.
/// See https://developer.apple.com/documentation/spritekit/skview
SK_EXPORT @interface SKView : UIView
#else
#import <Cocoa/Cocoa.h>
NS_ASSUME_NONNULL_BEGIN
/// A view that shows a scene and runs it: each frame it updates the scene's actions and physics and draws the result.
/// Ours draws with a CPU renderer; the options that only tune the system's GPU renderer are stored without effect.
/// See https://developer.apple.com/documentation/spritekit/skview
SK_EXPORT @interface SKView : NSView <NSSecureCoding>
#endif
/// Whether the view has stopped running the scene: no updates, actions or physics, and no new frames.
@property (nonatomic, getter = isPaused) BOOL paused;
/// Whether the frame rate, smoothed over recent frames, is written at the bottom right of the view.
@property (nonatomic) BOOL showsFPS;
/// Whether the number of draw batches in each frame is written at the bottom right of the view.
@property (nonatomic) BOOL showsDrawCount;
/// Whether the number of nodes in the scene, the scene included, is written at the bottom right of the view.
@property (nonatomic) BOOL showsNodeCount;
/// Whether the number of quads drawn in each frame is written at the bottom right of the view.
@property (nonatomic) BOOL showsQuadCount API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether the outlines of physics bodies are drawn over the scene.
@property (nonatomic) BOOL showsPhysics API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether the areas of physics fields are drawn over the scene; ours is a simplified picture.
@property (nonatomic) BOOL showsFields API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether frames may be drawn off the main thread. Stored only: ours always draws on the main thread.
@property (nonatomic, getter=isAsynchronous) BOOL asynchronous;
/// Whether parts of the scene that are not opaque let the content behind the view show through. Stored only.
@property (nonatomic) BOOL allowsTransparency API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether drawing order comes from z position and tree depth alone, leaving the order among siblings free.
@property (nonatomic) BOOL ignoresSiblingOrder;
/// Whether nodes outside the visible area are left out of drawing; YES by default. Stored only: every node is drawn.
@property (nonatomic) BOOL shouldCullNonVisibleNodes API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// How many frames a second the view aims to draw; 0 or less means 60.
@property (nonatomic) NSInteger preferredFramesPerSecond API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Whether the view does without a depth and stencil buffer. Stored only: ours draws without one either way.
@property (nonatomic) BOOL disableDepthStencilBuffer;
/// An object asked before each frame whether to draw it. Not retained.
@property (nonatomic, weak, nullable) NSObject<SKViewDelegate> *delegate API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// An older way to set the frame rate, as display refreshes per frame. Stored only.
@property (nonatomic) NSInteger frameInterval NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older name for the frame rate the view aims for. Stored only; use `preferredFramesPerSecond`.
@property(nonatomic) float preferredFrameRate NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Shows the scene in the view at once, replacing the current one; nil leaves the view empty. The old scene is told it left the view, the new one that it arrived.
- (void)presentScene:(nullable SKScene *)scene;
/// Replaces the current scene with another through an animated transition.
- (void)presentScene:(SKScene *)scene transition:(SKTransition *)transition;
/// The scene the view is showing, or nil.
@property (nonatomic, readonly, nullable) SKScene *scene;
/// Draws a node and everything under it into a new texture the size of its accumulated frame. Nil if nothing can be drawn.
- (nullable SKTexture *)textureFromNode:(SKNode *)node;
/// Draws a node and everything under it into a new texture holding only the part inside the rectangle, measured from the node's position.
- (nullable SKTexture *)textureFromNode:(SKNode *)node crop:(CGRect)crop;
/// Maps a point in the view's coordinates to the scene's, taking the scene's scale mode, anchor point and camera into account.
- (CGPoint)convertPoint:(CGPoint)point toScene:(SKScene *)scene;
/// Maps a point in the scene's coordinates to the view's; the reverse of `convertPoint:toScene:`.
- (CGPoint)convertPoint:(CGPoint)point fromScene:(SKScene *)scene;
@end
/// Methods an object implements to control when a view draws.
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @protocol SKViewDelegate <NSObject>
@optional
/// Called before each frame with its time in seconds; returning NO skips the frame, so the scene is neither updated nor drawn.
- (BOOL)view:(SKView *)view shouldRenderAtTime:(NSTimeInterval)time;
@end
NS_ASSUME_NONNULL_END
#endif
