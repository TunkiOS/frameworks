/* Objective-C's exceptions: what @throw, @catch and @finally are compiled
 * into, over <unwind.h>. */
#ifndef _SYSROOT_OBJC_EXCEPTION_H
#define _SYSROOT_OBJC_EXCEPTION_H

#include <objc/objc.h>

#pragma clang assume_nonnull begin

OBJC_EXPORT void objc_exception_throw(id exception) __attribute__((__noreturn__));
OBJC_EXPORT void objc_exception_rethrow(void) __attribute__((__noreturn__));
OBJC_EXPORT id objc_begin_catch(void *exception);
OBJC_EXPORT void objc_end_catch(void);
OBJC_EXPORT void objc_terminate(void) __attribute__((__noreturn__));

/* Called with an exception that nothing catches, before the program ends.
 * Setting one returns the one before. */
typedef void (*objc_uncaught_exception_handler)(id _Null_unspecified exception);
OBJC_EXPORT objc_uncaught_exception_handler
objc_setUncaughtExceptionHandler(objc_uncaught_exception_handler handler);

#pragma clang assume_nonnull end

#endif
