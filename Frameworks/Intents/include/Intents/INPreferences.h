#pragma once
#include <os/availability.h>
#import <Intents/INSiriAuthorizationStatus.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INPreferences : NSObject
+ (INSiriAuthorizationStatus)siriAuthorizationStatus API_AVAILABLE(watchos(6.0));
+ (void)requestSiriAuthorization:(nonnull void (^)(INSiriAuthorizationStatus))handler API_AVAILABLE(watchos(6.0));
+ (nonnull NSString *)siriLanguageCode;
@end

#ifdef __cplusplus
}
#endif
