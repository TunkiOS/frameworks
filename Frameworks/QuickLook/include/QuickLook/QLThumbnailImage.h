#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <ApplicationServices/ApplicationServices.h>
#include <QuickLook/QLBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Makes a thumbnail of a document at once, or returns NULL if there can't be one.
__attribute__((visibility("default"))) extern CGImageRef QLThumbnailImageCreate(CFAllocatorRef allocator, CFURLRef url, CGSize maxThumbnailSize, CFDictionaryRef options) API_DEPRECATED("No longer supported.", macos(10.6, 15.0));
/// Whether the thumbnail is to look like an icon.
__attribute__((weak_import)) __attribute__((visibility("default"))) extern const CFStringRef kQLThumbnailOptionIconModeKey;
/// How many pixels there are to a point.
__attribute__((weak_import)) __attribute__((visibility("default"))) extern const CFStringRef kQLThumbnailOptionScaleFactorKey;

#ifdef __cplusplus
}
#endif
