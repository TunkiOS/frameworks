#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

// A view as an animatable property container. Changes made through the animator
// apply at once, so the animator is the view itself; the animations set on a
// view are kept and handed back, and the class names a default animation for
// each key it would animate.

static char animationsKey;

// QUIRK: the frame's and bounds' parts, the alpha value and the corner radius get a basic
// animation that fills backwards; being hidden and ordering in and out get a transition; the
// frame as a whole and other keys get none. Observed through defaultAnimationForKey: on macOS
// 27.0.1; pinned by ViewAdditionTests.
static NSSet<NSString *> *basicAnimationKeys(void) {
    static NSSet<NSString *> *keys;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        keys = [NSSet setWithArray:@[@"bounds", @"frameOrigin", @"frameSize", @"frameRotation", @"boundsOrigin", @"boundsSize",
                                     @"boundsRotation", @"alphaValue", @"cornerRadius"]];
    });
    return keys;
}

static NSSet<NSString *> *transitionKeys(void) {
    static NSSet<NSString *> *keys;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        keys = [NSSet setWithArray:@[@"hidden", @"NSAnimationTriggerOrderIn", @"NSAnimationTriggerOrderOut"]];
    });
    return keys;
}

@implementation NSView (NSAnimation)

- (instancetype)animator {
    return self;
}

- (NSDictionary<NSAnimatablePropertyKey, id> *)animations {
    return objc_getAssociatedObject(self, &animationsKey) ?: @{};
}

- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey, id> *)animations {
    objc_setAssociatedObject(self, &animationsKey, [animations copy], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (id)animationForKey:(NSAnimatablePropertyKey)key {
    return self.animations[key] ?: [[self class] defaultAnimationForKey:key];
}

+ (id)defaultAnimationForKey:(NSAnimatablePropertyKey)key {
    CAAnimation *animation = nil;
    if ([basicAnimationKeys() containsObject:key]) animation = [CABasicAnimation animation];
    else if ([transitionKeys() containsObject:key]) animation = [CATransition animation];
    animation.fillMode = kCAFillModeBackwards;
    return animation;
}

@end
#endif
