#import <UIKit/UIResponder.h>
#import <objc/runtime.h>

static const void *const UIResponderTouchBarKey = &UIResponderTouchBarKey;

// NSTouchBar is AppKit's class; Swift cannot name it here, so this part of
// the responder is written in Objective-C.
@implementation UIResponder (UIResponderTouchBarProvider)

- (NSTouchBar *)touchBar {
    NSTouchBar *bar = objc_getAssociatedObject(self, UIResponderTouchBarKey);
    if (bar) return bar;
    // Asked again on each read while it makes none, as the system does.
    bar = [self makeTouchBar];
    if (bar) objc_setAssociatedObject(self, UIResponderTouchBarKey, bar, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return bar;
}

- (void)setTouchBar:(NSTouchBar *)touchBar {
    objc_setAssociatedObject(self, UIResponderTouchBarKey, touchBar, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSTouchBar *)makeTouchBar { return nil; }

@end
