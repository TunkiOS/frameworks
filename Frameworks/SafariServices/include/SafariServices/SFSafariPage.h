#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>

@class SFSafariPageProperties;
@class SFSafariTab;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFSafariPage : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)dispatchMessageToScriptWithName:(nonnull NSString *)messageName userInfo:(nullable NSDictionary<NSString *,id> *)userInfo;
- (void)reload;
- (void)getPagePropertiesWithCompletionHandler:(nonnull void (^)(SFSafariPageProperties * _Nullable))completionHandler;
- (void)getContainingTabWithCompletionHandler:(nonnull void (^)(SFSafariTab * _Nonnull))completionHandler API_AVAILABLE(macos(10.14.4));
- (void)getScreenshotOfVisibleAreaWithCompletionHandler:(nonnull void (^)(NSImage * _Nullable))completionHandler API_AVAILABLE(macos(10.14.4));
@end

#endif

#ifdef __cplusplus
}
#endif
