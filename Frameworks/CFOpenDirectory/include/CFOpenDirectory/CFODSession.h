#pragma once
#include <os/availability.h>
#include <CFOpenDirectory/CFOpenDirectory.h>

#ifdef __cplusplus
extern "C" {
#endif

extern ODSessionRef kODSessionDefault API_AVAILABLE(macos(10.6));
extern CFTypeID ODSessionGetTypeID(void) API_AVAILABLE(macos(10.6));
extern ODSessionRef ODSessionCreate(CFAllocatorRef allocator, CFDictionaryRef options, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern CFArrayRef ODSessionCopyNodeNames(CFAllocatorRef allocator, ODSessionRef session, CFErrorRef *error) API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif
