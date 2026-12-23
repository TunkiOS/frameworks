#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INBalanceType : NSInteger;
typedef enum INBalanceType INBalanceType;

/// What an account counts.
enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INBalanceType : NSInteger {
    /// It isn't known.
    INBalanceTypeUnknown = 0,
    /// Money.
    INBalanceTypeMoney,
    /// Points.
    INBalanceTypePoints,
    /// Miles.
    INBalanceTypeMiles
};

#ifdef __cplusplus
}
#endif
