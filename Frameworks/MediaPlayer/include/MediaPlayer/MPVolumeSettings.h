#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Shows a window with the volume.
__attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos, visionos) extern void MPVolumeSettingsAlertShow(void) API_DEPRECATED("No longer supported.", ios(2.0, 11.3));
/// Puts the window with the volume away.
__attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos, visionos) extern void MPVolumeSettingsAlertHide(void) API_DEPRECATED("No longer supported.", ios(2.0, 11.3));
/// Whether the window with the volume is shown.
__attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos, visionos) extern BOOL MPVolumeSettingsAlertIsVisible(void) API_DEPRECATED("No longer supported.", ios(2.0, 11.3));

#ifdef __cplusplus
}
#endif
