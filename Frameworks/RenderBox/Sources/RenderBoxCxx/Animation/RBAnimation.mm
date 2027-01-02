//
//  RBAnimation.mm
//  RenderBox

#include <RenderBox/RBAnimation.h>

#if RB_OBJC_FOUNDATION

#include "RBAnimation_Private.h"

@implementation RBAnimation {
    ORB::Animation _animation;
}

- (id)copyWithZone:(NSZone *)zone {
    RBAnimation *copy = [RBAnimation new];
    copy->_animation = _animation;
    return copy;
}

- (BOOL)isEqual:(id)object {
    return [object isKindOfClass:[RBAnimation class]]
        && _animation == ((RBAnimation *)object)->_animation;
}

- (NSUInteger)hash { return _animation.hash(); }
- (BOOL)orb_isEmpty { return _animation.empty(); }
- (void)removeAll { _animation.clear(); }

- (double)activeDuration {
    return _animation.active_duration();
}

- (void)addSpringDuration:(double)duration mass:(double)mass stiffness:(double)stiffness damping:(double)damping initialVelocity:(double)velocity {
    _animation.add_spring(duration, mass, stiffness, damping, velocity);
}

- (void)addPreset:(unsigned int)preset duration:(double)duration {
    _animation.add_preset(preset, duration);
}

- (void)addBezierDuration:(double)duration controlPoint1:(CGPoint)point1 controlPoint2:(CGPoint)point2 {
    _animation.add_bezier(duration, point1.x, point1.y, point2.x, point2.y);
}

- (void)addSampledFunctionWithDuration:(double)duration count:(size_t)count values:(const float *)values {
    _animation.add_samples(duration, count, values);
}

- (void)addDelay:(double)delay { _animation.add_delay(delay); }
- (void)addSpeed:(double)speed { _animation.add_speed(speed); }

- (void)addRepeatCount:(double)count autoreverses:(BOOL)autoreverses {
    _animation.add_repeat(count, autoreverses);
}

- (const ORB::Animation &)orb_animation { return _animation; }
- (void)setORBAnimation:(const ORB::Animation &)animation { _animation = animation; }

// Evaluation requires the animation engine.

@end

#endif /* RB_OBJC_FOUNDATION */
