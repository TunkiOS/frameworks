#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

// The constraint is CoreAutoLayout's class; that its constant can be changed through an animator is
// AppKit's. Changes are made at once: the animator is the constraint itself.

NS_ASSUME_NONNULL_BEGIN

static const char AnimationsKey;

@implementation NSLayoutConstraint (NSLayoutConstraintAnimation)

- (instancetype)animator { return self; }

- (NSDictionary<NSAnimatablePropertyKey, id> *)animations { return objc_getAssociatedObject(self, &AnimationsKey) ?: @{}; }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey, id> *)animations {
    objc_setAssociatedObject(self, &AnimationsKey, animations, OBJC_ASSOCIATION_COPY_NONATOMIC);
}
- (nullable id)animationForKey:(NSAnimatablePropertyKey)key { return self.animations[key]; }
+ (nullable id)defaultAnimationForKey:(NSAnimatablePropertyKey)key { return nil; }

@end

NS_ASSUME_NONNULL_END
#endif
