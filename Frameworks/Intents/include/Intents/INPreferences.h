#pragma once
#include <os/availability.h>
#import <Intents/INSiriAuthorizationStatus.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What the user has set for requests.
API_AVAILABLE(ios(10.0), watchos(3.2), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INPreferences : NSObject
/// Whether the app may take requests.
+ (INSiriAuthorizationStatus)siriAuthorizationStatus API_AVAILABLE(watchos(6.0));
/// Asks the user to allow requests.
+ (void)requestSiriAuthorization:(nonnull void (^)(INSiriAuthorizationStatus))handler API_AVAILABLE(watchos(6.0));
/// The language that requests are in.
+ (nonnull NSString *)siriLanguageCode;
@end

#ifdef __cplusplus
}
#endif
