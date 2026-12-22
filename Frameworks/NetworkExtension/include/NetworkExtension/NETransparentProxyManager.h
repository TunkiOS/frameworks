#pragma once
#include <os/availability.h>
#include <NetworkExtension/NEVPNManager.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos)
@interface NETransparentProxyManager : NEVPNManager
+ (void)loadAllFromPreferencesWithCompletionHandler:(nonnull void (^)(NSArray<NETransparentProxyManager *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
@end

#endif

#ifdef __cplusplus
}
#endif
