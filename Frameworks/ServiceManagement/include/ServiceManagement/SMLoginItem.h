#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/cdefs.h>
#include <xpc/xpc.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.6, 13.0)) __attribute__((visibility("default"))) __attribute__((nonnull(1))) extern Boolean SMLoginItemSetEnabled(CFStringRef identifier, Boolean enabled);

#ifdef __cplusplus
}
#endif
