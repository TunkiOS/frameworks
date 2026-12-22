#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

/// Which part of a controller shakes.
typedef NSString *GCHapticsLocality __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

#ifdef __cplusplus
extern "C" {
#endif

/// The one that fits most.
__attribute__((visibility("default"))) extern const GCHapticsLocality _Nonnull GCHapticsLocalityDefault API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Everything that can.
__attribute__((visibility("default"))) extern const GCHapticsLocality _Nonnull GCHapticsLocalityAll API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Both handles.
__attribute__((visibility("default"))) extern const GCHapticsLocality _Nonnull GCHapticsLocalityHandles API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The left handle.
__attribute__((visibility("default"))) extern const GCHapticsLocality _Nonnull GCHapticsLocalityLeftHandle API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The right handle.
__attribute__((visibility("default"))) extern const GCHapticsLocality _Nonnull GCHapticsLocalityRightHandle API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Both triggers.
__attribute__((visibility("default"))) extern const GCHapticsLocality _Nonnull GCHapticsLocalityTriggers API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The left trigger.
__attribute__((visibility("default"))) extern const GCHapticsLocality _Nonnull GCHapticsLocalityLeftTrigger API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The right trigger.
__attribute__((visibility("default"))) extern const GCHapticsLocality _Nonnull GCHapticsLocalityRightTrigger API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

#ifdef __cplusplus
}
#endif
