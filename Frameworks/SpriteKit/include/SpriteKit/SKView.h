#pragma once
#import <SpriteKit/SpriteKitBase.h>
#if SKVIEW_AVAILABLE
@class SKScene, SKTransition, SKTexture, SKNode;
@protocol SKViewDelegate;
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN
/// The view class.
SK_EXPORT @interface SKView : UIView
#else
#import <Cocoa/Cocoa.h>
NS_ASSUME_NONNULL_BEGIN
/// The view class.
SK_EXPORT @interface SKView : NSView <NSSecureCoding>
#endif
/// Whether it is paused.
@property (nonatomic, getter = isPaused) BOOL paused;
/// Whether shows fps.
@property (nonatomic) BOOL showsFPS;
/// Whether shows draw count.
@property (nonatomic) BOOL showsDrawCount;
/// Whether shows node count.
@property (nonatomic) BOOL showsNodeCount;
/// Whether shows quad count.
@property (nonatomic) BOOL showsQuadCount API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether shows physics.
@property (nonatomic) BOOL showsPhysics API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether shows fields.
@property (nonatomic) BOOL showsFields API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether it is asynchronous.
@property (nonatomic, getter=isAsynchronous) BOOL asynchronous;
/// Whether allows transparency.
@property (nonatomic) BOOL allowsTransparency API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether ignores sibling order.
@property (nonatomic) BOOL ignoresSiblingOrder;
/// Whether should cull non visible nodes.
@property (nonatomic) BOOL shouldCullNonVisibleNodes API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The preferred frames per second.
@property (nonatomic) NSInteger preferredFramesPerSecond API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Whether disable depth stencil buffer.
@property (nonatomic) BOOL disableDepthStencilBuffer;
/// The delegate.
@property (nonatomic, weak, nullable) NSObject<SKViewDelegate> *delegate API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The frame interval.
@property (nonatomic) NSInteger frameInterval NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The preferred frame rate.
@property(nonatomic) float preferredFrameRate NS_DEPRECATED(10_12, 10_12, 10_0, 10_0);
/// Instance method: present scene.
- (void)presentScene:(nullable SKScene *)scene;
/// Instance method: present scene transition.
- (void)presentScene:(SKScene *)scene transition:(SKTransition *)transition;
/// The scene (read only).
@property (nonatomic, readonly, nullable) SKScene *scene;
/// Instance method: texture from node.
- (nullable SKTexture *)textureFromNode:(SKNode *)node;
/// Instance method: texture from node crop.
- (nullable SKTexture *)textureFromNode:(SKNode *)node crop:(CGRect)crop;
/// Instance method: convert point to scene.
- (CGPoint)convertPoint:(CGPoint)point toScene:(SKScene *)scene;
/// Instance method: convert point from scene.
- (CGPoint)convertPoint:(CGPoint)point fromScene:(SKScene *)scene;
@end
SK_EXPORT API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12)) @protocol SKViewDelegate <NSObject>
@optional
/// Instance method: view should render at time.
- (BOOL)view:(SKView *)view shouldRenderAtTime:(NSTimeInterval)time;
@end
NS_ASSUME_NONNULL_END
#endif
