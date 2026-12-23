#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFStream.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of a stream's errors that are an FTP server's reply codes.
__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainFTP API_AVAILABLE(macos(10.3));
/// The name to log in with, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPUserName API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The password to log in with, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPPassword API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// Whether the client opens the connection for the data, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPUsePassiveMode API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The size of the file that is read, a number.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPResourceSize API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// Whether the size is asked for before the file is read, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPFetchResourceInfo API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// Where in the file to begin, a number.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPFileTransferOffset API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// Whether the connection may serve another stream later, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPAttemptPersistentConnection API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The proxy to use, a dictionary with the keys below.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPProxy API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The host of the proxy, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPProxyHost API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The port of the proxy, a number.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPProxyPort API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The name to give to the proxy, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPProxyUser API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The password to give to the proxy, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyFTPProxyPassword API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The permission bits of a listed file, a number.
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceMode API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The name of a listed file, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceName API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The owner of a listed file, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceOwner API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The group of a listed file, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceGroup API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// Where a listed symbolic link leads, a string that is empty for other files.
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceLink API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The size of a listed file in bytes, a number.
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceSize API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// The kind of a listed file, a number with the values of `<sys/dirent.h>`.
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceType API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// When a listed file was last changed, a date.
__attribute__((visibility("default"))) extern const CFStringRef kCFFTPResourceModDate API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// Makes a stream that reads a file or the listing of a folder from an FTP server. Here it can't be opened: FTP isn't implemented.
__attribute__((visibility("default"))) extern CFReadStreamRef _Nonnull CFReadStreamCreateWithFTPURL(CFAllocatorRef _Nullable alloc, CFURLRef _Nonnull ftpURL) API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// Reads the first line of a folder's listing, in the form of `ls -l`. Returns the number of bytes that it took, 0 for an unfinished line and -1 for an error; `parsed` is NULL when the line describes no file.
__attribute__((visibility("default"))) extern CFIndex CFFTPCreateParsedResourceListing(CFAllocatorRef _Nullable alloc, const UInt8 * _Nonnull buffer, CFIndex bufferLength, CFDictionaryRef _Nullable * _Nullable parsed) API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// Makes a stream that writes a file to an FTP server. Here it can't be opened: FTP isn't implemented.
__attribute__((visibility("default"))) extern CFWriteStreamRef _Nonnull CFWriteStreamCreateWithFTPURL(CFAllocatorRef _Nullable alloc, CFURLRef _Nonnull ftpURL) API_DEPRECATED("No longer supported.", macos(10.3, 10.11));

#ifdef __cplusplus
}
#endif
