/* The person's home directory. See "CFCopyHomeDirectoryURL" in Apple's Core
 * Foundation documentation: other systems than macOS have it. */
#ifndef _SYSROOT_CF_UTILITIES_H
#define _SYSROOT_CF_UTILITIES_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFURL.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

CF_EXPORT CFURLRef CFCopyHomeDirectoryURL(void) API_UNAVAILABLE(macos);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
