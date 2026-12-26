/*
 * How a request of ioctl(2) is made up. Its low sixteen bits are a group
 * (a letter, by custom) and a number in it, the next thirteen are the size
 * of the argument, and the top three say which way the argument goes:
 * nowhere, out of the kernel or into it.
 */
#ifndef _SYSROOT_SYS_IOCCOM_H
#define _SYSROOT_SYS_IOCCOM_H

#include <_darwin/types.h>

#define IOC_VOID ((__uint32_t)0x20000000)
#define IOC_OUT ((__uint32_t)0x40000000)
#define IOC_IN ((__uint32_t)0x80000000)
#define IOC_INOUT (IOC_IN | IOC_OUT)
#define IOC_DIRMASK ((__uint32_t)0xe0000000)
#define IOCPARM_MASK 0x1fff
#define IOCPARM_MAX (IOCPARM_MASK + 1)

#define _IOC(direction, group, number, size) \
    ((number) | (group) << 8 | ((size) & IOCPARM_MASK) << 16 | (direction))
#define _IO(group, number) _IOC(IOC_VOID, group, number, 0)
#define _IOR(group, number, type) _IOC(IOC_OUT, group, number, sizeof(type))
#define _IOW(group, number, type) _IOC(IOC_IN, group, number, sizeof(type))
#define _IOWR(group, number, type) _IOC(IOC_INOUT, group, number, sizeof(type))

#endif
