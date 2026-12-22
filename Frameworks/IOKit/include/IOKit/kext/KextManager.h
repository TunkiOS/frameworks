#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <libkern/OSReturn.h>
#include <sys/cdefs.h>

#ifdef __cplusplus
extern "C" {
#endif

CFURLRef KextManagerCreateURLForBundleIdentifier(CFAllocatorRef allocator, CFStringRef kextIdentifier) API_AVAILABLE(macos(10.2));
OSReturn KextManagerLoadKextWithIdentifier(CFStringRef kextIdentifier, CFArrayRef dependencyKextAndFolderURLs) API_AVAILABLE(macos(10.6));
OSReturn KextManagerLoadKextWithURL(CFURLRef kextURL, CFArrayRef dependencyKextAndFolderURLs) API_AVAILABLE(macos(10.6));
OSReturn KextManagerUnloadKextWithIdentifier(CFStringRef kextIdentifier) API_AVAILABLE(macos(10.7));
CFDictionaryRef KextManagerCopyLoadedKextInfo(CFArrayRef kextIdentifiers, CFArrayRef infoKeys) API_AVAILABLE(macos(10.7));

#ifdef __cplusplus
}
#endif
