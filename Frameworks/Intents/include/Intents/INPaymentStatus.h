#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPaymentStatus : NSInteger;
typedef enum INPaymentStatus INPaymentStatus;

/// How far a payment is.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INPaymentStatus : NSInteger {
    /// It isn't known.
    INPaymentStatusUnknown = 0,
    /// Pending.
    INPaymentStatusPending,
    /// Completed.
    INPaymentStatusCompleted,
    /// Canceled.
    INPaymentStatusCanceled,
    /// Failed.
    INPaymentStatusFailed,
    /// Unpaid.
    INPaymentStatusUnpaid
};

#ifdef __cplusplus
}
#endif
