/* URLs (RFC 3986), and the file paths they stand for. See "CFURL" in
 * Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_URL_H
#define _SYSROOT_CF_URL_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFString.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_TYPE(NSURL) __CFURL;
typedef const struct __CFURL *CFURLRef;

/* How a path separates its parts: with slashes, with the colons of the
 * classic Mac OS, or with backslashes. */
typedef CF_ENUM(CFIndex, CFURLPathStyle) {
    kCFURLPOSIXPathStyle = 0,
    kCFURLHFSPathStyle = 1,
    kCFURLWindowsPathStyle = 2
};

CF_EXPORT CFTypeID CFURLGetTypeID(void);

/* URLs from text or its bytes, alone or relative to a base. */
CF_EXPORT CFURLRef CFURLCreateWithString(CFAllocatorRef allocator, CFStringRef text, CFURLRef base);
CF_EXPORT CFURLRef CFURLCreateWithBytes(CFAllocatorRef allocator, const UInt8 *bytes, CFIndex length,
                                        CFStringEncoding encoding, CFURLRef base);
CF_EXPORT CFURLRef CFURLCreateAbsoluteURLWithBytes(CFAllocatorRef allocator, const UInt8 *bytes, CFIndex length,
                                                   CFStringEncoding encoding, CFURLRef base, Boolean compatibly);
CF_EXPORT CFDataRef CFURLCreateData(CFAllocatorRef allocator, CFURLRef url, CFStringEncoding encoding,
                                    Boolean escapeWhitespace);
CF_EXPORT CFURLRef CFURLCopyAbsoluteURL(CFURLRef url);
CF_EXPORT CFURLRef CFURLGetBaseURL(CFURLRef url);
CF_EXPORT CFStringRef CFURLGetString(CFURLRef url);

/* URLs from paths, and back. */
CF_EXPORT CFURLRef CFURLCreateWithFileSystemPath(CFAllocatorRef allocator, CFStringRef path, CFURLPathStyle style,
                                                 Boolean directory);
CF_EXPORT CFURLRef CFURLCreateWithFileSystemPathRelativeToBase(CFAllocatorRef allocator, CFStringRef path,
                                                               CFURLPathStyle style, Boolean directory,
                                                               CFURLRef base);
CF_EXPORT CFURLRef CFURLCreateFromFileSystemRepresentation(CFAllocatorRef allocator, const UInt8 *path,
                                                           CFIndex length, Boolean directory);
CF_EXPORT CFURLRef CFURLCreateFromFileSystemRepresentationRelativeToBase(CFAllocatorRef allocator,
                                                                         const UInt8 *path, CFIndex length,
                                                                         Boolean directory, CFURLRef base);
CF_EXPORT CFStringRef CFURLCopyFileSystemPath(CFURLRef url, CFURLPathStyle style);
CF_EXPORT Boolean CFURLGetFileSystemRepresentation(CFURLRef url, Boolean resolve, UInt8 *buffer, CFIndex size);

/* The parts of a URL. */
CF_EXPORT Boolean CFURLCanBeDecomposed(CFURLRef url);
CF_EXPORT CFStringRef CFURLCopyScheme(CFURLRef url);
CF_EXPORT CFStringRef CFURLCopyNetLocation(CFURLRef url);
CF_EXPORT CFStringRef CFURLCopyUserName(CFURLRef url);
CF_EXPORT CFStringRef CFURLCopyPassword(CFURLRef url);
CF_EXPORT CFStringRef CFURLCopyHostName(CFURLRef url);
CF_EXPORT SInt32 CFURLGetPortNumber(CFURLRef url);
CF_EXPORT CFStringRef CFURLCopyPath(CFURLRef url);
CF_EXPORT CFStringRef CFURLCopyStrictPath(CFURLRef url, Boolean *absolute);
CF_EXPORT Boolean CFURLHasDirectoryPath(CFURLRef url);
CF_EXPORT CFStringRef CFURLCopyResourceSpecifier(CFURLRef url);
CF_EXPORT CFStringRef CFURLCopyParameterString(CFURLRef url, CFStringRef left);
CF_EXPORT CFStringRef CFURLCopyQueryString(CFURLRef url, CFStringRef left);
CF_EXPORT CFStringRef CFURLCopyFragment(CFURLRef url, CFStringRef left);

/* The same as places in the URL's bytes. */
typedef CF_ENUM(CFIndex, CFURLComponentType) {
    kCFURLComponentScheme = 1,
    kCFURLComponentNetLocation = 2,
    kCFURLComponentPath = 3,
    kCFURLComponentResourceSpecifier = 4,
    kCFURLComponentUser = 5,
    kCFURLComponentPassword = 6,
    kCFURLComponentUserInfo = 7,
    kCFURLComponentHost = 8,
    kCFURLComponentPort = 9,
    kCFURLComponentParameterString = 10,
    kCFURLComponentQuery = 11,
    kCFURLComponentFragment = 12
};
CF_EXPORT CFIndex CFURLGetBytes(CFURLRef url, UInt8 *buffer, CFIndex size);
CF_EXPORT CFRange CFURLGetByteRangeForComponent(CFURLRef url, CFURLComponentType component,
                                                CFRange *withSeparators);

/* The last part of the path and its extension. */
CF_EXPORT CFStringRef CFURLCopyLastPathComponent(CFURLRef url);
CF_EXPORT CFStringRef CFURLCopyPathExtension(CFURLRef url);
CF_EXPORT CFURLRef CFURLCreateCopyAppendingPathComponent(CFAllocatorRef allocator, CFURLRef url,
                                                         CFStringRef component, Boolean directory);
CF_EXPORT CFURLRef CFURLCreateCopyDeletingLastPathComponent(CFAllocatorRef allocator, CFURLRef url);
CF_EXPORT CFURLRef CFURLCreateCopyAppendingPathExtension(CFAllocatorRef allocator, CFURLRef url,
                                                         CFStringRef extension);
CF_EXPORT CFURLRef CFURLCreateCopyDeletingPathExtension(CFAllocatorRef allocator, CFURLRef url);

/* Percent escapes. "Left" are characters whose escapes stay as they are. */
CF_EXPORT CFStringRef CFURLCreateStringByAddingPercentEscapes(CFAllocatorRef allocator, CFStringRef text,
                                                              CFStringRef unescaped, CFStringRef escaped,
                                                              CFStringEncoding encoding);
CF_EXPORT CFStringRef CFURLCreateStringByReplacingPercentEscapes(CFAllocatorRef allocator, CFStringRef text,
                                                                 CFStringRef left);
CF_EXPORT CFStringRef CFURLCreateStringByReplacingPercentEscapesUsingEncoding(CFAllocatorRef allocator,
                                                                              CFStringRef text, CFStringRef left,
                                                                              CFStringEncoding encoding);

/* The file that a file reference of the Carbon File Manager names, and the
 * other way around. The structure is in CarbonCore's <Files.h>. */
struct FSRef;
CF_EXPORT CFURLRef CFURLCreateFromFSRef(CFAllocatorRef allocator, const struct FSRef *reference);
CF_EXPORT Boolean CFURLGetFSRef(CFURLRef url, struct FSRef *reference);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
