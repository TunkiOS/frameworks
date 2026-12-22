#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__

void *cp_retain(void *obj) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_release(void *obj) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#endif

#ifdef __cplusplus
}
#endif
