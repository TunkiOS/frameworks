#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INAccountType.h>
#import <Intents/INBalanceType.h>

@class INAccountTypeResolutionResult;
@class INBalanceTypeResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForAccountsIntent : INIntent
- (nonnull instancetype)initWithAccountNickname:(nullable INSpeakableString *)accountNickname accountType:(INAccountType)accountType organizationName:(nullable INSpeakableString *)organizationName requestedBalanceType:(INBalanceType)requestedBalanceType __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INSpeakableString *accountNickname;
@property (readonly, assign, atomic) INAccountType accountType;
@property (readonly, copy, atomic, nullable) INSpeakableString *organizationName;
@property (readonly, assign, atomic) INBalanceType requestedBalanceType;
@end

@class INSearchForAccountsIntentResponse;

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchForAccountsIntentHandling <NSObject>
- (void)handleSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent completion:(nonnull void (^)(INSearchForAccountsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent completion:(nonnull void (^)(INSearchForAccountsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveAccountNicknameForSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAccountNickname(for:with:)")));
- (void)resolveAccountTypeForSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent withCompletion:(nonnull void (^)(INAccountTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAccountType(for:with:)")));
- (void)resolveOrganizationNameForSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveOrganizationName(for:with:)")));
- (void)resolveRequestedBalanceTypeForSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent withCompletion:(nonnull void (^)(INBalanceTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRequestedBalanceType(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
