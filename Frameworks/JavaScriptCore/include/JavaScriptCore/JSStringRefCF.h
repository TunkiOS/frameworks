#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <JavaScriptCore/JSBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) JSStringRef JSStringCreateWithCFString(CFStringRef string);
__attribute__((visibility("default"))) CFStringRef JSStringCopyCFString(CFAllocatorRef alloc, JSStringRef string) __attribute__((cf_returns_retained));

#ifdef __cplusplus
}
#endif
