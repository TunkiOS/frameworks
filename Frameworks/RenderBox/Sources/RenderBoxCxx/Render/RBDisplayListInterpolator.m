//
//  RBDisplayListInterpolator.m
//  RenderBox

#include <RenderBox/RBDisplayListInterpolator.h>

#if RB_OBJC_FOUNDATION

RBDisplayListInterpolatorOptionKey const RBDisplayListInterpolatorTransition = @"transition";
RBDisplayListInterpolatorOptionKey const RBDisplayListInterpolatorAnimation = @"animation";
RBDisplayListInterpolatorOptionKey const RBDisplayListInterpolatorFadeInOutFraction = @"fadeInOutFraction";

@implementation RBDisplayListInterpolator

- (void)drawInState:(RBDrawingState)state by:(float)by {}

@end

#endif /* RB_OBJC_FOUNDATION */
