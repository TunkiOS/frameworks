#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCallAudioRoute : NSInteger;
typedef enum INCallAudioRoute INCallAudioRoute;

/// Where a call is heard.
enum API_AVAILABLE(ios(13.0), macos(12.0), watchos(6.0)) API_UNAVAILABLE(tvos) INCallAudioRoute : NSInteger {
    /// It isn't known.
    INCallAudioRouteUnknown = 0,
    /// Speakerphone audio route.
    INCallAudioRouteSpeakerphoneAudioRoute,
    /// Bluetooth audio route.
    INCallAudioRouteBluetoothAudioRoute
};

#ifdef __cplusplus
}
#endif
