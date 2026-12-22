#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Accounts/AccountsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ACAccountCredentialRenewResult : NSInteger;
typedef enum ACAccountCredentialRenewResult ACAccountCredentialRenewResult;

enum ACAccountCredentialRenewResult : NSInteger {
    ACAccountCredentialRenewResultRenewed,
    ACAccountCredentialRenewResultRejected,
    ACAccountCredentialRenewResultFailed
};
typedef void (^ACAccountStoreSaveCompletionHandler)(BOOL, NSError *);
typedef void (^ACAccountStoreRemoveCompletionHandler)(BOOL, NSError *);
typedef void (^ACAccountStoreRequestAccessCompletionHandler)(BOOL, NSError *);
typedef void (^ACAccountStoreCredentialRenewalHandler)(ACAccountCredentialRenewResult, NSError *);
@class ACAccount;
@class ACAccountType;

API_DEPRECATED("No longer supported.", ios(6.0, 15.0), macos(10.8, 12.0))
@interface ACAccountStore : NSObject
@property (readonly, atomic, weak) NSArray *accounts;
- (ACAccount *)accountWithIdentifier:(NSString *)identifier;
- (ACAccountType *)accountTypeWithAccountTypeIdentifier:(NSString *)typeIdentifier;
- (NSArray *)accountsWithAccountType:(ACAccountType *)accountType;
- (void)saveAccount:(ACAccount *)account withCompletionHandler:(ACAccountStoreSaveCompletionHandler)completionHandler;
- (void)requestAccessToAccountsWithType:(ACAccountType *)accountType withCompletionHandler:(ACAccountStoreRequestAccessCompletionHandler)handler API_DEPRECATED("No longer supported.", ios(5.0, 6.0)) API_UNAVAILABLE(macos);
- (void)requestAccessToAccountsWithType:(ACAccountType *)accountType options:(NSDictionary *)options completion:(ACAccountStoreRequestAccessCompletionHandler)completion;
- (void)renewCredentialsForAccount:(ACAccount *)account completion:(ACAccountStoreCredentialRenewalHandler)completionHandler;
- (void)removeAccount:(ACAccount *)account withCompletionHandler:(ACAccountStoreRemoveCompletionHandler)completionHandler;
@end

__attribute__((visibility("default"))) extern NSString *const ACAccountStoreDidChangeNotification API_DEPRECATED("No longer supported.", ios(5.0, 14.0), macos(10.8, 11.0), tvos(5.0, 14.0), watchos(1.0, 6.0));

#ifdef __cplusplus
}
#endif
