#pragma once
#include <os/availability.h>
#include <JavaRuntimeSupport/JRSDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __x86_64__

__attribute__((visibility("default"))) API_UNAVAILABLE(ios) char *JRSCopyOSName(void) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) char *JRSCopyOSVersion(void) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) char *JRSCopyOSJavaSupportVersion(void) API_DEPRECATED("No longer supported.", macos(10.10, 11.0));
#endif

#ifdef __cplusplus
}
#endif
