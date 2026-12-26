/* Mach's error codes in general: the kernel's own (<mach/kern_return.h>) and
 * those of other subsystems, which set the higher bits. */
#ifndef _SYSROOT_MACH_ERROR_H
#define _SYSROOT_MACH_ERROR_H

#include <mach/kern_return.h>

typedef kern_return_t mach_error_t;

#define ERR_SUCCESS ((mach_error_t)0)

#endif
