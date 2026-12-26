/* The numbers syscall(2) takes. Programs should call the functions of the
 * library instead, so only a few are here. */
#ifndef _SYSROOT_SYS_SYSCALL_H
#define _SYSROOT_SYS_SYSCALL_H

#define SYS_syscall 0
#define SYS_exit 1
#define SYS_fork 2
#define SYS_read 3
#define SYS_write 4
#define SYS_open 5
#define SYS_close 6
#define SYS_getpid 20
#define SYS_kill 37
#define SYS_ioctl 54
#define SYS_munmap 73
#define SYS_gettimeofday 116
#define SYS_mmap 197
#define SYS_gettid 286
#define SYS_thread_selfid 372

#endif
