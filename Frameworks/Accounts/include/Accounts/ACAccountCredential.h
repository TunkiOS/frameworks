#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Accounts/AccountsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(6.0, 15.0), macos(10.8, 12.0))
@interface ACAccountCredential : NSObject
- (instancetype)initWithOAuthToken:(NSString *)token tokenSecret:(NSString *)secret;
- (instancetype)initWithOAuth2Token:(NSString *)token refreshToken:(NSString *)refreshToken expiryDate:(NSDate *)expiryDate;
@property (copy, nonatomic) NSString *oauthToken;
@end

#ifdef __cplusplus
}
#endif
