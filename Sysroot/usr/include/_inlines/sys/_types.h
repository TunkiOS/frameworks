/* Correction to <sys/_types.h> for C++, where a pointer to void does not
 * convert to other pointers: null there is the compiler's own constant. */
#ifndef _SYSROOT_INLINES_SYS__TYPES_H_
#define _SYSROOT_INLINES_SYS__TYPES_H_

#ifdef __cplusplus
#undef __DARWIN_NULL
#define __DARWIN_NULL __null
#endif

#endif
