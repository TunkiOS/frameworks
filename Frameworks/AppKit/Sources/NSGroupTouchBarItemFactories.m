#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Written in Objective-C so that the factory makes an instance of the class
// it is sent to.

NS_ASSUME_NONNULL_BEGIN

@implementation NSGroupTouchBarItem (NSGroupTouchBarItemFactories)

+ (instancetype)groupItemWithIdentifier:(NSTouchBarItemIdentifier)identifier items:(NSArray<NSTouchBarItem *> *)items {
    NSGroupTouchBarItem *group = [[self alloc] initWithIdentifier:identifier];
    NSMutableArray<NSTouchBarItemIdentifier> *identifiers = [NSMutableArray arrayWithCapacity:items.count];
    for (NSTouchBarItem *item in items) [identifiers addObject:item.identifier];
    group.groupTouchBar.templateItems = [NSSet setWithArray:items];
    group.groupTouchBar.defaultItemIdentifiers = identifiers;
    return group;
}

@end

NS_ASSUME_NONNULL_END

#endif
