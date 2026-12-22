#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>

@protocol NCWidgetSearchViewDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios)
@interface NCWidgetSearchViewController : NSViewController
@property (weak, nullable) id<NCWidgetSearchViewDelegate> delegate API_UNAVAILABLE(ios);
@property (copy, nullable) NSArray<id> *searchResults API_UNAVAILABLE(ios);
@property (copy, nullable) NSString *searchDescription API_UNAVAILABLE(ios);
@property (copy, nullable) NSString *searchResultsPlaceholderString API_UNAVAILABLE(ios);
@property (copy, nullable) NSString *searchResultKeyPath API_UNAVAILABLE(ios);
@end

API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios)
@protocol NCWidgetSearchViewDelegate <NSObject>
- (void)widgetSearch:(nonnull NCWidgetSearchViewController *)controller searchForTerm:(nonnull NSString *)searchTerm maxResults:(NSUInteger)max API_UNAVAILABLE(ios);
- (void)widgetSearchTermCleared:(nonnull NCWidgetSearchViewController *)controller API_UNAVAILABLE(ios);
- (void)widgetSearch:(nonnull NCWidgetSearchViewController *)controller resultSelected:(nonnull id)object API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
