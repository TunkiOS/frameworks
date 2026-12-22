#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKConstants.h>

@class PKLabeledValue;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKAddPaymentPassStyle : NSInteger;
typedef enum PKAddPaymentPassStyle PKAddPaymentPassStyle;

enum API_AVAILABLE(ios(12.0), watchos(5.0)) PKAddPaymentPassStyle : NSInteger {
    PKAddPaymentPassStylePayment,
    PKAddPaymentPassStyleAccess
};

API_AVAILABLE(ios(9.0), watchos(2.0))
@interface PKAddPaymentPassRequestConfiguration : NSObject
- (nullable instancetype)initWithEncryptionScheme:(nonnull PKEncryptionScheme)encryptionScheme __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) PKEncryptionScheme _Nonnull encryptionScheme;
@property (assign, nonatomic) PKAddPaymentPassStyle style API_AVAILABLE(ios(12.0), watchos(5.0));
@property (copy, nonatomic, nullable) NSString *cardholderName;
@property (copy, nonatomic, nullable) NSString *primaryAccountSuffix;
@property (copy, nonatomic) NSArray<PKLabeledValue *> * _Nonnull cardDetails API_AVAILABLE(ios(10.1), watchos(3.1));
@property (copy, nonatomic, nullable) NSString *localizedDescription;
@property (copy, nonatomic, nullable) NSString *primaryAccountIdentifier;
@property (copy, nonatomic, nullable) PKPaymentNetwork paymentNetwork;
@property (copy, nonatomic) NSSet<NSString *> * _Nonnull productIdentifiers API_AVAILABLE(ios(12.3), watchos(5.3));
@property (assign, nonatomic) BOOL requiresFelicaSecureElement API_AVAILABLE(ios(10.1), watchos(3.1));
@end

API_AVAILABLE(ios(9.0), watchos(2.0))
@interface PKAddPaymentPassRequest : NSObject
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (copy, nonatomic, nullable) NSData *encryptedPassData;
@property (copy, nonatomic, nullable) NSData *activationData;
@property (copy, nonatomic, nullable) NSData *ephemeralPublicKey;
@property (copy, nonatomic, nullable) NSData *wrappedKey;
@end

#ifdef __cplusplus
}
#endif
