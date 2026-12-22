#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <os/log.h>
#import <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSError * _Nonnull fs_errorForPOSIXError(int) API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
extern NSError * _Nonnull fs_errorForMachError(int errorCode) API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
extern NSError * _Nonnull fs_errorForCocoaError(int errorCode) API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

#ifdef __cplusplus
}
#endif
