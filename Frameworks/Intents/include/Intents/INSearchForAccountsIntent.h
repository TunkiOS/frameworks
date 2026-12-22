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

/// A request to search for accounts.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForAccountsIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithAccountNickname:(nullable INSpeakableString *)accountNickname accountType:(INAccountType)accountType organizationName:(nullable INSpeakableString *)organizationName requestedBalanceType:(INBalanceType)requestedBalanceType __attribute__((objc_designated_initializer));
/// The account nickname.
@property (readonly, copy, atomic, nullable) INSpeakableString *accountNickname;
/// The account type.
@property (readonly, assign, atomic) INAccountType accountType;
/// The organization name.
@property (readonly, copy, atomic, nullable) INSpeakableString *organizationName;
/// The requested balance type.
@property (readonly, assign, atomic) INBalanceType requestedBalanceType;
@end

@class INSearchForAccountsIntentResponse;

/// Something that can search for accounts.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchForAccountsIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent completion:(nonnull void (^)(INSearchForAccountsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent completion:(nonnull void (^)(INSearchForAccountsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the account nickname, and calls the block with what the app makes of it.
- (void)resolveAccountNicknameForSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAccountNickname(for:with:)")));
/// Looks at the account type, and calls the block with what the app makes of it.
- (void)resolveAccountTypeForSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent withCompletion:(nonnull void (^)(INAccountTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAccountType(for:with:)")));
/// Looks at the organization name, and calls the block with what the app makes of it.
- (void)resolveOrganizationNameForSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveOrganizationName(for:with:)")));
/// Looks at the requested balance type, and calls the block with what the app makes of it.
- (void)resolveRequestedBalanceTypeForSearchForAccounts:(nonnull INSearchForAccountsIntent *)intent withCompletion:(nonnull void (^)(INBalanceTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRequestedBalanceType(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
