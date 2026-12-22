#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialDescriptor.h>
#import <Foundation/Foundation.h>

typedef NSString *ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_wrapper(struct))) __attribute__((swift_name("ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor.Transport")));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) extern const ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransportUSB __attribute__((swift_name("usb")));
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) extern const ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransportNFC __attribute__((swift_name("nfc")));
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) extern const ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransportBluetooth __attribute__((swift_name("bluetooth")));
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport> * _Nonnull ASAuthorizationAllSupportedPublicKeyCredentialDescriptorTransports(void) __attribute__((swift_name("getter:ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport.allSupported()")));

API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos)
@interface ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor : NSObject <ASAuthorizationPublicKeyCredentialDescriptor>
- (nonnull instancetype)initWithCredentialID:(nonnull NSData *)credentialID transports:(nonnull NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport> *)allowedTransports __attribute__((objc_designated_initializer));
@property (nonatomic) NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport> * _Nonnull transports;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
