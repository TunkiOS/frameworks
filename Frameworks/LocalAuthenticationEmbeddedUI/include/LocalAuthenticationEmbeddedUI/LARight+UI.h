#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LARight.h>
#import <LocalAuthenticationEmbeddedUI/LAPresentationContext.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos)
@interface LARight(UI)
- (void)authorizeWithLocalizedReason:(nonnull NSString *)localizedReason inPresentationContext:(nonnull LAPresentationContext)presentationContext completion:(nonnull void (^)(NSError * _Nullable))handler __attribute__((swift_name("authorize(localizedReason:in:completion:)")));
@end

#ifdef __cplusplus
}
#endif
