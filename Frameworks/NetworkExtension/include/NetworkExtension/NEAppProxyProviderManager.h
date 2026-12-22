#pragma once
#include <os/availability.h>
#import <NetworkExtension/NETunnelProviderManager.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEAppProxyProviderManager : NETunnelProviderManager
+ (void)loadAllFromPreferencesWithCompletionHandler:(nonnull void (^)(NSArray<NEAppProxyProviderManager *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
