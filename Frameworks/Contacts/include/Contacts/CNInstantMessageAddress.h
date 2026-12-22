#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNInstantMessageAddress : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull username;
@property (readonly, copy, atomic) NSString * _Nonnull service;
- (nonnull instancetype)initWithUsername:(nonnull NSString *)username service:(nonnull NSString *)service;
+ (nonnull NSString *)localizedStringForKey:(nonnull NSString *)key;
+ (nonnull NSString *)localizedStringForService:(nonnull NSString *)service;
@end

__attribute__((visibility("default"))) extern NSString *const CNInstantMessageAddressUsernameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageAddressServiceKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageServiceAIM API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageServiceFacebook API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageServiceGaduGadu API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageServiceGoogleTalk API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageServiceICQ API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageServiceJabber API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageServiceMSN API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageServiceQQ API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageServiceSkype API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNInstantMessageServiceYahoo API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
