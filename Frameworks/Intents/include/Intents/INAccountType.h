#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAccountType : NSInteger;
typedef enum INAccountType INAccountType;

/// The kinds of bank accounts.
enum API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INAccountType : NSInteger {
    /// It isn't known.
    INAccountTypeUnknown = 0,
    /// Checking.
    INAccountTypeChecking,
    /// Credit.
    INAccountTypeCredit,
    /// Debit.
    INAccountTypeDebit,
    /// Investment.
    INAccountTypeInvestment,
    /// Mortgage.
    INAccountTypeMortgage,
    /// Prepaid.
    INAccountTypePrepaid,
    /// Saving.
    INAccountTypeSaving
};

#ifdef __cplusplus
}
#endif
