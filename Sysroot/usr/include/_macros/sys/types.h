/* Function-like macros of <sys/types.h>: device numbers, and counting
 * units. */
#ifndef _SYSROOT_MACROS_SYS_TYPES_H_
#define _SYSROOT_MACROS_SYS_TYPES_H_

/* A device number holds the driver in its top 8 bits and the unit in the
 * other 24. */
#define major(x) ((int32_t)(((u_int32_t)(x) >> 24) & 0xff))
#define minor(x) ((int32_t)((x) & 0xffffff))
#define makedev(x, y) ((dev_t)(((x) << 24) | (y)))

/* How many units of y it takes to hold x. */
#define howmany(x, y) __DARWIN_howmany(x, y)

#endif
