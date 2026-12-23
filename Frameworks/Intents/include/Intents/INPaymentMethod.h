#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INPaymentMethodType.h>

@class INImage;

#ifdef __cplusplus
extern "C" {
#endif

/// A way to pay.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INPaymentMethod : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithType:(INPaymentMethodType)type name:(nullable NSString *)name identificationHint:(nullable NSString *)identificationHint icon:(nullable INImage *)icon __attribute__((objc_designated_initializer));
/// What kind it is.
@property (readonly, assign, atomic) INPaymentMethodType type;
/// Its name.
@property (readonly, copy, atomic, nullable) NSString *name;
/// The icon.
@property (readonly, copy, atomic, nullable) INImage *icon;
/// The identification hint.
@property (readonly, copy, atomic, nullable) NSString *identificationHint;
/// Apple Pay.
+ (nonnull instancetype)applePayPaymentMethod;
@end

#ifdef __cplusplus
}
#endif
