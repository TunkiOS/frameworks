/* Function-like macro of <sys/ttycom.h>: user commands of a pseudo
 * terminal. */
#ifndef _SYSROOT_MACROS_SYS_TTYCOM_H_
#define _SYSROOT_MACROS_SYS_TTYCOM_H_

/* The ioctl that sends the byte n to the primary side (man 4 pty). */
#define UIOCCMD(n) _IO('u', n)

#endif
