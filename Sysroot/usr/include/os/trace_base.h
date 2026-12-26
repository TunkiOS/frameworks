/* What the headers of the system log share. */
#ifndef _SYSROOT_OS_TRACE_BASE_H
#define _SYSROOT_OS_TRACE_BASE_H

#include <os/base.h>

/* The image this code is in, a symbol the linker makes in each one: its
 * format strings are looked up there. */
__BEGIN_DECLS
extern struct mach_header __dso_handle;
__END_DECLS

#endif
