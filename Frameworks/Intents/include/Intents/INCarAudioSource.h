#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCarAudioSource : NSInteger;
typedef enum INCarAudioSource INCarAudioSource;

/// What a car plays.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INCarAudioSource : NSInteger {
    /// It isn't known.
    INCarAudioSourceUnknown = 0,
    /// Car play.
    INCarAudioSourceCarPlay,
    /// I pod.
    INCarAudioSourceiPod,
    /// Radio.
    INCarAudioSourceRadio,
    /// Bluetooth.
    INCarAudioSourceBluetooth,
    /// AUX.
    INCarAudioSourceAUX,
    /// USB.
    INCarAudioSourceUSB,
    /// Memory card.
    INCarAudioSourceMemoryCard,
    /// Optical drive.
    INCarAudioSourceOpticalDrive,
    /// Hard drive.
    INCarAudioSourceHardDrive
};

#ifdef __cplusplus
}
#endif
