#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PKPaymentMethod;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0))
@interface PKPaymentToken : NSObject
@property (readonly, nonatomic, strong) PKPaymentMethod * _Nonnull paymentMethod API_AVAILABLE(ios(9.0), macos(11.0), watchos(3.0));
@property (readonly, copy, nonatomic) NSString *paymentInstrumentName API_DEPRECATED("No longer supported.", ios(8.0, 9.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy, nonatomic) NSString *paymentNetwork API_DEPRECATED("No longer supported.", ios(8.0, 9.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy, nonatomic) NSString * _Nonnull transactionIdentifier;
@property (readonly, copy, nonatomic) NSData * _Nonnull paymentData;
@end

#ifdef __cplusplus
}
#endif
