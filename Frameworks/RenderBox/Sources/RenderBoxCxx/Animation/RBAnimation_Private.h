//
//  RBAnimation_Private.h
//  RenderBox

#pragma once

#include <RenderBox/RBAnimation.h>

#if RB_OBJC_FOUNDATION && defined(__cplusplus)
#include "Animation.hpp"

@interface RBAnimation ()
- (const ORB::Animation &)orb_animation __attribute__((objc_direct));
- (void)setORBAnimation:(const ORB::Animation &)animation __attribute__((objc_direct));
@end
#endif
