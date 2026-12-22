#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNSocialProfile : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull urlString;
@property (readonly, copy, atomic) NSString * _Nonnull username;
@property (readonly, copy, atomic) NSString * _Nonnull userIdentifier;
@property (readonly, copy, atomic) NSString * _Nonnull service;
- (nonnull instancetype)initWithUrlString:(nullable NSString *)urlString username:(nullable NSString *)username userIdentifier:(nullable NSString *)userIdentifier service:(nullable NSString *)service;
+ (nonnull NSString *)localizedStringForKey:(nonnull NSString *)key;
+ (nonnull NSString *)localizedStringForService:(nonnull NSString *)service;
@end

__attribute__((visibility("default"))) extern NSString *const CNSocialProfileURLStringKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileUsernameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileUserIdentifierKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileServiceKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileServiceFacebook API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileServiceFlickr API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileServiceLinkedIn API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileServiceMySpace API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileServiceSinaWeibo API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileServiceTencentWeibo API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileServiceTwitter API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileServiceYelp API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNSocialProfileServiceGameCenter API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
