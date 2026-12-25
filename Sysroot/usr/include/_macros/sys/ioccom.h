/* Function-like macros of <sys/ioccom.h>: building an ioctl request number
 * and taking it apart. */
#ifndef _SYSROOT_MACROS_SYS_IOCCOM_H_
#define _SYSROOT_MACROS_SYS_IOCCOM_H_

/* A request holds, from the top: the direction (3 bits), the size of the
 * argument (13 bits), the group letter and the command (8 bits each). */
#define _IOC(inout, group, num, len) \
    ((inout) | (((len) & IOCPARM_MASK) << 16) | ((group) << 8) | (num))

/* Requests that take no argument, read one, write one, or do both. t is
 * the argument's type. */
#define _IO(g, n) _IOC(IOC_VOID, (g), (n), 0)
#define _IOR(g, n, t) _IOC(IOC_OUT, (g), (n), sizeof(t))
#define _IOW(g, n, t) _IOC(IOC_IN, (g), (n), sizeof(t))
#define _IOWR(g, n, t) _IOC(IOC_INOUT, (g), (n), sizeof(t))

/* The argument size, the request without that size, and the group. */
#define IOCPARM_LEN(x) (((x) >> 16) & IOCPARM_MASK)
#define IOCBASECMD(x) ((x) & ~(IOCPARM_MASK << 16))
#define IOCGROUP(x) (((x) >> 8) & 0xff)

#endif
