#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEAppPushProvider : NEProvider
@property (readonly, nullable) NSDictionary<NSString *,id> *providerConfiguration API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)startWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async(none))) API_DEPRECATED("No longer supported.", ios(14.0, 100000)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)start API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)stopWithReason:(NEProviderStopReason)reason completionHandler:(nonnull void (^)(void))completionHandler API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)reportIncomingCallWithUserInfo:(NSDictionary * _Nonnull)userInfo API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)reportPushToTalkMessageWithUserInfo:(NSDictionary * _Nonnull)userInfo API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(macos, macCatalyst, tvos, watchos);
- (void)handleTimerEvent API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)unmatchEthernet API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, watchos, tvos, visionos);
@end

#ifdef __cplusplus
}
#endif
