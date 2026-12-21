#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@implementation NSGridView (NSGridViewFactory)
+ (instancetype)gridViewWithNumberOfColumns:(NSInteger)columnCount rows:(NSInteger)rowCount {
    NSGridView *grid = [[self alloc] initWithFrame:NSZeroRect];
    for (NSInteger column = 0; column < columnCount; column++) [grid addColumnWithViews:@[]];
    for (NSInteger row = 0; row < rowCount; row++) [grid addRowWithViews:@[]];
    return grid;
}

+ (instancetype)gridViewWithViews:(NSArray<NSArray<NSView *> *> *)rows {
    NSGridView *grid = [[self alloc] initWithFrame:NSZeroRect];
    for (NSArray<NSView *> *row in rows) [grid addRowWithViews:row];
    return grid;
}
@end

@implementation NSTabViewItem (NSTabViewItemFactory)
+ (instancetype)tabViewItemWithViewController:(NSViewController *)viewController {
    NSTabViewItem *item = [[self alloc] initWithIdentifier:nil];
    item.view = nil;
    item.viewController = viewController;
    item.label = viewController.title ?: @"";
    return item;
}
@end
#endif
