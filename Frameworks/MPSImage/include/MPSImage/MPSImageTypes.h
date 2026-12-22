#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSAlphaType : NSUInteger;
typedef enum MPSAlphaType MPSAlphaType;

enum MPSAlphaType : NSUInteger {
    MPSAlphaTypeNonPremultiplied API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) __attribute__((swift_name("nonPremultiplied"))) = 0,
    MPSAlphaTypeAlphaIsOne API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 1,
    MPSAlphaTypePremultiplied API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 2
};

#ifdef __cplusplus
}
#endif
