#pragma once
#import <SpriteKit/SpriteKitBase.h>

NS_ASSUME_NONNULL_BEGIN

#if __has_include(<CoreImage/CIFilter.h>)
@class CIFilter;
#endif

/// The side a scene transition moves toward.
typedef NS_ENUM(NSInteger, SKTransitionDirection) {
    /// Toward the top of the view.
    SKTransitionDirectionUp,
    /// Toward the bottom of the view.
    SKTransitionDirectionDown,
    /// Toward the right edge of the view.
    SKTransitionDirectionRight,
    /// Toward the left edge of the view.
    SKTransitionDirectionLeft
} API_AVAILABLE(macos(10.9), ios(7.0));

/// How a view replaces its presented scene with another one.
SK_EXPORT
@interface SKTransition : NSObject <NSCopying>

/// Blends the outgoing scene into the incoming one.
+ (SKTransition *)crossFadeWithDuration:(NSTimeInterval)sec;
/// Fades the outgoing scene to black, then shows the incoming one.
+ (SKTransition *)fadeWithDuration:(NSTimeInterval)sec;
/// Fades the outgoing scene to a color, then shows the incoming one.
+ (SKTransition *)fadeWithColor:(SKColor *)color duration:(NSTimeInterval)sec;
/// Turns the view around a vertical axis to show the incoming scene.
+ (SKTransition *)flipHorizontalWithDuration:(NSTimeInterval)sec;
/// Turns the view around a horizontal axis to show the incoming scene.
+ (SKTransition *)flipVerticalWithDuration:(NSTimeInterval)sec;
/// Slides the outgoing scene away to uncover the incoming one.
+ (SKTransition *)revealWithDirection:(SKTransitionDirection)direction duration:(NSTimeInterval)sec;
/// Slides the incoming scene over the outgoing one.
+ (SKTransition *)moveInWithDirection:(SKTransitionDirection)direction duration:(NSTimeInterval)sec;
/// Pushes the outgoing scene off as the incoming one slides in.
+ (SKTransition *)pushWithDirection:(SKTransitionDirection)direction duration:(NSTimeInterval)sec;
/// Opens two doors, left and right, onto the incoming scene.
+ (SKTransition *)doorsOpenHorizontalWithDuration:(NSTimeInterval)sec;
/// Opens two doors, top and bottom, onto the incoming scene.
+ (SKTransition *)doorsOpenVerticalWithDuration:(NSTimeInterval)sec;
/// Closes two doors, left and right, over the outgoing scene.
+ (SKTransition *)doorsCloseHorizontalWithDuration:(NSTimeInterval)sec;
/// Closes two doors, top and bottom, over the outgoing scene.
+ (SKTransition *)doorsCloseVerticalWithDuration:(NSTimeInterval)sec;
/// Opens doors onto the incoming scene as it grows toward the viewer.
+ (SKTransition *)doorwayWithDuration:(NSTimeInterval)sec;

#if __has_include(<CoreImage/CIFilter.h>)
/// Uses a Core Image transition filter taking an input and a target image.
+ (SKTransition *)transitionWithCIFilter:(CIFilter *)filter duration:(NSTimeInterval)sec;
#endif

/// Whether the incoming scene is paused while the transition runs. The default is YES.
@property (nonatomic) BOOL pausesIncomingScene;
/// Whether the outgoing scene is paused while the transition runs. The default is YES.
@property (nonatomic) BOOL pausesOutgoingScene;

@end

NS_ASSUME_NONNULL_END
