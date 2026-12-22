#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <Foundation/NSExtensionRequestHandling.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_UNAVAILABLE(ios) NCUpdateResult : NSUInteger;
typedef enum NCUpdateResult NCUpdateResult API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) NCUpdateResult : NSUInteger {
    NCUpdateResultNewData API_UNAVAILABLE(ios),
    NCUpdateResultNoData API_UNAVAILABLE(ios),
    NCUpdateResultFailed API_UNAVAILABLE(ios)
};

API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios)
@protocol NCWidgetProviding <NSExtensionRequestHandling>
@optional
- (void)widgetPerformUpdateWithCompletionHandler:(nonnull void (^)(NCUpdateResult))completionHandler API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios);
- (NSEdgeInsets)widgetMarginInsetsForProposedMarginInsets:(NSEdgeInsets)defaultMarginInset API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios);
@property (readonly) BOOL widgetAllowsEditing API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios);
- (void)widgetDidBeginEditing API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios);
- (void)widgetDidEndEditing API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios);
@end

@interface NSViewController(NCWidgetProvidingPresentationStyles)
- (void)presentViewControllerInWidget:(nonnull NSViewController *)viewController API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
