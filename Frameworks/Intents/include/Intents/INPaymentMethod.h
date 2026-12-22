#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INPaymentMethodType.h>

@class INImage;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INPaymentMethod : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithType:(INPaymentMethodType)type name:(nullable NSString *)name identificationHint:(nullable NSString *)identificationHint icon:(nullable INImage *)icon __attribute__((objc_designated_initializer));
@property (readonly, assign, atomic) INPaymentMethodType type;
@property (readonly, copy, atomic, nullable) NSString *name;
@property (readonly, copy, atomic, nullable) INImage *icon;
@property (readonly, copy, atomic, nullable) NSString *identificationHint;
+ (nonnull instancetype)applePayPaymentMethod;
@end

#ifdef __cplusplus
}
#endif
