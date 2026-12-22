#pragma once
#include <os/availability.h>
#import <SceneKit/SCNAnimation.h>

@interface CAAnimation(SCNAnimation) <SCNAnimation>
@end

@interface CAAnimation(SceneKitAdditions)
+ (nonnull CAAnimation *)animationWithSCNAnimation:(nonnull SCNAnimation *)animation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
@property BOOL usesSceneTimeBase;
@property CGFloat fadeInDuration API_AVAILABLE(macos(10.9));
@property CGFloat fadeOutDuration API_AVAILABLE(macos(10.9));
@property (copy, nonatomic, nullable) NSArray<SCNAnimationEvent *> *animationEvents API_AVAILABLE(macos(10.9));
@end
