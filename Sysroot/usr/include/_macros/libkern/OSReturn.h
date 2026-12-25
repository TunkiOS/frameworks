/* Function-like macros of <libkern/OSReturn.h>: a kernel library error is the
   library's system and subsystem with a code (see <mach/error.h>). */
#ifndef _SYSROOT_MACROS_LIBKERN_OSRETURN_H_
#define _SYSROOT_MACROS_LIBKERN_OSRETURN_H_

#define libkern_common_err(return) (sys_libkern | sub_libkern_common | (return))
#define libkern_metaclass_err(return) (sys_libkern | sub_libkern_metaclass | (return))

#endif
