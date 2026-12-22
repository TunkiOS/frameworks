#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKConstants.h>

@class CNContact;
@class PKPaymentPass;
@class PKSecureElementPass;
@class PKPaymentMethod;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKPaymentMethodType : NSUInteger;
typedef enum PKPaymentMethodType PKPaymentMethodType;

enum API_AVAILABLE(macos(11.0), ios(9.0), watchos(3.0)) PKPaymentMethodType : NSUInteger {
    PKPaymentMethodTypeUnknown = 0,
    PKPaymentMethodTypeDebit = 1,
    PKPaymentMethodTypeCredit = 2,
    PKPaymentMethodTypePrepaid = 3,
    PKPaymentMethodTypeStore = 4,
    PKPaymentMethodTypeEMoney = 5
};

API_AVAILABLE(macos(11.0), ios(9.0), watchos(3.0))
@interface PKPaymentMethod : NSObject
@property (readonly, copy, nonatomic, nullable) NSString *displayName;
@property (readonly, copy, nonatomic, nullable) PKPaymentNetwork network;
@property (readonly, nonatomic) PKPaymentMethodType type;
@property (readonly, copy, nonatomic, nullable) PKPaymentPass *paymentPass API_DEPRECATED("No longer supported.", ios(8.0, 100000.0), macos(11.0, 100000.0), watchos(3.0, 100000.0));
@property (readonly, copy, nonatomic, nullable) PKSecureElementPass *secureElementPass API_AVAILABLE(ios(13.4), macos(11.0), watchos(6.2));
@property (readonly, copy, nonatomic, nullable) CNContact *billingAddress API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
