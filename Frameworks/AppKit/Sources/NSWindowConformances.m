#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

// What a window and a title bar accessory answer as animatable property
// containers, and what a window answers as an identified, validating object.
// Changes made through an animator apply at once, so the animator is the
// object itself; animations set on the object are kept and handed back.

static char animationsKey;
static char identifierKey;

// A basic animation that is removed when it ends, as the defaults of windows and accessories are.
static CAAnimation *removedBasicAnimation(void) {
    CABasicAnimation *animation = [CABasicAnimation animation];
    animation.fillMode = kCAFillModeRemoved;
    return animation;
}

@implementation NSWindow (NSWindowAnimatablePropertyContainer)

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

// QUIRK: a window animates its frame and its alpha value by default, with basic animations that
// are removed when they end; other keys get none (observed through defaultAnimationForKey: on
// macOS 27.0.1); pinned by ViewControllerAdditionTests.
+ (id)defaultAnimationForKey:(NSAnimatablePropertyKey)key {
    if ([key isEqualToString:@"frame"] || [key isEqualToString:@"alphaValue"]) return removedBasicAnimation();
    return nil;
}

- (NSUserInterfaceItemIdentifier)identifier {
    return objc_getAssociatedObject(self, &identifierKey);
}

- (void)setIdentifier:(NSUserInterfaceItemIdentifier)identifier {
    objc_setAssociatedObject(self, &identifierKey, identifier, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

// QUIRK: closing, miniaturizing and zooming need the matching style; the toolbar actions need a
// toolbar (one the user may customize, for the palette); full screen needs the full-screen
// collection behavior; the tab bar needs a tab group, and the other tab actions a second tab; any
// other action is valid (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
- (BOOL)validateUserInterfaceItem:(id<NSValidatedUserInterfaceItem>)item {
    SEL action = item.action;
    NSWindowStyleMask style = self.styleMask;
    if (action == @selector(performClose:)) return (style & NSWindowStyleMaskClosable) != 0;
    if (action == @selector(performMiniaturize:)) return (style & NSWindowStyleMaskMiniaturizable) != 0;
    if (action == @selector(performZoom:)) return (style & NSWindowStyleMaskResizable) != 0;
    if (action == @selector(toggleToolbarShown:)) return self.toolbar != nil;
    if (action == @selector(runToolbarCustomizationPalette:)) return self.toolbar.allowsUserCustomization;
    if (action == @selector(toggleFullScreen:)) return (self.collectionBehavior & NSWindowCollectionBehaviorFullScreenPrimary) != 0;
    if (action == @selector(toggleTabBar:)) return self.tabGroup != nil;
    if (action == @selector(selectNextTab:) || action == @selector(selectPreviousTab:) || action == @selector(moveTabToNewWindow:) ||
        action == @selector(mergeAllWindows:) || action == @selector(toggleTabOverview:)) {
        return self.tabbedWindows.count > 1;
    }
    return YES;
}

// A full-screen item is titled for what it would do.
- (BOOL)validateMenuItem:(NSMenuItem *)menuItem {
    if (menuItem.action == @selector(toggleFullScreen:)) {
        menuItem.title = (self.styleMask & NSWindowStyleMaskFullScreen) ? @"Exit Full Screen" : @"Enter Full Screen";
    }
    return [self validateUserInterfaceItem:menuItem];
}

@end

@implementation NSTitlebarAccessoryViewController (NSTitlebarAccessoryAnimatablePropertyContainer)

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

// QUIRK: an accessory animates only being hidden, with a basic animation removed when it ends
// (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
+ (id)defaultAnimationForKey:(NSAnimatablePropertyKey)key {
    return [key isEqualToString:@"hidden"] ? removedBasicAnimation() : nil;
}

@end
#endif
