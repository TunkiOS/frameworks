#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INVisualCodeType : NSInteger;
typedef enum INVisualCodeType INVisualCodeType;

/// What a code to scan can be for.
enum API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos) INVisualCodeType : NSInteger {
    /// It isn't known.
    INVisualCodeTypeUnknown = 0,
    /// Contact.
    INVisualCodeTypeContact,
    /// Request payment.
    INVisualCodeTypeRequestPayment,
    /// Send payment.
    INVisualCodeTypeSendPayment,
    /// Transit.
    INVisualCodeTypeTransit API_AVAILABLE(ios(12.0), watchos(5.0)),
    /// Bus.
    INVisualCodeTypeBus API_AVAILABLE(ios(12.0), watchos(5.0)),
    /// Subway.
    INVisualCodeTypeSubway API_AVAILABLE(ios(12.0), watchos(5.0))
};

#ifdef __cplusplus
}
#endif
