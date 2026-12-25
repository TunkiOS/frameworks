/* Function-like macro of <sys/un.h>: the length of a socket address. */
#ifndef _SYSROOT_MACROS_SYS_UN_H_
#define _SYSROOT_MACROS_SYS_UN_H_

/* The bytes in use in the address at su: all up to the path, and the path
 * without its terminator. */
#define SUN_LEN(su) \
    (sizeof(*(su)) - sizeof((su)->sun_path) + __builtin_strlen((su)->sun_path))

#endif
