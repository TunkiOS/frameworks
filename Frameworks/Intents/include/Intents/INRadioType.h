#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRadioType : NSInteger;
typedef enum INRadioType INRadioType;

/// The kinds of radio.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INRadioType : NSInteger {
    /// It isn't known.
    INRadioTypeUnknown = 0,
    /// AM.
    INRadioTypeAM,
    /// FM.
    INRadioTypeFM,
    /// HD.
    INRadioTypeHD,
    /// Satellite.
    INRadioTypeSatellite,
    /// DAB.
    INRadioTypeDAB
};

#ifdef __cplusplus
}
#endif
