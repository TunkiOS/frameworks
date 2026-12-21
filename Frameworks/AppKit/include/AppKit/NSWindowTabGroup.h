#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

@class NSWindow;

/// The windows that share one tab bar, in the order of their tabs.
API_AVAILABLE(macos(10.13))
@interface NSWindowTabGroup : NSObject
/// The tabbing identifier the windows of the group have in common.
@property (readonly, copy) NSWindowTabbingIdentifier identifier;
/// The windows of the group, in the order of their tabs.
@property (readonly, copy) NSArray<NSWindow *> *windows;
/// Whether the overview of all tabs is shown.
@property (getter=isOverviewVisible) BOOL overviewVisible;
/// Whether the tab bar shows: when the group has more than one window, or after it is turned on.
@property (readonly, getter=isTabBarVisible) BOOL tabBarVisible;
/// The window whose tab is chosen; not retained.
@property (weak) NSWindow *selectedWindow;
/// Adds a window as the last tab, taking it out of its own group.
- (void)addWindow:(NSWindow *)window;
/// Adds a window as the tab at the index, taking it out of its own group.
- (void)insertWindow:(NSWindow *)window atIndex:(NSInteger)index;
/// Takes a window out of the group into a group of its own.
- (void)removeWindow:(NSWindow *)window;
@end

NS_ASSUME_NONNULL_END
