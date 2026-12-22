#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios)
@interface NCWidgetController : NSObject
+ (nonnull instancetype)widgetController API_UNAVAILABLE(ios);
+ (nonnull NCWidgetController *)defaultWidgetController __attribute__((deprecated("No longer supported."))) API_UNAVAILABLE(ios);
- (void)setHasContent:(BOOL)flag forWidgetWithBundleIdentifier:(nonnull NSString *)bundleID API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
