#pragma once
#include <os/availability.h>
#include <stdint.h>

typedef enum : uint32_t {
    SPEulerPitchYawRoll __attribute__((swift_private)) API_DEPRECATED("No longer supported.", macos(13.0, 14.0), ios(16.0, 17.0), watchos(9.0, 10.0), tvos(16.0, 17.0)) = 1,
    SPEulerXYZ __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) = 1,
    SPEulerZXY __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) = 2
} SPEulerAngleOrder __attribute__((swift_private)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

typedef enum : uint32_t {
    SPAxisX __attribute__((swift_private)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 1,
    SPAxisY __attribute__((swift_private)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 2,
    SPAxisZ __attribute__((swift_private)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 4
} SPAxis __attribute__((swift_name("Axis3D")));
