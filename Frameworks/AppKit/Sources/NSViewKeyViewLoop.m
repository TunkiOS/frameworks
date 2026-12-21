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

- (NSView *)previousValidKeyView {
    NSHashTable<NSView *> *seen = [NSHashTable hashTableWithOptions:NSPointerFunctionsObjectPointerPersonality | NSPointerFunctionsWeakMemory];
    for (NSView *view = self.previousKeyView; view != nil && ![seen containsObject:view]; view = view.previousKeyView) {
        if (view.canBecomeKeyView) return view;
        [seen addObject:view];
    }
    return nil;
}

@end

// The nearest opaque view, which the view does not retain; it is always in the view's own
// superview chain, so it lives as long as the view is in it.
@implementation NSView (NSOpaqueAncestor)

// QUIRK: outside a window there is none, and in one the window's outermost view answers when no
// view on the way up is opaque (observed on macOS 27.0.1); pinned by ViewAdditionTests.
- (NSView *)opaqueAncestor {
    if (self.window == nil) return nil;
    NSView *top = self;
    for (NSView *view = self; view != nil; view = view.superview) {
        if (view.isOpaque) return view;
        top = view;
    }
    return top;
}

@end
#endif
