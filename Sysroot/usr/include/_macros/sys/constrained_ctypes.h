/* Function-like macros of <sys/constrained_ctypes.h>: pointer types that
 * carry a bounds annotation. */
#ifndef _SYSROOT_MACROS_SYS_CONSTRAINED_CTYPES_H_
#define _SYSROOT_MACROS_SYS_CONSTRAINED_CTYPES_H_

/* Without -fbounds-safety an annotated pointer is a plain pointer, and the
 * headers declare no extra types for it. */
#define __CCT_DECLARE_CONSTRAINED_PTR_TYPE(basetype, basetag, ...)
#define __CCT_DECLARE_CONSTRAINED_PTR_TYPES(basetype, basetag)

#endif
