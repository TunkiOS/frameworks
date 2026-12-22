#pragma once
#include <os/availability.h>
#include <NetworkExtension/NEVPNProtocol.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) NEVPNIKEAuthenticationMethod : NSInteger;
typedef enum NEVPNIKEAuthenticationMethod NEVPNIKEAuthenticationMethod;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEVPNIKEAuthenticationMethod : NSInteger {
    NEVPNIKEAuthenticationMethodNone = 0,
    NEVPNIKEAuthenticationMethodCertificate = 1,
    NEVPNIKEAuthenticationMethodSharedSecret = 2
};
#else

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEVPNIKEAuthenticationMethodNone = 0,
    NEVPNIKEAuthenticationMethodCertificate = 1,
    NEVPNIKEAuthenticationMethodSharedSecret = 2
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEVPNProtocolIPSec : NEVPNProtocol
@property NEVPNIKEAuthenticationMethod authenticationMethod API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL useExtendedAuthentication API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSData *sharedSecretReference API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *localIdentifier API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *remoteIdentifier API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
