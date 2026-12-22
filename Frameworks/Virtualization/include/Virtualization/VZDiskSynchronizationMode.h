#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) VZDiskSynchronizationMode : NSInteger;
typedef enum VZDiskSynchronizationMode VZDiskSynchronizationMode;

enum API_AVAILABLE(macos(14.0)) VZDiskSynchronizationMode : NSInteger {
    VZDiskSynchronizationModeFull,
    VZDiskSynchronizationModeNone
};
#else

enum API_AVAILABLE(macos(14.0)) {
    VZDiskSynchronizationModeFull,
    VZDiskSynchronizationModeNone
};
#endif

#ifdef __cplusplus
}
#endif
