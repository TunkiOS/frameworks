/* Function-like macro of <sys/fcntl.h>: leases. */
#ifndef _SYSROOT_MACROS_SYS_FCNTL_H_
#define _SYSROOT_MACROS_SYS_FCNTL_H_

/* The argument of F_SETLEASE: the lease type t, with oc from bit 2 up. */
#define F_SETLEASE_ARG(t, oc) ((t) | ((oc) << 2))

#endif
