#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@implementation NSTrackingSeparatorToolbarItem (NSTrackingSeparatorToolbarItemFactory)

+ (instancetype)trackingSeparatorToolbarItemWithIdentifier:(NSToolbarItemIdentifier)identifier splitView:(NSSplitView *)splitView dividerIndex:(NSInteger)dividerIndex {
    NSTrackingSeparatorToolbarItem *item = [[self alloc] initWithItemIdentifier:identifier];
    item.splitView = splitView;
    item.dividerIndex = dividerIndex;
    return item;
}

@end
#endif
