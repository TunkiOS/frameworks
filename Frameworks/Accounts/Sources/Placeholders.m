// Placeholder bodies for what Accounts declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Accounts/Accounts.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Accounts: %s is not implemented\n", name);
    abort();
}


@implementation ACAccount
- (instancetype)initWithAccountType:(ACAccountType *)type { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (ACAccountType *)accountType { Stop(__func__); }
- (void)setAccountType:(ACAccountType *)value { Stop(__func__); }
- (NSString *)accountDescription { Stop(__func__); }
- (void)setAccountDescription:(NSString *)value { Stop(__func__); }
- (NSString *)username { Stop(__func__); }
- (void)setUsername:(NSString *)value { Stop(__func__); }
- (ACAccountCredential *)credential { Stop(__func__); }
- (void)setCredential:(ACAccountCredential *)value { Stop(__func__); }
@end

@implementation ACAccountCredential
- (instancetype)initWithOAuthToken:(NSString *)token tokenSecret:(NSString *)secret { Stop(__func__); }
- (instancetype)initWithOAuth2Token:(NSString *)token refreshToken:(NSString *)refreshToken expiryDate:(NSDate *)expiryDate { Stop(__func__); }
- (NSString *)oauthToken { Stop(__func__); }
- (void)setOauthToken:(NSString *)value { Stop(__func__); }
@end

@implementation ACAccountStore
- (NSArray *)accounts { Stop(__func__); }
- (ACAccount *)accountWithIdentifier:(NSString *)identifier { Stop(__func__); }
- (ACAccountType *)accountTypeWithAccountTypeIdentifier:(NSString *)typeIdentifier { Stop(__func__); }
- (NSArray *)accountsWithAccountType:(ACAccountType *)accountType { Stop(__func__); }
- (void)saveAccount:(ACAccount *)account withCompletionHandler:(ACAccountStoreSaveCompletionHandler)completionHandler { Stop(__func__); }
- (void)requestAccessToAccountsWithType:(ACAccountType *)accountType options:(NSDictionary *)options completion:(ACAccountStoreRequestAccessCompletionHandler)completion { Stop(__func__); }
- (void)renewCredentialsForAccount:(ACAccount *)account completion:(ACAccountStoreCredentialRenewalHandler)completionHandler { Stop(__func__); }
- (void)removeAccount:(ACAccount *)account withCompletionHandler:(ACAccountStoreRemoveCompletionHandler)completionHandler { Stop(__func__); }
@end

@implementation ACAccountType
- (NSString *)accountTypeDescription { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (BOOL)accessGranted { Stop(__func__); }
@end
