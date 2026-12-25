/* The deprecation note of the section functions, for <mach-o/getsect.h>. */
#ifndef _SYSROOT_MACROS_MACH_O_GETSECT_H_
#define _SYSROOT_MACROS_MACH_O_GETSECT_H_

/* As __CCTOOLS_DEPRECATED, with a message or the name of a replacement. */
#define __CCTOOLS_DEPRECATED_MSG(_msg) \
    __API_DEPRECATED_WITH_REPLACEMENT(_msg, macos(10.0, 13.0), ios(1.0, 16.0), watchos(1.0, 8.0), tvos(1.0, 16.0))

#endif
