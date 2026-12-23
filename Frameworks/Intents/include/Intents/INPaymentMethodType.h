#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPaymentMethodType : NSInteger;
typedef enum INPaymentMethodType INPaymentMethodType;

/// The ways to pay.
enum API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos) INPaymentMethodType : NSInteger {
    /// It isn't known.
    INPaymentMethodTypeUnknown = 0,
    /// Checking.
    INPaymentMethodTypeChecking,
    /// Savings.
    INPaymentMethodTypeSavings,
    /// Brokerage.
    INPaymentMethodTypeBrokerage,
    /// Debit.
    INPaymentMethodTypeDebit,
    /// Credit.
    INPaymentMethodTypeCredit,
    /// Prepaid.
    INPaymentMethodTypePrepaid,
    /// Store.
    INPaymentMethodTypeStore,
    /// Apple pay.
    INPaymentMethodTypeApplePay
};

#ifdef __cplusplus
}
#endif
