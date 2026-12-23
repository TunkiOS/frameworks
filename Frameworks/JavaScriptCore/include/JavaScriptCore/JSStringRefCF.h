#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <JavaScriptCore/JSBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Makes a string from one of Core Foundation.
__attribute__((visibility("default"))) JSStringRef JSStringCreateWithCFString(CFStringRef string);
/// A Core Foundation string with the same text, which the caller releases.
__attribute__((visibility("default"))) CFStringRef JSStringCopyCFString(CFAllocatorRef alloc, JSStringRef string) __attribute__((cf_returns_retained));

#ifdef __cplusplus
}
#endif
