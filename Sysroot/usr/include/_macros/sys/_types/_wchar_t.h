/* C++ has wchar_t built in, so there the C type of <sys/_types/_wchar_t.h>
 * is declared under another name; _inlines/ puts the name back. */
#ifndef _SYSROOT_MACROS_SYS__TYPES__WCHAR_T_H_
#define _SYSROOT_MACROS_SYS__TYPES__WCHAR_T_H_

#ifdef __cplusplus
#define wchar_t __sysroot_wchar_t
#endif

#endif
