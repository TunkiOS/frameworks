#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

NS_ASSUME_NONNULL_BEGIN

/// The key the badge is kept under on its item.
static char NSToolbarItemBadgeKey;

@implementation NSToolbarItem (NSToolbarItemBadge)

- (nullable NSItemBadge *)badge {
    return objc_getAssociatedObject(self, &NSToolbarItemBadgeKey);
}

- (void)setBadge:(nullable NSItemBadge *)badge {
    objc_setAssociatedObject(self, &NSToolbarItemBadgeKey, badge, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

@end

NS_ASSUME_NONNULL_END
#endif
