// Placeholder bodies for what NotificationCenter declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <NotificationCenter/NotificationCenter.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "NotificationCenter: %s is not implemented\n", name);
    abort();
}


@implementation NCWidgetController
+ (nonnull instancetype)widgetController { Stop(__func__); }
+ (nonnull NCWidgetController *)defaultWidgetController { Stop(__func__); }
- (void)setHasContent:(BOOL)flag forWidgetWithBundleIdentifier:(nonnull NSString *)bundleID { Stop(__func__); }
@end

@implementation NCWidgetListViewController
- (id<NCWidgetListViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<NCWidgetListViewDelegate>)value { Stop(__func__); }
- (NSArray<id> *)contents { Stop(__func__); }
- (void)setContents:(NSArray<id> *)value { Stop(__func__); }
- (NSUInteger)minimumVisibleRowCount { Stop(__func__); }
- (void)setMinimumVisibleRowCount:(NSUInteger)value { Stop(__func__); }
- (BOOL)hasDividerLines { Stop(__func__); }
- (void)setHasDividerLines:(BOOL)value { Stop(__func__); }
- (BOOL)editing { Stop(__func__); }
- (void)setEditing:(BOOL)value { Stop(__func__); }
- (BOOL)showsAddButtonWhenEditing { Stop(__func__); }
- (void)setShowsAddButtonWhenEditing:(BOOL)value { Stop(__func__); }
- (nonnull NSViewController *)viewControllerAtRow:(NSUInteger)row makeIfNecessary:(BOOL)makeIfNecesary { Stop(__func__); }
- (NSUInteger)rowForViewController:(nonnull NSViewController *)viewController { Stop(__func__); }
@end

@implementation NCWidgetSearchViewController
- (id<NCWidgetSearchViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<NCWidgetSearchViewDelegate>)value { Stop(__func__); }
- (NSArray<id> *)searchResults { Stop(__func__); }
- (void)setSearchResults:(NSArray<id> *)value { Stop(__func__); }
- (NSString *)searchDescription { Stop(__func__); }
- (void)setSearchDescription:(NSString *)value { Stop(__func__); }
- (NSString *)searchResultsPlaceholderString { Stop(__func__); }
- (void)setSearchResultsPlaceholderString:(NSString *)value { Stop(__func__); }
- (NSString *)searchResultKeyPath { Stop(__func__); }
- (void)setSearchResultKeyPath:(NSString *)value { Stop(__func__); }
@end

@implementation NSViewController (NotificationCenterPlaceholders)
- (void)presentViewControllerInWidget:(nonnull NSViewController *)viewController { Stop(__func__); }
@end
