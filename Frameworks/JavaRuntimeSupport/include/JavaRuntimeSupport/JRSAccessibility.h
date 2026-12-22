#pragma once
#include <os/availability.h>
#include <JavaRuntimeSupport/JRSDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSAccessibilityUnregisterUniqueIdForUIElement(id element);
#else
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) void JRSAccessibilityUnregisterUniqueIdForUIElement(int element);
#endif

#ifdef __cplusplus
}
#endif
