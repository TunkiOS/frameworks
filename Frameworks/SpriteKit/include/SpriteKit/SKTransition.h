#pragma once
#import <SpriteKit/SpriteKitBase.h>

NS_ASSUME_NONNULL_BEGIN

#if __has_include(<CoreImage/CIFilter.h>)
@class CIFilter;
#endif

/// The way the scenes move in a sliding transition.
typedef NS_ENUM(NSInteger, SKTransitionDirection) {
    /// Upward, toward the top of the view.
    SKTransitionDirectionUp,
    /// Downward, toward the bottom of the view.
    SKTransitionDirectionDown,
    /// Rightward, toward the right edge of the view.
    SKTransitionDirectionRight,
    /// Leftward, toward the left edge of the view.
    SKTransitionDirectionLeft
} API_AVAILABLE(macos(10.9), ios(7.0));

/// An animated change from one scene to the next, passed to a view's `presentScene:transition:`.
/// See https://developer.apple.com/documentation/spritekit/sktransition
SK_EXPORT
@interface SKTransition : NSObject <NSCopying>

/// The old scene fades out while the new one fades in on top of it, over the duration in seconds.
+ (SKTransition *)crossFadeWithDuration:(NSTimeInterval)sec;
/// The old scene fades to black, then the new one fades in from black.
+ (SKTransition *)fadeWithDuration:(NSTimeInterval)sec;
/// Like `fadeWithDuration:`, through the given color instead of black.
+ (SKTransition *)fadeWithColor:(SKColor *)color duration:(NSTimeInterval)sec;
/// The view turns over about its vertical axis, showing the new scene on its back.
+ (SKTransition *)flipHorizontalWithDuration:(NSTimeInterval)sec;
/// The view turns over about its horizontal axis, showing the new scene on its back.
+ (SKTransition *)flipVerticalWithDuration:(NSTimeInterval)sec;
/// The old scene slides off in the direction, uncovering the new one lying still beneath it.
+ (SKTransition *)revealWithDirection:(SKTransitionDirection)direction duration:(NSTimeInterval)sec;
/// The new scene slides in, moving in the direction, and covers the old one, which stays still.
+ (SKTransition *)moveInWithDirection:(SKTransitionDirection)direction duration:(NSTimeInterval)sec;
/// Both scenes slide together in the direction, the new one pushing the old one out of view.
+ (SKTransition *)pushWithDirection:(SKTransitionDirection)direction duration:(NSTimeInterval)sec;
/// The old scene splits down the middle and its halves slide apart sideways, uncovering the new one.
+ (SKTransition *)doorsOpenHorizontalWithDuration:(NSTimeInterval)sec;
/// The old scene splits across the middle and its halves slide apart up and down, uncovering the new one.
+ (SKTransition *)doorsOpenVerticalWithDuration:(NSTimeInterval)sec;
/// Two halves of the new scene slide in from the left and right edges and meet in the middle over the old one.
+ (SKTransition *)doorsCloseHorizontalWithDuration:(NSTimeInterval)sec;
/// Two halves of the new scene slide in from the top and bottom edges and meet in the middle over the old one.
+ (SKTransition *)doorsCloseVerticalWithDuration:(NSTimeInterval)sec;
/// The old scene opens like a pair of doors swinging away while the new scene comes forward from behind them.
+ (SKTransition *)doorwayWithDuration:(NSTimeInterval)sec;

#if __has_include(<CoreImage/CIFilter.h>)
/// A transition drawn by a Core Image transition filter. Ours keeps the filter but cross-fades instead, as the engine has no Core Image.
+ (SKTransition *)transitionWithCIFilter:(CIFilter *)filter duration:(NSTimeInterval)sec;
#endif

/// Whether the new scene stays frozen until the transition ends; YES by default.
@property (nonatomic) BOOL pausesIncomingScene;
/// Whether the old scene freezes as the transition starts; YES by default.
@property (nonatomic) BOOL pausesOutgoingScene;

@end

NS_ASSUME_NONNULL_END
