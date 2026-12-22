#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class ASAuthorizationPublicKeyCredentialLargeBlobRegistrationInput;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface ASPasskeyRegistrationCredentialExtensionInput : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, nullable) ASAuthorizationPublicKeyCredentialLargeBlobRegistrationInput *largeBlob;
@end

#else
API_UNAVAILABLE(ios) int (id);
#endif

#ifdef __cplusplus
}
#endif
