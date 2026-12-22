#pragma once
#include <os/availability.h>

@class ASAuthorizationPublicKeyCredentialLargeBlobAssertionOutput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface ASPasskeyAssertionCredentialExtensionOutput : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithLargeBlobOutput:(nullable ASAuthorizationPublicKeyCredentialLargeBlobAssertionOutput *)largeBlob;
@property (readonly, copy, nonatomic, nullable) ASAuthorizationPublicKeyCredentialLargeBlobAssertionOutput *largeBlobAssertionOutput;
@end

#ifdef __cplusplus
}
#endif
