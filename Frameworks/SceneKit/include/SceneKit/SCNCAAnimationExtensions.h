#pragma once
#include <os/availability.h>
#import <SceneKit/SCNAnimation.h>

/// Core Animation's animations, for SceneKit's objects.
@interface CAAnimation(SCNAnimation) <SCNAnimation>
@end

/// What SceneKit adds to Core Animation's.
@interface CAAnimation(SceneKitAdditions)
/// Makes one from SceneKit's.
+ (nonnull CAAnimation *)animationWithSCNAnimation:(nonnull SCNAnimation *)animation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Whether it goes by the scene's time, and not from when it was added.
@property BOOL usesSceneTimeBase;
/// How long its effect takes to be full.
@property CGFloat fadeInDuration API_AVAILABLE(macos(10.9));
/// How long its effect takes to fade at the end.
@property CGFloat fadeOutDuration API_AVAILABLE(macos(10.9));
/// What to run as the animation passes some points.
@property (copy, nonatomic, nullable) NSArray<SCNAnimationEvent *> *animationEvents API_AVAILABLE(macos(10.9));
@end
