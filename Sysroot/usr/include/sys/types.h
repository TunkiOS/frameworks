/* The system's basic types. See POSIX <sys/types.h> and types(5). */
#ifndef _SYSROOT_SYS_TYPES_H
#define _SYSROOT_SYS_TYPES_H

#include <_darwin/fdset.h>
#include <_darwin/pthread.h>
#include <_darwin/types.h>
#include <machine/endian.h>

/* Integers of an exact width. */
typedef signed char int8_t;
typedef short int16_t;
typedef int int32_t;
typedef long long int64_t;
typedef unsigned char u_int8_t;
typedef unsigned short u_int16_t;
typedef unsigned int u_int32_t;
typedef unsigned long long u_int64_t;
typedef __darwin_intptr_t intptr_t;
typedef unsigned long uintptr_t;

/* Short names for the unsigned types. */
typedef unsigned char u_char;
typedef unsigned short u_short;
typedef unsigned int u_int;
typedef unsigned long u_long;
typedef unsigned short ushort;
typedef unsigned int uint;
typedef u_int64_t u_quad_t;
typedef int64_t quad_t;

/* Sizes and time. */
typedef __darwin_size_t size_t;
typedef __darwin_ssize_t ssize_t;
typedef __darwin_size_t rsize_t;
typedef __darwin_time_t time_t;
typedef __darwin_clock_t clock_t;
typedef __darwin_suseconds_t suseconds_t;
typedef __darwin_useconds_t useconds_t;
typedef int errno_t;

/* Files and devices. */
typedef __darwin_off_t off_t;
typedef __darwin_blkcnt_t blkcnt_t;
typedef __darwin_blksize_t blksize_t;
typedef __darwin_dev_t dev_t;
typedef __darwin_fsblkcnt_t fsblkcnt_t;
typedef __darwin_fsfilcnt_t fsfilcnt_t;
typedef __darwin_ino_t ino_t;
typedef __darwin_ino64_t ino64_t;
typedef __darwin_mode_t mode_t;
typedef __uint16_t nlink_t;
typedef int32_t daddr_t;
typedef char *caddr_t;

/* Processes, users and System V keys. */
typedef __darwin_pid_t pid_t;
typedef __darwin_uid_t uid_t;
typedef __darwin_gid_t gid_t;
typedef __darwin_id_t id_t;
typedef __int32_t key_t;

/* Internet addresses and ports, in network byte order. */
typedef __uint32_t in_addr_t;
typedef __uint16_t in_port_t;

/* A device number: the driver in the top eight bits, the unit in the other
 * twenty-four. The compiler shows macros of these names on macOS in C and
 * functions in C++, and so does this. */
#ifdef __cplusplus
static inline __int32_t major(__uint32_t device) { return (__int32_t)(device >> 24); }
static inline __int32_t minor(__uint32_t device) { return (__int32_t)(device & 0xffffff); }
static inline dev_t makedev(__uint32_t driver, __uint32_t unit) { return (dev_t)(driver << 24 | unit); }
#else
#define major(device) ((__int32_t)((__uint32_t)(device) >> 24))
#define minor(device) ((__int32_t)((__uint32_t)(device) & 0xffffff))
#define makedev(driver, unit) ((dev_t)(((__uint32_t)(driver) << 24) | (__uint32_t)(unit)))
#endif

#endif
