/* Mach errors for people to read. */
#ifndef _SYSROOT_MACH_MACH_ERROR_H
#define _SYSROOT_MACH_MACH_ERROR_H

#include <mach/error.h>
#include <sys/cdefs.h>

__BEGIN_DECLS

/* The error in words, which the caller does not free. */
extern char *mach_error_string(mach_error_t error);

/* Writes `text` and the error in words to standard error. */
extern void mach_error(const char *text, mach_error_t error);

__END_DECLS

#endif
