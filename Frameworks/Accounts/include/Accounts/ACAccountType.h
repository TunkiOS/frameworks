#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Accounts/AccountsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const ACAccountTypeIdentifierTwitter API_DEPRECATED("No longer supported.", ios(5.0, 11.0), macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const ACAccountTypeIdentifierFacebook API_DEPRECATED("No longer supported.", ios(6.0, 11.0), macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const ACAccountTypeIdentifierSinaWeibo API_DEPRECATED("No longer supported.", ios(6.0, 11.0), macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const ACAccountTypeIdentifierTencentWeibo API_DEPRECATED("No longer supported.", ios(7.0, 11.0), macos(10.9, 10.13));
__attribute__((visibility("default"))) extern NSString *const ACAccountTypeIdentifierLinkedIn API_DEPRECATED("No longer supported.", macos(10.9, 10.13)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ACFacebookAppIdKey API_DEPRECATED("No longer supported.", ios(6.0, 11.0), macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const ACFacebookPermissionsKey API_DEPRECATED("No longer supported.", ios(6.0, 11.0), macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const ACFacebookAudienceKey API_DEPRECATED("No longer supported.", ios(6.0, 11.0), macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const ACFacebookAudienceEveryone API_DEPRECATED("No longer supported.", ios(6.0, 11.0), macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const ACFacebookAudienceFriends API_DEPRECATED("No longer supported.", ios(6.0, 11.0), macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const ACFacebookAudienceOnlyMe API_DEPRECATED("No longer supported.", ios(6.0, 11.0), macos(10.8, 10.13));
__attribute__((visibility("default"))) extern NSString *const ACLinkedInAppIdKey API_DEPRECATED("No longer supported.", macos(10.9, 10.13)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ACLinkedInPermissionsKey API_DEPRECATED("No longer supported.", macos(10.9, 10.13)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ACTencentWeiboAppIdKey API_DEPRECATED("No longer supported.", ios(7.0, 11.0), macos(10.9, 10.13));

API_DEPRECATED("No longer supported.", ios(6.0, 15.0), macos(10.8, 12.0))
@interface ACAccountType : NSObject
@property (readonly, nonatomic) NSString *accountTypeDescription;
@property (readonly, nonatomic) NSString *identifier;
@property (readonly, nonatomic) BOOL accessGranted;
@end

#ifdef __cplusplus
}
#endif
