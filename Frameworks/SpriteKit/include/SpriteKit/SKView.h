#pragma once
#import <SpriteKit/SpriteKitBase.h>
#if SKVIEW_AVAILABLE
@class SKScene, SKTransition, SKTexture, SKNode;
@protocol SKViewDelegate;
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN
/// A view that renders and animates a scene.
SK_EXPORT @interface SKView : UIView
#else
#import <Cocoa/Cocoa.h>
NS_ASSUME_NONNULL_BEGIN
/// A view that renders and animates a scene.
SK_EXPORT @interface SKView : NSView <NSSecureCoding>
#endif
/// When YES, the scene's simulation and animation are suspended.
@property (nonatomic, getter = isPaused) BOOL paused;
/// Shows the current frame rate as an on-screen overlay.
@property (nonatomic) BOOL showsFPS;
/// Shows the number of draw passes per frame as an overlay.
@property (nonatomic) BOOL showsDrawCount;
/// Shows the number of nodes in the scene as an overlay.
@property (nonatomic) BOOL showsNodeCount;
/// Shows the number of quads drawn per frame as an overlay.
@property (nonatomic) BOOL showsQuadCount API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Draws outlines of physics bodies and joints.
@property (nonatomic) BOOL showsPhysics API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Draws the regions of physics fields.
@property (nonatomic) BOOL showsFields API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// When YES, the view renders on its own thread rather than in step with the main run loop.
@property (nonatomic, getter=isAsynchronous) BOOL asynchronous;
/// Whether the view may be composited with transparent regions showing what is behind it.
@property (nonatomic) BOOL allowsTransparency API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// When YES, siblings are drawn in an unspecified order rather than child-list order, which lets the renderer batch them.
@property (nonatomic) BOOL ignoresSiblingOrder;
/// Whether nodes that lie outside the visible area are skipped when drawing.
@property (nonatomic) BOOL shouldCullNonVisibleNodes API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The target number of frames rendered each second.
@property (nonatomic) NSInteger preferredFramesPerSecond API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// When YES, the view does not allocate a depth/stencil buffer.
@property (nonatomic) BOOL disableDepthStencilBuffer;
/// Receives a callback to decide whether each frame should be rendered.
@property (nonatomic, weak, nullable) NSObject<SKViewDelegate> *delegate API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Deprecated: the number of display refreshes between frames.
@property (nonatomic) NSInteger frameInterval NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: the target frame rate; use preferredFramesPerSecond.
@property(nonatomic) float preferredFrameRate NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Makes the scene the one displayed by the view, or removes the current scene when nil.
- (void)presentScene:(nullable SKScene *)scene;
/// Presents a scene using an animated transition from the current one.
- (void)presentScene:(SKScene *)scene transition:(SKTransition *)transition;
/// The scene currently shown by the view, or nil.
@property (nonatomic, readonly, nullable) SKScene *scene;
/// Renders a node and its descendants into a new texture.
- (nullable SKTexture *)textureFromNode:(SKNode *)node;
/// Renders the part of a node tree inside the crop rectangle into a new texture.
- (nullable SKTexture *)textureFromNode:(SKNode *)node crop:(CGRect)crop;
/// Converts a point from view coordinates into the given scene's coordinates.
- (CGPoint)convertPoint:(CGPoint)point toScene:(SKScene *)scene;
/// Converts a point from the given scene's coordinates into view coordinates.
- (CGPoint)convertPoint:(CGPoint)point fromScene:(SKScene *)scene;
@end
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @protocol SKViewDelegate <NSObject>
@optional
/// Asks whether the view should render a frame at the given time in seconds; return NO to skip it.
- (BOOL)view:(SKView *)view shouldRenderAtTime:(NSTimeInterval)time;
@end
NS_ASSUME_NONNULL_END
#endif
