#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(13.3), macCatalyst(16.4), ios(17.4)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationWebBrowserPlatformPublicKeyCredential : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic, nullable) NSString *customTitle API_AVAILABLE(ios(17.4), macCatalyst(17.0), macos(14.0));
@property (readonly, nonatomic) NSString * _Nonnull relyingParty;
@property (readonly, nonatomic) NSData * _Nonnull credentialID;
@property (readonly, nonatomic) NSData * _Nonnull userHandle;
@property (readonly, nonatomic) NSString * _Nonnull providerName API_AVAILABLE(macCatalyst(17.0), macos(14.0));
@end

#ifdef __cplusplus
}
#endif
