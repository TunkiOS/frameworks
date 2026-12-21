#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

/// A group whose items are made one per entry, with labels where given.
static NSToolbarItemGroup *makeGroup(Class groupClass, NSToolbarItemIdentifier identifier, NSUInteger count,
                                     void (^configure)(NSToolbarItem *item, NSUInteger index),
                                     NSToolbarItemGroupSelectionMode selectionMode, NSArray<NSString *> *_Nullable labels,
                                     id _Nullable target, SEL _Nullable action) {
    NSToolbarItemGroup *group = [[groupClass alloc] initWithItemIdentifier:identifier];
    NSMutableArray<NSToolbarItem *> *items = [NSMutableArray arrayWithCapacity:count];
    for (NSUInteger index = 0; index < count; index++) {
        NSToolbarItem *item = [[NSToolbarItem alloc] initWithItemIdentifier:[NSUUID UUID].UUIDString];
        if (index < labels.count) item.label = labels[index];
        configure(item, index);
        [items addObject:item];
    }
    group.selectionMode = selectionMode;
    group.subitems = items;
    group.target = target;
    group.action = action;
    return group;
}

@implementation NSToolbarItemGroup (NSToolbarItemGroupFactories)

+ (instancetype)groupWithItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier titles:(NSArray<NSString *> *)titles selectionMode:(NSToolbarItemGroupSelectionMode)selectionMode labels:(nullable NSArray<NSString *> *)labels target:(nullable id)target action:(nullable SEL)action {
    return (id)makeGroup(self, itemIdentifier, titles.count, ^(NSToolbarItem *item, NSUInteger index) {
        item.title = titles[index];
    }, selectionMode, labels, target, action);
}

+ (instancetype)groupWithItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier images:(NSArray<NSImage *> *)images selectionMode:(NSToolbarItemGroupSelectionMode)selectionMode labels:(nullable NSArray<NSString *> *)labels target:(nullable id)target action:(nullable SEL)action {
    return (id)makeGroup(self, itemIdentifier, images.count, ^(NSToolbarItem *item, NSUInteger index) {
        item.image = images[index];
    }, selectionMode, labels, target, action);
}

@end

NS_ASSUME_NONNULL_END
#endif
