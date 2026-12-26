/* What is in a directory, and the volumes that are mounted, one URL at a
 * time. See "CFURLEnumerator" in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_URLENUMERATOR_H
#define _SYSROOT_CF_URLENUMERATOR_H

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFError.h>
#include <CoreFoundation/CFURL.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(id) __CFURLEnumerator;
typedef const struct __CFURLEnumerator *CFURLEnumeratorRef;

/* Whether to go down, what to skip, which kind of URL to give, and whether a
 * directory comes before what is in it, after it, or both. */
typedef CF_OPTIONS(CFOptionFlags, CFURLEnumeratorOptions) {
    kCFURLEnumeratorDefaultBehavior = 0,
    kCFURLEnumeratorDescendRecursively = 0x01,
    kCFURLEnumeratorSkipInvisibles = 0x02,
    kCFURLEnumeratorGenerateFileReferenceURLs = 0x04,
    kCFURLEnumeratorSkipPackageContents = 0x08,
    kCFURLEnumeratorIncludeDirectoriesPreOrder = 0x10,
    kCFURLEnumeratorIncludeDirectoriesPostOrder = 0x20,
    kCFURLEnumeratorGenerateRelativePathURLs = 0x40
};

/* The keys are of resource properties to read ahead. */
CF_EXPORT CFTypeID CFURLEnumeratorGetTypeID(void);
CF_EXPORT CFURLEnumeratorRef CFURLEnumeratorCreateForDirectoryURL(CFAllocatorRef allocator, CFURLRef directory,
                                                                  CFURLEnumeratorOptions options, CFArrayRef keys);
CF_EXPORT CFURLEnumeratorRef CFURLEnumeratorCreateForMountedVolumes(CFAllocatorRef allocator,
                                                                    CFURLEnumeratorOptions options, CFArrayRef keys);

/* The next URL: there is one, there are no more, it failed (and may go on),
 * or it is a directory that comes after what is in it. */
typedef CF_ENUM(CFIndex, CFURLEnumeratorResult) {
    kCFURLEnumeratorSuccess = 1,
    kCFURLEnumeratorEnd = 2,
    kCFURLEnumeratorError = 3,
    kCFURLEnumeratorDirectoryPostOrderSuccess = 4
};
CF_EXPORT CFURLEnumeratorResult CFURLEnumeratorGetNextURL(CFURLEnumeratorRef enumerator, CFURLRef *url,
                                                          CFErrorRef *error);

/* Leaving out what is in the directory just given, how deep the last URL
 * was, and whether the directory changed since the start. */
CF_EXPORT void CFURLEnumeratorSkipDescendents(CFURLEnumeratorRef enumerator);
CF_EXPORT CFIndex CFURLEnumeratorGetDescendentLevel(CFURLEnumeratorRef enumerator);
CF_EXPORT Boolean CFURLEnumeratorGetSourceDidChange(CFURLEnumeratorRef enumerator);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
