#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Accounts/AccountsDefines.h>

@class ACAccountType;
@class ACAccountCredential;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(6.0, 15.0), macos(10.8, 12.0))
@interface ACAccount : NSObject
- (instancetype)initWithAccountType:(ACAccountType *)type __attribute__((objc_designated_initializer));
@property (readonly, atomic, weak) NSString *identifier;
@property (atomic, strong) ACAccountType *accountType;
@property (copy, atomic) NSString *accountDescription;
@property (copy, atomic) NSString *username;
@property (readonly, atomic) NSString *userFullName API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(macos);
@property (atomic, strong) ACAccountCredential *credential;
@end

#ifdef __cplusplus
}
#endif
