#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

/// Holds an object without retaining it, so that an associated object can be weak.
@interface AppKitWeakReference : NSObject
@property (nonatomic, weak) id object;
@end

@implementation AppKitWeakReference
@end

static char windowControllerKey;

@implementation NSWindow (NSWindowControllerOwner)
- (NSWindowController *)windowController {
    return ((AppKitWeakReference *)objc_getAssociatedObject(self, &windowControllerKey)).object;
}
- (void)setWindowController:(NSWindowController *)windowController {
    AppKitWeakReference *reference = [AppKitWeakReference new];
    reference.object = windowController;
    objc_setAssociatedObject(self, &windowControllerKey, reference, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
@end

@implementation NSWindow (NSWindowControllerFactory)
+ (instancetype)windowWithContentViewController:(NSViewController *)contentViewController {
    NSWindowStyleMask style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable;
    NSRect content = { NSZeroPoint, contentViewController.view.frame.size };
    NSWindow *window = [[self alloc] initWithContentRect:content styleMask:style backing:NSBackingStoreBuffered defer:NO];
    window.contentViewController = contentViewController;
    // QUIRK: a window made for a controller with no title is titled "Untitled". Observed with
    // NSWindow(contentViewController:) on macOS 27.0.1; pinned by ControllerTests.
    window.title = contentViewController.title ?: @"Untitled";
    return window;
}
@end

@implementation NSSplitViewItem (NSSplitViewItemFactories)
+ (instancetype)splitViewItemWithViewController:(NSViewController *)viewController {
    NSSplitViewItem *item = [[self alloc] init];
    [item _compatSetBehavior:NSSplitViewItemBehaviorDefault viewController:viewController];
    return item;
}
+ (instancetype)sidebarWithViewController:(NSViewController *)viewController {
    NSSplitViewItem *item = [[self alloc] init];
    [item _compatSetBehavior:NSSplitViewItemBehaviorSidebar viewController:viewController];
    return item;
}
+ (instancetype)contentListWithViewController:(NSViewController *)viewController {
    NSSplitViewItem *item = [[self alloc] init];
    [item _compatSetBehavior:NSSplitViewItemBehaviorContentList viewController:viewController];
    return item;
}
+ (instancetype)inspectorWithViewController:(NSViewController *)viewController {
    NSSplitViewItem *item = [[self alloc] init];
    [item _compatSetBehavior:NSSplitViewItemBehaviorInspector viewController:viewController];
    return item;
}
@end
#endif
