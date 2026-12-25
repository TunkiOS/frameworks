/* Function-like macros of <os/trace_base.h>: attributes for the unified log's
   declarations. */
#ifndef _SYSROOT_MACROS_OS_TRACE_BASE_H_
#define _SYSROOT_MACROS_OS_TRACE_BASE_H_

/* os_log-style format checking: positions of the format and of its first
   argument. */
#define OS_LOG_FORMATLIKE(x, y) __attribute__((__format__(__os_log__, x, y)))

/* A typedef that Swift imports as a type of its own (struct or enum). */
#define LOG_SWIFT_NEWTYPE(_type) __attribute__((__swift_newtype__(_type)))

/* A declaration's name in Swift, for the C interface only: the Objective-C
   one, which Swift reads, keeps its declarations' own names. */
#if defined(__OBJC__)
#define LOG_SWIFT_NAME(_type)
#else
#define LOG_SWIFT_NAME(_type) __attribute__((__swift_name__(#_type)))
#endif

#endif
