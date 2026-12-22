#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAmountType : NSInteger;
typedef enum INAmountType INAmountType;

/// Which amount of an account is meant.
enum API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INAmountType : NSInteger {
    /// It isn't known.
    INAmountTypeUnknown = 0,
    /// Minimum due.
    INAmountTypeMinimumDue,
    /// Amount due.
    INAmountTypeAmountDue,
    /// Current balance.
    INAmountTypeCurrentBalance,
    /// Maximum transfer amount.
    INAmountTypeMaximumTransferAmount API_AVAILABLE(ios(11.0), watchos(4.0)),
    /// Minimum transfer amount.
    INAmountTypeMinimumTransferAmount API_AVAILABLE(ios(11.0), watchos(4.0)),
    /// Statement balance.
    INAmountTypeStatementBalance API_AVAILABLE(ios(11.0), watchos(4.0))
};

#ifdef __cplusplus
}
#endif
