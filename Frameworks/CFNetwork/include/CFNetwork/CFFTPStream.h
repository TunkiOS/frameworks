#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFStream.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainFTP API_AVAILABLE(macos(10.3));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPUserName API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPPassword API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPUsePassiveMode API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPResourceSize API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPFetchResourceInfo API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPFileTransferOffset API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPAttemptPersistentConnection API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPProxy API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPProxyHost API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPProxyPort API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPProxyUser API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPProxyPassword API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceMode API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceName API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceOwner API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceGroup API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceLink API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceSize API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceType API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceModDate API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern CFReadStreamRef _Nonnull CFReadStreamCreateWithFTPURL(CFAllocatorRef _Nullable alloc, CFURLRef _Nonnull ftpURL) API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern CFIndex CFFTPCreateParsedResourceListing(CFAllocatorRef _Nullable alloc, const UInt8 * _Nonnull buffer, CFIndex bufferLength, CFDictionaryRef _Nullable * _Nullable parsed) API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern CFWriteStreamRef _Nonnull CFWriteStreamCreateWithFTPURL(CFAllocatorRef _Nullable alloc, CFURLRef _Nonnull ftpURL) API_DEPRECATED("No longer supported.", macos(10.3, 10.11));

#ifdef __cplusplus
}
#endif
