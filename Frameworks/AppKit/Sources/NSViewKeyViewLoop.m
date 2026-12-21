#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

// The key view loop. Its links do not retain the views they name, which a
// property written in Swift cannot do, so they are kept here as unretained
// associated objects.

static char nextKeyViewKey;
static char previousKeyViewKey;

@implementation NSView (NSKeyViewLoop)

- (NSView *)nextKeyView { return objc_getAssociatedObject(self, &nextKeyViewKey); }

- (void)setNextKeyView:(NSView *)view {
    NSView *old = self.nextKeyView;
    if (old.previousKeyView == self) objc_setAssociatedObject(old, &previousKeyViewKey, nil, OBJC_ASSOCIATION_ASSIGN);
    objc_setAssociatedObject(self, &nextKeyViewKey, view, OBJC_ASSOCIATION_ASSIGN);
    if (view) objc_setAssociatedObject(view, &previousKeyViewKey, self, OBJC_ASSOCIATION_ASSIGN);
}

- (NSView *)previousKeyView { return objc_getAssociatedObject(self, &previousKeyViewKey); }

- (NSView *)nextValidKeyView {
    NSHashTable<NSView *> *seen = [NSHashTable hashTableWithOptions:NSPointerFunctionsObjectPointerPersonality | NSPointerFunctionsWeakMemory];
    for (NSView *view = self.nextKeyView; view != nil && ![seen containsObject:view]; view = view.nextKeyView) {
        if (view.canBecomeKeyView) return view;
        [seen addObject:view];
    }
    return nil;
}

@end
#endif
