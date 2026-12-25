/* A function-like macro of <Foundation/NSScanner.h>. */
#ifndef _SYSROOT_MACROS_FOUNDATION_NSSCANNER_H_
#define _SYSROOT_MACROS_FOUNDATION_NSSCANNER_H_

/* Methods deprecated for Swift alone, which has others in their place. */
#if defined(__swift__)
#define _NS_SCANNER_DEPRECATED_FOR_SWIFT_ONLY_WITH_REPLACEMENT(...) API_DEPRECATED_WITH_REPLACEMENT(__VA_ARGS__)
#else
#define _NS_SCANNER_DEPRECATED_FOR_SWIFT_ONLY_WITH_REPLACEMENT(...)
#endif

#endif
