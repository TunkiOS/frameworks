#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// The stretch is kept beside the view: nothing draws with it.
static const void *const UIViewContentStretchKey = &UIViewContentStretchKey;

@implementation UIView (UIViewContentStretch)

- (CGRect)contentStretch {
    NSValue *kept = objc_getAssociatedObject(self, UIViewContentStretchKey);
    return kept ? kept.CGRectValue : CGRectMake(0, 0, 1, 1);
}

- (void)setContentStretch:(CGRect)contentStretch {
    objc_setAssociatedObject(self, UIViewContentStretchKey, [NSValue valueWithCGRect:contentStretch], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end
