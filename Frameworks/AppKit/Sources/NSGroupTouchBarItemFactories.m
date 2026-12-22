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

/// A group of the items that may shrink only in the ways allowed, all at
/// once.
+ (instancetype)groupItemWithIdentifier:(NSTouchBarItemIdentifier)identifier items:(NSArray<NSTouchBarItem *> *)items allowedCompressionOptions:(NSUserInterfaceCompressionOptions *)allowedCompressionOptions {
    NSGroupTouchBarItem *group = [self groupItemWithIdentifier:identifier items:items];
    group.prioritizedCompressionOptions = @[ allowedCompressionOptions ];
    return group;
}

/// QUIRK: on macOS 27.0.1 an alert-style group made its items equally wide
/// and gave each 108 points; pinned by TouchBarItemTests.
+ (instancetype)alertStyleGroupItemWithIdentifier:(NSTouchBarItemIdentifier)identifier {
    NSGroupTouchBarItem *group = [[self alloc] initWithIdentifier:identifier];
    group.prefersEqualWidths = YES;
    group.preferredItemWidth = 108;
    return group;
}

@end

NS_ASSUME_NONNULL_END

#endif
