/* mbstate_t alone. libc++ looks for it under this path on Darwin. */
#ifndef _SYSROOT_MBSTATE_T_H
#define _SYSROOT_MBSTATE_T_H

#include <_darwin/types.h>

typedef __darwin_mbstate_t mbstate_t;

#endif
