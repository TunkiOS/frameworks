#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>

@protocol NCWidgetListViewDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios)
@interface NCWidgetListViewController : NSViewController
@property (weak, nullable) id<NCWidgetListViewDelegate> delegate API_UNAVAILABLE(ios);
@property (copy) NSArray<id> * _Nonnull contents API_UNAVAILABLE(ios);
@property (assign) NSUInteger minimumVisibleRowCount API_UNAVAILABLE(ios);
@property (assign) BOOL hasDividerLines API_UNAVAILABLE(ios);
@property (assign) BOOL editing API_UNAVAILABLE(ios);
@property (assign) BOOL showsAddButtonWhenEditing API_UNAVAILABLE(ios);
- (nonnull NSViewController *)viewControllerAtRow:(NSUInteger)row makeIfNecessary:(BOOL)makeIfNecesary API_UNAVAILABLE(ios);
- (NSUInteger)rowForViewController:(nonnull NSViewController *)viewController API_UNAVAILABLE(ios);
@end

API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios)
@protocol NCWidgetListViewDelegate <NSObject>
- (nonnull NSViewController *)widgetList:(nonnull NCWidgetListViewController *)list viewControllerForRow:(NSUInteger)row API_UNAVAILABLE(ios);
@optional
- (void)widgetListPerformAddAction:(nonnull NCWidgetListViewController *)list API_UNAVAILABLE(ios);
- (BOOL)widgetList:(nonnull NCWidgetListViewController *)list shouldReorderRow:(NSUInteger)row API_UNAVAILABLE(ios);
- (void)widgetList:(nonnull NCWidgetListViewController *)list didReorderRow:(NSUInteger)row toRow:(NSUInteger)newIndex API_UNAVAILABLE(ios);
- (BOOL)widgetList:(nonnull NCWidgetListViewController *)list shouldRemoveRow:(NSUInteger)row API_UNAVAILABLE(ios);
- (void)widgetList:(nonnull NCWidgetListViewController *)list didRemoveRow:(NSUInteger)row API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
