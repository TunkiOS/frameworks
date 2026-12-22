#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) PKPassType : NSUInteger;
typedef enum PKPassType PKPassType;

enum API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0)) PKPassType : NSUInteger {
    PKPassTypeBarcode,
    PKPassTypeSecureElement API_AVAILABLE(macos(11.0), ios(13.4), watchos(6.2)),
    PKPassTypePayment API_DEPRECATED("No longer supported.", macos(10.12, 100000), ios(8.0, 100000), watchos(3.0, 100000)) = PKPassTypeSecureElement,
    PKPassTypeAny = ~(NSUInteger)0
};
#else

enum API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0)) {
    PKPassTypeBarcode,
    PKPassTypeSecureElement API_AVAILABLE(macos(11.0), ios(13.4), watchos(6.2)),
    PKPassTypePayment API_DEPRECATED("No longer supported.", macos(10.12, 100000), ios(8.0, 100000), watchos(3.0, 100000)) = PKPassTypeSecureElement,
    PKPassTypeAny = ~(NSUInteger)0
};
#endif

#ifdef __cplusplus
}
#endif
