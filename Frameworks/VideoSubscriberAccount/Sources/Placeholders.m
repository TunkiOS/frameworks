// Placeholder bodies for what VideoSubscriberAccount declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <VideoSubscriberAccount/VideoSubscriberAccount.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "VideoSubscriberAccount: %s is not implemented\n", name);
    abort();
}


@implementation VSAccountApplicationProvider
- (nonnull instancetype)initWithLocalizedDisplayName:(nonnull NSString *)localizedDisplayName identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (NSString *)localizedDisplayName { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
@end

@implementation VSAccountManager
- (id<VSAccountManagerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<VSAccountManagerDelegate>)value { Stop(__func__); }
@end

@implementation VSAccountManagerResult
- (void)cancel { Stop(__func__); }
@end

@implementation VSAccountMetadata
- (NSString *)accountProviderIdentifier { Stop(__func__); }
- (NSDate *)authenticationExpirationDate { Stop(__func__); }
- (NSData *)verificationData { Stop(__func__); }
- (NSString *)SAMLAttributeQueryResponse { Stop(__func__); }
- (VSAccountProviderResponse *)accountProviderResponse { Stop(__func__); }
@end

@implementation VSAccountMetadataRequest
- (NSString *)channelIdentifier { Stop(__func__); }
- (void)setChannelIdentifier:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)supportedAccountProviderIdentifiers { Stop(__func__); }
- (void)setSupportedAccountProviderIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)featuredAccountProviderIdentifiers { Stop(__func__); }
- (void)setFeaturedAccountProviderIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)verificationToken { Stop(__func__); }
- (void)setVerificationToken:(NSString *)value { Stop(__func__); }
- (BOOL)includeAccountProviderIdentifier { Stop(__func__); }
- (void)setIncludeAccountProviderIdentifier:(BOOL)value { Stop(__func__); }
- (BOOL)includeAuthenticationExpirationDate { Stop(__func__); }
- (void)setIncludeAuthenticationExpirationDate:(BOOL)value { Stop(__func__); }
- (NSString *)localizedVideoTitle { Stop(__func__); }
- (void)setLocalizedVideoTitle:(NSString *)value { Stop(__func__); }
- (BOOL)isInterruptionAllowed { Stop(__func__); }
- (void)setInterruptionAllowed:(BOOL)value { Stop(__func__); }
- (BOOL)forceAuthentication { Stop(__func__); }
- (void)setForceAuthentication:(BOOL)value { Stop(__func__); }
- (NSArray<NSString *> *)attributeNames { Stop(__func__); }
- (void)setAttributeNames:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<VSAccountProviderAuthenticationScheme> *)supportedAuthenticationSchemes { Stop(__func__); }
- (void)setSupportedAuthenticationSchemes:(NSArray<VSAccountProviderAuthenticationScheme> *)value { Stop(__func__); }
- (NSString *)accountProviderAuthenticationToken { Stop(__func__); }
- (void)setAccountProviderAuthenticationToken:(NSString *)value { Stop(__func__); }
- (NSArray<VSAccountApplicationProvider *> *)applicationAccountProviders { Stop(__func__); }
- (void)setApplicationAccountProviders:(NSArray<VSAccountApplicationProvider *> *)value { Stop(__func__); }
@end

@implementation VSAccountProviderResponse
- (VSAccountProviderAuthenticationScheme)authenticationScheme { Stop(__func__); }
- (NSString *)status { Stop(__func__); }
- (NSString *)body { Stop(__func__); }
@end

@implementation VSAppleSubscription
- (NSString *)customerID { Stop(__func__); }
- (void)setCustomerID:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)productCodes { Stop(__func__); }
- (void)setProductCodes:(NSArray<NSString *> *)value { Stop(__func__); }
- (nonnull instancetype)initWithCustomerID:(nonnull NSString *)customerID productCodes:(nonnull NSArray<NSString *> *)productCodes { Stop(__func__); }
@end

@implementation VSAutoSignInToken
- (VSAutoSignInAuthorization)authorization { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation VSSubscription
- (NSDate *)expirationDate { Stop(__func__); }
- (void)setExpirationDate:(NSDate *)value { Stop(__func__); }
- (VSSubscriptionAccessLevel)accessLevel { Stop(__func__); }
- (void)setAccessLevel:(VSSubscriptionAccessLevel)value { Stop(__func__); }
- (NSArray<NSString *> *)tierIdentifiers { Stop(__func__); }
- (void)setTierIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)billingIdentifier { Stop(__func__); }
- (void)setBillingIdentifier:(NSString *)value { Stop(__func__); }
@end

@implementation VSSubscriptionRegistrationCenter
+ (nonnull VSSubscriptionRegistrationCenter *)defaultSubscriptionRegistrationCenter { Stop(__func__); }
- (void)setCurrentSubscription:(nullable VSSubscription *)currentSubscription { Stop(__func__); }
@end

@implementation VSUserAccount
- (NSURL *)updateURL { Stop(__func__); }
- (void)setUpdateURL:(NSURL *)value { Stop(__func__); }
- (BOOL)requiresSystemTrust { Stop(__func__); }
- (void)setRequiresSystemTrust:(BOOL)value { Stop(__func__); }
- (NSString *)accountProviderIdentifier { Stop(__func__); }
- (void)setAccountProviderIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (void)setIdentifier:(NSString *)value { Stop(__func__); }
- (VSUserAccountType)accountType { Stop(__func__); }
- (void)setAccountType:(VSUserAccountType)value { Stop(__func__); }
- (BOOL)isSignedOut { Stop(__func__); }
- (void)setSignedOut:(BOOL)value { Stop(__func__); }
- (NSDate *)subscriptionBillingCycleEndDate { Stop(__func__); }
- (void)setSubscriptionBillingCycleEndDate:(NSDate *)value { Stop(__func__); }
- (NSArray<NSString *> *)tierIdentifiers { Stop(__func__); }
- (void)setTierIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)billingIdentifier { Stop(__func__); }
- (void)setBillingIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)authenticationData { Stop(__func__); }
- (void)setAuthenticationData:(NSString *)value { Stop(__func__); }
- (BOOL)isFromCurrentDevice { Stop(__func__); }
- (VSOriginatingDeviceCategory)deviceCategory { Stop(__func__); }
- (VSAppleSubscription *)appleSubscription { Stop(__func__); }
- (void)setAppleSubscription:(VSAppleSubscription *)value { Stop(__func__); }
- (nonnull instancetype)initWithAccountType:(VSUserAccountType)accountType updateURL:(nullable NSURL *)url { Stop(__func__); }
@end

@implementation VSUserAccountManager
+ (VSUserAccountManager *)sharedUserAccountManager { Stop(__func__); }
- (void)updateUserAccount:(nonnull VSUserAccount *)account completion:(void (^ _Nullable)(NSError * _Nullable))completion { Stop(__func__); }
- (void)queryUserAccountsWithOptions:(VSUserAccountQueryOptions)options completion:(nonnull void (^)(NSArray<VSUserAccount *> * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)queryAutoSignInTokenWithCompletionHandler:(nonnull void (^)(VSAutoSignInToken * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)deleteAutoSignInTokenWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
@end
