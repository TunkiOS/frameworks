#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class ASAuthorizationPublicKeyCredentialPRFAssertionInputValues;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private))
@interface ASAuthorizationPublicKeyCredentialPRFRegistrationInput : NSObject
+ (nonnull instancetype)checkForSupport;
- (nonnull instancetype)initWithInputValues:(nullable ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *)inputValues;
@property (readonly, nonatomic) BOOL shouldCheckForSupport;
@property (readonly, nonatomic, nullable) ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *inputValues;
@end

#else
API_UNAVAILABLE(ios) int (id);
#endif

#ifdef __cplusplus
}
#endif
