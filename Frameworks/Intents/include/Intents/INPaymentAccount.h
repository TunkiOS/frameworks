#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INAccountType.h>

@class INBalanceAmount;
@class INSpeakableString;

#ifdef __cplusplus
extern "C" {
#endif

/// A bank account.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPaymentAccount : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithNickname:(nonnull INSpeakableString *)nickname number:(nullable NSString *)number accountType:(INAccountType)accountType organizationName:(nullable INSpeakableString *)organizationName balance:(nullable INBalanceAmount *)balance secondaryBalance:(nullable INBalanceAmount *)secondaryBalance __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(11.0), watchos(4.0));
/// Makes one from the given parts.
- (nullable instancetype)initWithNickname:(nonnull INSpeakableString *)nickname number:(nullable NSString *)number accountType:(INAccountType)accountType organizationName:(nullable INSpeakableString *)organizationName API_DEPRECATED("No longer supported.", ios(10.3, 11.0), watchos(3.2, 4.0));
/// The nickname.
@property (readonly, copy, atomic, nullable) INSpeakableString *nickname;
/// The account number.
@property (readonly, copy, atomic, nullable) NSString *accountNumber;
/// The account type.
@property (readonly, assign, atomic) INAccountType accountType;
/// The organization name.
@property (readonly, copy, atomic, nullable) INSpeakableString *organizationName;
/// The balance.
@property (readonly, copy, atomic, nullable) INBalanceAmount *balance API_AVAILABLE(ios(11.0), watchos(4.0));
/// The secondary balance.
@property (readonly, copy, atomic, nullable) INBalanceAmount *secondaryBalance API_AVAILABLE(ios(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
