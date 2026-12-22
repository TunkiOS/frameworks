#pragma once
#include <os/availability.h>
#import <NetworkExtension/NEFilterProvider.h>

@class NEFilterFlow;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEFilterControlProvider : NEFilterProvider
@property (copy, nullable) NSDictionary<NSString *,NSDictionary<NSString *,NSObject *> *> *remediationMap API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy, nullable) NSDictionary<NSString *,NSString *> *URLAppendStringMap API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)handleRemediationForFlow:(nonnull NEFilterFlow *)flow completionHandler:(nonnull void (^)(NEFilterControlVerdict * _Nonnull))completionHandler API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)handleNewFlow:(nonnull NEFilterFlow *)flow completionHandler:(nonnull void (^)(NEFilterControlVerdict * _Nonnull))completionHandler API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
- (void)notifyRulesChanged API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
