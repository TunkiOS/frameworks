#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private))
@interface ASAuthorizationPublicKeyCredentialPRFRegistrationOutput : NSObject
@property (readonly, nonatomic) BOOL isSupported;
@property (readonly, nonatomic, nullable) NSData *first;
@property (readonly, nonatomic, nullable) NSData *second;
@end

#ifdef __cplusplus
}
#endif
