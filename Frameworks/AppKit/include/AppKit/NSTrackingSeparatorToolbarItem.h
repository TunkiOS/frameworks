#import <AppKit/NSToolbarItem.h>

@class NSSplitView;

NS_ASSUME_NONNULL_BEGIN

/// A toolbar separator that lines up with a split view's divider.
@interface NSTrackingSeparatorToolbarItem : NSToolbarItem
/// The split view whose divider the separator follows.
@property (strong) NSSplitView *splitView;
/// Which of the split view's dividers the separator follows.
@property NSInteger dividerIndex;
@end

/// Making a tracking separator.
@interface NSTrackingSeparatorToolbarItem (NSTrackingSeparatorToolbarItemFactory)
/// A separator of the identifier following a divider of the split view.
+ (instancetype)trackingSeparatorToolbarItemWithIdentifier:(NSToolbarItemIdentifier)identifier splitView:(NSSplitView *)splitView dividerIndex:(NSInteger)dividerIndex;
@end

NS_ASSUME_NONNULL_END
